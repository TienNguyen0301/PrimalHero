"""Vẽ bụi, nổ, khói kiểu hoạt hình vẽ tay bằng CỤM CẦU: ve_khoi_cau.py <bui|no|khoi> <kiểu 1|2|3> <ra.webp> [cột] [ô px] [số khung]
Mỗi khung là vài chục quả cầu chiếu theo góc máy của game: lấy pháp tuyến để đổ bóng thành 3-4 mảng màu có mép sạch. Tan bằng cách KHOÉT:
mỗi cụm bị một cụm trống lớn dần từ phía khuất nắng ăn vào, còn lại lưỡi liềm rồi hết (lối vẽ khói quen thuộc của hoạt hình), không mờ đều.
Kiểu 1 mềm, 2 vẽ tay (gom bậc, mép sạch), 3 đậm (tương phản mạnh, viền tối ở kẽ)."""
import sys, os, numpy as np, cv2
cv2.setNumThreads(2); loai, kieu, ra = sys.argv[1], int(sys.argv[2]), sys.argv[3]; cot = int(sys.argv[4]) if len(sys.argv) > 4 else 8; o = int(sys.argv[5]) if len(sys.argv) > 5 else 256; n = int(sys.argv[6]) if len(sys.argv) > 6 else 32
S = o * 2; rg = np.random.default_rng({'bui': 5, 'no': 11, 'khoi': 3, 'cum': 8}[loai]); CUI = np.radians(50); sc, cc = np.sin(CUI), np.cos(CUI)
hex_ = lambda h: np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], np.float32) / 255
ss = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
def ramp(x, ds): ps = [d[0] for d in ds]; cs = np.array([hex_(d[1]) for d in ds]); return np.dstack([np.interp(x, ps, cs[:, i]) for i in range(3)]).astype(np.float32)
def bac(x, ng, mem):  # ng: các ngưỡng; trả về bậc 0..len(ng) với mép mềm vài điểm ảnh
    return sum(ss(a - mem, a + mem, x) for a in ng)
def nhieu(seed, tan):  # nhiễu trơn cỡ S, giá trị -1..1
    r = np.random.default_rng(seed); z = cv2.resize(r.normal(size=(tan, tan)).astype(np.float32), (S, S), interpolation=cv2.INTER_CUBIC); return z / (np.abs(z).max() + 1e-6)
U = lambda a, b, k=None: rg.uniform(a, b, k)
yy, xx = np.mgrid[0:S, 0:S].astype(np.float32); L = np.array([-.52, .62, .59]); L /= np.linalg.norm(L); w1, w2 = nhieu(1, 9), nhieu(2, 9); w3, w4 = nhieu(3, 26), nhieu(4, 26)
hx = (np.arange(S) - S / 2) * 2. / S
# --- kịch bản: mỗi cầu trả (x, y, z, r, khoét 0..1, nhiệt) theo t 0..1; đơn vị ô = 2, gốc ở (0, GOC)
if loai == 'bui':
    GOC = -.16; N = 30; a = np.linspace(0, 2 * np.pi, N, endpoint=False) + U(-.10, .10, N); xa = U(.62, .92, N); cao = U(.02, .20, N) * (1 + .6 * (np.sin(a * 3 + 1) > .2)); r1 = U(.10, .20, N); t0 = .28 + .22 * (.5 + .5 * np.sin(a * 2 + 2)) + U(-.05, .05, N); tl = U(.30, .44, N); nh = U(.85, 1.1, N)
    a2 = U(0, 6.28, 9); x2 = U(.05, .36, 9)
    def canh(t):
        e = 1 - np.exp(-5.2 * t); q = []
        for i in range(N): d = (.10 + xa[i] * e * nh[i]) * .76; q.append((np.cos(a[i]) * d, np.sin(a[i]) * d, cao[i] * (1 - (1 - min(1, t * 2.2)) ** 2) + .05 * t, r1[i] * (.55 + .55 * min(1, t * 3.2)) * (1 + .12 * t), np.clip((t - t0[i]) / tl[i], 0, 1), 0.))
        for i in range(9): d = x2[i] * (.3 + .9 * e); q.append((np.cos(a2[i]) * d, np.sin(a2[i]) * d, .10 + .30 * e * (1 - x2[i]), .20 * (1 - .3 * t), np.clip((t - .10 - .02 * i) / .22, 0, 1), 0.))
        return q
    P = {1: [(0, '#8d6f54'), (1, '#b7967030'[:7]), (2, '#d9bf98'), (3, '#f1e3c6')], 2: [(0, '#9a7452'), (1, '#c09a70'), (2, '#dcbf96'), (3, '#efdcb8')], 3: [(0, '#6b4a34'), (1, '#a67d56'), (2, '#dfc193'), (3, '#fff3d8')]}[kieu]
