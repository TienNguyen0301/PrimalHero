"""Ảnh nền cho bộ hạt mịn (combat): anh_min.py <thư mục ra>. Tất cả là KÊNH DỮ LIỆU, màu do shader tô, không có màu sẵn.
min_nhieu.png 256 lặp kín: R khói mịn nhiều tầng, G sợi (ridge), B tế bào mềm, A khói tần thấp
min_khoi.png  512, lưới 2x2 bốn cụm khói mềm: R độ dày, G ánh sáng từ trên trái, B thứ tự tan (mép tan trước)
min_nut.png   512 vết nứt đất: R khoảng cách tới khe (1 giữa khe), G quầng mềm quanh khe, B nhiễu làm nguội"""
import sys, numpy as np
from PIL import Image
from scipy import ndimage as nd
D = sys.argv[1]; rg = np.random.default_rng(7); b8 = lambda x: (np.clip(x, 0, 1) * 255 + .5).astype(np.uint8); ss = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
def pho(n, mu, lo=1, hi=999):  # nhiễu lặp kín bằng phổ: biên độ 1/f^mu trong dải tần
    f = np.hypot(*np.meshgrid(np.fft.fftfreq(n) * n, np.fft.fftfreq(n) * n)); a = np.where((f >= lo) & (f <= hi), np.maximum(f, 1) ** -mu, 0); z = np.fft.ifft2(a * np.exp(2j * np.pi * rg.random((n, n)))).real; z /= z.std(); return z
chuan = lambda z: np.clip(z / 4.4 + .5, 0, 1)
N = 256; soi = np.abs(pho(N, 1.5, 2, 60)); soi = np.exp(-soi * 3.2) * .65 + np.exp(-np.abs(pho(N, 1.3, 5, 90)) * 3.2) * .35
pt = rg.random((70, 2)) * N; gy, gx = np.mgrid[0:N, 0:N]; d = np.min([np.hypot((gx - x + N / 2) % N - N / 2, (gy - y + N / 2) % N - N / 2) for y, x in pt], 0); te = np.clip(1 - d / 26, 0, 1)
Image.fromarray(b8(np.dstack([chuan(pho(N, 1.55, 2, 80)), soi, te, chuan(pho(N, 2.0, 1, 10))]))).save(D + '/min_nhieu.png')
M = 256; K = np.zeros((M * 2, M * 2, 3)); yy, xx = np.mgrid[-1:1:M * 1j, -1:1:M * 1j]
for i in range(4):
    a, b, c, e = pho(M, 1.9, 1, 8), pho(M, 1.9, 1, 8), pho(M, 1.5, 3, 30), pho(M, 1.15, 12, 110); X = xx + a * .085 + c * .022; Y = yy + b * .085 + nd.shift(c, 9, mode='wrap') * .022; den = np.zeros((M, M))
    for _ in range(15): r = rg.uniform(.16, .36); t, q = rg.uniform(0, 6.28), rg.uniform(0, .44); den += np.exp(-(((X - np.cos(t) * q) ** 2 + (Y - np.sin(t) * q) ** 2) / r ** 2) * 2.2) * rg.uniform(.3, .6)
    den *= (.78 + .20 * c + .10 * e); bao = ss(.98, .42, np.hypot(xx, yy)); al = (1 - np.exp(-np.clip(den, 0, 9) * 1.15)) * bao  # Beer-Lambert: mép mỏng dần thật, không phải nhoè đều
    h = nd.gaussian_filter(np.clip(den, 0, 3), 5) + .25 * nd.gaussian_filter(np.clip(den, 0, 3), 1.6); gyy, gxx = np.gradient(h); sang = np.clip(.52 + (gxx * .62 + gyy * .78) * 6, 0, 1); tan = np.clip(.55 * (1 - np.hypot(xx, yy)) + .18 * c + .10 * e + .32, 0, 1)
    K[i // 2 * M:(i // 2 + 1) * M, i % 2 * M:(i % 2 + 1) * M] = np.dstack([al, nd.gaussian_filter(sang, .8), tan])
Image.fromarray(b8(K)).save(D + '/min_khoi.png')
Q = 512; S = Q * 2; yy, xx = np.mgrid[-1:1:S * 1j, -1:1:S * 1j]; w1, w2 = pho(S, 1.7, 2, 60) * .016, pho(S, 1.7, 2, 60) * .016; from PIL import ImageDraw
im = Image.new('L', (S, S)); dr = ImageDraw.Draw(im)
def re(x, y, g, dai, day, cap):  # một nhánh nứt đi dần ra, gãy khúc, tách nhánh, nhỏ lại
    n = max(3, int(dai / .045))
    for j in range(n):
        g2 = g + rg.normal(0, .33); b = dai / n * rg.uniform(.7, 1.3); x2, y2 = x + np.cos(g2) * b, y + np.sin(g2) * b; w = day * (1 - j / n) ** .8; p = lambda u, v: ((u + 1) * S / 2, (v + 1) * S / 2); dr.line([p(x, y), p(x2, y2)], fill=255, width=max(1, int(w * S / 2))); q = p(x2, y2); k = w * S / 4; dr.ellipse([q[0] - k, q[1] - k, q[0] + k, q[1] + k], fill=255)
        if cap and rg.random() < .30: re(x2, y2, g2 + rg.choice([-1, 1]) * rg.uniform(.5, 1.1), dai * (1 - j / n) * rg.uniform(.35, .6), w * .6, cap - 1)
        x, y = x2, y2
for i in range(9): g = 6.283 * (i + rg.uniform(-.3, .3)) / 9; re(np.cos(g) * .05, np.sin(g) * .05, g, rg.choice([.86, .6, .74]) * rg.uniform(.85, 1.), rg.uniform(.022, .036), 2)
m = np.asarray(im, np.float32) / 255; m = nd.map_coordinates(m, [np.clip((yy + w1 + 1) * S / 2, 0, S - 1), np.clip((xx + w2 + 1) * S / 2, 0, S - 1)], order=1); dt = nd.distance_transform_edt(m > .5); ngoai = nd.distance_transform_edt(m <= .5)
R = np.clip(.5 + dt / 10 - ngoai / 5, 0, 1); G = np.exp(-ngoai / 30) * .55 + np.exp(-ngoai / 8) * .45; B = chuan(pho(S, 1.5, 3, 80)); v = ss(1., .90, np.hypot(xx, yy)); z = np.dstack([R * v, G * v, B]); Image.fromarray(b8(z.reshape(Q, 2, Q, 2, 3).mean((1, 3)))).save(D + '/min_nut.png')
