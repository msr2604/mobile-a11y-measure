// Follow-up probes: heading (swipe left from first focus), and state after double-tap
// on the toggle button (item 6) and the custom "Pickup" radio (item 13).
// Usage: TALKOVER=... node checks/roles/android-probe.mjs <out.json>
import { writeFileSync } from 'node:fs';
import { adb, launch, talkback } from '../../lib/talkover.mjs';

const out = process.argv[2];
if (!out) { console.error('usage: android-probe.mjs <out.json>'); process.exit(2); }
const t = talkback();
const log = [];
const step = async (label, gesture) => {
  t.reset();
  await t.backend.gesture(gesture);
  log.push({ label, said: t.heard() });
  console.log(label, JSON.stringify(t.heard()));
};
const relaunch = async () => log.push({ label: 'launch', said: await launch(t) });

await t.backend.start();
try {
  await relaunch();
  await step('back from first focus', 'swipeLeft');
  await relaunch();
  for (let i = 1; i <= 6; i++) await step(`next ${i}`, 'swipeRight');
  await step('double-tap toggle', 'doubleTap');
  await step('stay (prev+next)', 'swipeLeft');
  await step('return to toggle', 'swipeRight');
  for (let i = 7; i <= 13; i++) await step(`next ${i}`, 'swipeRight');
  await step('double-tap pickup', 'doubleTap');
} finally {
  await t.backend.stop();
  adb('shell', 'am', 'force-stop', 'measure.roles');
}
writeFileSync(out, JSON.stringify(log, null, 2) + '\n');
