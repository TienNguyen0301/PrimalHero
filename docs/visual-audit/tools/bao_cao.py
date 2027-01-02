#!/usr/bin/env python3
"""Sinh ASSET_MANIFEST.csv, ASSET_REGEN_QUEUE.md, UI_UX_AUDIT.md, ASSET_AUDIT.md, VISUAL_CONSISTENCY.md từ findings.json và danh_muc.json.
python3 bao_cao.py <docs/visual-audit> <game> <danh_muc.json> <thư mục có meta_model.json>"""
import csv, json, os, sys, glob, collections, shutil
from PIL import Image
V, G, DM, R = sys.argv[1:5]; A = json.load(open(DM)); D = {a["id"]: a for a in A}; FS = json.load(open(f"{V}/findings.json"))
for i, c in json.load(open(f"{V}/tools/ghi_de.json")).items(): D[i]["cong_dung"] = c  # công dụng viết tay cho asset mà danh_muc.py chỉ đọc được số
META = {}
for p in glob.glob(f"{R}/*/meta_model.json"): META.update(json.load(open(p)))
MUC = ["P0", "P1", "P2", "P3"]; FS.sort(key=lambda f: (MUC.index(f["muc"]), f["id"]))
LOAI = {"ui": "Lỗi UI, sửa source", "data": "Lỗi dữ liệu/mô tả", "model": "Lỗi model", "icon": "Lỗi icon/texture", "anim": "Lỗi animation", "vfx": "Lỗi VFX", "tham_my": "Đề xuất thẩm mỹ"}
def sheets(a):
    i, n = a["id"], a["nhom"]; p = i.split("-"); k = lambda nh: [x["id"] for x in A if x["nhom"] in nh]
    o = {"Vũ khí": [f"vu-khi-{p[1]}"], "Đạn": ["dan-theo-bac"], "Kỹ năng": ["icon-ky-nang-the"], "Thẻ nét": ["icon-ky-nang-the"], "Thẻ số": ["icon-ky-nang-the"], "Trang bị": [f"trang-bi-{p[1]}", "trang-bi-mac-tron-bo"],
         "Cự thú": ["cu-thu"], "Đồ cự thú": ["do-cu-thu"], "Skin": ["skin"], "Trang trí": ["icon-cua-hang-su-kien"], "Rương": ["icon-cua-hang-su-kien"], "Gói cửa hàng": ["icon-cua-hang-su-kien"], "Sự kiện": ["icon-cua-hang-su-kien"],
         "Icon giao diện": ["icon-giao-dien"], "Icon cũ": ["icon-cu"], "Khung giao diện": ["khung-giao-dien"], "Tranh, chân dung": ["tranh-chan-dung"], "Màn chờ, logo": ["tranh-chan-dung"], "Môi trường": ["moi-truong"],
         "Nhân vật": ["nhan-vat"], "Nhân vật phụ, phụ kiện": ["nhan-vat"], "Model cũ, hiệu ứng, dụng cụ": ["model-cu"]}.get(n)
    if n == "Thú cưỡi": o = [f"thu-cuoi-{k(['Thú cưỡi']).index(i)//7+1}"]
    if n in ("Quái", "Quái tinh anh", "Trùm"): o = [f"quai-trum-{k(['Quái','Quái tinh anh','Trùm']).index(i)//8+1}"]
    if n == "Công trình": bl = list(dict.fromkeys(x.split("-")[1] for x in k(["Công trình"]))); o = [f"cong-trinh-{bl.index(p[1])//7+1}"]
    if i.startswith("KD-"): return sorted(f"screenshots/tran/kieu-danh/{os.path.basename(x)}" for x in glob.glob(f"{V}/screenshots/tran/kieu-danh/*{p[1]}*")) or [x for x in ["screenshots/ui/d14/d14_09_cong_da.jpg"] if os.path.exists(f"{V}/{x}")]
    return [f"contact-sheets/{x}.jpg" for x in o or [] if os.path.exists(f"{V}/contact-sheets/{x}.jpg")]
