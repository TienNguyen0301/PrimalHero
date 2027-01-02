#!/usr/bin/env python3
"""Lập danh mục asset gốc từ dữ liệu game: mã, tên, công dụng, mô tả, bậc, file nguồn, icon, model, nơi dùng. Ghi danh_muc.json.
Chạy: python3 danh_muc.py <thư mục game> <file ra>"""
import json, sys, os, glob, re
G, OUT = sys.argv[1], sys.argv[2]
J = lambda f: json.load(open(f"{G}/data/{f}.json"))
SRC = {os.path.relpath(f, G): open(f).read() for f in glob.glob(f"{G}/scripts/**/*.gd", recursive=True) + glob.glob(f"{G}/data/*.json")}
TIER = ["", "Gỗ Đá", "Xương", "Pha Lê", "Sừng Sét", "Than Lửa", "Nham Thạch", "Ngọc Cổ", "Cự Thú"]
def where(*ns):
    o = []
    for n in ns:
        if not n: continue
        r = re.compile(r'(?<![A-Za-z0-9_])' + re.escape(n) + r'(?![A-Za-z0-9_])')
        o += [f for f, s in SRC.items() if r.search(s) and f not in o]
    return o
L = []
def add(id, ten, nhom, dung, mota, cap, icon="", model="", mk="", scene=None, nguon="", con=True):
    L.append(dict(id=id, ten=ten, nhom=nhom, cong_dung=dung, mo_ta=mota, cap=cap, icon=icon and f"game/assets/ui/icons2/{icon}.png" if icon and "/" not in icon else icon,
                  model=model and f"game/assets/models/{mk}/{model}.glb", nguon=nguon, scene=scene or "; ".join(where(icon and os.path.basename(icon).replace(".png", ""), model)[:6]), dang_dung=con))
W = J("weapons"); sk = J("skills")["items"]; side = J("side"); shop = J("shop")
UI = "màn Nhân vật (ui/kit_screen.gd), Tiến hoá (turtle/evolve_screen.gd), HUD; cầm trên tay (actors/held.gd)"
for f in W["fam_order"]:
    F = W["fam"][f]
    for t in F["tiers"]:
        d = {**F, **t}; cu = f"{F['name']}: {F['ptext']}. Kỹ năng đi kèm: {sk[F['skill']]['name']}. Sát thương gốc {F['base_damage']}, hồi {F['cooldown']} giây"
        fx = [k for k in ("element", "chain", "knock", "cloud", "jade", "spirit") if t.get(k)]
        if fx: cu += ". Hiệu ứng bậc: " + ", ".join(f"{k}={t[k]}" for k in fx)
        add(f"WP-{f}-{t['tier']}", t["name"], "Vũ khí", cu, t["desc"], f"Bậc {t['tier']} ({TIER[t['tier']]})", t["icon"], t["model"], "weapons", UI, "game/data/weapons.json fam")
        if t["shot"].startswith("pr_"): add(f"PR-{f}-{t['tier']}", "Đạn của " + t["name"], "Đạn", "Vật bay ra khi bắn, hình nhỏ trong trận", "", f"Bậc {t['tier']}", "", t["shot"], "weapons", "combat/projectile.gd, actors/held.gd", "game/data/weapons.json fam.tiers.shot")
for k, v in sk.items(): add(f"SK-{k}", v["name"], "Kỹ năng", f"Sát thương {v.get('damage')}, hồi {v['cooldown']} giây", v["desc"], "Cấp 1–5", v["icon"], "", "", "HUD nút kỹ năng, màn Nhân vật, combat/skill_fx.gd", "game/data/skills.json")
for f, v in side["variants"].items():
    for q in v["order"]: add(f"KD-{f}-{q}", v[q]["name"], "Kiểu đánh", "Cách đánh chọn ở Cổng Đá", v[q]["say"], "-", "", "", "", "side/kinds_panel.gd (hình dựng trực tiếp, không có icon riêng)", "game/data/side.json variants")
