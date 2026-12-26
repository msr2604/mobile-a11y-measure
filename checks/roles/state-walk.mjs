// Walks to one control with TalkBack, activates it twice with a double-tap, and saves what TalkBack said:
// on arrival, at each change, and when moving away and back after each change.
// Usage: node state-walk.mjs <out.json> <package> <app> <control name>
import { writeFileSync } from 'node:fs';
import { openTalkBack, sleep as wait } from '../../lib/talkback.mjs';
const [out, pkg, app, name] = process.argv.slice(2);
if (!name) { console.error('usage: state-walk.mjs <out.json> <package> <app> <control name>'); process.exit(2); }
const { backend, adb, meta } = await openTalkBack();
let said = [];
backend.on('output', ({ data }) => said.push(data));
const did = async (g) => { said = []; await backend.gesture(g, { settleMs: 2500 }); return [...said]; };
const result = { meta: { ...meta, app }, control: name };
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