def spec(a):
    s = []
    if a["icon"] and os.path.exists(f"{G}/../{a['icon']}"):
        im = Image.open(f"{G}/../{a['icon']}"); s.append(f"ảnh {im.width}×{im.height} {im.format} {im.mode}")
    if a["model"]:
        m = META.get(os.path.basename(a["model"])[:-4])
        if m: s.append(f"model {m.get('tris','?')} tam giác, texture {'/'.join(m.get('tex', [])) or 'màu đỉnh'}, cỡ {'×'.join(str(round(v, 2)) for v in m.get('size', []))} m")
    return "; ".join(s)
by = collections.defaultdict(list); regen = {}
for f in FS:
    for i in f["asset_ids"]: assert i in D, (f["id"], i); by[i].append(f)
    for t in f.get("tao_lai") or []: assert t["asset_id"] in D or t["asset_id"].startswith("NEW-"), (f["id"], t["asset_id"]); regen.setdefault(t["asset_id"], (f, t))
H = ["Asset ID", "Tên vật phẩm", "Nhóm asset", "Công dụng thực tế", "Mô tả trong game", "Cấp độ và độ hiếm", "Đường dẫn file nguồn", "Đường dẫn icon", "Đường dẫn model", "Scene sử dụng", "Đường dẫn ảnh đối chứng", "Vấn đề phát hiện", "Mức độ ưu tiên", "Loại asset cần tạo lại", "Thông số kỹ thuật", "Trạng thái nghiệm thu"]
def tspec(t): return f"{t['hinh_moi']} | kích thước {t['kich_thuoc']}; tỷ lệ {t['ty_le']}; nền {t['nen']}; góc nhìn {t['goc_nhin']}; định dạng {t['dinh_dang']}; turnaround: {t['turnaround']}"
with open(f"{V}/ASSET_MANIFEST.csv", "w", newline="", encoding="utf-8-sig") as o:
    w = csv.writer(o); w.writerow(H)
    for a in A + [dict(id=i, ten=t.get("ten", i), nhom="Asset mới đề xuất", cong_dung=f["tieu_de"], mo_ta="", cap="-", icon="", model="", nguon="chưa có", scene="; ".join(f.get("man", [])), dang_dung=False) for i, (f, t) in regen.items() if i not in D]:
        fs = by[a["id"]] or ([regen[a["id"]][0]] if a["id"] in regen else []); t = regen.get(a["id"])
        st = "Chờ nghiệm thu: đề xuất tạo lại" if t else ("Chờ nghiệm thu: sửa, không vẽ lại" if fs else ("Không thấy vấn đề" if a["dang_dung"] else "Không dùng trong mã, không chấm"))
        w.writerow([a["id"], a["ten"], a["nhom"], a["cong_dung"], a["mo_ta"], a["cap"], a["nguon"], a["icon"], a["model"], a["scene"], "; ".join(dict.fromkeys(sheets(a) + [x for f in fs for x in f["bang_chung"]])),
                    " | ".join(f"{f['id']}: {f['tieu_de']}" for f in fs), min((f["muc"] for f in fs), default=""), t[1]["loai"] if t else "", "; ".join(x for x in (spec(a), t and "YÊU CẦU MỚI: " + tspec(t[1])) if x), st])
def anh(f): return " ".join(f"[{os.path.basename(x)}]({x})" for x in f["bang_chung"])
def muc(f):
    s = f"### {f['id']} · {f['muc']} · {f['tieu_de']}\n- **Loại:** {LOAI[f['loai']]} · **Chắc chắn:** {f['chac']}" + (f" · **Kiểm chéo:** {f['kiem']}" if f.get("kiem") else "") + f"\n- **Thấy gì:** {f['mo_ta']}\n"
    if f["asset_ids"]: s += "- **Asset:** " + ", ".join(f"`{i}`" for i in f["asset_ids"]) + "\n"
    if f.get("man"): s += "- **Màn:** " + ", ".join(f["man"]) + "\n"
    s += f"- **Ảnh chứng:** {anh(f)}\n" + (f"- **Nguồn:** " + ", ".join(f"`{x}`" for x in f["nguon"]) + "\n" if f["nguon"] else "") + f"- **Đề xuất:** {f['de_xuat']}\n"
    for x in f["bang_chung"][:1]: s += f"\n<img src=\"{x}\" width=\"420\">\n"
    return s
