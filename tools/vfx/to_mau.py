"""Phối màu khung EXR tách kênh thành ảnh chuỗi: to_mau.py <thư mục khung> <kiểu> <ra.webp> <cột> <ô px> [lặp]
Kiểu: lua_mem lua_tay lua_dam · bui_mem bui_tay bui_dam · no_mem no_tay no_dam · khoi. Thêm _xem.png trên nền đất để duyệt."""
import os; os.environ['OPENCV_IO_ENABLE_OPENEXR'] = '1'
import sys, glob, cv2, numpy as np
cv2.setNumThreads(2)
tm, kieu, ra, cot, o = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4]), int(sys.argv[5]); loai, phong = (kieu.split('_') + ['mem'])[:2]
hex_ = lambda h: np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], np.float32) / 255
ss = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
def ramp(x, ds): ps = [d[0] for d in ds]; cs = np.array([hex_(d[1]) for d in ds]); return np.dstack([np.interp(x, ps, cs[:, i]) for i in range(3)]).astype(np.float32)
def kuwahara(im, r=3):  # nét cọ: mỗi điểm lấy trung bình của góc phần tư phẳng nhất, giữ mép, gom mảng
    im = im.astype(np.float32); g = im.mean(2); k = 2 * r + 1; m = cv2.boxFilter(im, -1, (r + 1, r + 1), anchor=(0, 0)); q = cv2.boxFilter(g * g, -1, (r + 1, r + 1), anchor=(0, 0)) - cv2.boxFilter(g, -1, (r + 1, r + 1), anchor=(0, 0)) ** 2
    M, V = [], []
    for dy in (0, -r):
        for dx in (0, -r): T = np.float32([[1, 0, -dx], [0, 1, -dy]]); M.append(cv2.warpAffine(m, T, g.shape[::-1], borderMode=cv2.BORDER_REPLICATE)); V.append(cv2.warpAffine(q, T, g.shape[::-1], borderMode=cv2.BORDER_REPLICATE))
    i = np.argmin(np.array(V), 0); return np.take_along_axis(np.array(M), i[None, ..., None], 0)[0]
def bac(x, n, mem=.25):  # gom thành n bậc nhưng mép giữa hai bậc vẫn mềm
    y = x * n; f = np.floor(y); return (f + ss(.5 - mem, .5 + mem, y - f)) / n
fs = sorted(glob.glob(tm + '/k_*.exr')); n = 0; F = [cv2.imread(f, cv2.IMREAD_UNCHANGED).astype(np.float32) for f in fs]; n = len(F); O = []
if loai == 'lua' and glob.glob(tm + '/k_*.npy'):  # khung từ chieu_lua.py: kênh 0 bề dày lửa, 1 lớp vỏ cháy
    from scipy.ndimage import gaussian_filter as GF, map_coordinates
    G = np.array([np.load(f) for f in sorted(glob.glob(tm + '/k_*.npy'))]); lap = int(sys.argv[6]) if len(sys.argv) > 6 else 0
    if lap: m = len(G) - lap; w = ss(0, 1, (np.arange(lap) + .5) / lap)[:, None, None, None]; G[:lap] = (G[m:] ** 2 * (1 - w) + G[:lap] ** 2 * w) ** .5; G = G[:m]
    n = len(G); S = G.shape[1]; yy, xx = np.mgrid[0:S, 0:S].astype(np.float32); cao = np.clip((S * .93 - yy) / (S * .86), 0, 1)
    T0 = np.percentile(G[..., 0][G[..., 0] > .02], 96); V0 = np.percentile(G[..., 1][G[..., 1] > .02], 96); px = S / 512.
    for g in G:
        t, v = g[..., 0] / T0, g[..., 1] / V0
        if phong == 'mem':   # bán thực: còn đủ nếp gập, mép tan mềm, ngọn mỏng
            h = (GF(t, 1.2 * px) * .95 + GF(v, 1.0 * px) * .22); h = np.clip(h * (1.05 - .42 * cao), 0, 1.3) ** .92; al = ss(.02, .26, h); c = ramp(h, [(0, '#c22c08'), (.12, '#ea4a0c'), (.30, '#ff7412'), (.52, '#ff9d22'), (.76, '#ffca4e'), (1.0, '#ffeb9e'), (1.2, '#fff6cf')])
        elif phong == 'tay':  # vẽ tay: làm trơn theo chiều đứng rồi gom bậc, mỗi bậc một mảng nét
            h = GF(t, (5.5 * px, 2.6 * px)) * 1.25 + GF(v, (4 * px, 2 * px)) * .25; h = np.clip(h * (1.1 - .25 * cao), 0, 1.2) ** .72; al = ss(.155, .195, h); c = ramp(bac(np.clip(h / 1.0, 0, 1), 5, .10), [(0, '#d63b16'), (.2, '#f0561a'), (.4, '#ff8f27'), (.6, '#ffc247'), (.8, '#ffe893'), (1, '#fff7da')])
        else:                 # khối dày: thân kem đặc, mép cam mảnh, mảng rời rõ
            h = GF(t, (3.6 * px, 2.2 * px)) * 1.35 + GF(v, 2 * px) * .30; h = np.clip(h * (1.12 - .15 * cao), 0, 1.3) ** .70; al = ss(.17, .23, h); c = ramp(h, [(0, '#f2480f'), (.21, '#f2480f'), (.29, '#ff8a22'), (.37, '#ffc25a'), (.55, '#ffe08e'), (.8, '#fff2c6'), (1.1, '#fffbe8')])
        al = al * ss(0, .03, cao) * (1 - ss(.94, 1, cao)); O.append(np.dstack([c, al]))
