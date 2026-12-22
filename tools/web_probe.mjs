// 用 Edge 的 CDP 接口把导出的网页版真跑一遍：加载 → 截标题页 → 按空格开局 → 截战斗画面。
// 顺便把控制台里的报错全部收集回来，比肉眼看浏览器 console 可靠。
import { spawn } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';

const EDGE = 'C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe';
const PORT = Number(process.env.CDP_PORT || 9333);
const PAGE_URL = process.env.PAGE_URL || 'http://127.0.0.1:8123/index.html';
const OUT_DIR = process.env.OUT_DIR || 'art/preview';
// 默认从标题页开生存模式；设 START_KEY=KeyH 可验证地狱模式入口。
const START_KEY = process.env.START_KEY || 'Space';
// 设 STORY_MODE=1 时完整走一遍序章的两个分支并截结尾画面。
const STORY_MODE = process.env.STORY_MODE === '1';

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

class CDP {
  constructor(ws) {
    this.ws = ws;
    this.seq = 0;
    this.pending = new Map();
    this.handlers = [];
    ws.addEventListener('message', (ev) => {
      const msg = JSON.parse(String(ev.data));
      if (msg.id && this.pending.has(msg.id)) {
        const { res, rej } = this.pending.get(msg.id);
        this.pending.delete(msg.id);
        if (msg.error) rej(new Error(JSON.stringify(msg.error)));
        else res(msg.result);
      } else if (msg.method) {
        for (const h of this.handlers) h(msg);
      }
    });
  }
  send(method, params = {}, sessionId = undefined) {
    const id = ++this.seq;
    return new Promise((res, rej) => {
      this.pending.set(id, { res, rej });
      const payload = { id, method, params };
      if (sessionId) payload.sessionId = sessionId;
      this.ws.send(JSON.stringify(payload));
    });
  }
  on(fn) { this.handlers.push(fn); }
}

async function waitForDevtools(timeoutMs = 20000) {
  const deadline = Date.now() + timeoutMs;
  while (Date.now() < deadline) {
    try {
      const r = await fetch(`http://127.0.0.1:${PORT}/json/version`);
      if (r.ok) return await r.json();
    } catch { /* 还没起来 */ }
    await sleep(300);
  }
  throw new Error('devtools endpoint never came up');
}