elif loai == 'no':
    GOC = -.20; N = 42; a = U(0, 6.283, N); el = np.arcsin(U(.02, 1., N)); xa = U(.50, .84, N) * (1 - .15 * np.sin(el)); r1 = U(.13, .25, N); t0 = U(.40, .62, N); tl = U(.24, .38, N); ng = U(-.05, .10, N)
    def canh(t):
        e = 1 - np.exp(-7.5 * t); q = []
        for i in range(N): d = (.05 + xa[i] * e) * .78; k = np.cos(el[i]); q.append((np.cos(a[i]) * k * d, np.sin(a[i]) * k * d, np.sin(el[i]) * d * .95 + .16 * t * t + .06, r1[i] * (.62 + .50 * min(1, t * 4)) * (1 + .10 * t), np.clip((t - t0[i]) / tl[i], 0, 1), 1.25 * np.exp(-((t + ng[i]) / .235) ** 2)))
        for i in range(6): q.append((U(-.1, .1) * 0 + .12 * np.cos(i), .12 * np.sin(i), .22 + .32 * e, .32 * (.6 + .4 * e), np.clip((t - .42) / .3, 0, 1), 1.3 * np.exp(-(t / .30) ** 2)))
        return q
    P = {1: [(0, '#4a3a34'), (1, '#7a655a'), (2, '#ab9485'), (3, '#d8c7b6')], 2: [(0, '#43322d'), (1, '#735b50'), (2, '#a98d7c'), (3, '#dcc8b4')], 3: [(0, '#2e2220'), (1, '#644b41'), (2, '#a58572'), (3, '#e6d1ba')]}[kieu]
elif loai == 'cum':
    GOC = -.42; N = 11; a = np.linspace(0, 6.283, N, endpoint=False) + U(-.3, .3, N); xa = U(.10, .52, N); z0 = U(.02, .42, N) * (1 - xa); r1 = U(.17, .33, N) * (1.15 - .6 * xa); t0 = .22 + .34 * (1 - xa) + U(-.05, .05, N); tl = U(.30, .44, N)
    def canh(t): e = 1 - np.exp(-5.5 * t); return [(np.cos(a[i]) * xa[i] * (.35 + .95 * e), np.sin(a[i]) * xa[i] * (.35 + .8 * e), z0[i] * (.5 + .8 * e) + .10 * t, r1[i] * (.55 + .55 * min(1, t * 3.5)), np.clip((t - t0[i]) / tl[i], 0, 1), 0.) for i in range(N)]
    P = {1: [(0, '#9a7452'), (1, '#c09a70'), (2, '#dcbf96'), (3, '#efdcb8')], 2: [(0, '#8f6a49'), (1, '#b98f63'), (2, '#dcbf96'), (3, '#f3e2c0')], 3: [(0, '#6b4a34'), (1, '#a67d56'), (2, '#dfc193'), (3, '#fff3d8')]}[kieu]
else:  # một cụm khói bốc, dùng nhiều cụm nối nhau thành dải
    GOC = -.35; N = 13; a = U(0, 6.283, N); xa = U(.04, .30, N); z0 = U(.0, .5, N); r1 = U(.15, .27, N); t0 = U(.28, .5, N); tl = U(.32, .5, N)
    def canh(t): return [(np.cos(a[i] + t * .8) * xa[i] * (.5 + .9 * t), np.sin(a[i]) * xa[i] * .5, z0[i] * (.4 + .8 * t) + .42 * t, r1[i] * (.45 + .7 * min(1, t * 2.0)), np.clip((t - t0[i]) / tl[i], 0, 1), 0.) for i in range(N)]
    P = {1: [(0, '#77737a'), (1, '#97929a'), (2, '#b9b3b6'), (3, '#d9d2cf')], 2: [(0, '#6d6870'), (1, '#8d8790'), (2, '#b3acb0'), (3, '#d8d1cd')], 3: [(0, '#57525c'), (1, '#837c86'), (2, '#b1aab0'), (3, '#e0d9d4')]}[kieu]
