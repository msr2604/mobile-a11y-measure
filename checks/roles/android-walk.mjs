// Walk the roles check app with TalkBack and save what it says for each swipe.
// Uses the talkover Android backend (https://github.com/msr2604/mweb-talkover) for gestures + speech.
//
// Usage: TALKOVER=~/Projects/mweb-talkover node checks/roles/android-walk.mjs <out.json> [steps]
// Needs: a running Google Play emulator (emulator-5554), the roles APK installed,
//        TalkBack log output level set to VERBOSE (as talkover requires).
import { execFileSync } from 'node:child_process';
import { writeFileSync } from 'node:fs';
import path from 'node:path';

const talkover = process.env.TALKOVER;
if (!talkover) throw new Error('set TALKOVER to the mweb-talkover checkout');
const { AndroidBackend, adbPath } = await import(path.join(talkover, 'src/android/backend.js'));

const out = process.argv[2];
const steps = Number(process.argv[3] ?? 22);
const adb = (...a) => execFileSync(adbPath(), ['-s', process.env.ANDROID_SERIAL || 'emulator-5554', ...a], { encoding: 'utf8' }).trim();
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const backend = new AndroidBackend({ log: (m) => console.error('[talkover]', m) });
let heard = [];
backend.on('output', ({ data }) => heard.push(data));

const walk = { app: 'measure.roles', talkback: (await backend.capabilities()).atVersion,
  android: adb('shell', 'getprop', 'ro.build.version.release'), steps: [] };
await backend.start();
try {
  // KEEP_STATE=1 walks the app as it is (e.g. after toggling a control by hand) instead of relaunching it.
  if (!process.env.KEEP_STATE) adb('shell', 'am', 'force-stop', 'measure.roles');
  heard = [];
  adb('shell', 'am', 'start', '-W', '-n', 'measure.roles/.MainActivity');
  await sleep(3000);
  backend.parser.flush();
  walk.launch = heard;
  for (let i = 1; i <= steps; i++) {
    heard = [];
    await backend.gesture('swipeRight');
    walk.steps.push({ step: i, said: heard });
    console.log(i, JSON.stringify(heard));
    if (heard.some((s) => s.includes('End of list'))) break;
  }
} finally {
  await backend.stop();
  adb('shell', 'am', 'force-stop', 'measure.roles');
}
writeFileSync(out, JSON.stringify(walk, null, 2) + '\n');
console.log('saved', out);
