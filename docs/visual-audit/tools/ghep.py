#!/usr/bin/env python3
"""Ghép contact sheet từ ảnh render và icon gốc. python3 ghep.py <game> <thư mục render> <danh_muc.json> <thư mục ra>
Không sửa màu, không tô lại: chỉ thu phóng và đặt lên nền trung tính."""
import sys, os, json, glob
from PIL import Image, ImageDraw, ImageFont
G, R, DM, OUT = sys.argv[1:5]; L = json.load(open(DM)); D = {x["id"]: x for x in L}; os.makedirs(OUT, exist_ok=True)
F = lambda s: ImageFont.truetype(sorted(glob.glob(f"{G}/assets/fonts/*.ttf"))[0], s)
f1, f2, f3 = F(17), F(14), F(30); BG, CARD, TX, SUB = "#5f6b5c", "#77856f", "#ffffff", "#e6ead9"
IDX = {}
for p in glob.glob(f"{R}/*/*.png"): IDX[os.path.basename(p)] = p
def im(n):
    p = IDX.get(n) if n and "/" not in n else (os.path.join(G, "..", n) if n else None)
    return Image.open(p).convert("RGBA") if p and os.path.exists(p) else None
def cell(W, n, x, y, w, h, note=""):
    d = ImageDraw.Draw(W); d.rectangle((x, y, x + w - 5, y + h - 5), fill=CARD); i = im(n) if isinstance(n, str) else n
    if i is None: d.text((x + 8, y + h // 2 - 8), note or "không có", font=f2, fill="#d8dccd"); return
    b = i.getchannel("A").getbbox()
    k = min((w - 9) / i.width, (h - 9) / i.height); i = i.resize((max(1, round(i.width * k)), max(1, round(i.height * k))), Image.LANCZOS); W.paste(i, (x + (w - 5 - i.width) // 2, y + (h - 5 - i.height) // 2), i)
def cut(d, t, f, w):
    while d.textlength(t, font=f) > w and len(t) > 3: t = t[:-2].rstrip("…") + "…"
    return t
def sheet(name, title, cols, rows, get, heads, w=210, h=210, note=""):
    """cols: danh sách mã; rows: nhãn từng hàng ảnh; get(id, i) -> tên ảnh"""
    L0 = 118; W = Image.new("RGB", (L0 + w * len(cols) + 8, 56 + 50 + h * len(rows) + 8), BG); d = ImageDraw.Draw(W); d.text((10, 8), title, font=f3, fill=TX)
    if note: d.text((20 + d.textlength(title, font=f3), 20), note, font=f2, fill=SUB)
    for c, id in enumerate(cols):
        a, b = heads(id); d.text((L0 + c * w + 4, 56), cut(d, a, f1, w - 8), font=f1, fill="#ffe08a"); d.text((L0 + c * w + 4, 79), cut(d, b, f2, w - 8), font=f2, fill=SUB)
    for r, nm in enumerate(rows):
        for k, ln in enumerate(nm.split("\n")): d.text((8, 106 + r * h + h // 2 - 16 + k * 18), ln, font=f2, fill=TX)
        for c, id in enumerate(cols): cell(W, get(id, r), L0 + c * w, 106 + r * h, w, h)
    W.save(f"{OUT}/{name}.jpg", quality=88); print(name, W.size)
def grid(name, title, items, per=8, w=210, h=210, note=""):
    """items: [(mã, tên, ảnh)]"""
    n = -(-len(items) // per); W = Image.new("RGB", (w * per + 12, 56 + n * (h + 46) + 6), BG); d = ImageDraw.Draw(W); d.text((10, 8), title, font=f3, fill=TX)
    if note: d.text((20 + d.textlength(title, font=f3), 20), note, font=f2, fill=SUB)
    for i, (id, ten, a) in enumerate(items):
        x, y = 8 + i % per * w, 56 + i // per * (h + 46); cell(W, a, x, y, w, h); d.text((x + 3, y + h - 3), cut(d, id, f1, w - 8), font=f1, fill="#ffe08a"); d.text((x + 3, y + h + 18), cut(d, ten, f2, w - 8), font=f2, fill=SUB)
    W.save(f"{OUT}/{name}.jpg", quality=88); print(name, W.size)
of = lambda nh: [x for x in L if x["nhom"] in nh]; base = lambda p: os.path.basename(p)[:-4] if p else ""
H = lambda id: (id, D[id]["ten"])
for f in ("sling", "spear", "bow", "xbow", "rang", "blow"):
    ids = [f"WP-{f}-{t}" for t in range(1, 9)]
    sheet(f"vu-khi-{f}", f"Vũ khí: {D[ids[0]]['cong_dung'].split(':')[0]}, 8 bậc", ids, ["Icon", "Model 3/4", "Góc\ngameplay", "Cầm lúc\nđứng", "Lúc giương/\nném"], lambda id, r: [D[id]["icon"], base(D[id]["model"]) + "_q.png", base(D[id]["model"]) + "_g.png", f"cam_{f}_{id[-1]}_q.png", f"gio_{f}_{id[-1]}_q.png"][r], H)
for s in ("hat", "body", "boots", "neck"):
    sheet(f"trang-bi-{s}", f"Trang bị ô {s}, 8 bậc", [f"GR-{s}-{t}" for t in range(1, 9)], ["Icon", "Model 3/4", "Model trước", "Model bên"], lambda id, r: [D[id]["icon"], base(D[id]["model"]) + "_q.png", base(D[id]["model"]) + "_f.png", base(D[id]["model"]) + "_s.png"][r], H)
sheet("trang-bi-mac-tron-bo", "Mặc trọn bộ theo bậc", [f"GR-hat-{t}" for t in range(1, 9)], ["3/4", "Trước", "Sau", "Góc\ngameplay"], lambda id, r: f"mac_bo_{id[-1]}_{'qfbg'[r]}.png", lambda id: (f"Bộ bậc {id[-1]}", D[id]["cap"]), 210, 245)
pr = [x for x in L if x["nhom"] == "Đạn"]
for f in ("sling", "bow", "xbow", "blow"): pass
grid("dan-theo-bac", "Đạn theo bậc (góc 3/4)", [(x["id"], x["ten"], base(x["model"]) + "_q.png") for x in pr], 8)
m = [x["id"] for x in of(["Thú cưỡi"])]
for k in range(3): sheet(f"thu-cuoi-{k+1}", f"Thú cưỡi ({k+1}/3)", m[k*7:k*7+7], ["Icon", "Model 3/4", "Góc\ngameplay", "Bên"], lambda id, r: [D[id]["icon"], base(D[id]["model"]) + "_q.png", base(D[id]["model"]) + "_g.png", base(D[id]["model"]) + "_s.png"][r], lambda id: (id, D[id]["ten"] + " · " + D[id]["cap"].split(" (")[0]), 230, 230)
e = [x["id"] for x in of(["Quái", "Quái tinh anh", "Trùm"])]
for k in range(3): sheet(f"quai-trum-{k+1}", f"Quái và trùm ({k+1}/3)", e[k*8:k*8+8], ["Model 3/4", "Trước", "Cỡ thật\ntrong trận"], lambda id, r: [base(D[id]["model"]) + "_q.png", base(D[id]["model"]) + "_f.png", "co_" + id[3:] + "_g.png"][r], lambda id: (id, D[id]["ten"]), 225, 225, "Hàng cuối: quái thường khung 4 m, trùm khung 8 m")
b = [x["id"] for x in of(["Cự thú"])]
sheet("cu-thu", "Cự thú", b, ["Icon", "Model 3/4", "Trước", "Bên"], lambda id, r: [D[id]["icon"], base(D[id]["model"]) + "_q.png", base(D[id]["model"]) + "_f.png", base(D[id]["model"]) + "_s.png"][r], H, 280, 260)
sheet("do-cu-thu", "Đồ cự thú", [x["id"] for x in of(["Đồ cự thú"])], ["Icon", "Model 3/4", "Góc\ngameplay"], lambda id, r: [D[id]["icon"], base(D[id]["model"]) + "_q.png", base(D[id]["model"]) + "_g.png"][r], H)
bl = []
for x in of(["Công trình"]):
    k = x["id"].split("-")[1]
    if k not in bl: bl.append(k)
for p in range(2): sheet(f"cong-trinh-{p+1}", f"Công trình theo cấp ({p+1}/2)", bl[p*7:p*7+7], ["Icon màn\nLàng"] + [f"Cấp {i}" for i in range(1, 6)], lambda k, r: D[f"BL-{k}-1"]["icon"] if r == 0 else f"nha_{k}_{r}_g.png", lambda k: (f"BL-{k}", D[f"BL-{k}-1"]["ten"].rsplit(" cấp", 1)[0]), 250, 250, "Cùng một khung cho cả 5 cấp của mỗi nhà")
sheet("skin", "Skin", [x["id"] for x in of(["Skin"])], ["Ảnh trong\nmàn", "Model 3/4", "Trước"], lambda id, r: [D[id]["icon"], f"skin_{id[3:]}_q.png", f"skin_{id[3:]}_f.png"][r], H)
T = lambda nh: [(x["id"], x["ten"], x["icon"]) for x in of(nh)]
grid("icon-ky-nang-the", "Kỹ năng, thẻ nét, thẻ số", T(["Kỹ năng", "Thẻ nét", "Thẻ số"]), 8, 190, 190)
grid("icon-cua-hang-su-kien", "Cửa hàng, rương, trang trí, sự kiện", T(["Trang trí", "Rương", "Gói cửa hàng", "Sự kiện"]), 8, 190, 190)
grid("icon-giao-dien", "Icon giao diện", T(["Icon giao diện"]), 10, 170, 170)
grid("icon-cu", "Icon đời cũ", T(["Icon cũ"]), 10, 170, 170, "Phần lớn thuộc chế độ cũ, không hiện trong lượt chơi mới")
grid("khung-giao-dien", "Khung giao diện", T(["Khung giao diện"]), 10, 170, 150)
grid("tranh-chan-dung", "Tranh, chân dung, màn chờ", T(["Tranh, chân dung", "Màn chờ, logo"]), 10, 170, 190)
env = of(["Môi trường"]); grid("moi-truong", "Môi trường, vật thể (3/4)", [(x["id"], x["cong_dung"], x["ten"] + "_q.png") for x in env], 8)
grid("nhan-vat", "Nhân vật, người phụ (3/4)", [(x["id"], x["ten"], x["ten"] + "_q.png") for x in of(["Nhân vật", "Nhân vật phụ, phụ kiện"])] + [("HR-mac-" + h, "mặc bộ bậc 1", f"mac_hero_{h}_q.png") for h in ("roc", "bup", "meo", "veo", "gam")], 6, 240, 260)
grid("model-cu", "Model đời cũ, hiệu ứng, dụng cụ", [(x["id"], "đang dùng" if x["dang_dung"] else "không thấy tên", x["ten"] + "_q.png") for x in of(["Model cũ, hiệu ứng, dụng cụ"])], 10, 170, 170)
dong = {}
for p in IDX:
    if p.startswith("dong_"): a, c = p[5:].rsplit("-", 1) if p.count("-") == 1 else p[5:].split("-", 1); dong.setdefault(a, {}).setdefault(c.rsplit("_", 2)[0], []).append(p)
ks = sorted(dong)
for nhom, pre in (("quai", ("enemy", "elite", "boss")), ("cu-thu-npc", ("beast", "npc", "con", "bird", "pet")), ("thu-cuoi", ("mount",))):
    rows = [(a, c, sorted(dong[a][c])) for a in ks if a.startswith(pre) for c in sorted(dong[a])]
    for k in range(0, len(rows), 14):
        rr = rows[k:k+14]; w = h = 150; cols = 2; n = -(-len(rr) // cols); W = Image.new("RGB", (cols * (w * 6 + 20) + 10, 50 + n * (h + 26)), BG); d = ImageDraw.Draw(W); d.text((10, 6), f"Hoạt ảnh {nhom} ({k//14+1})", font=f3, fill=TX)
        for i, (a, c, ps) in enumerate(rr):
            x, y = 10 + i % cols * (w * 6 + 20), 50 + i // cols * (h + 26); d.text((x, y), f"{a} · {c}", font=f1, fill="#ffe08a")
            for j, p in enumerate(ps[:6]): cell(W, p, x + j * w, y + 22, w, h)
        W.save(f"{OUT}/hoat-anh-{nhom}-{k//14+1}.jpg", quality=86); print("hoat-anh", nhom, k, W.size)
# ---- VFX: cắt đúng vùng đánh, không chỉnh màu
def crop(p, box=(60, 60, 480, 560)):
    i = Image.open(p).convert("RGBA"); k = i.width / 540; return i.crop(tuple(round(v * k) for v in box))
HO = ["sling", "spear", "bow", "xbow", "rang", "blow"]; TEN = {f: D[f"WP-{f}-1"]["cong_dung"].split(":")[0] for f in HO}
if any(k.startswith("96_") for k in IDX):
    for pt in "abc":
        w, h = 210, 250; W = Image.new("RGB", (118 + w * 8 + 8, 84 + h * 6 + 8), BG); d = ImageDraw.Draw(W); d.text((10, 8), f"VFX đòn thường, 6 họ × 8 bậc (thời điểm {pt})", font=f3, fill=TX)
        for t in range(8): d.text((122 + t * w, 56), f"Bậc {t+1}", font=f1, fill="#ffe08a")
        for r, f in enumerate(HO):
            d.text((8, 84 + r * h + h // 2), TEN[f], font=f1, fill=TX)
            for t in range(1, 9): n = f"96_{f}_{t}_{pt}.png"; cell(W, crop(IDX[n]) if n in IDX else "", 118 + (t - 1) * w, 84 + r * h, w, h)
        W.save(f"{OUT}/vfx-don-thuong-{pt}.jpg", quality=88); print("vfx", pt, W.size)
    w, h = 210, 250; W = Image.new("RGB", (118 + w * 8 + 8, 60 + h * 6 + 8), BG); d = ImageDraw.Draw(W); d.text((10, 8), "VFX kỹ năng, 8 khung theo thời gian", font=f3, fill=TX)
    for r, f in enumerate(HO):
        sk_ = D["WP-" + f + "-1"]["cong_dung"].split("đi kèm: ")[1].split(".")[0]; d.text((8, 60 + r * h + h // 2 - 20), TEN[f], font=f1, fill="#ffe08a"); d.text((8, 60 + r * h + h // 2 + 2), cut(d, sk_, f2, 108), font=f2, fill=TX)
        ps = sorted((k for k in IDX if k.startswith(f"97_{f}_")), key=lambda k: int(k[:-4].split("_")[-1])); ps = [ps[round(i * (len(ps) - 1) / 7)] for i in range(8)] if len(ps) > 7 else ps
        for c, n in enumerate(ps): cell(W, crop(IDX[n]), 118 + c * w, 60 + r * h, w, h)
    W.save(f"{OUT}/vfx-ky-nang.jpg", quality=88); print("vfx kn", W.size)