def con(q, so, ti):  # thêm cầu con bám quanh cầu lớn: bề mặt thành súp lơ thay vì một hòn cuội
    r2 = np.random.default_rng(77); ra_ = []
    for i, (x, y, z, r, kh, he) in enumerate(q):
        ra_.append((x, y, z, r, kh, he)); g = np.random.default_rng(900 + i)
        for j in range(so): a_ = g.uniform(0, 6.283); e_ = g.uniform(.1, 1.3); k_ = r * g.uniform(.62, .88); ra_.append((x + np.cos(a_) * np.cos(e_) * k_, y + np.sin(a_) * np.cos(e_) * k_, max(.02, z + np.sin(e_) * k_), r * g.uniform(*ti), min(1, kh * g.uniform(.95, 1.3)), he * g.uniform(.88, 1.1)))
    return ra_
HOT = [(0, '#8f1f0a'), (.16, '#d63d12'), (.34, '#ff6e17'), (.54, '#ffa62a'), (.74, '#ffd35e'), (.95, '#fff0b8'), (1.25, '#fffbe6')]
hy = (S / 2 - np.arange(S)) * 2. / S - GOC; MEM = {1: .16, 2: .035, 3: .035}[kieu]; O = []; px = 2. / S
for f in range(n):
    t = f / (n - 1.); q = con(canh(t), {'bui': 4, 'no': 4, 'khoi': 3, 'cum': 4}[loai], (.34, .62)); B = np.full((S, S), -9, np.float32); NX = np.zeros((S, S, 3), np.float32); D = np.zeros((S, S), np.float32); HE = np.zeros((S, S), np.float32); AL = np.zeros((S, S), np.float32); K = np.zeros((S, S), np.float32)
    X = (xx - S / 2) * px + w1 * .040 + w3 * .012; Y = (S / 2 - yy) * px - GOC + w2 * .040 + w4 * .012  # bẻ nhẹ toạ độ cho cầu khỏi tròn vo
    for x, y, z, r, kh, he in sorted(q, key=lambda c: -c[1] * cc + c[2] * sc):  # xa trước, gần sau
        if kh >= 1 or r <= 0: continue
        sx, sy, sd = x, y * sc + z * cc, -y * cc + z * sc; lo = .075 + r; i0, i1 = np.searchsorted(hx, [sx - lo, sx + lo]); j0, j1 = np.searchsorted(-hy, [-(sy + lo), -(sy - lo)]); w_ = np.s_[max(0, j0):j1, max(0, i0):i1]
        dx, dy = (X[w_] - sx) / r, (Y[w_] - sy) / r; d2 = dx * dx + dy * dy; trong = d2 < 1
        if not trong.any(): continue
        if kh > 0:  # cụm trống ăn từ dưới phải (khuất nắng) lên, lớn hơn cụm một chút khi hết
            k = ss(0, 1, kh); bx, by = .95 - .80 * k, -1.05 + .90 * k; br = .25 + 1.05 * k; trong &= ((dx - bx) ** 2 + (dy - by) ** 2) > br * br
        h = np.sqrt(np.clip(1 - d2, 0, 1)); sau = sd + h * r; m = trong & (sau > B[w_]); D[w_][m] = sau[m]; B[w_][m] = sau[m]; HE[w_][m] = he * (1.08 - .35 * np.sqrt(x * x + y * y + .5 * z * z)); NX[w_][m] = np.dstack([dx, dy, h])[m]; AL[w_][trong] = 1
    if not AL.any(): O.append(np.zeros((o, o, 4), np.float32)); continue
    be = np.where(AL > 0, B, 0); nen = cv2.GaussianBlur(be, (0, 0), S * .035) / np.maximum(cv2.GaussianBlur(AL, (0, 0), S * .035), .05); ke = np.clip((nen - be) / .16, 0, 1) * AL  # kẽ giữa hai cụm: tối, và là chỗ lửa lộ ra
    M = np.maximum(cv2.GaussianBlur(AL, (0, 0), S * .009), .05)[..., None]; N1 = cv2.GaussianBlur(NX, (0, 0), S * .009) / M; M2 = np.maximum(cv2.GaussianBlur(AL, (0, 0), S * .04), .05)[..., None]; N2 = cv2.GaussianBlur(NX, (0, 0), S * .04) / M2; NX = N1 * .55 + N2 * .75; NX /= np.maximum(np.linalg.norm(NX, axis=2, keepdims=True), .2)  # hoà pháp tuyến: bóng chảy qua cả khối, không theo từng hòn
    lam = (NX @ L.astype(np.float32)) * .5 + .5; lam = lam - ke * (.34 if kieu == 3 else .24); tong = {'bui': cv2.GaussianBlur(AL, (0, 0), S * .05), 'no': 1, 'khoi': 1, 'cum': 1}[loai]
    v = bac(lam, {'bui': [.34, .56, .76], 'no': [.40, .60, .82], 'khoi': [.36, .58, .80], 'cum': [.36, .56, .76]}[loai], MEM); c = ramp(v, P)
    if loai == 'no':
        he = cv2.GaussianBlur(HE, (0, 0), S * .022) / np.maximum(cv2.GaussianBlur(AL, (0, 0), S * .022), .05); h = np.clip(he * (.52 + .62 * lam + .10 * w3 - .25 * ke), 0, 1.25); hb = (bac(h, [.10, .24, .42, .62, .84], .02 if kieu > 1 else .06) / 5 * 1.1) if kieu > 1 else h
        lua = ramp(hb, HOT); tt = ss(.13, .17 if kieu > 1 else .34, h)[..., None]; c = c * (1 - tt) + lua * tt
        trg = ss(.86, .98, cv2.GaussianBlur(AL, (0, 0), S * .03)); khe = trg * ss(.35, .75, ke) * ss(.16, .30, t) * (1 - ss(.44, .66, t)); kb = ss(.3, .5, khe)[..., None] if kieu > 1 else khe[..., None]; c = c * (1 - kb) + ramp(khe * .62, HOT) * kb  # lửa còn âm trong kẽ khói
    al = AL.copy()
    if loai == 'khoi': al *= .62
    im = np.dstack([c, al]); A = im[..., 3:]; im[..., :3] *= A; im = cv2.GaussianBlur(im, (0, 0), {1: 1.5, 2: .8, 3: .8}[kieu]); im = cv2.resize(im, (o, o), interpolation=cv2.INTER_AREA); O.append(im)
