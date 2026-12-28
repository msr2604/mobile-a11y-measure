// The one place that talks to mweb-talkover (https://github.com/msr2604/mweb-talkover), which reads
// TalkBack's speech from its log and, on an emulator, sends TalkBack gestures.
//
// Two ways to walk a screen, with the same result shape:
//   openTalkBack()         gestures (swipe, double-tap), as a person uses TalkBack. Emulator only.
//   openTalkBackByFocus()  no gestures: the caller moves the focus through the accessibility API. Any device.
//
// Env: TALKOVER = the mweb-talkover checkout. ANDROID_SERIAL picks the device (default: the only one).
import { execFileSync } from 'node:child_process';
import path from 'node:path';

export const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

const TALKBACK_PACKAGE = 'com.google.android.marvin.talkback';
const TALKBACK_SERVICE = `${TALKBACK_PACKAGE}/${TALKBACK_PACKAGE}.TalkBackService`;

// What both ways need: the checkout, adb for the chosen device, and what the run is made on.
async function connect() {
  if (!process.env.TALKOVER) throw new Error('set TALKOVER to the mweb-talkover checkout');
  const talkover = path.resolve(process.env.TALKOVER);
  const backend = await import(path.join(talkover, 'src/android/backend.js'));
  const adbBin = backend.adbPath();
  const serial = process.env.ANDROID_SERIAL || execFileSync(adbBin, ['get-serialno'], { encoding: 'utf8' }).trim();
  const adb = (...args) => execFileSync(adbBin, ['-s', serial, ...args], { encoding: 'utf8' }).trim();
  const prop = (name) => adb('shell', 'getprop', name);
  const meta = {
    screenReader: 'TalkBack',
    version: adb('shell', 'dumpsys', 'package', TALKBACK_PACKAGE).match(/versionName=(\S+)/)?.[1],
    device: `${prop('ro.product.model')} (${/ranchu|goldfish/.test(prop('ro.hardware')) ? 'emulator' : 'phone'})`,
    os: `Android ${prop('ro.build.version.release')} (${prop('ro.build.id')})`,
    tool: `mweb-talkover ${execFileSync('git', ['-C', talkover, 'describe', '--tags', '--always'], { encoding: 'utf8' }).trim()}`,
    date: new Date().toISOString().slice(0, 10),
  };
  return { talkover, backend, adbBin, serial, adb, meta };
}

/**
 * Connect to TalkBack and drive it with gestures. Returns:
 *   backend      mweb-talkover's Android backend: start(), stop(), gesture(name), on('output', ...)
 *   adb(...args) runs adb against the chosen device and returns its trimmed output
 *   adbPath, serial  for callers that start their own adb process
 *   flushSpeech()    reads any speech still waiting in the log
 *   meta         what the run was made on, for the result file
 * TalkBack is turned back off if the process is interrupted.
 */
export async function openTalkBack({ log } = {}) {
  const { backend: { AndroidBackend }, adbBin, serial, adb, meta } = await connect();
  const backend = new AndroidBackend({ serial, ...(log ? { log } : {}) });
  for (const signal of ['SIGINT', 'SIGTERM']) process.once(signal, () => backend.stop().finally(() => process.exit(130)));
  return { backend, adb, adbPath: adbBin, serial, meta, flushSpeech: () => backend.reader.flush() };
}

/**
 * Connect to TalkBack without gestures. TalkBack is turned on through the settings and its speech is read
 * from the log; the caller moves the focus and activates controls itself (see `Nodes focus` in lib/android-nodes).
 * Returns:
 *   start()      turns TalkBack on, and fails if its speech isn't in the log
 *   stop()       puts the accessibility settings back as they were; never throws
 *   heard(ms)    waits at least ms and until TalkBack has gone quiet, then returns what was said since the last call.
 *                Fails if the log was lost, so that lost speech is never saved as silence.
 *   adb, meta    as openTalkBack()
 */
export async function openTalkBackByFocus() {
  const { talkover, adbBin, serial, adb, meta } = await connect();
  const { TalkBackLog, followLogcat } = await import(path.join(talkover, 'src/android/talkback-log.js'));
  const QUIET_MS = 400, MAX_WAIT_MS = 6000, STARTUP_MAX_MS = 15000;
  const services = () => adb('shell', 'settings', 'get', 'secure', 'enabled_accessibility_services')
    .split(':').filter((s) => s && s !== 'null');
  const setServices = (list) => (list.length
    ? adb('shell', 'settings', 'put', 'secure', 'enabled_accessibility_services', list.join(':'))
    : adb('shell', 'settings', 'delete', 'secure', 'enabled_accessibility_services'));
  let said = [], logcat = null, before = null, broken = null;
  const reader = new TalkBackLog(({ data }) => said.push(data));

  const stop = async () => {
    logcat?.kill();
    logcat = null;
    if (!before) return;
    const was = before;
    before = null;
    for (const put of [() => setServices(was.services), () => adb('shell', 'settings', 'put', 'secure', 'accessibility_enabled', was.enabled)]) {
      try { put(); } catch (err) { console.error(`could not put the accessibility settings back: ${err.message}`); }
    }
  };
  for (const signal of ['SIGINT', 'SIGTERM']) process.once(signal, () => stop().finally(() => process.exit(130)));

  const heard = async (ms) => {
    const until = Date.now() + Math.max(ms, MAX_WAIT_MS);
    await sleep(ms);
    while (Date.now() - reader.lastSpeechAt < QUIET_MS && Date.now() < until) await sleep(100);
    reader.flush();
    if (broken || reader.error) throw new Error(`TalkBack's log can't be read any more (${broken ?? reader.error.message})`);
    const out = said;
    said = [];
    return out;
  };

  const start = async () => {
    const found = services();
    if (found.includes(TALKBACK_SERVICE)) throw new Error('TalkBack is already on; turn it off and run again');
    before = { services: found, enabled: adb('shell', 'settings', 'get', 'secure', 'accessibility_enabled') === '1' ? '1' : '0' };
    logcat = followLogcat({
      adb: adbBin, serial, since: adb('shell', 'date', '+%s.000'), reader,
      onExit: (why) => { if (logcat) broken = `logcat stopped: ${why}`; },
    });
    setServices([...found, TALKBACK_SERVICE]);
    adb('shell', 'settings', 'put', 'secure', 'accessibility_enabled', '1');
    for (const end = Date.now() + STARTUP_MAX_MS; reader.heard === 0 && Date.now() < end;) await sleep(250);
    if (reader.heard === 0) {
      throw new Error('TalkBack started, but its speech is not in the log. Set TalkBack > Settings > Advanced settings > '
        + 'Developer settings > Log output level to VERBOSE');
    }
    await heard(2000); // let the greeting finish, and drop it
  };
  return { start, stop, heard, adb, meta: { ...meta, tool: `${meta.tool} (log reader only)` } };
}
