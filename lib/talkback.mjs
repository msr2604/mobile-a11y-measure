// The one place that talks to mweb-talkover (https://github.com/msr2604/mweb-talkover), which sends
// TalkBack gestures to the device and reads TalkBack's speech from its log.
//
// Env: TALKOVER = the mweb-talkover checkout. ANDROID_SERIAL picks the device (default: the only one).
import { execFileSync } from 'node:child_process';
import path from 'node:path';

export const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

/**
 * Connect to TalkBack on the device. Returns:
 *   backend      mweb-talkover's Android backend: start(), stop(), gesture(name), on('output', ...)
 *   adb(...args) runs adb against the chosen device and returns its trimmed output
 *   adbPath, serial  for callers that start their own adb process
 *   flushSpeech()    reads any speech still waiting in the log
 *   meta         what the run was made on, for the result file
 * TalkBack is turned back off if the process is interrupted.
 */
export async function openTalkBack({ log } = {}) {
  if (!process.env.TALKOVER) throw new Error('set TALKOVER to the mweb-talkover checkout');
  const talkover = path.resolve(process.env.TALKOVER);
  const { AndroidBackend, adbPath } = await import(path.join(talkover, 'src/android/backend.js'));
  const adbBin = adbPath();
  const serial = process.env.ANDROID_SERIAL || execFileSync(adbBin, ['get-serialno'], { encoding: 'utf8' }).trim();
  const adb = (...args) => execFileSync(adbBin, ['-s', serial, ...args], { encoding: 'utf8' }).trim();
  const prop = (name) => adb('shell', 'getprop', name);
  const backend = new AndroidBackend({ serial, ...(log ? { log } : {}) });
  for (const signal of ['SIGINT', 'SIGTERM']) process.once(signal, () => backend.stop().finally(() => process.exit(130)));
  const meta = {
    screenReader: 'TalkBack',
    version: (await backend.capabilities()).atVersion,
    device: `${prop('ro.product.model')} (${/ranchu|goldfish/.test(prop('ro.hardware')) ? 'emulator' : 'phone'})`,
    os: `Android ${prop('ro.build.version.release')} (${prop('ro.build.id')})`,
    tool: `mweb-talkover ${execFileSync('git', ['-C', talkover, 'describe', '--tags', '--always'], { encoding: 'utf8' }).trim()}`,
    date: new Date().toISOString().slice(0, 10),
  };
  return { backend, adb, adbPath: adbBin, serial, meta, flushSpeech: () => backend.reader.flush() };
}

const TALKBACK_SERVICE = 'com.google.android.marvin.talkback/com.google.android.marvin.talkback.TalkBackService';

/**
 * TalkBack on a real phone. mweb-talkover sends gestures through the emulator, so it can't drive a phone.
 * This turns TalkBack on through the settings, reads its speech from the log with mweb-talkover's reader,
 * and leaves moving the focus to the caller (see `Nodes focus` in lib/android-nodes). Returns:
 *   start()      turns TalkBack on, and fails if its speech isn't in the log
 *   stop()       puts the accessibility settings back as they were
 *   heard(ms)    waits, then returns what was said since the last call
 *   adb, meta    as openTalkBack()
 */
export async function openTalkBackOnPhone() {
  if (!process.env.TALKOVER) throw new Error('set TALKOVER to the mweb-talkover checkout');
  const talkover = path.resolve(process.env.TALKOVER);
  const { adbPath } = await import(path.join(talkover, 'src/android/backend.js'));
  const { TalkBackLog, followLogcat } = await import(path.join(talkover, 'src/android/talkback-log.js'));
  const adbBin = adbPath();
  const serial = process.env.ANDROID_SERIAL || execFileSync(adbBin, ['get-serialno'], { encoding: 'utf8' }).trim();
  const adb = (...args) => execFileSync(adbBin, ['-s', serial, ...args], { encoding: 'utf8' }).trim();
  const prop = (name) => adb('shell', 'getprop', name);
  const setting = (name) => adb('shell', 'settings', 'get', 'secure', name);
  let said = [], logcat = null, before = null;
  const reader = new TalkBackLog(({ data }) => said.push(data));
  const stop = async () => {
    logcat?.kill();
    logcat = null;
    if (!before) return;
    if (before.services === 'null') adb('shell', 'settings', 'delete', 'secure', 'enabled_accessibility_services');
    else adb('shell', 'settings', 'put', 'secure', 'enabled_accessibility_services', before.services);
    adb('shell', 'settings', 'put', 'secure', 'accessibility_enabled', before.enabled === '1' ? '1' : '0');
    before = null;
  };
  for (const signal of ['SIGINT', 'SIGTERM']) process.once(signal, () => stop().finally(() => process.exit(130)));
  const heard = async (ms) => { await sleep(ms); reader.flush(); const out = said; said = []; return out; };
  const start = async () => {
    before = { services: setting('enabled_accessibility_services'), enabled: setting('accessibility_enabled') };
    if (before.services.includes(TALKBACK_SERVICE)) throw new Error('TalkBack is already on; turn it off and run again');
    logcat = followLogcat({ adb: adbBin, serial, since: adb('shell', 'date', '+%s.000'), reader });
    adb('shell', 'settings', 'put', 'secure', 'enabled_accessibility_services',
      [...(before.services === 'null' ? [] : before.services.split(':')), TALKBACK_SERVICE].join(':'));
    adb('shell', 'settings', 'put', 'secure', 'accessibility_enabled', '1');
    await sleep(7000);
    if (reader.heard === 0) {
      throw new Error('TalkBack started, but its speech is not in the log. Set TalkBack > Settings > Advanced settings > '
        + 'Developer settings > Log output level to VERBOSE');
    }
    await heard(0);
  };
  const meta = {
    screenReader: 'TalkBack',
    version: adb('shell', 'dumpsys', 'package', 'com.google.android.marvin.talkback').match(/versionName=(\S+)/)?.[1],
    device: `${prop('ro.product.model')} (phone)`,
    os: `Android ${prop('ro.build.version.release')} (${prop('ro.build.id')})`,
    tool: `mweb-talkover ${execFileSync('git', ['-C', talkover, 'describe', '--tags', '--always'], { encoding: 'utf8' }).trim()} (log reader only)`,
    date: new Date().toISOString().slice(0, 10),
  };
  return { start, stop, heard, adb, meta };
}
