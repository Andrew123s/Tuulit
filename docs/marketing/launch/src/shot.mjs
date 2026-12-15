// Headless Chromium over CDP. still: node shot.mjs still page.html out.png W H [query]
// video: node shot.mjs video page.html out.mp4 W H fps seconds | frames: ... frames page.html outPrefix W H t1,t2,...
import { spawn } from 'node:child_process'; import fs from 'node:fs'; import path from 'node:path'; import os from 'node:os'; import { pathToFileURL } from 'node:url';
const [mode, page, out, W, H, a, b] = process.argv.slice(2);
const root = path.join(process.env.LOCALAPPDATA, 'ms-playwright');
const dir = fs.readdirSync(root).filter(d => d.startsWith('chromium_headless_shell')).sort().pop();
const exe = path.join(root, dir, 'chrome-headless-shell-win64', 'chrome-headless-shell.exe');
async function open(port) {
  const prof = fs.mkdtempSync(path.join(os.tmpdir(), 'tuu-'));
  const p = spawn(exe, [`--remote-debugging-port=${port}`, `--user-data-dir=${prof}`, '--hide-scrollbars', '--allow-file-access-from-files', '--force-color-profile=srgb', 'about:blank'], { stdio: 'ignore' });
  let tabs; for (let i = 0; i < 80; i++) { try { tabs = await (await fetch(`http://127.0.0.1:${port}/json`)).json(); if (tabs.length) break; } catch {} await new Promise(r => setTimeout(r, 150)); }
  const ws = new WebSocket(tabs.find(t => t.type === 'page').webSocketDebuggerUrl); await new Promise(r => ws.onopen = r);
  let id = 0; const wait = new Map();
  ws.onmessage = e => { const m = JSON.parse(e.data); if (m.id) { wait.get(m.id)(m); wait.delete(m.id); } else if (m.method === 'Runtime.exceptionThrown') console.error('PAGE', m.params.exceptionDetails.exception?.description); };
  const send = (method, params = {}) => new Promise(r => { wait.set(++id, r); ws.send(JSON.stringify({ id, method, params })); });
  await send('Runtime.enable'); await send('Page.enable');
  await send('Emulation.setDeviceMetricsOverride', { width: +W, height: +H, deviceScaleFactor: 1, mobile: false });
  await send('Page.navigate', { url: pathToFileURL(path.resolve(page)).href + (mode === 'still' && a ? '?' + a : '') });
  await new Promise(r => setTimeout(r, 1200));
  const ev = async s => { const r = await send('Runtime.evaluate', { expression: s, awaitPromise: true, returnByValue: true }); if (r.result.exceptionDetails) throw new Error(r.result.exceptionDetails.exception?.description); return r.result.result.value; };
  await ev('window.ready||document.fonts.ready.then(()=>1)');
  const shot = async f => Buffer.from((await send('Page.captureScreenshot', f === 'png' ? { format: 'png' } : { format: 'jpeg', quality: 96 })).result.data, 'base64');
  return { ev, shot, close: () => { ws.close(); p.kill(); } };
}
if (mode === 'still') { const c = await open(9410); fs.writeFileSync(out, await c.shot('png')); c.close(); }
if (mode === 'frames') { const c = await open(9411); for (const t of a.split(',')) { await c.ev(`draw(${t})`); fs.writeFileSync(`${out}${(+t).toFixed(2).padStart(5, '0')}.jpg`, await c.shot()); } c.close(); }
if (mode === 'video') {
  const fps = +a, n = Math.round(fps * +b), K = 6, cs = await Promise.all([...Array(K)].map((_, i) => open(9420 + i)));
  const ff = spawn('ffmpeg', ['-v', 'error', '-y', '-f', 'image2pipe', '-framerate', fps, '-c:v', 'mjpeg', '-i', '-', '-vf', 'scale=in_range=pc:out_range=tv:out_color_matrix=bt709,format=yuv420p', '-c:v', 'libx264', '-crf', '16', '-preset', 'slow', '-color_primaries', 'bt709', '-color_trc', 'bt709', '-colorspace', 'bt709', out], { stdio: ['pipe', 'inherit', 'inherit'] });
  for (let i = 0; i < n; i += K) {
    const bufs = await Promise.all(cs.map(async (c, k) => { if (i + k >= n) return null; await c.ev(`draw(${(i + k) / fps})`); return c.shot(); }));
    for (const x of bufs) if (x && !ff.stdin.write(x)) await new Promise(r => ff.stdin.once('drain', r));
    if (i % 120 === 0) console.log(i, '/', n);
  }
  ff.stdin.end(); await new Promise(r => ff.on('close', r)); cs.forEach(c => c.close());
}
process.exit(0);
