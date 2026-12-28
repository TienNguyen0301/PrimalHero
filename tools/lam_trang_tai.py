"""Sinh game/web/trang_tai.html: trang trình duyệt hiện trong lúc tải game, giống màn chờ trong game (wait_screen.gd).
Đổi tranh, logo hay phông thì chạy lại: python3 tools/lam_trang_tai.py"""
import base64, io, os, subprocess, tempfile
from PIL import Image
G = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "game", "")
U = G + "assets/ui/"

def b64(b, t): return "data:%s;base64,%s" % (t, base64.b64encode(b).decode())
def web(p, s, q):
    i = Image.open(p); i.thumbnail(s, Image.LANCZOS); b = io.BytesIO(); i.save(b, "WEBP", quality=q, method=6); return b64(b.getvalue(), "image/webp")
def font():
    with tempfile.TemporaryDirectory() as d:
        subprocess.run(["python3", "-m", "fontTools.subset", G + "assets/fonts/Baloo2-Variable.ttf", "--text=Đang tải game… 0123456789%Lần đầu hơi lâu, lần sau vào nhanh hơn.Đánh thức Cụ Rùa", "--flavor=woff2", "--output-file=" + d + "/f.woff2"], check=True)
        return b64(open(d + "/f.woff2", "rb").read(), "font/woff2")

