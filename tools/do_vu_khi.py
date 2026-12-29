#!/usr/bin/env python3
"""Đo cân bằng 6 vũ khí (B3.1). Chỉ đọc dữ liệu game và chạy bộ đo, không sửa gì trong game.
  tools/do_vu_khi.py san      sân đo: game/tests/do_vu_khi.gd  -> <OUT>/san.jsonl
  tools/do_vu_khi.py dem      đêm đo: game/tests/do_vu_khi_dem.gd -> <OUT>/dem.jsonl
  tools/do_vu_khi.py ba       mang ba món một lúc, bậc 5 -> <OUT>/ba_mon.jsonl
  tools/do_vu_khi.py bang     dựng bảng markdown từ số thô -> <OUT>/bang.md
  tools/do_vu_khi.py gia      giá nâng và tiến hoá, tính từ weapons.json -> <OUT>/gia.json
Chạy trên bản chép ở ổ SSD cho nhanh. Biến môi trường: GODOT, OUT, JOBS, SEEDS (mặc định 1,2,3)."""
import concurrent.futures as cf, json, os, statistics as st, subprocess, sys, tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
GAME = os.path.join(ROOT, "game")
GODOT = os.environ.get("GODOT", os.path.expanduser("~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64"))
OUT = os.environ.get("OUT", os.path.join(ROOT, "docs", "do_can_bang", "b3"))
JOBS = int(os.environ.get("JOBS", "4"))
SEEDS = os.environ.get("SEEDS", "1,2,3")
VK = ["sling", "spear", "bow", "rang", "blow", "xbow"]          # thứ tự mở
MO = {"sling": 1, "spear": 2, "bow": 6, "rang": 9, "blow": 14, "xbow": 26}  # sáng sớm nhất có được theo mốc
NGAY = [1, 2, 5, 6, 9, 13, 14, 20, 25, 26, 34, 40, 45]          # 10 mốc yêu cầu + 3 đêm trùm 5, 13, 25


def weapons():
    with open(os.path.join(GAME, "data", "weapons.json"), encoding="utf-8") as f:
        return json.load(f)


def godot(scene, args, timeout):
    with tempfile.TemporaryDirectory() as home:
        p = subprocess.run([GODOT, "--headless", "--fixed-fps", "60", "--path", GAME, "res://tests/" + scene, "--", *args],
                           capture_output=True, text=True, timeout=timeout, env={**os.environ, "XDG_DATA_HOME": home})
    text = p.stdout + p.stderr
    if "SCRIPT ERROR" in text or "Parse Error" in text:
        raise RuntimeError(text[-3000:])
    return text


# ---------------- giá ----------------
def buoc(rule, lv):
    """Giá một lần nâng từ tổng cấp lv lên lv+1: (Vỏ Sò, Lõi Thú)."""
    t, sub = (lv - 1) // rule["step"] + 1, (lv - 1) % rule["step"] + 1
    if sub < rule["step"]:
        return rule["cost"][t - 1], 0
    return rule["cost"][t] * 3, rule["core"][t - 1]


def gia(rule, tu, den):
    so = [buoc(rule, lv) for lv in range(tu, den)]
    return sum(a for a, _ in so), sum(b for _, b in so)


