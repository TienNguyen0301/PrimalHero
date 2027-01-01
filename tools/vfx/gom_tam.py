"""Gom khung PNG thành một tấm ảnh chuỗi: gom_tam.py <thư mục khung> <ra.webp> [cột=5] [cỡ=112] [số khung=25] [nen=1 để xuất thêm .png xem trên nền đất]
Màu ở chỗ trong suốt lấy theo lân cận để mép không viền đen."""
import sys, glob, numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter
fs = sorted(glob.glob(sys.argv[1] + '/k_*.png')); ra = sys.argv[2]; cot = int(sys.argv[3]) if len(sys.argv) > 3 else 5; co = int(sys.argv[4]) if len(sys.argv) > 4 else 112; n = int(sys.argv[5]) if len(sys.argv) > 5 else 25
x = np.linspace(0, 1, n) * (len(fs) - 1); hang = -(-n // cot); T = np.zeros((hang * co, cot * co, 4), np.float32)
for i, f in enumerate(x):
    im = np.asarray(Image.open(fs[int(round(f))]).convert('RGBA').resize((co, co), Image.LANCZOS), np.float32) / 255; A = im[..., 3]; b = gaussian_filter(A, 5) + 1e-4; k = np.clip(A * 6, 0, 1)
    c = np.dstack([im[..., j] * k + gaussian_filter(im[..., j] * A, 5) / b * (1 - k) for j in range(3)]); v = np.clip(np.minimum.reduce(np.meshgrid(*[np.minimum(np.arange(co), co - 1 - np.arange(co))] * 2)) / 6., 0, 1)
    T[i // cot * co:(i // cot + 1) * co, i % cot * co:(i % cot + 1) * co] = np.dstack([c, A * v])
T = np.clip(T, 0, 1); Image.fromarray((T * 255 + .5).astype(np.uint8)).save(ra, quality=88, method=6, exact=True); bg = np.array([.61, .42, .28]); a = T[..., 3:]
Image.fromarray(((T[..., :3] * a + bg * (1 - a)) * 255).astype(np.uint8)).save(ra.rsplit('.', 1)[0] + '_xem.png'); print(ra, T.shape)
