// Walk the roles check app with TalkBack and save what it says for each swipe.
// Uses the talkover Android backend (https://github.com/msr2604/mweb-talkover) for gestures + speech.
//
// Usage: TALKOVER=~/Projects/mweb-talkover node checks/roles/android-walk.mjs <out.json> [steps]
// Needs: a running Google Play emulator (ANDROID_SERIAL, default emulator-5554), the roles APK
//        installed, TalkBack log output level set to VERBOSE (as talkover requires).
// KEEP_STATE=1 walks the app as it is (e.g. after toggling a control by hand) instead of relaunching it.
import { writeFileSync } from 'node:fs';
import { adb, launch, talkback } from '../../lib/talkover.mjs';

const out = process.argv[2];
if (!out) { console.error('usage: android-walk.mjs <out.json> [steps]'); process.exit(2); }
const steps = Number(process.argv[3] ?? 22);

const t = talkback();
const walk = { app: 'measure.roles', talkback: (await t.backend.capabilities()).atVersion,
  android: adb('shell', 'getprop', 'ro.build.version.release'), steps: [] };
await t.backend.start();
try {
  walk.launch = await launch(t, { keepState: !!process.env.KEEP_STATE });
  for (let i = 1; i <= steps; i++) {
    t.reset();
    await t.backend.gesture('swipeRight');
    walk.steps.push({ step: i, said: t.heard() });
    console.log(i, JSON.stringify(t.heard()));
    if (t.heard().some((s) => s.includes('End of list'))) break;
  }
} finally {
  await t.backend.stop();
  adb('shell', 'am', 'force-stop', 'measure.roles');
}
writeFileSync(out, JSON.stringify(walk, null, 2) + '\n');
console.log('saved', out);
