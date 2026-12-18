// Open an app, swipe right through it with TalkBack and save what TalkBack says at each stop.
// Called by checks/roles/android.sh; gestures and speech come from mweb-talkover.
//
// Usage: TALKOVER=<mweb-talkover checkout> node talkback-walk.mjs <out.json> <package> <app> <toolkit>
import { execFileSync } from 'node:child_process';
import { writeFileSync } from 'node:fs';
import path from 'node:path';

const [out, pkg, app, toolkit] = process.argv.slice(2);
if (!toolkit) { console.error('usage: talkback-walk.mjs <out.json> <package> <app> <toolkit>'); process.exit(2); }
const MAX_STEPS = 30;
const talkover = process.env.TALKOVER;
const { AndroidBackend, adbPath } = await import(path.join(talkover, 'src/android/backend.js'));

const serial = process.env.ANDROID_SERIAL || execFileSync(adbPath(), ['get-serialno'], { encoding: 'utf8' }).trim();
const adb = (...a) => execFileSync(adbPath(), ['-s', serial, ...a], { encoding: 'utf8' }).trim();
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

const backend = new AndroidBackend({ serial, log: (m) => console.error('[talkover]', m) });
let said = [];
backend.on('output', ({ data }) => said.push(data));

const walk = {
  meta: {
    screenReader: 'TalkBack',
    version: (await backend.capabilities()).atVersion,
    device: `${adb('shell', 'getprop', 'ro.product.model')} (emulator)`,
    os: `Android ${adb('shell', 'getprop', 'ro.build.version.release')} (${adb('shell', 'getprop', 'ro.build.id')})`,
    app, toolkit,
    tool: `mweb-talkover ${execFileSync('git', ['-C', talkover, 'rev-parse', '--short', 'HEAD'], { encoding: 'utf8' }).trim()}`,
    method: 'swipe right once per step; speech read from the TalkBack log',
    date: new Date().toISOString().slice(0, 10),
  },
  launch: [],   // speech while the app opens
  top: [],      // the first item, read again after swiping back to it
  steps: [],    // one entry per swipe right from there
};

await backend.start();
try {
  adb('shell', 'am', 'force-stop', pkg);
  adb('shell', 'am', 'start', '-W', '-n', `${pkg}/.MainActivity`);
  await sleep(3000);
  backend.reader.flush();
  walk.launch = said;
  // Step away, then swipe back to the first item, so it is read as an item and not as the app opening.
  said = [];
  await backend.gesture('swipeRight');
  for (let i = 0; i < 4; i++) {
    said = [];
    await backend.gesture('swipeLeft');
    if (!said.length) break;
    walk.top = said;
  }
  for (let step = 1; step <= MAX_STEPS; step++) {
    said = [];
    await backend.gesture('swipeRight');
    walk.steps.push({ step, said });
    console.log(step, JSON.stringify(said));
    if (said.some((s) => s.includes('End of list'))) break;
  }
} finally {
  await backend.stop();
  adb('shell', 'am', 'force-stop', pkg);
}
writeFileSync(out, JSON.stringify(walk, null, 2) + '\n');
console.log(`${walk.steps.length} steps`);
