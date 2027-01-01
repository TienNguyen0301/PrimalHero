"""Chiếu lưới lửa thành khung tách kênh .npy cho to_mau.py: chieu_lua.py <thư mục lưới> <ra> <khung đầu> <số khung> <ô px> [xem]
Kênh 0 = độ dày lửa (thân), kênh 1 = lớp vỏ cháy (mép tấm lửa, cho thấy các nếp gập), kênh 2 = độ cao tương đối."""
import sys, os, numpy as np; from scipy.ndimage import zoom, map_coordinates
g, ra, f0, n, o = sys.argv[1], sys.argv[2], int(sys.argv[3]), int(sys.argv[4]), int(sys.argv[5]); os.makedirs(ra, exist_ok=True); S = o * 2; GIAN = float(sys.argv[6]) if len(sys.argv) > 6 else 1.25
for i in range(n):
    G = np.load('%s/g_%03d.npz' % (g, f0 + i))['f'].astype(np.float32); G = np.clip(zoom(G, (2, 1, 2), order=3), 0, 2)
    than = G.sum(1) / G.shape[1]; vo = (np.clip(G / .10, 0, 1) * np.exp(-(G / .42) ** 2)).sum(1) / G.shape[1]
    h, w = than.shape; yy, xx = np.mgrid[0:S, 0:S].astype(np.float32); v = (S * .93 - yy) / (S * .80); x = (xx - S / 2) / S   # v: 0 chân lửa, 1 đỉnh ô
    # kéo nhọn như hoạ sĩ: càng cao càng giãn đứng và thu ngang, chân lửa bo cong theo đống củi
    bo = .55 * x ** 2; vg = np.clip(v - bo, 0, 1); cao = vg ** 1.18 / GIAN; rong = (1 + .75 * vg ** 1.3); im = []
    Y = np.where(v - bo < 0, -9, cao * h); X = w / 2 + x * rong * h * (1 / .80) / 1.02
    for c in (than, vo): im.append(np.clip(map_coordinates(c, [Y, X], order=3, mode='constant', cval=0.), 0, None))
    np.save('%s/k_%03d.npy' % (ra, i), np.dstack(im).astype(np.float32))
print('XONG_CHIEU', n)
