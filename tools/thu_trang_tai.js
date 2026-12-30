// Kiểm trang tải web (game/web/trang_tai.html) không cần trình duyệt: node tools/thu_trang_tai.js [file]
// Engine của Godot còn gọi onProgress sau khi game đã bảo gỡ trang tải: không được văng lỗi, vẫn phải tải gói thứ hai đúng một lần.
const fs = require('fs'), path = require('path');
const f = process.argv[2] || path.join(__dirname, '../game/web/trang_tai.html');
const js = fs.readFileSync(f, 'utf8').match(/const GOI_THEM[\s\S]*?\}\(\)\);/)[0].replace('const GOI_THEM = ""', 'const GOI_THEM = "them.pck"');
let so = 0, hong = 0; const kiem = (ok, t) => { so++; if (!ok) { hong++; console.log('HONG', t); } };
function chay(kich) {
	const el = {}, cho = []; let prog = null, tai = 0;
	for (const i of ['khung', 'status', 'status-notice', 'day-vang', 'rua', 'chu']) el[i] = { style: { setProperty() {} } };
	el.status.remove = () => { for (const i of ['khung', 'status', 'day-vang', 'rua', 'chu']) delete el[i]; };
	const win = {}; class Engine { static getMissingFeatures() { return []; } startGame(o) { prog = o.onProgress; return { then() {} }; } copyToFS() {} }
	new Function('window', 'document', 'Engine', 'GODOT_CONFIG', 'GODOT_THREADS_ENABLED', 'innerWidth', 'innerHeight', 'addEventListener', 'setTimeout', 'fetch', 'console', js)(
		win, { getElementById: (i) => el[i] || null }, Engine, {}, false, 540, 960, () => {}, (g) => cho.push(g), () => { tai++; return new Promise(() => {}); }, { error() {}, warn() {} });
	let loi = ''; try { kich({ prog: (a, b) => prog(a, b), win, het: () => cho.splice(0).forEach((g) => g()), el }); } catch (e) { loi = e.message; }
	return { loi, tai, el };
}
let r = chay((x) => { x.prog(30, 100); kiem(x.el['day-vang'].style.width === '18%', 'thanh chạy theo phần đã tải: ' + x.el['day-vang'].style.width); x.prog(100, 100); });
kiem(r.loi === '' && r.tai === 1, 'tải bình thường: không lỗi, gói hai tải một lần ' + r.loi + r.tai);
r = chay((x) => { x.prog(100, 100); x.win.vaoGame(); x.het(); x.prog(100, 100); x.prog(100, 100); });
kiem(r.loi === '' && r.tai === 1, 'onProgress sau khi gỡ trang tải: ' + (r.loi || r.tai));
r = chay((x) => { x.prog(50, 100); x.win.vaoGame(); x.het(); x.prog(100, 100); });
kiem(r.loi === '' && r.tai === 1, 'gỡ trang trước khi báo đủ 100%: gói hai vẫn được tải: ' + (r.loi || r.tai));
console.log('TRANG_TAI: %d test, %d hỏng', so, hong); process.exit(hong ? 1 : 0);