def fam_k(rule, lv):
    n = rule["step"]
    return (1.0 + rule["per_level"] * ((lv - 1) % n)) * ((1.0 + rule["per_level"] * (n - 1)) * rule["evolve"]) ** ((lv - 1) // n)


def bac_mo(ngay):
    """Bậc mở ở sáng ngày đó, theo đúng cờ mà bản lưu mẫu (do_dem) dựng."""
    moc = [6, 9, 14, 20, 26, 34, 41]  # ngày sớm nhất mỗi cổng mở (fam_rule.gate, mục 3.2 tài liệu cân bằng)
    return 1 + sum(1 for d in moc if ngay >= d)


def cap_vao(rule, vk):
    """Tổng cấp lúc vừa nhận: loại nhận muộn vào thẳng bậc thấp hơn bậc đang mở một bậc (progress.gd grant_weapon)."""
    return (max(1, bac_mo(MO[vk]) - 1) - 1) * rule["step"] + 1


def bang_gia():
    r = weapons()["fam_rule"]
    out = {"cap_vao": {v: cap_vao(r, v) for v in VK}, "bac_mo_khi_nhan": {v: bac_mo(MO[v]) for v in VK},
           "mien_phi_nho_nhan_muon": {v: gia(r, 1, cap_vao(r, v)) for v in VK},
           "gia_toi_cap": {str(lv): gia(r, 1, lv) for lv in (10, 20, 30, 40, 50, 60, 70, 80)},
           "fam_k": {str(lv): round(fam_k(r, lv), 4) for lv in (1, 5, 10, 15, 25, 35, 45, 55, 65, 75, 80)}}
    ghi("gia.json", json.dumps(out, ensure_ascii=False, indent=1) + "\n")
    print(json.dumps(out, ensure_ascii=False))


def ghi(ten, chu):
    os.makedirs(OUT, exist_ok=True)
    with open(os.path.join(OUT, ten), "w", encoding="utf-8") as f:
        f.write(chu)


# ---------------- sân đo ----------------
def mot_san(job):
    vk, ten, args = job
    with tempfile.TemporaryDirectory() as d:
        o = os.path.join(d, "o.jsonl")
        text = godot("do_vu_khi.tscn", [f"vk={vk}", f"out={o}", *args], 1500)
        if "XONG " + vk not in text:
            raise RuntimeError(f"sân đo không xong: {vk} {ten}\n{text[-3000:]}")
        with open(o, encoding="utf-8") as f:
            return [dict(json.loads(x), nhom=ten) for x in f]


def san():
    nhom = [("tran", [f"seed={SEEDS}"]),
            ("ban", ["bt=ban3,ban5", "bac=3,5,8", f"seed={SEEDS}"]),
            ("kn", ["kieu=kn", "knlv=1", "bac=1,3,5,8", "sc=don,giap,hang6,nhom5,nhom20,bay50,trum", f"seed={SEEDS}"]),
            ("kn", ["kieu=kn", "knlv=5", "bac=1,3,5,8", "sc=don,giap,hang6,nhom5,nhom20,bay50,trum", f"seed={SEEDS}"])]
    jobs = [(v, t, a) for t, a in nhom for v in VK]
    with cf.ThreadPoolExecutor(JOBS) as ex:
        rows = [r for l in ex.map(mot_san, jobs) for r in l]
    ghi("san.jsonl", "".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows))
    print("sân đo:", len(rows), "lượt")


def mot_ba(job):
    vk, phu, nhanh = job
    rows = mot_san((vk, "ba", [f"phu={phu}", f"nhanh={nhanh}", "bac=5", "sc=don,nhom20", f"seed={SEEDS}"]))
    return [dict(r, phu=phu, nhanh=nhanh) for r in rows]


def ba():
    bo = [("sling", "spear,bow"), ("xbow", "sling,spear"), ("bow", "xbow,spear"), ("spear", "xbow,sling"), ("rang", "xbow,spear"), ("blow", "xbow,spear")]
    jobs = [(v, p, n) for v, p in bo for n in (0, 1)]
    with cf.ThreadPoolExecutor(JOBS) as ex:
        rows = [r for l in ex.map(mot_ba, jobs) for r in l]
    ghi("ba_mon.jsonl", "".join(json.dumps(r, ensure_ascii=False) + "\n" for r in rows))
    print("ba món:", len(rows), "lượt")


# ---------------- đêm đo ----------------
def mot_dem(job):
    nhom, args = job
    for thu in (1, 2):
        text = godot("do_vu_khi_dem.tscn", args, 600)
        for line in text.splitlines():
            if line.startswith("DEM "):
                return dict(json.loads(line[4:]), nhom=nhom)
    raise RuntimeError(f"không ra kết quả: {job}\n{text[-3000:]}")


