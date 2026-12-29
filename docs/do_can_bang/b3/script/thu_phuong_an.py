"""Đo thử các phương án đề xuất ở mục 10 của docs/B3_WEAPON_BALANCE_ANALYSIS.md.
SỬA TẠM weapons.json và projectile.gd trong một BẢN CHÉP của dự án rồi trả lại như cũ. Không chạy trên repo.
Dùng: python3 thu_phuong_an.py <bản chép> <thư mục ghi kết quả> [tên một phép thử]"""
import concurrent.futures as cf, json, os, shutil, sys, importlib.util
W, OUT = sys.argv[1], sys.argv[2]
CHI = sys.argv[3] if len(sys.argv) > 3 else ""  # chỉ chạy một phép thử ở sân, bỏ đêm đo
if os.path.exists(os.path.join(W, ".git")): sys.exit("Đây là repo thật, chỉ chạy trên bản chép.")
spec = importlib.util.spec_from_file_location("m", W + "/tools/do_vu_khi.py"); m = importlib.util.module_from_spec(spec); spec.loader.exec_module(m)
data = W + "/game/data/weapons.json"; proj = W + "/game/scripts/combat/projectile.gd"
goc_d, goc_p = open(data, encoding="utf-8").read(), open(proj, encoding="utf-8").read()
def bien(ten):
    open(data, "w", encoding="utf-8").write(goc_d); open(proj, "w", encoding="utf-8").write(goc_p)
    d = json.loads(goc_d); f = d["fam"]
    if ten == "t7_giu_no":
        for v in m.VK: f[v]["tiers"][6]["radius"] = f[v]["tiers"][5].get("radius", f[v]["radius"])
    if ten == "t5_giu_set":
        for v in ("sling", "bow"): f[v]["tiers"][4]["chain"] = 2
    if ten == "so_goc":
        f["rang"]["base_damage"] = 20; f["blow"]["base_damage"] = 17; f["bow"]["base_damage"] = 20
    if ten == "doc_theo_buff":
        a = 'st.power = maxf(st.power, Progress.fam_k(int(Progress.s.weapons.get(weapon, 1))))'
        assert goc_p.count(a) == 1
        open(proj, "w", encoding="utf-8").write(goc_p.replace(a, 'st.power = maxf(st.power, Progress.weapon_mult(weapon))'))
    if ten == "dem_phat_nem":  # chỉ phát ném gốc (_k = 1) mới được đếm; ngọc giảm theo lần nảy
        t = goc_p
        for a, b in (('var n := int(_shots.get(weapon, 0)) + 1;', 'var n := int(_shots.get(weapon, 0)) + (1 if _k >= 0.99 else 0);'),
                     ('if d.has("spirit") and n %', 'if d.has("spirit") and _k >= 0.99 and n %'), ('if n % int(ps.every) == 0 and', 'if _k >= 0.99 and n % int(ps.every) == 0 and'),
                     ('float(d.base_damage) * mult * 0.35)', 'float(d.base_damage) * mult * _k * 0.35)')):
            assert t.count(a) == 1, a
            t = t.replace(a, b)
        open(proj, "w", encoding="utf-8").write(t)
    if ten not in ("goc", "doc_theo_buff", "dem_phat_nem"):
        open(data, "w", encoding="utf-8").write(json.dumps(d, ensure_ascii=False))
def san(ten, vks, args):
    with cf.ThreadPoolExecutor(4) as ex:
        return [dict(r, bien=ten) for l in ex.map(m.mot_san, [(v, "thu", args) for v in vks]) for r in l]
def dem(ten, vks):
    jobs = [(n, [f"ngay={d}", f"seed={s}", f"vk={v}"] + them) for d in (9, 14, 20, 25, 26, 34, 40) for v in vks if m.MO[v] <= d for s in "123"
            for n, them in (("yeu", ["do=yeu"]), ("khong_lang", ["do=chuan", "lang=0"]))]
    with cf.ThreadPoolExecutor(4) as ex:
        return [dict(r, bien=ten) for r in ex.map(m.mot_dem, jobs)]
rows, drows = [], []
try:
    for ten, vks, args in (("t7_giu_no", m.VK, ["bac=7", "sc=don,trum,hang6,nhom5,nhom20,bay50", "seed=1"]),
                           ("t5_giu_set", ["sling", "bow"], ["bac=5", "sc=don,trum,hang6,nhom5,nhom20,bay50", "seed=1"]),
                           ("doc_theo_buff", ["blow"], ["bac=1,3,5,8", "sc=don,trum,nhom20", "bt=ban5", "seed=1"]),
                           ("dem_phat_nem", ["sling", "bow", "xbow"], ["bac=7,8", "sc=don,trum,nhom5,nhom20,bay50", "bt=ban5", "seed=1"])):
        if CHI and ten != CHI: continue
        for b in ("goc", ten):
            bien(b); rows += [dict(r, thu=ten) for r in san(b, vks, args)]
        print("xong sân", ten, flush=True)
    for ten, vks in (("goc", ["rang", "blow", "bow"]), ("so_goc", ["rang", "blow", "bow"]), ("doc_theo_buff", ["blow"])):
        if CHI: continue
        bien(ten); drows += dem(ten, vks); print("xong đêm", ten, flush=True)
finally:
    open(data, "w", encoding="utf-8").write(goc_d); open(proj, "w", encoding="utf-8").write(goc_p)
for n, v in (("thu_san.jsonl", rows), ("thu_dem.jsonl", drows)):
    open(os.path.join(OUT, n), "w", encoding="utf-8").write("".join(json.dumps(r, ensure_ascii=False) + "\n" for r in v))
