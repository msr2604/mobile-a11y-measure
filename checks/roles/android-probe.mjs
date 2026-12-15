// Follow-up probes: heading (swipe left from first focus), and state after double-tap
// on the toggle button (item 6) and the custom "Pickup" radio (item 13).
// Usage: TALKOVER=... node checks/roles/android-probe.mjs <out.json>
import { execFileSync } from 'node:child_process';
import { writeFileSync } from 'node:fs';
import path from 'node:path';
if (!process.env.TALKOVER) throw new Error('set TALKOVER to the mweb-talkover checkout');
const { AndroidBackend, adbPath } = await import(path.join(process.env.TALKOVER, 'src/android/backend.js'));
const adb = (...a) => execFileSync(adbPath(), ['-s', process.env.ANDROID_SERIAL || 'emulator-5554', ...a], { encoding: 'utf8' }).trim();
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
const b = new AndroidBackend({ log: (m) => console.error('[talkover]', m) });
let heard = []; b.on('output', ({ data }) => heard.push(data));
const log = [];
const step = async (label, g) => { heard = []; await b.gesture(g); log.push({ label, said: heard }); console.log(label, JSON.stringify(heard)); };
const launch = async () => { adb('shell', 'am', 'force-stop', 'measure.roles'); heard = []; adb('shell', 'am', 'start', '-W', '-n', 'measure.roles/.MainActivity'); await sleep(3000); b.parser.flush(); log.push({ label: 'launch', said: heard }); };
await b.start();
try {
  await launch();
  await step('back from first focus', 'swipeLeft');
  await launch();
  for (let i = 1; i <= 6; i++) await step(`next ${i}`, 'swipeRight');
  await step('double-tap toggle', 'doubleTap');
  await step('stay (prev+next)', 'swipeLeft'); await step('return to toggle', 'swipeRight');
  for (let i = 7; i <= 13; i++) await step(`next ${i}`, 'swipeRight');
  await step('double-tap pickup', 'doubleTap');
} finally { await b.stop(); adb('shell', 'am', 'force-stop', 'measure.roles'); }
writeFileSync(process.argv[2], JSON.stringify(log, null, 2) + '\n');
