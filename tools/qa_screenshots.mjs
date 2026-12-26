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
      if (label === ${JSON.stringify(text)}) {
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

await send('Page.enable');
await send('Runtime.enable');
await send('Emulation.setDeviceMetricsOverride', {
  width: 390, height: 844, deviceScaleFactor: 2, mobile: true,
});
await send('Page.navigate', { url: URL_TO_LOAD });
await sleep(9000);
// Enable Flutter semantics so we can find/tap by text.
await evaluate(`document.querySelector('flt-semantics-placeholder')?.click()`);
await sleep(1500);

await shot('01-tutorial');
await tapText('شروع سفر');
await sleep(1200);
await shot('02-home');
await sleep(750);
await shot('02b-home-anim');

// Gameplay + win level 1 (مار، رمان، کنار، کرمان).
await tapText('ادامهٔ سفر');
await sleep(1500);
await shot('05-game');
for (const word of ['مار', 'رمان', 'کنار', 'کرمان']) {
  for (const ch of word) { await tapExact(ch); await sleep(200); }
  await tapText('ثبت واژه');
  await sleep(700);
}
await sleep(1800);
await shot('05b-win');
await tapText('اشتراک این لحظه');
await sleep(1400);
await shot('05c-share-card');
await tapText('بستن');
await sleep(800);
await evaluate('history.back()');
await sleep(1200);

// Daily.
await tapText('چالش روزانه');
await sleep(1200);
await shot('06-daily');
await tapText('شروع چالش');
await sleep(1200);
await shot('07-daily-running');
await evaluate('history.back()');
await sleep(1200);

// Album + achievements.
await tapText('آلبوم سفر و گنجینه');
await sleep(1200);
await shot('03b-album');
await evaluate('history.back()');
await sleep(1000);
await tapText('افتخارهای سفر');
await sleep(1200);
await shot('03c-achievements');
await evaluate('history.back()');
await sleep(1000);

// Map + chapter story + levels.
await send('Input.dispatchMouseEvent', { type: 'mouseWheel', x: 195, y: 500, deltaX: 0, deltaY: 650 });
await sleep(1000);
await shot('03-home-map');
await tapText('آغاز سفر از پایتخت');
await sleep(1400);
await sleep(1600);
await shot('04-story-narrator');
await tapText('ادامه');
await sleep(1800);
await shot('04c-story-dialogue');
await tapText('رد کن');
await sleep(1100);
await shot('04b-levels');
await evaluate('history.back()');
await sleep(1000);
await send('Input.dispatchMouseEvent', { type: 'mouseWheel', x: 195, y: 500, deltaX: 0, deltaY: -1400 });
await sleep(900);

// Moments gallery.
await tapText('لحظه‌های من');
await sleep(1200);
await shot('03d-moments');
await evaluate('history.back()');
await sleep(1000);

// Shop via coin pill.
await tap(70, 42);
await sleep(1200);
await shot('08-shop');

ws.close();
chrome.kill('SIGTERM');
console.log('done');
