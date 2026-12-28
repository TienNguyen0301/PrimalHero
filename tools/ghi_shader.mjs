// Ghi lại shader mà bản web dịch lúc vào game vào game/web/shader_san.js, để trang tải cho card đồ họa dịch trước trong lúc chờ tải.
// Dùng sau khi thêm vật liệu, hiệu ứng mới: node tools/ghi_shader.mjs https://127.0.0.1:8791/ rồi tools/web.sh build lại. Không chạy lại thì shader mới chỉ dịch chậm như thường.
import { spawn } from 'child_process'; import fs from 'fs'; import os from 'os'; import path from 'path';
const url = process.argv[2] || 'https://127.0.0.1:8791/', dir = fs.mkdtempSync(path.join(os.tmpdir(), 'ghi-')), out = path.join(path.dirname(new URL(import.meta.url).pathname), '../game/web/shader_san.js');
const ch = spawn('google-chrome', ['--headless=new', '--remote-debugging-port=9345', '--user-data-dir=' + dir, '--no-first-run', '--mute-audio', '--use-gl=angle', '--use-angle=gl-egl', '--ignore-gpu-blocklist', '--ignore-certificate-errors', 'about:blank'], { stdio: 'ignore' });
const het = (m, k) => { console.log(m); ch.kill(); setTimeout(() => { fs.rmSync(dir, { recursive: true, force: true }); process.exit(k); }, 600); }, cho = (ms) => new Promise((r) => setTimeout(r, ms));
setTimeout(() => het('Quá 90 giây, không ghi được', 1), 90000);
let t; while (!t) { try { t = (await (await fetch('http://127.0.0.1:9345/json')).json()).find((x) => x.type === 'page'); } catch { } await cho(200); }
const ws = new WebSocket(t.webSocketDebuggerUrl); await new Promise((r) => ws.onopen = r); let id = 0, xong = false; const w = {};
ws.onmessage = (e) => { const m = JSON.parse(e.data); if (m.id) w[m.id]?.(m.result); else if (m.method === 'Runtime.consoleAPICalled' && /Vào làng sau/.test(m.params.args[0]?.value)) xong = true; };
const c = (method, params = {}) => new Promise((r) => { w[++id] = r; ws.send(JSON.stringify({ id, method, params })); });
await c('Page.enable'); await c('Runtime.enable'); await c('Network.enable'); await c('Network.setBlockedURLs', { urls: ['*.nong.js'] }); await c('Emulation.setDeviceMetricsOverride', { width: 390, height: 844, deviceScaleFactor: 2, mobile: true });
await c('Page.addScriptToEvaluateOnNewDocument', { source: `(() => { const P = WebGL2RenderingContext.prototype, o = { s: P.shaderSource, a: P.attachShader, l: P.linkProgram, f: P.transformFeedbackVaryings }; window.GHI = [];
P.shaderSource = function (s, t) { s._t = t; o.s.call(this, s, t); }; P.attachShader = function (p, s) { (p._s ||= []).push([s._t, this.getShaderParameter(s, this.SHADER_TYPE) === this.VERTEX_SHADER ? 1 : 0]); o.a.call(this, p, s); }; P.transformFeedbackVaryings = function (p, ...x) { p._f = 1; o.f.call(this, p, ...x); };
P.linkProgram = function (p) { if (!p._f) GHI.push(p._s); window.UBO = this.getParameter(this.MAX_UNIFORM_BLOCK_SIZE); o.l.call(this, p); }; })()` });
await c('Page.navigate', { url }); while (!xong) await cho(200); await cho(2500);
const { L, ubo } = JSON.parse((await c('Runtime.evaluate', { expression: 'JSON.stringify({ L: GHI, ubo: UBO })', returnByValue: true })).result.value);
const dinh = [], dong = [], vt = new Map(), ng = [], vn = new Map(), so = (m, a, k) => { if (!m.has(k)) { m.set(k, a.length); a.push(k); } return m.get(k); };
const p = L.map((q) => q.map(([s, d]) => { const i = so(vn, ng, s); dinh[i] = d; return i; })), s = ng.map((x) => { const r = []; for (const l of x.split('\n')) { const i = so(vt, dong, l); if (r.length && r.at(-2) + r.at(-1) === i) r[r.length - 1]++; else r.push(i, 1); } return r; });
fs.writeFileSync(out, 'window.SHADER_SAN=' + JSON.stringify({ ubo, dong, s, dinh, p }) + ';window.dichTruoc&&dichTruoc();\n'); het(`${p.length} chương trình, ${ng.length} shader, ${fs.statSync(out).size >> 10} KB`, 0);
