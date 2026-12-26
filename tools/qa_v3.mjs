// Screenshot QA for Safar Vazheha web build via Chrome DevTools Protocol.
// Usage: node tools/qa_screenshots.mjs [url]
// Requires the web build served (default http://127.0.0.1:8791/) and the
// staged Chrome at ~/chrome-install/stage/opt/google/chrome/chrome.
import { spawn } from 'node:child_process';
import { writeFileSync, mkdirSync, rmSync } from 'node:fs';
import { homedir } from 'node:os';

const URL_TO_LOAD = process.argv[2] || 'http://127.0.0.1:8791/';
const CHROME = `${homedir()}/chrome-install/stage/opt/google/chrome/chrome`;
const PROFILE = '/tmp/sv-qa-profile-v3';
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
  if (msg.method === 'Runtime.consoleAPICalled') {
    console.log('CONSOLE', msg.params.type, msg.params.args.map(a=>a.value??a.description??'').join(' ').slice(0,500));
  }
  if (msg.method === 'Runtime.exceptionThrown') {
    console.log('EXCEPTION', msg.params.exceptionDetails.exception?.description?.slice(0,600) || JSON.stringify(msg.params.exceptionDetails).slice(0,600));
  }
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
      if (label === ${JSON.stringify(text)} || label.split(String.fromCharCode(10))[0] === ${JSON.stringify(text)}) {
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


async function findExact(text) {
  return evaluate(`(() => {
    const nodes = document.querySelectorAll('flt-semantics, [role="button"], [aria-label]');
    let best = null;
    for (const n of nodes) {
      const label = ((n.getAttribute && n.getAttribute('aria-label')) || n.textContent || '').trim();
      if (label === ${JSON.stringify(text)} || label.split(String.fromCharCode(10))[0] === ${JSON.stringify(text)}) {
        const r = n.getBoundingClientRect();
        if (r.width > 0 && r.height > 0) {
          const area = r.width * r.height;
          if (!best || area < best.area) best = {x: r.x + r.width/2, y: r.y + r.height/2, area};
        }
      }
    }
    return best;
  })()`);
}
async function dragThrough(points, shotMid) {
  const [first, ...rest] = points;
  await send('Input.dispatchMouseEvent', {type:'mousePressed', x:first.x, y:first.y, button:'left', buttons:1, clickCount:1});
  await sleep(160);
  for (const pt of rest) {
    for (let i = 1; i <= 6; i++) {
      await send('Input.dispatchMouseEvent', {type:'mouseMoved',
        x: first.x + (pt.x-first.x)*i/6, y: first.y + (pt.y-first.y)*i/6,
        button:'left', buttons:1});
      await sleep(35);
    }
    first.x = pt.x; first.y = pt.y;
    await sleep(120);
  }
  if (shotMid) await shot(shotMid);
  await send('Input.dispatchMouseEvent', {type:'mouseReleased', x:first.x, y:first.y, button:'left', clickCount:1});
  await sleep(500);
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
async function frameTiming(label) {
  const stats = await evaluate(`new Promise((resolve) => {
    const deltas = []; let last = performance.now();
    function tick(now) {
      deltas.push(now - last); last = now;
      if (deltas.length < 180) requestAnimationFrame(tick);
      else {
        const sorted = [...deltas].sort((a,b)=>a-b);
        resolve({avg: deltas.reduce((a,b)=>a+b,0)/deltas.length,
                 p95: sorted[Math.floor(sorted.length*0.95)],
                 max: sorted[sorted.length-1]});
      }
    }
    requestAnimationFrame(tick);
  })`);
  console.log('frameTiming', label, JSON.stringify(stats));
}

await send('Page.enable');
await send('Runtime.enable');
await send('Emulation.setDeviceMetricsOverride', {
  width: 390, height: 844, deviceScaleFactor: 2, mobile: true,
});
await send('Page.navigate', { url: URL_TO_LOAD });
await sleep(9000);
await evaluate(`document.querySelector('flt-semantics-placeholder')?.click()`);
await sleep(1500);
await shot('v3-01-tutorial');
await tapText('شروع سفر');
await sleep(1400);
await shot('v3-02-home');
await sleep(800);
await shot('v3-02b-home-anim');
await frameTiming('home');

// Cat-camel banter card.
await send('Input.dispatchMouseEvent', {type:'mouseWheel', x:195, y:500, deltaX:0, deltaY:700});
await sleep(900);
await shot('v3-02c-cat-camel-banter');
await tap(195, 430);
await sleep(700);
await shot('v3-02d-cat-camel-banter2');

// Map + levels + story with talking bursts.
for (let i = 0; i < 5; i++) {
  await send('Input.dispatchMouseEvent', {type:'mouseWheel', x:195, y:500, deltaX:0, deltaY:900});
  await sleep(450);
}
await sleep(800);
await shot('v3-03-home-map');
await send('Input.dispatchMouseEvent', {type:'mouseWheel', x:195, y:500, deltaX:0, deltaY:650});
await sleep(800);
await tapText('تهران با برزو');
await sleep(1600);
await shot('v3-04-levels');
await tapText('داستان این شهر');
await sleep(1800);
await shot('v3-05-story-narrator');
await burst('narrator', 10, 150);
await frameTiming('story');
await tapText('ادامه'); await sleep(500);
await tapText('ادامه'); await sleep(350);
await shot('v3-06-story-rahi');
await burst('rahi', 16, 140);
for (let i = 0; i < 6; i++) { await tapText('ادامه'); await sleep(450); }
await shot('v3-07-story-naneh');
await burst('naneh', 16, 140);
await tapText('رد کن');
await sleep(1400);
// Back on levels: tap level 1 tile (top-right in RTL grid).
await tap(330, 505);
await sleep(2000);
await shot('v3-08-game');
const pts = [];
for (const ch of ['م','ا','ر']) { const pt = await findExact(ch); console.log('letter', ch, pt); pts.push(pt); }
await dragThrough(pts, 'v3-09-game-swipe');
await tapText('ثبت واژه');
await sleep(800);
await shot('v3-10-game-correct');
for (const word of ['رمان','کنار','کرمان']) {
  for (const ch of word) { await tapExact(ch); await sleep(180); }
  await tapText('ثبت واژه');
  await sleep(650);
}
await sleep(2000);
await shot('v3-11-win');
await evaluate('history.back()');
await sleep(1000);
await evaluate('history.back()');
await sleep(1000);
for (let i = 0; i < 4; i++) {
  await send('Input.dispatchMouseEvent', {type:'mouseWheel', x:195, y:500, deltaX:0, deltaY:-1600});
  await sleep(400);
}
await sleep(700);

// Daily (Jalali calendar) + achievements + shop + avatar creator.
await tapText('بازی روزانه');
await sleep(1300);
await shot('v3-12-daily');
await evaluate('history.back()');
await sleep(1000);
await send('Input.dispatchMouseEvent', {type:'mouseWheel', x:195, y:500, deltaX:0, deltaY:1200});
await sleep(900);
await tapText('افتخارهای سفر');
await sleep(1300);
await shot('v3-13-achievements');
await evaluate('history.back()');
await sleep(1000);
await send('Input.dispatchMouseEvent', {type:'mouseWheel', x:195, y:500, deltaX:0, deltaY:-1600});
await sleep(900);
await tap(70, 42);
await sleep(1300);
await shot('v3-14-shop');
await evaluate('history.back()');
await sleep(1000);
await tapText('رقابت زمانی');
await sleep(1300);
await shot('v3-14b-duel');
await tap(345, 42);
await sleep(1300);
await shot('v3-14c-avatar-creator');
await evaluate('history.back()');
await sleep(900);
await evaluate('history.back()');
await sleep(1000);

// Chapter chest: seed progress to the last Tehran level, finish it.
await evaluate(`(() => {
  const stars = {};
  for (let i = 0; i < 16; i++) stars[i] = 3;
  localStorage.setItem('flutter.stars_json', JSON.stringify(stars));
  localStorage.setItem('flutter.seen_tutorial', 'true');
})()`);
await send('Page.reload');
await sleep(8000);
await evaluate(`document.querySelector('flt-semantics-placeholder')?.click()`);
await sleep(1400);
await shot('v3-15-home-progress');
await tapText('شروع بازی');
await sleep(1800);
await shot('v3-16-game-last-tehran');
for (const word of ['تند','دشت','دانش','داشتن']) {
  for (const ch of word) { await tapExact(ch); await sleep(180); }
  await tapText('ثبت واژه');
  await sleep(650);
}
await sleep(700);
await shot('v3-17-win-chest-opening');
await sleep(1600);
await shot('v3-18-win-chest');

ws.close();
chrome.kill('SIGTERM');
console.log('done');
