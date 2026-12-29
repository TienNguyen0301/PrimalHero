#!/usr/bin/env python3
"""tong_hop.py <thư mục log> <tiền tố>: gộp các đoạn log của bot_b4 thành bảng Markdown so sánh bốn kiểu."""
import glob, json, os, re, sys

TEN = {"A": "thám hiểm", "B": "thợ săn", "C": "xây dựng", "D": "thuần thú"}
MOC = [13, 25, 40, 45, 55]


def doc(thu_muc, tien_to):
    luot = {}
    for p in glob.glob(os.path.join(thu_muc, tien_to + "*.log")):
        m = re.match(re.escape(tien_to) + r"([ABCD])(\d+)-d(\d+)\.log$", os.path.basename(p))
        if not m:
            continue
        k, sd, tu = m[1], int(m[2]), int(m[3])
        luot.setdefault((k, sd), []).append((tu, p))
    ra = {}
    for key, ds in luot.items():
        ngay, tong, loi = {}, None, ""
        for tu, p in sorted(ds):
            het = False
            for dong in open(p, encoding="utf-8", errors="replace"):
                if dong.startswith("NGAY "):
                    d = json.loads(dong[5:])
                    ngay[int(d["ngay"])] = d
                elif dong.startswith("TONG "):
                    tong = json.loads(dong[5:])
                    het = True
                elif "SCRIPT ERROR" in dong and not loi:
                    loi = "SCRIPT ERROR (đoạn %d)" % tu
            if not het and not loi:
                loi = "đoạn %d chưa xong" % tu
        ra[key] = {"ngay": ngay, "tong": tong, "loi": loi}
    return ra


def so(x):
    return "-" if x is None else str(int(round(x)))


def tb(ds):
    ds = [x for x in ds if x is not None]
    return sum(ds) / len(ds) if ds else None


def lien(ng):  # số ngày liền nhau dài nhất có thua đêm, kể cả đêm khác nhau
    dai = cur = 0
    for n in sorted(ng):
        cur = cur + 1 if ng[n]["thua"] else 0
        dai = max(dai, cur)
    return dai


def bang(dau, hang):
    print("| " + " | ".join(dau) + " |")
    print("|" + "---|" * len(dau))
    for h in hang:
        print("| " + " | ".join(h) + " |")
    print()


def main():
    R = doc(sys.argv[1], sys.argv[2])
    if not R:
        print("Không có log nào khớp.")
        return 1
    kieu = sorted({k for k, _ in R})

    def moc(r, n, f):
        d = r["ngay"].get(n)
        return None if d is None else d[f]

    print("### Từng lượt\n")
    hang = []
    for (k, sd), r in sorted(R.items()):
        t, ng = r["tong"] or {}, r["ngay"]
        cuoi = max(ng) if ng else 0
        kq = r["loi"] or (t.get("vi_sao", "-") if not t.get("dat") else "tới ngày %d" % cuoi)
        hang.append([k, str(sd), str(cuoi), so(sum(d["thua"] for d in ng.values())), so(t.get("chuoi_thua_dai_nhat")), so(lien(ng)),
                     so(sum(d["tre"] for d in ng.values())), so(t.get("guc")),
                     so(sum(d["giay"] for d in ng.values()) / 60), so(sum(d["may"] for d in ng.values()) / 60), kq])
    bang(["Kiểu", "Seed", "Ngày cuối", "Đêm thua", "Thua liền tại một đêm", "Ngày thua liền nhau", "Trễ", "Gục", "Phút game", "Phút máy", "Kết quả"], hang)

    for f, ten in [("go", "Gỗ"), ("da", "Đá"), ("so", "Vỏ Sò"), ("loi", "Lõi Thú"), ("do", "Tổng cấp trang bị"), ("vk_bac", "Bậc vũ khí cao nhất"), ("thu", "Số thú"), ("luc", "Lực chiến")]:
        print("### %s cuối ngày (trung bình các seed có tới mốc)\n" % ten)
        bang(["Kiểu"] + ["Ngày %d" % n for n in MOC],
             [["%s %s" % (k, TEN[k])] + [so(tb([moc(r, n, f) for (kk, _), r in R.items() if kk == k])) for n in MOC] for k in kieu])

    print("### Loại mục tiêu đã chọn (tổng mọi seed) và tỉ lệ xong\n")
    loai = sorted({d["loai"] for r in R.values() for d in r["ngay"].values() if d["loai"]})
    hang = []
    for k in kieu:
        ds = [d for (kk, _), r in R.items() if kk == k for d in r["ngay"].values()]
        o = ["%s %s" % (k, TEN[k])]
        for l in loai:
            chon = [d for d in ds if d["loai"] == l]
            o.append("%d (xong %d)" % (len(chon), sum(1 for d in chon if d["xong"])))
        hang.append(o)
    bang(["Kiểu"] + loai, hang)
    return 0


if __name__ == "__main__":
    sys.exit(main())
