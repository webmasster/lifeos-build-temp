// Screenshot QA for Safar Vazheha web build via Chrome DevTools Protocol.
// Usage: node tools/qa_screenshots.mjs [url]
// Requires the web build served (default http://127.0.0.1:8791/) and the
// staged Chrome at ~/chrome-install/stage/opt/google/chrome/chrome.
import { spawn } from 'node:child_process';
import { writeFileSync, mkdirSync, rmSync } from 'node:fs';
import { homedir } from 'node:os';

const URL_TO_LOAD = process.argv[2] || 'http://127.0.0.1:8791/';
const CHROME = `${homedir()}/chrome-install/stage/opt/google/chrome/chrome`;
const PROFILE = '/tmp/sv-qa-profile';
const PORT = 9223;

rmSync(PROFILE, { recursive: true, force: true });
mkdirSync('qa', { recursive: true });

const chrome = spawn(CHROME, [
  '--headless=new', '--no-sandbox', '--disable-gpu', '--hide-scrollbars',
  `--user-data-dir=${PROFILE}`,
  `--remote-debugging-port=${PORT}`,
  '--window-size=420,900',
  'about:blank',
], { stdio: 'ignore' });

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function getWsUrl() {
  for (let i = 0; i < 50; i++) {
    try {
      const res = await fetch(`http://127.0.0.1:${PORT}/json/list`);
      const list = await res.json();
      const page = list.find((t) => t.type === 'page');
      if (page) return page.webSocketDebuggerUrl;
    } catch {}
    await sleep(300);
  }
  throw new Error('chrome debugging endpoint not ready');
}

const ws = new WebSocket(await getWsUrl());
await new Promise((r) => ws.addEventListener('open', r, { once: true }));
let nextId = 1;
const pending = new Map();
ws.addEventListener('message', (ev) => {
  const msg = JSON.parse(ev.data);
  if (msg.id && pending.has(msg.id)) {
    pending.get(msg.id)(msg);
    pending.delete(msg.id);
  }
});
function send(method, params = {}) {
  const id = nextId++;
  ws.send(JSON.stringify({ id, method, params }));
  return new Promise((r) => pending.set(id, r));
}
async function evaluate(expression) {
  const res = await send('Runtime.evaluate', {
    expression, returnByValue: true, awaitPromise: true,
  });
  if (res.result?.exceptionDetails) {
    throw new Error(JSON.stringify(res.result.exceptionDetails).slice(0, 400));
  }
  return res.result?.result?.value;
}
async function shot(name) {
  const res = await send('Page.captureScreenshot', { format: 'png' });
  const data = res.result.data;
  writeFileSync(`qa/${name}.png`, Buffer.from(data, 'base64'));
  console.log('shot', name, Math.round(data.length * 0.75 / 1024), 'KB');
}
async function tap(x, y) {
  await send('Input.dispatchMouseEvent', { type: 'mousePressed', x, y, button: 'left', clickCount: 1 });
  await sleep(90);
  await send('Input.dispatchMouseEvent', { type: 'mouseReleased', x, y, button: 'left', clickCount: 1 });
  await sleep(900);
}
// Find a semantics node containing text, return its center.
async function findText(text) {
  return evaluate(`(() => {
    const nodes = document.querySelectorAll('flt-semantics, [role="button"], [aria-label]');
    let best = null;
    for (const n of nodes) {
      const label = (n.getAttribute && n.getAttribute('aria-label')) || n.textContent || '';
      if (label.includes(${JSON.stringify(text)})) {
        const r = n.getBoundingClientRect();
        if (r.width > 0 && r.height > 0) {
          const area = r.width * r.height;
          if (!best || area < best.area) {
            best = {x: r.x + r.width/2, y: r.y + r.height/2, label: label.slice(0,60), area};
          }
        }
      }
    }
    return best;
  })()`);
}
async function tapExact(text) {
  const pt = await evaluate(`(() => {
    const nodes = document.querySelectorAll('flt-semantics, [role="button"], [aria-label]');
    let best = null;
    for (const n of nodes) {
      const label = ((n.getAttribute && n.getAttribute('aria-label')) || n.textContent || '').trim();
      if (label === ${JSON.stringify(text)} || label.startsWith(${JSON.stringify(text)} + '\n')) {
        const r = n.getBoundingClientRect();
        if (r.width > 0 && r.height > 0) {
          const area = r.width * r.height;
          if (!best || area < best.area) best = {x: r.x + r.width/2, y: r.y + r.height/2, area};
        }
      }
    }
    return best;
  })()`);
  console.log('tapExact', text, pt);
  if (!pt) return false;
  await tap(pt.x, pt.y);
  return true;
}
async function tapText(text) {
  const pt = await findText(text);
  console.log('tapText', text, pt);
  if (!pt) return false;
  await tap(pt.x, pt.y);
  return true;
}



async function burst(prefix, count, gapMs) {
  mkdirSync('qa/frames', {recursive:true});
  for (let i = 0; i < count; i++) {
    const res = await send('Page.captureScreenshot', {format:'png'});
    writeFileSync(`qa/frames/${prefix}-${String(i).padStart(2,'0')}.png`,
      Buffer.from(res.result.data, 'base64'));
    await sleep(gapMs);
  }
  console.log('burst', prefix, count);
}
await send('Page.enable');
await send('Runtime.enable');
await send('Emulation.setDeviceMetricsOverride', {
  width: 390, height: 844, deviceScaleFactor: 2, mobile: true,
});
await send('Page.navigate', { url: URL_TO_LOAD });
await sleep(7200);
await evaluate(`document.querySelector('flt-semantics-placeholder')?.click()`);
await sleep(1500);
await shot('v2-00-splash');
await sleep(2600);
await shot('v2-00b-splash-title');
await tap(195, 500);
await sleep(900);
await tapText('شروع سفر');
await sleep(1400);
await shot('v2-02-home');
await send('Input.dispatchMouseEvent', {type:'mouseWheel', x:195, y:500, deltaX:0, deltaY:900});
await sleep(700);
await send('Input.dispatchMouseEvent', {type:'mouseWheel', x:195, y:500, deltaX:0, deltaY:900});
await sleep(1100);
await shot('v2-03-home-map');
await send('Input.dispatchMouseEvent', {type:'mouseWheel', x:195, y:500, deltaX:0, deltaY:900});
await sleep(900);
await shot('v2-03b-journey-map');
await send('Input.dispatchMouseEvent', {type:'mouseWheel', x:195, y:500, deltaX:0, deltaY:1100});
await sleep(900);
await tapText('تهران با برزو');
await sleep(1600);
await shot('v2-04-levels');
await tapText('داستان این شهر');
await sleep(900);
await shot('v2-05-story-narrator');
await burst('narrator', 12, 220);
await tapText('ادامه'); await sleep(500);
await tapText('ادامه'); await sleep(300);
await shot('v2-06-story-rahi');
await burst('rahi', 18, 220);
for (let i = 0; i < 6; i++) { await tapText('ادامه'); await sleep(450); }
await shot('v2-07-story-naneh');
await burst('naneh', 18, 220);
await tapText('رد کن');
await sleep(900);
ws.close();
chrome.kill('SIGTERM');
console.log('done');