def tong_cap_mau(ngay, kieu):
    """Tổng cấp mỗi vũ khí mà do_dem._build đặt cho bản lưu mẫu (chép công thức để tính ngân sách)."""
    bat_dau = [1, 6, 14, 26, 41]
    dai = [5, 8, 12, 15, 5]
    n = max(i + 1 for i, s in enumerate(bat_dau) if ngay >= s)
    c = ngay - bat_dau[n - 1] + 1
    moc = [1, 10, 26, 46, 66, 76]
    tong = int(moc[n - 1] + (moc[n] - moc[n - 1]) * (c / dai[n - 1]) + 0.5)
    if kieu == "yeu":
        tong = max(1, tong - 10)
    if kieu == "max":
        tong = bac_mo(ngay) * 10
    return min(tong, bac_mo(ngay) * 10)


def cap_theo_tien(r, vk, ngan):
    """Đổ ngan Vỏ Sò vào một loại từ cấp lúc nhận: tổng cấp đạt được."""
    lv = cap_vao(r, vk)
    while lv < 80 and buoc(r, lv)[0] <= ngan:
        ngan -= buoc(r, lv)[0]
        lv += 1
    return lv


def ngan_sach(r, ngay):
    """Ngân sách của người bình thường: số Vỏ Sò để đưa ba loại đầu tiên mình có lên mức của bản lưu mẫu 'chuan'."""
    co = [v for v in VK if MO[v] <= ngay][:3]
    den = tong_cap_mau(ngay, "chuan")
    return sum(gia(r, cap_vao(r, v), max(cap_vao(r, v), den))[0] for v in co)


