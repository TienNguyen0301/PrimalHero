#!/usr/bin/env python3
"""Test tools/sinh.py trên bản chép tạm của tools/ và game/data/: không đụng dữ liệu thật.  Chạy: python3 tools/test_sinh.py"""
import hashlib
import os
import shutil
import subprocess
import sys
import tempfile

GOC = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
dat = [0, 0]


def ok(c, t):
    dat[0] += 1
    dat[1] += 0 if c else 1
    print(("  DAT  " if c else "  HONG ") + t)


def bam(d):
    o = {}
    for goc, _, ten in os.walk(d):
        for f in ten:
            with open(os.path.join(goc, f), "rb") as h:
                o[os.path.relpath(os.path.join(goc, f), d)] = hashlib.sha256(h.read()).hexdigest()
    return o


def sua(p, a, b):
    with open(p, encoding="utf-8") as h:
        s = h.read()
    assert s.count(a) == 1, (p, a, s.count(a))
    with open(p, "w", encoding="utf-8") as h:
        h.write(s.replace(a, b))


def thu(ten, *tuy, chen=""):
    """Chép ra chỗ mới, chèn thêm mã vào cuối generator nếu cần, chạy sinh.py. Trả (mã thoát, chữ, file data đã đổi)."""
    with tempfile.TemporaryDirectory(prefix="tsinh_") as d:
        shutil.copytree(os.path.join(GOC, "tools"), os.path.join(d, "tools"), ignore=shutil.ignore_patterns("__pycache__"))
        shutil.copytree(os.path.join(GOC, "game", "data"), os.path.join(d, "game", "data"))
        if chen:
            with open(os.path.join(d, "tools", ten + ".py"), "a", encoding="utf-8") as h:
                h.write(chen)
        data = os.path.join(d, "game", "data")
        truoc = bam(data)
        r = subprocess.run([sys.executable, os.path.join(d, "tools", "sinh.py"), ten] + list(tuy), capture_output=True, text=True)
        sau = bam(data)
        return r.returncode, r.stdout + r.stderr, sorted(k for k in set(truoc) | set(sau) if truoc.get(k) != sau.get(k))


THEM_PHAM_VI = "\nopen(os.path.join(os.path.dirname(P), 'gear.json'), 'a').write(' ')\n"
DOI_TRONG = "\nopen(P, 'a').write('\\n')\n"
HONG_GIUA = "\nopen(P, 'w').write('{\"dang do')\nraise RuntimeError('hỏng giữa chừng')\n"
JSON_HONG = "\nopen(P, 'w').write('{\"dang do')\n"

that = bam(os.path.join(GOC, "game", "data"))
for ten in ("vu_khi", "trang_bi"):
    m, chu, doi = thu(ten)
    ok(m == 0 and "Không file nào đổi" in chu and doi == [], "%s: xem thử khớp JSON đang có" % ten)
    m, chu, doi = thu(ten, "--ghi")
    ok(m == 0 and doi == [], "%s --ghi khi đã khớp: không đổi gì" % ten)
m, chu, doi = thu("vu_khi", chen=DOI_TRONG)
ok(m == 0 and "weapons.json" in chu and doi == [], "xem thử có thay đổi: in ra file, không ghi vào data")
m, chu, doi = thu("vu_khi", "--ghi", chen=DOI_TRONG)
ok(m == 0 and doi == ["weapons.json"], "--ghi: chỉ ghi đúng file được phép %s" % doi)
m, chu, doi = thu("vu_khi", "--ghi", chen=DOI_TRONG + THEM_PHAM_VI)
ok(m == 2 and "TỪ CHỐI GHI TOÀN BỘ" in chu and doi == [], "đổi ngoài phạm vi: từ chối cả file trong phạm vi")
m, chu, doi = thu("vu_khi", "--ghi", chen="\nopen(os.path.join(os.path.dirname(P), 'la.json'), 'w').write('{}')\n")
ok(m == 2 and doi == [], "sinh thêm file lạ: từ chối")
m, chu, doi = thu("vu_khi", "--ghi", chen="\nos.remove(P)\n")
ok(m == 2 and doi == [], "generator xoá file: từ chối, dữ liệu còn nguyên")
m, chu, doi = thu("vu_khi", "--ghi", chen=HONG_GIUA)
ok(m == 1 and doi == [], "generator lỗi giữa chừng: dữ liệu còn nguyên")
m, chu, doi = thu("vu_khi", "--ghi", chen=JSON_HONG)
ok(m == 1 and doi == [], "generator ghi JSON cụt mà vẫn báo xong: không ghi")
for ten in ("vung_moi", "bo_tri_cu_thu", "thu_so"):
    m, chu, doi = thu(ten, "--ghi")
    ok(m == 2 and "đang khoá" in chu and doi == [], "%s đang khoá: từ chối ghi" % ten)
m, chu, doi = thu("vung_moi")
ok(m == 0 and "enemies.json" in chu and doi == [], "vung_moi xem thử: thấy chỗ lệch, không ghi")
for p in ("vung_moi.py", "bo_tri_cu_thu.py", os.path.join("v3", "thu_so.py")):
    with tempfile.TemporaryDirectory() as d:
        r = subprocess.run([sys.executable, os.path.join(GOC, "tools", p), d, os.path.join(d, "o.json")], capture_output=True, text=True, env={k: v for k, v in os.environ.items() if k != "SINH_THU"})
        ok(r.returncode != 0 and "Đang khoá" in r.stderr and os.listdir(d) == [], "chạy thẳng %s: bị khoá" % p)
ok(bam(os.path.join(GOC, "game", "data")) == that, "game/data thật không đổi sau cả bộ test")
print("SINH: %d test, %d hỏng" % tuple(dat))
sys.exit(1 if dat[1] else 0)
