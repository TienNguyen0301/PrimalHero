#!/usr/bin/env python3
"""Dựng ảnh chuỗi lửa, khói bụi, vụ nổ cho lớp hiệu ứng B4X. Hình tự tính, không lấy của ai.
  khoi_lua.py <thư mục ra> [hat|bui|no]
hat: ảnh nhiễu cho shader (ngọn lửa vẽ bằng assets/shaders/lua.gdshader, không lặp).
bui, no: khối 3D nhiễu nở ra rồi tan, đổ bóng theo nắng góc trên trái (cùng hướng nắng trong game); no có lõi cháy nguội dần thành khói."""
import sys, os
import numpy as np
from scipy.ndimage import map_coordinates, gaussian_filter
from PIL import Image

def ramp(x, stops):
    x = np.clip(x, 0, 1); p = [s[0] for s in stops]
    return np.stack([np.interp(x, p, [s[1][i] for s in stops]) for i in range(3)], -1)
# màu vật nóng: than đỏ sẫm, cam, vàng, gần trắng
NONG = [(0, (.16, .01, .0)), (.22, (.62, .07, .01)), (.45, (1., .30, .03)), (.68, (1., .62, .13)), (.86, (1., .88, .42)), (1, (1., .98, .82))]

def sheet(fr, cols, path, q=88):
    h, w = fr[0].shape[:2]; rows = -(-len(fr) // cols); im = np.zeros((rows * h, cols * w, 4), np.uint8)
    for i, f in enumerate(fr): im[i // cols * h:(i // cols + 1) * h, i % cols * w:(i % cols + 1) * w] = (np.clip(f, 0, 1) * 255 + .5).astype(np.uint8)
    Image.fromarray(im).save(path, quality=q, method=6, exact=True); print(path, im.shape, os.path.getsize(path) // 1024, 'KB')

def hat(ra, n=128):  # nhiễu mềm lặp được theo hai chiều, hai kênh khác nhau: shader lửa, khói, xói mòn đều đọc ảnh này
    ch = []
    for s, oc in ((1, (4, 8, 16)), (2, (8, 16, 32)), (3, (4, 8, 16, 32))):
        r = np.random.default_rng(s); o = np.zeros((n, n)); a = 1.
        for f in oc:
            g = np.pad(r.standard_normal((f, f)), 2, mode='wrap'); z = (np.arange(n) + .5) / (n / f) + 1.5; o += a * map_coordinates(g, np.meshgrid(z, z, indexing='ij'), order=3); a *= .55
        o = np.argsort(np.argsort(o.ravel())).reshape(n, n) / (n * n - 1.); ch.append(o)  # trải đều 0..1
    Image.fromarray((np.dstack(ch) * 255 + .5).astype(np.uint8)).save(ra + '/nhieu.png', optimize=True); print(ra + '/nhieu.png', os.path.getsize(ra + '/nhieu.png') // 1024, 'KB')

def nhieu(n, seed, octv=(4, 8, 16, 32), fall=.55):  # nhiễu mềm 3D nhiều tầng, lặp được theo mọi trục
    r = np.random.default_rng(seed); o = np.zeros((n, n, n)); a = 1.; tot = 0
    for f in octv:
        g = r.standard_normal((f, f, f)); g = np.pad(g, 2, mode='wrap'); k = n / f
        z = (np.arange(n) + .5) / k + 1.5; Z = np.meshgrid(z, z, z, indexing='ij'); o += a * map_coordinates(g, Z, order=2); tot += a * a; a *= fall
    return o / np.sqrt(tot) / .75

def khoi3d(t, na, nb, n, flat=1.0, cells=None):
    """độ đặc và 'tuổi' của khối tại lúc t 0..1"""
    c = (np.arange(n) + .5) / n * 2 - 1; Y, Z, X = np.meshgrid(-c, c, c, indexing='ij')
    gr = 1 - (1 - t) ** 3.2; d = np.full((n,) * 3, -9.)
    for (dx, dy, dz, s, de) in cells:
        k = np.clip((t - de) / (1 - de), 0, 1); g = 1 - (1 - k) ** 3.; R = s * (.28 + .72 * g)
        q = np.sqrt((X - dx * g) ** 2 + ((Y - dy * g - .10 * k) / flat) ** 2 + (Z - dz * g) ** 2); d = np.maximum(d, 1 - q / max(R, 1e-3))
    sh = int(t * n * .16); a = np.clip(np.roll(na, -sh, 0), -2, 2); b = np.clip(np.roll(nb, sh, 2), -2, 2)
    return d + .27 * a + .15 * b, gr, (X, Y, Z)

def ve(D, n):  # D trục (y xuống, z, x): đổ bóng theo nắng trên-trái-trước rồi gộp theo chiều sâu
    s = D * (26. / n); up = np.cumsum(s, 0); lf = np.cumsum(s, 2); fr_ = np.cumsum(s[:, ::-1], 1)[:, ::-1]
    L = np.exp(-(up * .55 + lf * .28 + fr_ * .12)); tr = np.exp(-np.cumsum(s[:, ::-1], 1)[:, ::-1] * 1.0)   # máy nhìn từ +z
    al = 1 - np.exp(-s); w = np.concatenate([tr[:, 1:], np.ones((n, 1, n))], 1) * al; A = w.sum(1)
    return A, (w * L).sum(1) / np.maximum(A, 1e-4), w

def lap(c, a):  # màu ở chỗ trong suốt lấy theo lân cận, không thì lúc phóng to mép bị viền đen
    b = gaussian_filter(a, 5) + 1e-4; k = np.clip(a * 6, 0, 1); return c * k + gaussian_filter(c * a, 5) / b * (1 - k)

def bui(ra, n=112):
    na, nb = nhieu(n, 5), nhieu(n, 9, (8, 16, 32), .6); r = np.random.default_rng(4); fr = []; N = 25
    cells = [(0, 0, 0, .44, 0)] + [(np.cos(a) * .44, r.uniform(-.16, .16), np.sin(a) * .40, r.uniform(.24, .36), r.uniform(0, .08)) for a in np.arange(9) * .698 + .3] + [(r.uniform(-.2, .2), .30, r.uniform(-.2, .2), .30, .03)]
    for i in range(N):
        t = (i + .6) / N; d, g, _ = khoi3d(t, na, nb, n, .86, cells); er = .05 + .62 * max(0, t - .18) ** 1.25   # xói mòn dần: tan thành mảng, không mờ đều
        D = np.clip((d - er) * 1.9, 0, 1) ** 1.3 * (.62 - .40 * t); A, L, _ = ve(D, n); g = lap(np.clip(.60 + .46 * L, 0, 1), A)   # bụi loãng: mép mềm, bóng nhạt
        fr.append(np.dstack([g] * 3 + [np.clip(A * 1.02, 0, 1) * np.clip((1 - t) * 3.2, 0, 1)]))
    sheet(fr, 5, ra + '/bui.webp', 86)

def no(ra, n=128):
    na, nb = nhieu(n, 21), nhieu(n, 33, (8, 16, 32), .6); r = np.random.default_rng(8); fr = []; N = 25
    cells = [(0, .04, 0, .46, 0)] + [(np.cos(a) * r.uniform(.30, .48), r.uniform(-.10, .42), np.sin(a) * .36, r.uniform(.26, .38), r.uniform(0, .05)) for a in np.arange(9) * .7]
    for i in range(N):
        t = (i + .8) / N; d, g, _ = khoi3d(t, na, nb, n, .95, cells); er = .02 + .55 * max(0, t - .22) ** 1.3
        D = np.clip((d - er) * 6.0, 0, 1) * (1.05 - .7 * t); A, L, w = ve(D, n)
        h = np.clip((d + .22 * nb) * 1.5 + 1.15 - t * 3.6, 0, 1) * np.clip(1.25 - t * 1.9, 0, 1); hot = (w * h).sum(1) / np.maximum(A, 1e-4)
        smoke = (np.array([.30, .255, .225]) * (.30 + .95 * L[..., None])); k = np.clip(hot * 1.9, 0, 1)[..., None]
        col = smoke * (1 - k) + ramp(np.clip(hot * 1.18 + .10 * L, 0, 1), NONG) * k; col = np.dstack([lap(col[..., i], A) for i in range(3)]); fr.append(np.dstack([col, np.clip(A * 1.1, 0, 1) * np.clip((1 - t) * 3., 0, 1)]))
    sheet(fr, 5, ra + '/no.webp', 88)

if __name__ == '__main__':
    ra = sys.argv[1]; os.makedirs(ra, exist_ok=True); k = sys.argv[2:] or ['hat', 'bui', 'no']
    for q in k: {'hat': hat, 'bui': bui, 'no': no}[q](ra)