elif loai == 'khoi' and glob.glob(tm + '/k_*.npy'):  # dải khói liền từ chieu_khoi.py
    G = np.array([np.load(f) for f in sorted(glob.glob(tm + '/k_*.npy'))]); lap = int(sys.argv[6]) if len(sys.argv) > 6 else 0
    if lap: m = len(G) - lap; w = ss(0, 1, (np.arange(lap) + .5) / lap)[:, None, None, None]; G[:lap] = G[m:] * (1 - w) + G[:lap] * w; G = G[:m]
    n = len(G); S = G.shape[1]; cao = np.clip((S * .97 - np.mgrid[0:S, 0:S][0]) / (S * .94), 0, 1)
    for g in G:
        a = cv2.GaussianBlur(g[..., 0], (0, 0), S / 200.); L = cv2.GaussianBlur(g[..., 1], (0, 0), S / 200.) / np.maximum(a, .02)
        c = ramp(np.clip(L * 1.25, 0, 1.2), [(0, '#6b6468'), (.35, '#8f888a'), (.7, '#bdb5b0'), (1.1, '#e6ded4')]); O.append(np.dstack([c, np.clip(a * 1.15, 0, 1) * ss(0, .16, cao) * (1 - ss(.50, .99, cao))]))
else:
    day = np.concatenate([(f[..., 2] / np.maximum(f[..., 3], .04))[f[..., 3] > .6] for f in F]); tro = np.concatenate([(f[..., 0] / np.maximum(f[..., 3], .04))[f[..., 3] > .6] for f in F]); KN = .78 / np.percentile(day, 96); KT = .30 / np.percentile(tro, 80)  # tự cân sáng: mặt hứng nắng gần bậc sáng nhất, mặt khuất còn sáng trời
    nhiet = np.concatenate([(f[..., 1] / np.maximum(f[..., 3], .04))[f[..., 3] > .6] for f in F[:max(2, n // 5)]]); NH = max(1e-3, np.percentile(nhiet, 85)) * float(os.environ.get('NH', '1'))
    for i, f in enumerate(F):
        a = np.clip(f[..., 3], 0, 1); k = 1 / np.maximum(a, .04); tr = np.clip(f[..., 0] * 0 + f[..., 0], 0, 9) * k; nang = f[..., 2] * k; nh = f[..., 1] * k  # cv2 đọc BGR: kênh 2 là đỏ (nắng), 0 là lam (trời)
        u = i / (n - 1.); L = np.clip(nang * KN + tr * KT, 0, 1.25)
        if loai in ('bui', 'khoi'):
            P = [(.0, '#6e5440'), (.30, '#9a7d5e'), (.58, '#cdb08a'), (.85, '#eadcc0'), (1.2, '#fbf3e0')] if loai == 'bui' else [(0, '#6c6a72'), (.4, '#9b979a'), (.8, '#d0cac4'), (1.2, '#efe9e0')]
            if phong == 'mem': c = ramp(L, P); al = a * (.86 if loai == 'bui' else .8)
            elif phong == 'tay': q = kuwahara(np.dstack([L, a, a]), 3); c = ramp(bac(np.clip(q[..., 0] / 1.05, 0, 1), 4, .18) * 1.05, P); al = ss(.28, .62, q[..., 1])
            else: c = ramp(bac(np.clip(cv2.GaussianBlur(L, (0, 0), 1.4), 0, 1), 3, .22), P); al = ss(.15, .6, a)
        else:
            khoi = [(0, '#2e2420'), (.28, '#57473f'), (.58, '#8d776a'), (.9, '#c4ae9c'), (1.2, '#e6d8c8')]
            H = np.clip(nh / NH, 0, 1.4)
            if phong == 'tay': q = kuwahara(np.dstack([L, H, a]), 3); L, H = bac(np.clip(q[..., 0], 0, 1), 4, .2), q[..., 1]; al = ss(.25, .6, q[..., 2])
            elif phong == 'dam': L = bac(np.clip(cv2.GaussianBlur(L, (0, 0), 1.3), 0, 1), 3, .25); al = ss(.15, .6, a)
            else: al = a
            h = np.clip(H, 0, 1.3) ** .5; lua = ramp(bac(np.clip(h, 0, 1), 6, .3) if phong != 'mem' else h, [(0, '#3a0f08'), (.18, '#a52508'), (.36, '#f04a10'), (.56, '#ff8a1e'), (.76, '#ffc043'), (.92, '#ffe89a'), (1.15, '#fffbe8')])
            t = ss(.10, .42, h)[..., None]; c = ramp(L, khoi) * (1 - t) + lua * t + ramp(h, [(0, '#000000'), (.25, '#5a1804'), (.5, '#000000')]) * (1 - t)  # khói cạnh lửa hắt đỏ
        O.append(np.dstack([c, al]))
# lề ô: xoá dần 5% mép; màu ở vùng trong suốt loang từ lân cận để mép không viền đen
mx = np.minimum.reduce(np.meshgrid(*[np.minimum(np.arange(o), o - 1 - np.arange(o))] * 2)) / (o * .05); mep = np.clip(mx, 0, 1)
hang = -(-n // cot); T = np.zeros((hang * o, cot * o, 4), np.float32); cat = 0
for i, im in enumerate(O):
    im = np.clip(cv2.resize(im.astype(np.float32), (o, o), interpolation=cv2.INTER_AREA if im.shape[0] > o else cv2.INTER_CUBIC), 0, 1); A = im[..., 3]; cat = max(cat, A[[0, -1]].max(), A[:, [0, -1]].max()); c = im[..., :3].copy(); w = A.copy()
    for s in (2, 5, 12): b = cv2.GaussianBlur(w, (0, 0), s) + 1e-5; cc = cv2.GaussianBlur(im[..., :3] * w[..., None], (0, 0), s) / b[..., None]; k = np.clip(A * 8, 0, 1)[..., None]; c = np.where(w[..., None] > .12, c, cc * (1 - k) + c * k) if s == 2 else np.where((b > 1e-3)[..., None] & (cv2.GaussianBlur(w, (0, 0), 2) < .01)[..., None], cc, c)
    T[i // cot * o:(i // cot + 1) * o, i % cot * o:(i % cot + 1) * o] = np.dstack([np.clip(c, 0, 1), A * mep])
b8 = lambda x: (np.clip(x, 0, 1) * 255 + .5).astype(np.uint8)
from PIL import Image
Image.fromarray(b8(T)).save(ra, quality=90, method=6, exact=True); bg = hex_('#9c6b48'); a = T[..., 3:]; X = T[..., :3] * a + bg * (1 - a); Image.fromarray(b8(X)).save(ra.rsplit('.', 1)[0] + '_xem.png'); print(ra, T.shape, os.path.getsize(ra) // 1024, 'KB', 'mép cắt %.2f' % cat)