t='''<!DOCTYPE html>
<html lang="vi">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, user-scalable=no, initial-scale=1.0, viewport-fit=cover">
<meta name="theme-color" content="#14202c">
<title>$GODOT_PROJECT_NAME</title>
<!-- Trang tải của BEASTBACK. Sinh bởi tools/lam_trang_tai.py: ảnh và phông nhúng sẵn để hiện ngay, không chờ thêm file. -->
<style>
@font-face{font-family:Bb;src:url(@FONT) format("woff2");font-weight:400 800}
html,body,#canvas{margin:0;padding:0;border:0}
body{background:#000;overflow:hidden;touch-action:none}
#canvas{display:block}#canvas:focus{outline:none}
#status{position:fixed;inset:0;background:#000;display:flex;justify-content:center;transition:opacity .25s;z-index:2}
#khung{position:relative;height:100%;width:var(--w);overflow:hidden;background:#14202c url(@BG) center/cover}
#logo{position:absolute;top:3.6%;left:50%;width:calc(840*var(--u));margin-left:calc(-420*var(--u))}
#day{position:absolute;left:0;right:0;bottom:4.5%;text-align:center;font-family:Bb,sans-serif;color:#f6ecd2}
#chu{font-size:calc(44*var(--u));font-weight:800;line-height:1.6;text-shadow:0 0 6px #14100c,0 2px 3px #14100c;margin-bottom:calc(20*var(--u))}
#thanh{position:relative;width:calc(860*var(--u));height:calc(92*var(--u));margin:0 auto calc(20*var(--u));box-sizing:border-box;border-style:solid;border-width:0 calc(70*var(--u));border-image:url(@PILL) 0 @SL fill stretch}
#long{position:absolute;left:calc(-14*var(--u));right:calc(-14*var(--u));top:calc(25*var(--u));bottom:calc(25*var(--u))}
#day-vang{height:100%;width:0;min-width:4%;border-radius:calc(14*var(--u));background:linear-gradient(#f0bf66 0 38%,#d9962f 38%);transition:width .25s}
#rua{position:absolute;left:0;top:50%;width:calc(112*var(--u));height:calc(112*var(--u));margin:calc(-62*var(--u)) 0 0 calc(-56*var(--u));background:url(@RUA) center/contain no-repeat;transition:left .25s;animation:di .52s ease-in-out infinite alternate}
@keyframes di{from{transform:rotate(-3deg)}to{transform:translateY(calc(-6*var(--u))) rotate(3deg)}}
#meo{height:calc(84*var(--u));font-size:calc(32*var(--u));line-height:1.35;font-weight:500;color:#cfc7ae}
#status-notice{display:none;position:absolute;left:8%;right:8%;top:42%;padding:1rem;border-radius:.6rem;background:#3a1f1c;color:#fbeedd;font:16px/1.4 sans-serif;text-align:center}
</style>
$GODOT_HEAD_INCLUDE
</head>
<body>
<canvas id="canvas">Trình duyệt này không chạy được game.</canvas>
<noscript>Cần bật JavaScript để chơi.</noscript>
<div id="status"><div id="khung">
<img id="logo" src="@LOGO" alt="Beastback: Bộ Lạc Cự Thú">
<div id="day"><div id="chu">Đang tải game…</div><div id="thanh"><div id="long"><div id="day-vang"></div><div id="rua"></div></div></div><div id="meo">Lần đầu hơi lâu, lần sau vào nhanh hơn.</div></div>
<div id="status-notice"></div>
</div></div>
<script>
// Godot dịch sẵn cho mỗi vật liệu 4 bản "mặc định" có USE_RADIANCE_MAP (bầu trời phản chiếu). Game này không dùng Sky nên các bản đó
// không bao giờ được vẽ, mà chiếm hơn nửa thời gian vào game. Ở đây bỏ qua chúng. Nếu sau này thêm Sky vào Environment thì xóa đoạn này.
(function () {
	if (!window.WebGL2RenderingContext) return;
	const G = WebGL2RenderingContext.prototype, g = {}, BO = Symbol('bo');
	const CU = Symbol('cu'), san = new Map(), cap = new Map();  // san: nguồn shader -> số thứ tự; cap: "đỉnh,điểm" -> chương trình đã dịch trước
	for (const n of ['shaderSource', 'compileShader', 'attachShader', 'linkProgram', 'getShaderParameter', 'getProgramParameter', 'getUniformBlockIndex', 'getUniformLocation', 'useProgram', 'deleteProgram']) g[n] = G[n];
	G.shaderSource = function (s, t) { if (/^\\s*#define USE_RADIANCE_MAP\\b/m.test(t)) { s[BO] = 1; return; } s[CU] = san.get(t); return g.shaderSource.call(this, s, t); };
	G.compileShader = function (s) { if (!s[BO] && s[CU] === undefined) g.compileShader.call(this, s); };  // có sẵn thì đợi tới lúc ghép mới biết có cần dịch không
	G.attachShader = function (p, s) { if (s[BO]) p[BO] = 1; (p.sh = p.sh || []).push(s); g.attachShader.call(this, p, s); };
	G.linkProgram = function (p) {
		if (p[BO]) return;
		const k = p.sh.map((s) => s[CU]).join(), q = cap.get(k);
		if (q) { p[CU] = q; cap.delete(k); return; }
		for (const s of p.sh) if (s[CU] !== undefined) g.compileShader.call(this, s);
		g.linkProgram.call(this, p);
	};
	// không hỏi kết quả từng shader: hỏi là phải đứng chờ. Lỗi, nếu có, vẫn lộ ra ở bước ghép chương trình
	G.getShaderParameter = function (s, k) { return k === 0x8B81 ? true : g.getShaderParameter.call(this, s, k); };
	G.getProgramParameter = function (p, k) {
		if (p && p[BO]) return k === 0x8B82 ? true : 0;
		const r = g.getProgramParameter.call(this, p && p[CU] || p, k);
		if (k !== 0x8B82 || r || !p || p.lai || !p.sh || this.isContextLost()) return r;
		// ghép hỏng: card đồ họa đang bận nhiều thỉnh thoảng trả lỗi vu vơ. Dịch lại từ đầu bằng shader của chính Godot, tối đa 3 lần
		p.lai = 1; window.GHEP_LAI = (window.GHEP_LAI || 0) + 1; if (p[CU]) { g.deleteProgram.call(this, p[CU]); p[CU] = undefined; }
		for (let i = 0; i < 3; i++) {
			for (const s of p.sh) g.compileShader.call(this, s);
			g.linkProgram.call(this, p); if (g.getProgramParameter.call(this, p, k)) return true;
		}
		return false;
	};
	G.getUniformBlockIndex = function (p, n) { return p[BO] ? 0xFFFFFFFF : g.getUniformBlockIndex.call(this, p[CU] || p, n); };
	G.getUniformLocation = function (p, n) { return p[BO] ? null : g.getUniformLocation.call(this, p[CU] || p, n); };
	G.useProgram = function (p) { g.useProgram.call(this, p ? (p[BO] ? null : p[CU] || p) : p); };
	G.deleteProgram = function (p) { if (p && p[CU]) g.deleteProgram.call(this, p[CU]); g.deleteProgram.call(this, p); };
	for (const n of ['getActiveUniform', 'getAttribLocation', 'uniformBlockBinding', 'getProgramInfoLog', 'getActiveAttrib', 'getActiveUniforms', 'getActiveUniformBlockParameter', 'getActiveUniformBlockName', 'getUniformIndices', 'getUniform', 'validateProgram']) { const f = G[n]; G[n] = function (p, ...x) { return f.call(this, p && p[CU] || p, ...x); }; }
	// Cuối mỗi khung hình Godot hỏi SCISSOR_TEST đang bật hay tắt; hỏi card đồ họa là đứng chờ nó làm xong hết việc. Tự nhớ lấy để trả lời ngay.
	const SC = Symbol('sc'), en = G.enable, di = G.disable, gp = G.getParameter, ie = G.isEnabled;
	G.enable = function (k) { if (k === 0xC11) this[SC] = true; en.call(this, k); };
	G.disable = function (k) { if (k === 0xC11) this[SC] = false; di.call(this, k); };
	G.getParameter = function (k) { return k === 0xC11 ? !!this[SC] : gp.call(this, k); };
	G.isEnabled = function (k) { return k === 0xC11 ? !!this[SC] : ie.call(this, k); };
	// Dịch trước trong lúc còn đang tải game: danh sách do tools/ghi_shader.mjs ghi. Card đồ họa khác thông số thì nguồn shader cũng khác, khi đó bỏ qua.
	window.dichTruoc = function () {
		const D = window.SHADER_SAN, gl = document.getElementById('canvas').getContext('webgl2', { alpha: false, depth: true, stencil: false, antialias: false, premultipliedAlpha: true, preserveDrawingBuffer: true, powerPreference: 'default', failIfMajorPerformanceCaveat: false });
		let X; window.SHADER_SAN = null; if (!gl || gl.getParameter(gl.MAX_UNIFORM_BLOCK_SIZE) !== D.ubo || !(X = gl.getExtension('KHR_parallel_shader_compile'))) return;
		const src = D.s.map((r) => { const o = []; for (let i = 0; i < r.length; i += 2) for (let k = 0; k < r[i + 1]; k++) o.push(D.dong[r[i] + k]); return o.join('\\n'); }), sh = [];
		let i = 0, dang = []; function lam() {  // cùng lúc tối đa 6 cái: dồn hết một lượt thì card đồ họa bận, trang tải không vẽ được
			dang = dang.filter((p) => !gl.getProgramParameter(p, X.COMPLETION_STATUS_KHR));
			for (; dang.length < 6 && i < D.p.length; i++) {
				const [a, b] = D.p[i], p = gl.createProgram();
				for (const x of [a, b]) { const kind = D.dinh[x] ? gl.VERTEX_SHADER : gl.FRAGMENT_SHADER; if (!sh[x]) { sh[x] = gl.createShader(kind); g.shaderSource.call(gl, sh[x], src[x]); g.compileShader.call(gl, sh[x]); san.set(src[x], x); } g.attachShader.call(gl, p, sh[x]); }
				g.linkProgram.call(gl, p); cap.set(a + ',' + b, p); dang.push(p);
			}
			if (i < D.p.length) setTimeout(lam, 8);
		}
		requestAnimationFrame(() => requestAnimationFrame(() => setTimeout(lam, 60)));
	};
}());
</script>
<script>
// Trang http không bảo mật (web nội bộ) thì trình duyệt giấu AudioWorklet, mà Godot vẫn gọi nên chết lúc khởi động. Đưa đồ giả cho đúng lần gọi
// đó; các lần hỏi sau trả "không có" để Godot tự chuyển sang ScriptProcessor. Có https thì đoạn này không chạy.
(function () {
	const A = window.AudioContext; if (!A || window.isSecureContext || 'audioWorklet' in A.prototype) return;
	const hoi = new WeakSet();
	Object.defineProperty(A.prototype, 'audioWorklet', { get() { if (hoi.has(this)) return undefined; hoi.add(this); return { addModule: () => Promise.resolve() }; } });
	window.AudioWorkletNode = function (ctx) { const n = ctx.createGain(); n.port = { postMessage() {}, onmessage: null }; n.parameters = new Map([['reset', n.gain]]); return n; };  // chỉ dùng để báo vị trí phát, game không đọc
}());
</script>
<script async src="primalhero.nong.js"></script>
<script src="$GODOT_URL"></script>
<script>
const GODOT_CONFIG = $GODOT_CONFIG;
const GODOT_THREADS_ENABLED = $GODOT_THREADS_ENABLED;
const GOI_THEM = "";  // tools/chia_goi.py điền tên gói dữ liệu thứ hai; để trống thì game chạy một gói như cũ
const engine = new Engine(GODOT_CONFIG);
(function () {
	const $ = (i) => document.getElementById(i), khung = $('khung');
	const PHAN = 0.6;  // tải file chiếm 60% thanh, phần còn lại do màn chờ trong game chạy tiếp (wait_screen.gd dùng cùng số này)
	function co() { const w = innerWidth > innerHeight * 0.8 ? innerHeight * 9 / 16 : innerWidth;  // giống frame.gd
		khung.style.setProperty('--w', w + 'px'); khung.style.setProperty('--u', Math.min(w / 1080, innerHeight / 1920) + 'px'); }
	co(); addEventListener('resize', co);
	function thanh(k) { $('day-vang').style.width = $('rua').style.left = (k * 100) + '%'; }
	let xong = false;
	window.vaoGame = function () {  // game gọi khi màn chờ của nó đã vẽ xong khung đầu, nhờ vậy không chớp đen
		if (xong) return; xong = true; const s = $('status'); s.style.opacity = 0; setTimeout(() => s.remove(), 260);
	};
	function loi(err) {
		console.error(err); const n = $('status-notice'); n.textContent = err instanceof Error ? err.message : String(err || 'Không mở được game.'); n.style.display = 'block'; xong = true;
	}
	const thieu = Engine.getMissingFeatures({ threads: GODOT_THREADS_ENABLED }).filter((t) => GODOT_THREADS_ENABLED || !t.startsWith('Secure'));
	if (thieu.length) { loi('Trình duyệt này thiếu tính năng để chạy game:\\n' + thieu.join('\\n')); return; }
	let cao = 0, may = false, buf = null;
	// Gói thứ hai tải ngầm ngay sau gói đầu. Game (late.gd) đọc goiThem, goiTai, goiXong.
	if (GOI_THEM) window.goiThem = 1;
	function chep() { if (may && buf) { engine.copyToFS('/tmp/them.pck', buf); buf = null; window.goiXong = 1; } }
	window.taiThem = async function () {
		for (let lan = 0; ; lan++) {
			try {
				const r = await fetch(GOI_THEM); if (!r.ok) throw new Error(r.status);
				const n = +r.headers.get('Content-Length') || 0, rd = r.body.getReader(), m = []; let c = 0;
				for (;;) { const { done, value } = await rd.read(); if (done) break; m.push(value); c += value.length; if (n) window.goiTai = Math.min(1, c / n); }
				if (n && c !== n) throw new Error('thiếu dữ liệu');
				const b = new Uint8Array(c); let i = 0; for (const x of m) { b.set(x, i); i += x.length; }
				buf = b.buffer; chep(); return;
			} catch (e) { console.warn('Gói thứ hai chưa tải được, thử lại', e); await new Promise((k) => setTimeout(k, Math.min(8000, 1000 << lan))); }
		}
	};
	engine.startGame({ onProgress(a, b) {
		if (!(a > 0 && b > 0)) return;
		const c0 = cao; cao = Math.max(cao, Math.min(1, a / b)); if (cao === 1 && c0 < 1 && GOI_THEM) window.taiThem(); thanh(cao * PHAN); $('chu').textContent = cao < 1 ? 'Đang tải game… ' + Math.floor(cao * 100) + '%' : 'Đánh thức Cụ Rùa…';
	} }).then(() => { may = true; chep(); setTimeout(window.vaoGame, 8000); }, loi);
}());
</script>
</body>
</html>
'''
r = {"@FONT": font(), "@BG": web(U + "lobby/wait_bg.png", (810, 1800), 62), "@LOGO": web(U + "lobby/logo_beastback.png", (640, 640), 78), "@PILL": web(U + "kit4/wallet_pill.png", (320, 320), 85), "@RUA": web(U + "icons2/turtle.png", (160, 160), 82), "@SL": "70"}
for k, v in r.items(): t = t.replace(k, v)
os.makedirs(G + "web", exist_ok=True); open(G + "web/trang_tai.html", "w", encoding="utf-8").write(t); print("web/trang_tai.html", len(t) // 1024, "KB")
