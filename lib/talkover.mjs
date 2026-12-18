// Shared setup for the TalkBack scripts: a talkover backend and adb, both on the same emulator.
// Env: TALKOVER (mweb-talkover checkout, required), ANDROID_SERIAL (default emulator-5554).
import { execFileSync } from 'node:child_process';
import path from 'node:path';

if (!process.env.TALKOVER) throw new Error('set TALKOVER to the mweb-talkover checkout');
const { AndroidBackend, adbPath } = await import(path.join(process.env.TALKOVER, 'src/android/backend.js'));

export const serial = process.env.ANDROID_SERIAL || 'emulator-5554';
export const adb = (...a) => execFileSync(adbPath(), ['-s', serial, ...a], { encoding: 'utf8' }).trim();
export const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

// Returns { backend, heard }: heard() gives the speech since the last reset(), reset() clears it.
export function talkback() {
  const backend = new AndroidBackend({ serial, log: (m) => console.error('[talkover]', m) });
  let said = [];
  backend.on('output', ({ data }) => said.push(data));
  return { backend, heard: () => said, reset: () => { said = []; } };
}

// Open the app (fresh unless keepState) and return what TalkBack said while it opened.
export async function launch(t, { pkg = 'measure.roles', keepState = false } = {}) {
  if (!keepState) adb('shell', 'am', 'force-stop', pkg);
  t.reset();
  adb('shell', 'am', 'start', '-W', '-n', `${pkg}/.MainActivity`);
  await sleep(3000);
  (t.backend.reader ?? t.backend.parser).flush(); // talkover renamed parser to reader
  return t.heard();
}
