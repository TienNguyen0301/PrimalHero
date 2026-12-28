#!/usr/bin/env python3
"""Chạy generator dữ liệu cho an toàn.

  python3 tools/sinh.py                 liệt kê generator, nguồn chuẩn, cái nào đang khoá
  python3 tools/sinh.py vu_khi          xem thử: chạy trên bản chép tạm, in file đổi và diff, không ghi gì
  python3 tools/sinh.py vu_khi --ghi    ghi vào game/data; từ chối toàn bộ nếu có file đổi ngoài phạm vi
  python3 tools/sinh.py thu_so -- <thư mục mount_*.json>     tham số sau -- chuyển cho generator

Generator luôn chạy trong thư mục tạm (bản chép tools/ và game/data/), nên lỗi giữa chừng không hỏng dữ liệu gốc.
"""
import difflib
import hashlib
import json
import os
import shutil
import subprocess
import sys
import tempfile

GOC = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# ghi: file được phép đổi. khoa: lý do không được ghi (JSON đang có là nguồn chuẩn).
BANG = {
    "vu_khi": {"script": "tools/vu_khi.py", "ghi": ["game/data/weapons.json"]},
    "trang_bi": {"script": "tools/trang_bi.py", "ghi": ["game/data/gear.json"]},
    "vung_moi": {
        "script": "tools/vung_moi.py",
        "ghi": ["game/data/" + n + ".json" for n in ("buildings", "enemies", "map", "nights", "turtle", "unlocks")],
        "khoa": "JSON đang có là nguồn chuẩn; script lệch (enemies.json, nights.json, turtle.json)",
    },
    "bo_tri_cu_thu": {
        "script": "tools/bo_tri_cu_thu.py",
        "ghi": ["game/data/beasts.json"],
        "khoa": "JSON đang có là nguồn chuẩn; đầu vào concepts/cu_thu_3d cho hình học khác",
        "tham_so": lambda tam: [os.path.join(GOC, "concepts", "cu_thu_3d"), os.path.join(tam, "game", "data", "beasts.json")],
    },
    "thu_so": {
        "script": "tools/v3/thu_so.py",
        "ghi": ["game/data/mounts.json"],
        "khoa": "JSON đang có là nguồn chuẩn; đầu vào mount_*.json nằm ngoài repo, chưa xác minh đủ",
    },
}


def bam(goc):
    """{đường dẫn tương đối: sha256} của mọi file dưới goc, bỏ cache python."""
    o = {}
    for d, con, ten in os.walk(goc):
        con[:] = [c for c in con if c != "__pycache__"]
        for f in ten:
            p = os.path.join(d, f)
            with open(p, "rb") as h:
                o[os.path.relpath(p, goc).replace(os.sep, "/")] = hashlib.sha256(h.read()).hexdigest()
    return o


def dong(p):
    if not os.path.exists(p):
        return []
    with open(p, encoding="utf-8", errors="replace") as h:
        s = h.read()
    if p.endswith(".json"):  # so theo nội dung: bỏ khác biệt chỉ do cách xuống dòng, thụt lề
        try:
            s = json.dumps(json.loads(s), ensure_ascii=False, indent=1)
        except ValueError:
            pass
    return s.splitlines()


def chep(tam):
    shutil.copytree(os.path.join(GOC, "tools"), os.path.join(tam, "tools"), ignore=shutil.ignore_patterns("__pycache__"))
    shutil.copytree(os.path.join(GOC, "game", "data"), os.path.join(tam, "game", "data"))


def chay(ten, ghi, them):
    q = BANG[ten]
    if ghi and "khoa" in q:
        print("TỪ CHỐI GHI: %s đang khoá. %s." % (ten, q["khoa"]))
        return 2
    with tempfile.TemporaryDirectory(prefix="sinh_") as tam:
        chep(tam)
        truoc = bam(tam)
        that = bam(os.path.join(GOC, "game", "data"))
        ts = them or (q["tham_so"](tam) if "tham_so" in q else [])
        env = dict(os.environ, SINH_THU=tam, PYTHONDONTWRITEBYTECODE="1")
        r = subprocess.run([sys.executable, os.path.join(tam, q["script"])] + ts, cwd=tam, env=env, capture_output=True, text=True)
        sys.stdout.write(r.stdout)
        if bam(os.path.join(GOC, "game", "data")) != that:
            print("LỖI: game/data thật đã đổi trong lúc chạy thử. Kiểm tra lại bằng tay.")
            return 3
        if r.returncode != 0:
            print(r.stderr[-2000:])
            print("Generator lỗi (mã %d). Không ghi gì." % r.returncode)
            return 1
        sau = bam(tam)
        doi = sorted(k for k in set(truoc) | set(sau) if truoc.get(k) != sau.get(k))
        if not doi:
            print("Không file nào đổi.")
            return 0
        ngoai = [k for k in doi if k not in q["ghi"] or k not in sau]
        for k in doi:
            a, b = dong(os.path.join(GOC, k)), dong(os.path.join(tam, k))
            d = list(difflib.unified_diff(a, b, "a/" + k, "b/" + k, lineterm="", n=1))
            print("== %s%s%s" % (k, "  (NGOÀI PHẠM VI)" if k in ngoai else "", "" if d else "  (chỉ khác cách trình bày)"))
            print("\n".join(d[:200]))
            if len(d) > 200:
                print("... còn %d dòng diff" % (len(d) - 200))
        if ngoai:
            print("TỪ CHỐI GHI TOÀN BỘ: %s đổi ngoài phạm vi: %s" % (ten, ", ".join(ngoai)))
            return 2
        if not ghi:
            print("Xem thử xong, chưa ghi gì. Thêm --ghi để ghi %d file." % len(doi) if "khoa" not in q else "Xem thử xong. %s đang khoá, không ghi được." % ten)
            return 0
        try:
            for k in doi:  # hỏng file nào thì dừng trước khi đụng bản thật
                if k.endswith(".json"):
                    with open(os.path.join(tam, k), encoding="utf-8") as h:
                        json.load(h)
        except ValueError as e:
            print("Generator ghi JSON hỏng (%s). Không ghi gì." % e)
            return 1
        for k in doi:
            dich = os.path.join(GOC, k)
            shutil.copyfile(os.path.join(tam, k), dich + ".tmp")
            os.replace(dich + ".tmp", dich)
            print("Đã ghi " + k)
    return 0


def main(a):
    them = []
    if "--" in a:
        i = a.index("--")
        a, them = a[:i], [os.path.abspath(x) for x in a[i + 1:]]
    ghi = "--ghi" in a
    ten = [x for x in a if x != "--ghi"]
    if len(ten) != 1 or ten[0] not in BANG:
        print(__doc__)
        for k, q in BANG.items():
            print("  %-14s %s" % (k, "KHOÁ: " + q["khoa"] if "khoa" in q else "nguồn chuẩn là script, ghi " + ", ".join(q["ghi"])))
        return 0 if not ten else 2
    return chay(ten[0], ghi, them)


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
