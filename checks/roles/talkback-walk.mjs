// Open an app, swipe right through it with TalkBack and save what TalkBack says at each stop.
// Called by checks/roles/android.sh; gestures and speech come from mweb-talkover.
//
// Usage: TALKOVER=<mweb-talkover checkout> node talkback-walk.mjs <out.json> <package> <app> <toolkit>
import { writeFileSync } from 'node:fs';
import { openTalkBack, sleep } from '../../lib/talkback.mjs';

const [out, pkg, app, toolkit] = process.argv.slice(2);
if (!toolkit) { console.error('usage: talkback-walk.mjs <out.json> <package> <app> <toolkit>'); process.exit(2); }
const MAX_STEPS = 30;
const { backend, adb, meta, flushSpeech } = await openTalkBack({ log: (m) => console.error('[talkover]', m) });
let said = [];
backend.on('output', ({ data }) => said.push(data));

const walk = {
  meta: { ...meta, app, toolkit, method: 'swipe right once per step; speech read from the TalkBack log' },
  launch: [],   // speech while the app opens
  top: [],      // the first item, read again after swiping back to it
  steps: [],    // one entry per swipe right from there
};

await backend.start();
try {
  adb('shell', 'am', 'force-stop', pkg);
  adb('shell', 'am', 'start', '-W', '-n', `${pkg}/.MainActivity`);
  await sleep(3000);
  flushSpeech();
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
if (!walk.steps.at(-1)?.said.some((s) => s.includes('End of list'))) {
  throw new Error(`stopped after ${walk.steps.length} steps without reaching "End of list"`);
}
writeFileSync(out, JSON.stringify(walk, null, 2) + '\n');
console.log(`${walk.steps.length} steps`);
