"""Mắt của 18 thú cưỡi mới. Hình mặt trước và hình ngang đều vẽ mắt ở hai chỗ khác nhau trên đầu, phủ thẳng lên model thì mỗi bên có hai mắt.
Ở đây: xoá mắt trong cả hai hình rồi dán lại đúng một mắt (lấy từ hình ngang) vào giữa hai chỗ đó, quay chéo ra trước.
EYE: [mắt trái, mắt phải, cao] ở hình trước; [ngang, cao] ở hình RIGHT và LEFT (theo khung sát con thú); cỡ mắt."""
import numpy as np
EYE = {}
for n, f, r, l, k in [
    ("goat", (.375, .63, .36), (.277, .493), (.733, .507), 1.0), ("leafbird", (.375, .625, .195), (.323, .243), (.70, .243), 1.0), ("hyena", (.39, .61, .355), (.277, .483), (.733, .467), 1.0),
    ("skullbird", (.36, .64, .25), (.423, .317), (.60, .31), 1.0), ("icebear", (.365, .635, .37), (.293, .523), (.693, .527), 1.0), ("axolotl", (.35, .64, .375), (.20, .483), (.807, .483), 1.3),
    ("antelope", (.38, .63, .30), (.267, .45), (.743, .433), .95), ("zebra", (.36, .645, .29), (.277, .363), (.723, .35), .95), ("emberfox", (.365, .64, .305), (.273, .40), (.727, .393), 1.1),
    ("phoenix", (.36, .635, .26), (.283, .333), (.707, .34), 1.0), ("lavabuffalo", (.39, .61, .375), (.277, .523), (.733, .543), 1.0), ("ankylo", (.345, .64, .565), (.223, .76), (.80, .757), 1.2),
    ("nghe", (.365, .635, .28), (.243, .387), (.733, .39), 1.0), ("jaguar", (.345, .665, .23), (.223, .30), (.79, .30), 1.0), ("peacock", (.405, .58, .245), (.257, .32), (.74, .30), .95),
    ("mammoth", (.375, .64, .32), (.50, .457), (.563, .457), 1.1), ("deer", (.43, .61, .365), (.297, .537), (.723, .533), .95), ("tricera", (.375, .635, .47), (.333, .643), (.673, .65), 1.05)]:
    EYE["mt_" + n] = dict(f=f, r=(r[0] * .5, r[1] * .7), l=(.5 + l[0] * .5, l[1] * .7), k=k)
RX, RZ = .040, .055  # nửa cỡ miếng mắt ở hình ngang, theo bề dài và chiều cao con thú


def wipe(im, u, v, rx, ry):  # xoá một mắt, lấp bằng lông da quanh đó
    import cv2  # chỉ bước đẽo cần, Blender không có
    h, w = im.shape[:2]; m = np.zeros((h, w), np.uint8); cv2.ellipse(m, (int(u * w), int((v - ry * .12) * h)), (int(rx * w), int(ry * h)), 0, 0, 360, 255, -1); return cv2.inpaint(np.ascontiguousarray(im.astype(np.uint8)), m, 5, cv2.INPAINT_TELEA)


def clean(name, Z, dim):
    if name not in EYE: return Z
    q = EYE[name]; nx, ny, nz = dim; k = q["k"]; Z["mat_xp"] = Z["xp"]; Z["mat_xn"] = Z["xn"]; fx = RX * k * ny / nx  # cùng cỡ thật ở hình trước
    Z["front"] = wipe(wipe(Z["front"], q["f"][0], q["f"][2], fx * 1.05, RZ * k * 1.1), q["f"][1], q["f"][2], fx * 1.05, RZ * k * 1.1)
    Z["xp"] = wipe(Z["xp"], *q["r"], RX * k * 1.05, RZ * k * 1.1); Z["xn"] = wipe(Z["xn"], *q["l"], RX * k * 1.05, RZ * k * 1.1); return Z


def put(name, Z, col, P, Nn, dim, occ, samp):  # dán mắt
    if name not in EYE: return col
    q = EYE[name]; nx, ny, nz = dim; k = q["k"]
    for s, side, uf, (us, vs) in ((1, "xp", q["f"][1], q["r"]), (-1, "xn", q["f"][0], q["l"])):
        yb = (us if s > 0 else 1 - us) * ny; zf = (1 - q["f"][2]) * nz; zb = (1 - vs) * nz; xf = uf * nx; cl = lambda a, n: int(np.clip(a, 0, n - 1))
        c = np.flatnonzero(occ[cl(zf, nz), :, cl(xf, nx)]); ya = c[0] if len(c) else yb
        c = np.flatnonzero(occ[cl(zb, nz), cl(yb, ny), :]); xb = (c[-1] if s > 0 else c[0]) if len(c) else xf
        A = np.array([xf, ya, (zf + zb) / 2]); B = np.array([xb, yb, (zf + zb) / 2]); M = (A + B) / 2; g = np.degrees(np.arctan2(B[1] - A[1], s * (B[0] - A[0])))  # góc của má: 0 là phẳng mặt trước, 90 là phẳng mặt bên
        g = np.radians(np.clip(g if np.hypot(*(B - A)[:2]) > 3 else 55, 38, 68)); t = np.array([s * np.cos(g), np.sin(g), 0]); d = np.array([s * np.sin(g), -np.cos(g), 0])
        R = P - M; a = R @ t; b = R[:, 2]; n = R @ d; ax, bz = RX * k * ny, RZ * k * nz; e = np.sqrt((a / ax) ** 2 + (b / bz) ** 2); w = np.clip((1 - e) / .28, 0, 1); w = w * w * (3 - 2 * w); w *= np.clip((Nn @ d - .05) / .25, 0, 1) * (np.abs(n) < max(9.0, .10 * ny))
        y = (yb + a) / ny; u = y if s > 0 else 1 - y; c = samp(Z["mat_" + side], u, 1 - (zb + b) / nz); col = col * (1 - w[:, None]) + c * w[:, None]; print("MAT", name, side, "goc %d" % np.degrees(g), "A", A.round(), "B", B.round(), "diem", int((w > .5).sum()))
    return col