async function main() {
  const profile = fs.mkdtempSync(path.join(os.tmpdir(), 'wb-edge-'));
  const args = [
    '--headless=new',
    `--remote-debugging-port=${PORT}`,
    `--user-data-dir=${profile}`,
    '--no-first-run', '--no-default-browser-check', '--disable-extensions',
    '--disable-background-timer-throttling',
    '--enable-unsafe-swiftshader',
    '--use-angle=swiftshader',
    '--window-size=1280,760',
    '--hide-scrollbars',
    'about:blank',
  ];
  const browser = spawn(EDGE, args, { stdio: 'ignore' });
  const logs = [];
  const errors = [];

  try {
    const version = await waitForDevtools();
    const ws = new WebSocket(version.webSocketDebuggerUrl);
    await new Promise((res, rej) => {
      ws.addEventListener('open', res, { once: true });
      ws.addEventListener('error', rej, { once: true });
    });
    const cdp = new CDP(ws);

    const { targetId } = await cdp.send('Target.createTarget', { url: 'about:blank' });
    const { sessionId } = await cdp.send('Target.attachToTarget', { targetId, flatten: true });

    cdp.on((msg) => {
      if (msg.method === 'Runtime.consoleAPICalled') {
        const text = (msg.params.args || [])
          .map((a) => (a.value !== undefined ? a.value : a.description || ''))
          .join(' ');
        logs.push(`[${msg.params.type}] ${text}`);
        if (msg.params.type === 'error') errors.push(text);
      } else if (msg.method === 'Runtime.exceptionThrown') {
        const d = msg.params.exceptionDetails;
        errors.push(`EXCEPTION: ${d.text} ${d.exception?.description || ''}`);
      } else if (msg.method === 'Log.entryAdded') {
        const e = msg.params.entry;
        logs.push(`[log:${e.level}] ${e.text}`);
        if (e.level === 'error') errors.push(e.text);
      }
    });

    await cdp.send('Runtime.enable', {}, sessionId);
    await cdp.send('Log.enable', {}, sessionId);
    await cdp.send('Page.enable', {}, sessionId);
    await cdp.send('Page.navigate', { url: PAGE_URL }, sessionId);

    // 等引擎打出版本横幅：wasm 编译 + pck 解析完成才会出现
    const bootDeadline = Date.now() + 90000;
    let booted = false;
    while (Date.now() < bootDeadline) {
      if (logs.some((l) => l.includes('Godot Engine v'))) { booted = true; break; }
      await sleep(400);
    }
    console.log('booted:', booted);
    if (!booted) {
      console.log('--- logs so far ---');
      console.log(logs.join('\n'));
      errors.push('engine never printed its version banner');
    }

    const shot = async (name) => {
      const { data } = await cdp.send('Page.captureScreenshot', { format: 'png' }, sessionId);
      const out = path.join(OUT_DIR, name);
      fs.writeFileSync(out, Buffer.from(data, 'base64'));
      console.log('saved', out);
    };

    const key = async (code, virtualKey, ch, text = ch) => {
      await cdp.send('Input.dispatchKeyEvent', {
        type: 'keyDown', code, key: ch, text, windowsVirtualKeyCode: virtualKey,
      }, sessionId);
      await sleep(60);
      await cdp.send('Input.dispatchKeyEvent', {
        type: 'keyUp', code, key: ch, windowsVirtualKeyCode: virtualKey,
      }, sessionId);
    };

    await sleep(4000);
    // 首次打开会进入原著序章：无论哪种模式都先截开场画面。
    await shot('web_story.png');

    if (STORY_MODE) {
      // 每个节点 2 次空格（第一次全显文字，第二次切下一节）。
      // n01~n06 共 6 节 → 12 次空格到达 n07 第一个分支。
      const press = async (code, vk, ch, times) => {
        for (let i = 0; i < times; i++) await key(code, vk, ch);
      };
      await press('Space', 32, ' ', 12);
      await sleep(400);
      await shot('web_story_choice.png');
      await key('Space', 32, ' '); // 确保当前句全显、选项已出现
      await key('Digit1', 49, '1');
      await sleep(300);
      // c1a → n08 → n09 → n10，3 节 × 2
      await press('Space', 32, ' ', 6);
      await sleep(300);
      await key('Space', 32, ' '); // 全显 n10 并弹出选项
      await key('Digit1', 49, '1');
      await sleep(300);
      // c2a → n11 ~ n17：按键间隔较长时打字机会自然完成，留 2 次余量避免
      // 在结尾面板多按一次直接跳进标题页，先截结尾再补按进标题页。
      await press('Space', 32, ' ', 14);
      await sleep(600);
      await shot('web_story_end.png');
      await key('Space', 32, ' ');
      await sleep(600);
      await shot('web_title.png');
    } else {
      // 用 ESC 跳过序章，验证跳过入口并进入标题页。
      await key('Escape', 27, 'Escape', '');
      await sleep(800);
      await shot('web_title.png');
    }

    if (START_KEY === 'Tab') await key('Tab', 9, '\t');
    else if (START_KEY === 'KeyH') await key('KeyH', 72, 'h');
    else await key('Space', 32, ' ');
    await sleep(1200);
    await key('KeyW', 87, 'w');
    await sleep(2500);
    await shot('web_gameplay.png');

    await sleep(4000);
    await key('KeyD', 68, 'd');
    await sleep(4000);
    await shot('web_gameplay2.png');

    const { result } = await cdp.send('Runtime.evaluate', {
      expression: `(() => {
        const c = document.querySelector('#canvas');
        return JSON.stringify({
          canvas: c ? [c.width, c.height] : null,
          rect: c ? [Math.round(c.getBoundingClientRect().width), Math.round(c.getBoundingClientRect().height)] : null,
          statusVisible: (() => { const s = document.querySelector('#status'); return s ? getComputedStyle(s).display : 'none'; })(),
        });
      })()`,
      returnByValue: true,
    }, sessionId);
    console.log('page state:', result.value);

    console.log('--- console (last 40) ---');
    console.log(logs.slice(-40).join('\n'));
    console.log('--- errors ---');
    console.log(errors.length ? errors.join('\n') : '(none)');

    await cdp.send('Target.closeTarget', { targetId });
    ws.close();
  } finally {
    browser.kill();
    await sleep(400);
    try { fs.rmSync(profile, { recursive: true, force: true }); } catch { /* 忽略 */ }
  }
}

main().catch((err) => { console.error('PROBE FAILED:', err); process.exit(1); });