hang = -(-n // cot); T = np.zeros((hang * o, cot * o, 4), np.float32); cat = 0
for i, im in enumerate(O):
    A = im[..., 3]; cat = max(cat, A[[0, -1]].max(), A[:, [0, -1]].max()); w = A.copy(); c = im[..., :3] / np.maximum(A, 1e-3)[..., None]
    lo = cv2.GaussianBlur(im[..., :3], (0, 0), 6) / np.maximum(cv2.GaussianBlur(w, (0, 0), 6), 1e-4)[..., None]; c = np.where(A[..., None] > .02, c, lo)  # loang màu ra vùng trong suốt: lọc ảnh không kéo viền đen vào
    T[i // cot * o:(i // cot + 1) * o, i % cot * o:(i % cot + 1) * o] = np.dstack([np.clip(c, 0, 1), A])
b8 = lambda x: (np.clip(x, 0, 1) * 255 + .5).astype(np.uint8)
from PIL import Image
Image.fromarray(b8(T)).save(ra, quality=92, method=6, exact=True); bg = hex_('#9c6b48'); a = T[..., 3:]; Image.fromarray(b8(T[..., :3] * a + bg * (1 - a))).save(ra.rsplit('.', 1)[0] + '_xem.png'); print(ra, T.shape, os.path.getsize(ra) // 1024, 'KB', 'mép cắt %.2f' % cat)
