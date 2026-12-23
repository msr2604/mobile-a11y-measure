// Walks to one control with TalkBack, activates it twice with a double-tap, and saves what TalkBack said:
// on arrival, at each change, and when moving away and back after each change.
// Usage: node state-walk.mjs <out.json> <package> <app> <control name>
import { writeFileSync } from 'node:fs';
import { execFileSync } from 'node:child_process';
import path from 'node:path';
const [out, pkg, app, name] = process.argv.slice(2);
const TALKOVER = path.resolve(process.env.TALKOVER);
const { AndroidBackend, adbPath } = await import(path.join(TALKOVER, 'src/android/backend.js'));
const serial = process.env.ANDROID_SERIAL ?? 'emulator-5554';
const adb = (...a) => execFileSync(adbPath(), ['-s', serial, ...a], { encoding: 'utf8' });
const wait = (ms) => new Promise((r) => setTimeout(r, ms));
let said = [];
const backend = new AndroidBackend({ serial });
backend.on('output', ({ data }) => said.push(data));
const did = async (g) => { said = []; await backend.gesture(g, { settleMs: 2500 }); return [...said]; };
const result = { app, control: name, talkback: (await backend.capabilities()).atVersion };
adb('shell', 'am', 'force-stop', pkg);
await backend.start();
try {
  adb('shell', 'am', 'start', '-W', '-n', `${pkg}/.MainActivity`);
  await wait(4000);
  for (let i = 0; i < 25; i++) {
    const s = await did('swipeRight');
    if (s.some((x) => x.includes(name))) { result.arrive = s; break; }
  }
  if (!result.arrive) throw new Error(`${name} not reached`);
  for (const n of [1, 2]) {
    result[`doubleTap${n}`] = await did('doubleTap');
    await did('swipeRight');
    result[`backAfter${n}`] = await did('swipeLeft');
  }
} finally { await backend.stop(); adb('shell', 'am', 'force-stop', pkg); }
writeFileSync(out, JSON.stringify(result, null, 2) + '\n');
console.log(JSON.stringify(result, null, 1));