for k, v in J("traits")["items"].items(): add(f"TN-{k}", v["name"], "Thẻ nét", "Đổi cách đánh, mang tối đa 3", v["desc"], "-", v["icon"], "", "", "b4x/trait_screen.gd, ui/kit_screen.gd", "game/data/traits.json")
for k, v in J("progression")["upgrades"].items(): add(f"TS-{k}", v["name"], "Thẻ số", "Cộng chỉ số khi lên cấp", v["desc"], f"Tối đa {v['max']}", v["icon"], "", "", "ui/level_up_screen.gd", "game/data/progression.json")
ST = {"crit": "chí mạng", "dmg": "sát thương", "hp": "máu", "armor": "giáp", "speed": "tốc chạy", "magnet": "tầm hút đồ", "rate": "tốc đánh"}
for s, v in J("gear")["rua"].items():
    for t in v["tiers"]: add(f"GR-{s}-{t['tier']}", t["name"], "Trang bị", "Cộng " + ", ".join(ST[x] for x in v["stats"]), "Chỉ số: " + ", ".join(f"{ST[x]} {y[0]}→{y[1]}" for x, y in v["stats"].items()), f"Bậc {t['tier']} ({TIER[t['tier']]})", t["icon"], t["model"], "gear", "màn Nhân vật; mặc lên người (actors/dress.gd)", "game/data/gear.json rua")
for k, v in J("mounts")["items"].items(): add(f"MT-{k}", v["name"], "Thú cưỡi", f"Tốc ×{v['speed']}, húc {v['dmg']}, giáp {v['armor']}" + (f", khả năng {v['perk']['k']}" if v.get("perk") else ", không có khả năng riêng"), v["desc"], f"Bậc {v['tier']} ({TIER[v['tier']]})", v["icon"], v["model"], "creatures", "màn Nhân vật tab Thú, cưỡi ngoài đất săn (actors/mounts.gd)", "game/data/mounts.json")
for k, v in J("enemies")["items"].items():
    boss = v.get("boss") or k.endswith("_night") or k in ("hoa_gam_last", "stonehorn_king"); el = v.get("elite")
    add(f"EN-{k}", v["name"], "Trùm" if boss else ("Quái tinh anh" if el else "Quái"), f"Máu {v['hp']}, cỡ ×{v.get('scale', 1.0)}", "", "-", "", v["model"], "creatures", "; ".join(where(k)[:5]), "game/data/enemies.json")
for k, v in J("beasts")["items"].items(): add(f"BE-{k}", v["name"], "Cự thú", "Chở cả làng; " + "; ".join(f"{t[1]}: {t[2]}" for t in v["traits"]), v["hello"], "-", v["icon"], v["model"], "creatures", "turtle/turtle.gd, màn Cự thú", "game/data/beasts.json")
add("BE-turtle", "Cụ Rùa", "Cự thú", "Con chở làng đầu tiên", "", "-", "beast_turtle", "turtle_elder", "creatures", "turtle/turtle.gd, màn Cự thú", "game/data/beasts.json order")
for k, v in J("tgear")["items"].items():
    m = "tg_" + {"back_catapult": "catapult", "feet_spike": "cuff_spike", "shell_spike": "spike", "head_horn": "horn", "shell_plate": "plate", "feet_stone": "cuff_stone", "back_ballista": "ballista", "head_crown": "crown"}[k]
    add(f"TG-{k}", v["name"], "Đồ cự thú", "Đồ gắn lên cự thú, tự đánh ban đêm", v["desc"], f"Bậc {v['tier']}", v["icon"], m, "env", "turtle/turtle_arms.gd, màn Cự thú tab Trang bị", "game/data/tgear.json")
for k, v in J("buildings")["items"].items():
    for l in range(5):
        add(f"BL-{k}-{l+1}", f"{v['name']} cấp {l+1}", "Công trình", v["desc"][l], v["desc"][l], f"Cấp {l+1}", v["icon"], v["models"][l], "env", "turtle/zones.gd house(); màn Làng (chỉ dùng icon)", "game/data/buildings.json")