def dem():
    r = weapons()["fam_rule"]
    jobs = []
    for d in NGAY:
        co = [v for v in VK if MO[v] <= d]
        ngan = ngan_sach(r, d)
        for v in co:
            for s in SEEDS.split(","):
                chung = [f"ngay={d}", f"seed={s}", f"vk={v}"]
                for nhom, them in (("chuan", ["do=chuan"]), ("yeu", ["do=yeu"]), ("max", ["do=max"]),
                                   ("khong_lang", ["do=chuan", "lang=0"]),
                                   ("don", ["do=chuan", f"tong={cap_theo_tien(r, v, ngan)}"]),
                                   ("chia", ["do=chuan", f"tong={cap_theo_tien(r, v, ngan // len(co))}"])):
                    jobs.append((nhom, chung + them))
    print("đêm đo:", len(jobs), "lượt", flush=True)
    os.makedirs(OUT, exist_ok=True)
    xong = 0
    with cf.ThreadPoolExecutor(JOBS) as ex, open(os.path.join(OUT, "dem.jsonl"), "w", encoding="utf-8") as f:
        for row in ex.map(mot_dem, jobs):
            f.write(json.dumps(row, ensure_ascii=False) + "\n")
            f.flush()
            xong += 1
            if xong % 100 == 0:
                print(xong, "/", len(jobs), flush=True)
    ghi("ngan_sach.json", json.dumps({str(d): {"ngan_sach": ngan_sach(r, d), "tong_cap_chuan": tong_cap_mau(d, "chuan"),
        "don": {v: cap_theo_tien(r, v, ngan_sach(r, d)) for v in VK if MO[v] <= d},
        "chia": {v: cap_theo_tien(r, v, ngan_sach(r, d) // len([w for w in VK if MO[w] <= d])) for v in VK if MO[v] <= d}} for d in NGAY}, indent=1) + "\n")
    print("xong")


# ---------------- bảng ----------------
TEN = {"sling": "Ná", "spear": "Lao", "bow": "Cung", "rang": "Boomerang", "blow": "Ống thổi", "xbow": "Nỏ"}
SC = [("don", "1 bia"), ("giap", "1 bia giáp 60"), ("chay", "bia chạy"), ("hang6", "hàng 6"), ("nhom5", "nhóm 5"), ("nhom20", "nhóm 20"), ("bay50", "vây 50"), ("trum", "trùm")]


def doc(ten):
    with open(os.path.join(OUT, ten), encoding="utf-8") as f:
        return [json.loads(x) for x in f]


def nhom_lai(rows, *khoa):
    g = {}
    for r in rows:
        g.setdefault(tuple(r[k] for k in khoa), []).append(r)
    return g


def tb(v, k):
    return st.mean(r[k] for r in v)


def bang_md(dau, dong):
    return "\n".join(["| " + " | ".join(dau) + " |", "|" + "---|" * len(dau)] + ["| " + " | ".join(str(x) for x in d) + " |" for d in dong]) + "\n"


def so(x):
    return f"{x:,.0f}".replace(",", ".")


def bang():
    san = doc("san.jsonl")
    out = ["# Bảng số đo vũ khí (sinh tự động bằng tools/do_vu_khi.py bang)\n"]
    g = nhom_lai([r for r in san if r["nhom"] == "tran"], "vk", "bac", "sc")
    dps = lambda v, b, sc: tb(g[(v, b, sc)], "tong") / g[(v, b, sc)][0]["giay"]
    for b in range(1, 9):
        out.append(f"\n## Sân đo, bậc {b} cấp 5, không buff: sát thương mỗi giây\n")
        out.append(bang_md(["Vũ khí"] + [n for _, n in SC], [[TEN[v]] + [so(dps(v, b, k)) for k, _ in SC] for v in VK]))
    out.append("\n## Số con bị trúng ít nhất một lần trong 20 giây (bậc 1 / 5 / 8)\n")
    out.append(bang_md(["Vũ khí", "hàng 6", "nhóm 5", "nhóm 20", "vây 50"], [[TEN[v]] + [" / ".join(so(tb(g[(v, b, k)], "bia_trung")) for b in (1, 5, 8)) for k in ("hang6", "nhom5", "nhom20", "bay50")] for v in VK]))
    out.append("\n## Công thức lực chiến so với đo (1 bia không giáp, trùm giáp 60)\n")
    dong = []
    for b in (1, 3, 5, 8):
        for v in VK:
            ct = tb(g[(v, b, "don")], "ct_hero_dps")
            dong.append([b, TEN[v], so(ct), so(dps(v, b, "don")), f"{dps(v, b, 'don') / ct:.2f}", so(dps(v, b, "trum")), f"{dps(v, b, 'trum') / ct:.2f}", so(dps(v, b, "nhom20")), f"{dps(v, b, 'nhom20') / ct:.2f}", so(tb(g[(v, b, "don")], "luc_chien"))])
    out.append(bang_md(["Bậc", "Vũ khí", "Công thức", "Đo 1 bia", "tỉ lệ", "Đo trùm", "tỉ lệ", "Đo nhóm 20", "tỉ lệ", "Lực chiến"], dong))
    out.append("\n## Phần độc, cháy trong tổng sát thương lên 1 bia (không buff)\n")
    out.append(bang_md(["Vũ khí"] + [f"bậc {b}" for b in range(1, 9)], [[TEN[v]] + [f"{100 * st.mean(r['loai'].get('burn', 0) / max(1, r['tong']) for r in g[(v, b, 'don')]):.0f}%" for b in range(1, 9)] for v in VK]))
    gb = nhom_lai([r for r in san if r["nhom"] == "ban"], "vk", "bac", "sc", "bt")
    for b in (3, 5, 8):
        out.append(f"\n## Bàn chế tạo: DPS không bàn → bàn cấp 3 → bàn cấp 5 (bậc {b})\n")
        dong = [[TEN[v]] + [" → ".join(so(x) for x in [dps(v, b, k)] + [tb(gb[(v, b, k, bt)], "tong") / 20 for bt in ("ban3", "ban5")]) for k in ("don", "hang6", "nhom20", "bay50", "trum")] for v in VK]
        out.append(bang_md(["Vũ khí", "1 bia", "hàng 6", "nhóm 20", "vây 50", "trùm"], dong))
    gk = nhom_lai([r for r in san if r["nhom"] == "kn"], "vk", "bac", "sc", "knlv")
    for lv in (1, 5):
        out.append(f"\n## Kỹ năng cấp {lv}: sát thương một lần tung (bậc 1 / 5 / 8)\n")
        dong = []
        for v in VK:
            dong.append([TEN[v]] + [" / ".join(so(tb(gk[(v, b, k, lv)], "tong")) for b in (1, 5, 8)) for k in ("don", "trum", "nhom5", "nhom20", "bay50")]
                        + [" / ".join(f"{tb(gk[(v, b, 'don', lv)], 'tong') / gk[(v, b, 'don', lv)][0]['kn_hoi'] / max(1.0, tb(gk[(v, b, 'don', lv)], 'ct_skill_dps')):.2f}" for b in (1, 5, 8)), f"{gk[(v, 1, 'don', lv)][0]['kn_hoi']:.1f}"])
        out.append(bang_md(["Vũ khí", "1 bia", "trùm", "nhóm 5", "nhóm 20", "vây 50", "1 bia: đo / công thức", "hồi (giây)"], dong))
    ba = doc("ba_mon.jsonl")
    out.append("\n## Mang ba món (bậc 5): số phát tới đích trong 20 giây / số phát đúng ra theo hồi chiêu; món đầu ở ô chính\n")
    dong = []
    for k, v in nhom_lai([r for r in ba if r["sc"] == "don"], "vk", "phu", "nhanh").items():
        mon = [k[0]] + k[1].split(",")
        dong.append([" + ".join(TEN[m] for m in mon), "tối đa" if k[2] else "gốc"] + [f"{TEN[m]} {st.mean(r['toi_dich'].get(m, 0) for r in v):.0f}/{20 / v[0]['cd_tung_mon'][m]:.0f}" for m in mon])
    out.append(bang_md(["Bộ mang", "Tốc độ đánh", "Ô chính", "Ô phụ 1", "Ô phụ 2"], dong))
    dem = [r for r in doc("dem.jsonl") if not r.get("khoa")]
    gd = nhom_lai(dem, "nhom", "ngay", "vk")
    ten_nhom = [("chuan", "Bình thường"), ("yeu", "Ít farm, ít nâng"), ("max", "Tối ưu"), ("don", "Ưu tiên một món"), ("chia", "Đổi món liên tục"), ("khong_lang", "Bình thường, tắt chòi đài và đồ cự thú")]
    for k, n in ten_nhom:
        out.append(f"\n## Đêm đo: {n}. Mỗi ô: thắng · lều thấp nhất % · giây của đêm (đêm trùm: giây hạ trùm)\n")
        dong = []
        for d in NGAY:
            o = []
            for v in VK:
                x = gd.get((k, d, v))
                if not x:
                    o.append("–")
                    continue
                trum = [r["ha_trum_s"] for r in x if r["ha_trum_s"] >= 0]
                giay = f"T{st.median(trum):.0f}" if trum else f"{st.median(r['dem_s'] for r in x):.0f}"
                o.append(f"{sum(r['giu'] for r in x)}/{len(x)} · {st.median(r['leu_min'] for r in x):.0f} · {giay}")
            dong.append([d] + o)
        out.append(bang_md(["Ngày"] + [TEN[v] for v in VK], dong))
    out.append("\n## Đêm đo: tổng cấp vũ khí mỗi nhóm đã dùng\n")
    out.append(bang_md(["Ngày", "Nhóm"] + [TEN[v] for v in VK], [[d, n] + [gd[(k, d, v)][0]["tong_cap"] if (k, d, v) in gd else "–" for v in VK] for d in NGAY for k, n in ten_nhom[:5]]))
    ghi("bang.md", "".join(out))
    print("đã ghi", os.path.join(OUT, "bang.md"))


if __name__ == "__main__":
    c = sys.argv[1] if len(sys.argv) > 1 else ""
    {"san": san, "dem": dem, "gia": bang_gia, "ba": ba, "bang": bang}.get(c, lambda: sys.exit(__doc__))()
