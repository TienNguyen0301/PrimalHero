"""Ghép khung EXR trên nền đất để duyệt: xem_exr.py <ra.png> <thư mục>... """
import os; os.environ['OPENCV_IO_ENABLE_OPENEXR'] = '1'
import sys, glob, cv2, numpy as np
H = []
for t in sys.argv[2:]:
    r = []
    for f in sorted(glob.glob(t + '/k_*.exr')):
        im = cv2.imread(f, cv2.IMREAD_UNCHANGED).astype(np.float32); a = np.clip(im[..., 3:], 0, 1); c = im[..., :3]
        nen = np.full(c.shape, 1, np.float32) * (np.array([72, 107, 156]) / 255.) ** 2.2
        o = c + nen * (1 - a); o = o / (1 + np.maximum(o - .8, 0)); r.append(np.clip(o, 0, 1) ** (1 / 2.2) * 255)
    H.append(np.hstack(r))
w = max(h.shape[1] for h in H); cv2.imwrite(sys.argv[1], np.vstack([np.pad(h, ((0, 0), (0, w - h.shape[1]), (0, 0))) for h in H]).astype(np.uint8))