for k, v in J("skins")["items"].items(): add(f"SN-{k}", v["name"], "Skin", "Chỉ đổi vẻ ngoài của Róc", v["need"] or "Có sẵn", "-", f"game/assets/ui/art/skin_{k}.png", "hero_roc", "heroes", "màn Nhân vật tab Skin, Cửa hàng; texture ở assets/models/heroes/skins", "game/data/skins.json")
for k, v in shop["looks"].items(): add(f"LK-{k}", v["name"], "Trang trí", "Chỉ đổi vẻ ngoài", "Chỉ đổi vẻ ngoài", "-", v["icon"], "", "", "turtle/shop_screen.gd", "game/data/shop.json looks")
for k, v in shop["chests"].items(): add(f"CH-{k}", v["name"], "Rương", f"Mở ra {v['n']} trang bị", "", "-", v["icon"], "", "", "turtle/shop_screen.gd", "game/data/shop.json chests")
for v in shop["packs"]: add(f"PK-{v['id']}", v["name"], "Gói cửa hàng", v["text"].replace("\n", " · "), v["text"].replace("\n", " · "), "-", v["icon"], "", "", "turtle/offer_screen.gd, shop_screen.gd", "game/data/shop.json packs")
for k, v in J("turtle")["events"]["items"].items(): add(f"EV-{k}", v["name"], "Sự kiện", v["text"], v["text"], "-", v["icon"], "", "", "turtle/route_screen.gd, hud", "game/data/turtle.json events")
seen = {os.path.basename(x["icon"])[:-4] for x in L if x["icon"]}; smod = {os.path.basename(x["model"])[:-4] for x in L if x["model"]}
LEG = re.compile(r"^(wp_(?!sling_|spear_|bow_\d|rang_|blow_|xbow_)|sk_|w_|g_)")
for f in sorted(glob.glob(f"{G}/assets/ui/icons2/*.png")):
    n = os.path.basename(f)[:-4]
    if n in seen: continue
    u = where(n); add(f"IC-{n}", n, "Icon cũ" if LEG.match(n) else "Icon giao diện", "Dùng ở: " + ", ".join(u[:4]) if u else "Không thấy mã nào gọi", "", "-", n, "", "", "; ".join(u[:6]) or "không dùng", "game/assets/ui/icons2", bool(u))
for kind, pre, nh in (("env", "EV3", "Môi trường"), ("creatures", "NP", "Nhân vật phụ, phụ kiện"), ("heroes", "HR", "Nhân vật"), ("weapons", "WX", "Model cũ, hiệu ứng, dụng cụ")):
    for f in sorted(glob.glob(f"{G}/assets/models/{kind}/*.glb")):
        n = os.path.basename(f)[:-4]
        if n in smod: continue
        u = where(n); add(f"{pre}-{n}", n, nh, "Dùng ở: " + ", ".join(u[:4]) if u else "Không thấy tên trong mã (có thể ghép tên động)", "", "-", "", n, kind, "; ".join(u[:6]) or "không thấy", f"game/assets/models/{kind}", bool(u))
for d, nh in (("kit", "Khung giao diện"), ("kit4", "Khung giao diện"), ("art", "Tranh, chân dung"), ("lobby", "Màn chờ, logo")):
    for f in sorted(glob.glob(f"{G}/assets/ui/{d}/*.png") + glob.glob(f"{G}/assets/ui/{d}/*.jpg")):
        n = os.path.basename(f).rsplit(".", 1)[0]
        if d == "art" and n.startswith("skin_"): continue
        u = where(f"{d}/{n}", n if d == "art" else ""); add(f"UI-{d}-{n}", n, nh, "Dùng ở: " + ", ".join(u[:4]) if u else "Không thấy tên trong mã (có thể ghép tên động)", "", "-", f"game/assets/ui/{d}/{os.path.basename(f)}", "", "", "; ".join(u[:6]) or "không thấy", f"game/assets/ui/{d}", bool(u))
ids = [x["id"] for x in L]; assert len(ids) == len(set(ids)), [i for i in ids if ids.count(i) > 1]
for x in L:
    for k in ("icon", "model"):
        if x[k] and not os.path.exists(os.path.join(G, "..", x[k])): print("THIẾU FILE", x["id"], x[k])
json.dump(L, open(OUT, "w"), ensure_ascii=False, indent=1)
import collections; print(len(L), dict(collections.Counter(x["nhom"] for x in L)))