def bang(fs): return "| Mã | Mức | Loại | Vấn đề | Vẽ lại? |\n|---|---|---|---|---|\n" + "\n".join(f"| {f['id']} | {f['muc']} | {LOAI[f['loai']]} | {f['tieu_de']} | {'Có (' + str(len(f['tao_lai'])) + ')' if f.get('tao_lai') else 'Không'} |" for f in fs) + "\n"
DAU = json.load(open(f"{V}/tools/loi_dau.json"))
for name, pre in (("UI_UX_AUDIT", "UI"), ("ASSET_AUDIT", "AS"), ("VISUAL_CONSISTENCY", "VC")):
    fs = [f for f in FS if f["id"].startswith(pre)]; c = collections.Counter(f["muc"] for f in fs)
    open(f"{V}/{name}.md", "w").write(DAU[name] + "\n\n## Tổng hợp\n" + f"{len(fs)} finding: " + ", ".join(f"{m} {c[m]}" for m in MUC) + "\n\n" + bang(fs) + "\n## Chi tiết\n\n" + "\n".join(muc(f) for f in fs))
q = sorted(regen.items(), key=lambda kv: (MUC.index(kv[1][0]["muc"]), kv[1][0]["id"])); os.makedirs(f"{V}/reference-assets", exist_ok=True); s = DAU["ASSET_REGEN_QUEUE"] + f"\n\nTổng: **{len(q)} asset**. Theo nhóm: " + ", ".join(f"{k} {v}" for k, v in collections.Counter((D[i]["nhom"] if i in D else "Asset mới") for i, _ in q).most_common()) + "\n"
for m in MUC:
    qq = [x for x in q if x[1][0]["muc"] == m]
    if not qq: continue
    s += f"\n## {m}\n"
    for n, (i, (f, t)) in enumerate(qq, 1):
        a = D.get(i); ref = []
        if a:
            if a["icon"]: shutil.copy(f"{G}/../{a['icon']}", f"{V}/reference-assets/{i}_goc{os.path.splitext(a['icon'])[1]}"); ref.append(f"{i}_goc{os.path.splitext(a['icon'])[1]}")
            if a["model"]:
                b = os.path.basename(a["model"])[:-4]; src = [f"nha_{i[3:].replace('-', '_')}_g.png"] if a["nhom"] == "Công trình" else [f"{b}_{g}.png" for g in "gqfsb"]
                for r in src:
                    p = glob.glob(f"{R}/*/{r}")
                    if p: Image.open(p[0]).save(f"{V}/reference-assets/{i}_{r}", optimize=True); ref.append(f"{i}_{r}")
        s += f"\n### {i} · {a['ten'] if a else t.get('ten', i)}\n- **Lý do:** {f['id']} ({f['muc']}): {f['tieu_de']}\n- **Công dụng thật:** {a['cong_dung'] if a else t.get('cong_dung', f['tieu_de'])}\n- **Cần làm:** {t['loai']}\n- **Hình mới phải thể hiện:** {t['hinh_moi']}\n- **Thông số:** {t['kich_thuoc']} · tỷ lệ {t['ty_le']} · nền {t['nen']} · góc nhìn {t['goc_nhin']} · {t['dinh_dang']}\n- **Turnaround sáu góc:** {t['turnaround']}\n"
        s += ("- **Hình hiện tại:** " + " ".join(f"<img src=\"reference-assets/{r}\" width=\"150\">" for r in ref) + "\n") if ref else "- **Hình hiện tại:** chưa có, " + anh(f) + "\n"
open(f"{V}/ASSET_REGEN_QUEUE.md", "w").write(s)
bad = [(f["id"], x) for f in FS for x in f["bang_chung"] if not os.path.exists(f"{V}/{x}")]; print("ảnh chứng thiếu:", bad)
c = collections.Counter(f["muc"] for f in FS); print("finding", len(FS), dict(c), "| loại", dict(collections.Counter(f["loai"] for f in FS)), "| tạo lại", len(q), dict(collections.Counter((D[i]["nhom"] if i in D else "mới") for i, _ in q)), "| asset", len(A))
