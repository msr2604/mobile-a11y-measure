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
