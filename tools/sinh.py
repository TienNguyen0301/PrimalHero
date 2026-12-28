#!/usr/bin/env python3
"""Chạy generator dữ liệu cho an toàn.

  python3 tools/sinh.py                 liệt kê generator, nguồn chuẩn, cái nào đang khoá
  python3 tools/sinh.py vu_khi          xem thử: chạy trên bản chép tạm, in file đổi và diff, không ghi gì
  python3 tools/sinh.py vu_khi --ghi    ghi vào game/data; từ chối toàn bộ nếu có file đổi ngoài phạm vi
  python3 tools/sinh.py thu_so -- <thư mục mount_*.json>     tham số sau -- chuyển cho generator
  python3 tools/sinh.py --khoi-phuc     trả lại bản cũ nếu lượt ghi trước bị tắt ngang

Generator luôn chạy trong thư mục tạm (bản chép tools/ và game/data/), nên lỗi giữa chừng không hỏng dữ liệu gốc.
Ghi nhiều file là được ăn cả hoặc trả lại cả: bản gốc ghi vào sổ tools/.sinh_dang_ghi trước khi thay file đầu tiên.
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
SO = os.path.join(GOC, "tools", ".sinh_dang_ghi")  # còn thư mục này là lượt ghi trước chưa xong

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


def xoa_tam(ds):
    for k in ds:
        if os.path.exists(os.path.join(GOC, k) + ".tmp"):
            os.remove(os.path.join(GOC, k) + ".tmp")


def khoi_phuc():
    """Trả lại bản gốc ghi trong sổ. ds.json chỉ có khi mọi bản gốc đã chép đủ, và chỉ trước đó thì chưa file nào bị thay."""
    if not os.path.isdir(SO):
        return
    so = os.path.join(SO, "ds.json")
    if os.path.exists(so):
        with open(so, encoding="utf-8") as h:
            ds = json.load(h)
        xoa_tam(ds)
        for i, k in enumerate(ds):
            goc, cu = os.path.join(GOC, k), os.path.join(SO, str(i))
            with open(cu, "rb") as a, open(goc, "rb") as b:
                if a.read() == b.read():
                    continue  # chưa bị thay
            shutil.copyfile(cu, goc + ".tmp")
            os.replace(goc + ".tmp", goc)
            print("Đã trả lại bản cũ: " + k)
    shutil.rmtree(SO)


def ghi_ca(ds, tam):
    """Thay các file trong ds bằng bản ở tam: được hết, hoặc giữ nguyên hết."""
    try:
        os.makedirs(SO)
        for i, k in enumerate(ds):
            shutil.copyfile(os.path.join(GOC, k), os.path.join(SO, str(i)))
        for k in ds:  # chép sẵn mọi bản mới cạnh bản thật, đĩa đầy thì hỏng ở đây, chưa đụng gì
            shutil.copyfile(os.path.join(tam, k), os.path.join(GOC, k) + ".tmp")
        so = os.path.join(SO, "ds.json")
        with open(so + ".moi", "w", encoding="utf-8") as h:
            json.dump(ds, h)
        os.replace(so + ".moi", so)
        for k in ds:
            os.replace(os.path.join(GOC, k) + ".tmp", os.path.join(GOC, k))
        os.remove(so)  # từ đây coi như đã ghi xong
        shutil.rmtree(SO)
    except BaseException as e:
        print("LỖI khi ghi: %s. Đang trả lại bản cũ." % e)
        xoa_tam(ds)
        try:
            khoi_phuc()
        except OSError as e2:
            print("Chưa trả lại được (%s). Sổ còn ở %s; chạy: python3 tools/sinh.py --khoi-phuc" % (e2, SO))
        return False
    for k in ds:
        print("Đã ghi " + k)
    return True


def chay(ten, ghi, them):
    q = BANG[ten]
    if ghi and "khoa" in q:
        print("TỪ CHỐI GHI: %s đang khoá. %s." % (ten, q["khoa"]))
        return 2
    if os.path.isdir(SO):
        if not ghi:
            print("Lượt ghi trước còn dở dang. Chạy: python3 tools/sinh.py --khoi-phuc")
            return 3
        khoi_phuc()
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
        ngoai = [k for k in doi if k not in q["ghi"] or k not in sau or k not in truoc]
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
        if not ghi_ca(doi, tam):
            return 1
    return 0


def main(a):
    them = []
    if "--" in a:
        i = a.index("--")
        a, them = a[:i], [os.path.abspath(x) for x in a[i + 1:]]
    if a == ["--khoi-phuc"]:
        khoi_phuc()
        print("Không còn lượt ghi dở dang.")
        return 0
    if os.path.isdir(SO) and "--ghi" not in a:
        print("Lượt ghi trước còn dở dang. Chạy: python3 tools/sinh.py --khoi-phuc")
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
