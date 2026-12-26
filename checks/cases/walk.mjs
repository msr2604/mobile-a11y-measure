// Walks the test cases with TalkBack. At each control it saves what TalkBack says. On cases that change,
// it double-taps, then saves what is said at that moment, the events the app sent, and what is said on return.
// Usage: TALKOVER=<mweb-talkover checkout> node walk.mjs <out.json> <changing case numbers, e.g. 4,8,9>
import { spawn } from 'node:child_process';
import { writeFileSync } from 'node:fs';
import { openTalkBack, sleep as wait } from '../../lib/talkback.mjs';
const [out, changing] = process.argv.slice(2);
if (!changing) { console.error('usage: walk.mjs <out.json> <changing case numbers, e.g. 4,8,9>'); process.exit(2); }
const change = new Set(changing.split(',').map(Number));
const { backend, adb, adbPath, serial, meta } = await openTalkBack();
const nodes = `CLASSPATH=${process.env.NODES_DEX ?? '/data/local/tmp/nodes.dex'} app_process / Nodes`; // see lib/android.sh
let said = [], events = [];
backend.on('output', ({ data }) => said.push(data));
const does = async (g, settleMs) => { said = []; events = []; await backend.gesture(g, settleMs ? { settleMs } : {}); return [...said]; };
const result = { meta, cases: {} };
const own = (es) => es.filter((e) => !/HOVER|TOUCH|GESTURE|ACCESSIBILITY_FOCUS|ANNOUNCE/.test(e)); // sent by the app
let listen;
process.once('exit', () => listen?.kill());
await backend.start();
try {
  adb('shell', 'am', 'force-stop', 'measure.cases');
  adb('shell', 'am', 'start', '-W', '-n', 'measure.cases/.MainActivity');
  await wait(3000);
  listen = spawn(adbPath, ['-s', serial, 'shell', `${nodes} listen 240`]);
  listen.stdout.on('data', (d) => events.push(...String(d).split('\n').filter((l) => l.startsWith('event '))));
  await wait(3000);
  let now = 1; // TalkBack starts on the first title, so the first swipe lands on control 1
  result.cases[1] = { arrive: [] };
  for (let i = 0; i < 60; i++) {
    const s = await does('swipeRight');
    const title = s.join(' ').match(/^Case (\d+)$/);
    if (title) { now = Number(title[1]); result.cases[now] = { arrive: [] }; continue; }
    if (s.some((x) => x.includes('End of list'))) break;
    const c = result.cases[now];
    c.arrive.push(...s);
    if (now >= 13 && !c.adjust) { // sliders: TalkBack's own adjust gesture, then the value by asking the app
      c.adjust = await does('swipeUp', 2500);
      c.adjustEvents = own(events);
    }
    if (change.has(now) && !c.doubleTap) {
      c.doubleTap = await does('doubleTap', 2500);
      c.events = own(events);
      await does('swipeRight');
      c.back = await does('swipeLeft');
    }
  }
  listen.kill();
  result.valuesAfterAdjust = Object.fromEntries(adb('shell', nodes).split('\n')
    .map((l) => JSON.parse(l)).filter((n) => /case1[345]$/.test(n.id ?? '')).map((n) => [n.id.match(/\d+$/)[0], n.range]));
} finally { listen?.kill(); await backend.stop(); adb('shell', 'am', 'force-stop', 'measure.cases'); }
if (Object.keys(result.cases).length !== 15) throw new Error(`reached ${Object.keys(result.cases).length} of 15 cases`);
writeFileSync(out, JSON.stringify(result, null, 2) + '\n');
