"""Chiếu lưới khói (lua_mong.py kịch bản khoi) thành khung .npy: kênh 0 độ đục, kênh 1 sáng (nắng từ trên trái, tự đổ bóng). chieu_khoi.py <lưới> <ra> <khung đầu> <số khung> <ô px>"""
import sys, os, numpy as np; from scipy.ndimage import zoom, map_coordinates, gaussian_filter
g, ra, f0, n, o = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4]), int(sys.argv[5]); os.makedirs(ra, exist_ok=True); S = o * 2
yy, xx = np.mgrid[0:S, 0:S].astype(np.float32); v = (S * .97 - yy) / (S * .94); x = (xx - S / 2) / S
for i in range(n):
    G = np.load('%s/g_%03d.npz' % (g, f0 + i))['f'].astype(np.float32); G = np.clip(zoom(G, (2, 1, 2), order=3), 0, 3); h, d, w = G.shape
    # bóng: mật độ dồn từ phía nắng (trên, trái, trước) theo từng bước chéo
    sh = np.zeros_like(G); cur = np.zeros((d, w), np.float32)
    for z in range(h - 1, -1, -1): cur = np.roll(cur, 1, 1); cur[:, 0] = 0; sh[z] = cur; cur = cur * .965 + G[z]
    T = np.exp(-np.cumsum(G, 1) * .22); a = (G * T).sum(1); L = (G * T * np.exp(-sh * .16)).sum(1) / np.maximum(a, 1e-4); al = 1 - np.exp(-G.sum(1) * .20)
    Y = np.clip(v, 0, 1) * h; Y = np.where((v < 0) | (v > 1), -9, Y); X = w / 2 + x * h * 1.02
    np.save('%s/k_%03d.npy' % (ra, i), np.dstack([map_coordinates(q, [Y, X], order=1, mode='constant') for q in (al, L * al)]).astype(np.float32))
print('XONG_CHIEU_KHOI', n, h, w)
