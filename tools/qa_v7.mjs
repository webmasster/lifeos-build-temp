// v7 home/story/game screenshot QA (390x844, fresh Chrome profile).
import { spawn } from 'node:child_process';
import { writeFileSync, mkdirSync, rmSync } from 'node:fs';
import { homedir } from 'node:os';

const URL_TO_LOAD = process.argv[2] || 'http://127.0.0.1:8791/';
const CHROME = `${homedir()}/chrome-install/stage/opt/google/chrome/chrome`;
const PROFILE = '/tmp/sv-qa-profile-v7';
const PORT = 9227;
rmSync(PROFILE, { recursive: true, force: true });
mkdirSync('qa', { recursive: true });
const chrome = spawn(CHROME, [
  '--headless=new', '--no-sandbox', '--disable-gpu', '--hide-scrollbars',
  `--user-data-dir=${PROFILE}`, `--remote-debugging-port=${PORT}`,
  '--window-size=420,900', 'about:blank',
], { stdio: 'ignore' });
const sleep = (ms) => new Promise((r) => setTimeout(r, ms));
async function getWsUrl() {
  for (let i = 0; i < 50; i++) {
    try {
      const res = await fetch(`http://127.0.0.1:${PORT}/json/list`);
      const page = (await res.json()).find((t) => t.type === 'page');
      if (page) return page.webSocketDebuggerUrl;
    } catch {}
    await sleep(300);
  }
  throw new Error('chrome not ready');
}
const ws = new WebSocket(await getWsUrl());
await new Promise((r) => ws.addEventListener('open', r, { once: true }));
let nextId = 1;
const pending = new Map();
ws.addEventListener('message', (ev) => {
  const msg = JSON.parse(ev.data);
  if (msg.method === 'Runtime.exceptionThrown') {
    console.log('EXCEPTION', msg.params.exceptionDetails?.exception?.description?.slice(0,2000));
  }
  if (msg.id && pending.has(msg.id)) { pending.get(msg.id)(msg); pending.delete(msg.id); }
});
function send(method, params = {}) {
  const id = nextId++;
  ws.send(JSON.stringify({ id, method, params }));
  return new Promise((r) => pending.set(id, r));
}
async function evaluate(expression) {
  const res = await send('Runtime.evaluate', { expression, returnByValue: true, awaitPromise: true });
  return res.result?.result?.value;
}
async function shot(name) {
  const res = await send('Page.captureScreenshot', { format: 'png' });
  writeFileSync(`qa/${name}.png`, Buffer.from(res.result.data, 'base64'));
  console.log('shot', name);
}
async function tap(x, y) {
  await send('Input.dispatchMouseEvent', { type: 'mousePressed', x, y, button: 'left', clickCount: 1 });
  await sleep(90);
  await send('Input.dispatchMouseEvent', { type: 'mouseReleased', x, y, button: 'left', clickCount: 1 });
  await sleep(1000);
}
async function tapText(text) {
  const pt = await evaluate(`(() => {
    const nodes = document.querySelectorAll('flt-semantics, [role="button"], [aria-label]');
    let best = null;
    for (const n of nodes) {
      const label = (n.getAttribute && n.getAttribute('aria-label')) || n.textContent || '';
      if (label.includes(${JSON.stringify(text)})) {
        const r = n.getBoundingClientRect();
        if (r.width > 0 && r.height > 0) {
          const area = r.width * r.height;
          if (!best || area < best.area) best = {x: r.x + r.width/2, y: r.y + r.height/2, area};
        }
      }
    }
    return best;
  })()`);
  console.log('tapText', text, pt);
  if (pt) await tap(pt.x, pt.y);
  return !!pt;
}
await send('Page.enable');
await send('Runtime.enable');
await send('Emulation.setDeviceMetricsOverride', { width: 390, height: 844, deviceScaleFactor: 2, mobile: true });
await send('Page.navigate', { url: URL_TO_LOAD });
await sleep(22000);
await evaluate(`document.querySelector('flt-semantics-placeholder')?.click()`);
await sleep(1500);
await tapText('شروع سفر');
await sleep(1600);
await shot('v7-home-real');
mkdirSync('qa/frames-v7', { recursive: true });
for (let i = 0; i < 24; i++) {
  const res = await send('Page.captureScreenshot', { format: 'png' });
  writeFileSync(`qa/frames-v7/home-${String(i).padStart(2, '0')}.png`, Buffer.from(res.result.data, 'base64'));
  await sleep(140);
}
console.log('burst home 24');
await tapText('شروع بازی');
await sleep(2200);
await shot('v7-story-real');
for (let i = 0; i < 16; i++) {
  const res = await send('Page.captureScreenshot', { format: 'png' });
  writeFileSync(`qa/frames-v7/story-${String(i).padStart(2, '0')}.png`, Buffer.from(res.result.data, 'base64'));
  await sleep(170);
}
console.log('burst story 16');
// Tap through story panels into gameplay.
for (let i = 0; i < 14; i++) {
  await tap(195, 760);
  await sleep(700);
}
await shot('v7-game-real');
chrome.kill();
process.exit(0);
