// Walks the test cases with TalkBack, without gestures. The focus is moved to each control through the
// accessibility API (Nodes focus) and TalkBack speaks it. Changing cases are activated the same way
// (Nodes click), and the sliders are asked to go up one step (Nodes increase).
// Use it where gestures can't be sent: mweb-talkover sends them through the emulator's console, and a swipe
// sent to a phone with `adb shell input` is taken by TalkBack as a finger exploring the screen.
// Usage: TALKOVER=<mweb-talkover checkout> node walk-focus.mjs <out.json> <changing case numbers, e.g. 4,8,9>
import { writeFileSync } from 'node:fs';
import { openTalkBackByFocus } from '../../lib/talkback.mjs';
const [out, changing] = process.argv.slice(2);
if (!changing) { console.error('usage: walk-focus.mjs <out.json> <changing case numbers, e.g. 4,8,9>'); process.exit(2); }
const change = new Set(changing.split(',').map(Number));
const { start, stop, heard, adb, meta } = await openTalkBackByFocus();
const nodes = (...args) => adb('shell', `CLASSPATH=${process.env.NODES_DEX ?? '/data/local/tmp/nodes.dex'} app_process / Nodes ${args.join(' ')} 2>&1`);
const focus = async (n) => {
  adb('shell', 'input', 'keyevent', 'KEYCODE_WAKEUP'); // a phone left alone goes to sleep
  if (!nodes('focus', `case${n}`).includes(`focus case${n}: true`)) throw new Error(`could not move the focus to case ${n}`);
  return heard(1500);
};
const result = {
  meta: { ...meta, method: 'focus moved and controls activated through the accessibility API, not by gestures' },
  cases: {},
};
adb('shell', 'input', 'keyevent', 'KEYCODE_WAKEUP');
adb('shell', 'am', 'force-stop', 'measure.cases');
adb('shell', 'am', 'start', '-W', '-n', 'measure.cases/.MainActivity');
try {
  await start();
  for (let n = 1; n <= 15; n++) {
    const c = result.cases[n] = { arrive: await focus(n) };
    if (n >= 13) {
      c.increase = JSON.parse(nodes('increase', `case${n}`).split('\n').find((l) => l.startsWith('{')));
      c.afterIncrease = await heard(1500);
    }
    if (change.has(n)) {
      c.events = nodes('click', `id:case${n}`).split('\n').filter((l) => l.startsWith('event ') && !/FOCUS|ANNOUNCE/.test(l));
      c.activate = await heard(1500);
      await focus(n === 1 ? 2 : n - 1);
      c.back = await focus(n);
    }
  }
} finally { await stop(); adb('shell', 'am', 'force-stop', 'measure.cases'); }
writeFileSync(out, JSON.stringify(result, null, 2) + '\n');
