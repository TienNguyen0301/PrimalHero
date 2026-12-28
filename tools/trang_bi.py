#!/usr/bin/env python3
"""Ghi 4 ô trang bị × 8 bậc vào game/data/gear.json (mục "rua" và "rule"). Chạy lại được nhiều lần.
Tên bộ, màu khung, trùm mở bậc dùng chung với vũ khí (weapons.json: fam_set, fam_rule.gate).
Bậc chưa có hình thì mượn hình cũ gần nhất và có "tam": true. Vẽ xong thì thêm số bậc vào HINH rồi chạy lại."""
import json, pathlib
P = pathlib.Path(__file__).resolve().parent.parent / "game/data/gear.json"
BO = ["Pha Lê", "Sừng Sét", "Than Lửa", "Nham Thạch", "Ngọc Cổ", "Cự Thú"]
# stats: [ở bậc 1 cấp 1, ở bậc 8 cấp 10]
O = {
    "hat": ("Mũ", "gr_hat", ["Mũ Lông Chim", "Mũ Sừng Xương"], {"crit": [0.05, 0.27], "dmg": [0.0, 0.23]}),
    "body": ("Giáp", "gr_armor", ["Áo Vai Lông", "Giáp Xương Sườn"], {"hp": [20, 140], "armor": [6, 52]}),
    "boots": ("Giày", "gr_boots", ["Ghệt Lông Thú", "Ghệt Ống Xương"], {"speed": [0.05, 0.27], "magnet": [0.4, 2.7]}),
    "neck": ("Bùa", "gr_charm", ["Bùa Răng Thú", "Bùa Xương"], {"rate": [0.06, 0.33], "dmg": [0.0, 0.20]}),
}
HINH = {k: list(range(1, 9)) for k in ("hat", "body", "boots", "neck")}  # số hình đang có

d = json.loads(P.read_text(encoding="utf-8"))
if "old" not in d:  # 12 món rời trước 28/12/2026: giữ lại để đổi file lưu cũ
    d["old"] = d["rua"]; d["old_per"] = d["per"]
rua = {}
for k, (ten, hinh, dau, st) in O.items():
    names = dau + ["%s %s" % (ten, b) for b in BO]; tiers = []
    for t in range(1, 9):
        n = t if t in HINH[k] else max(HINH[k][:3])
        q = {"tier": t, "name": names[t - 1], "icon": "%s_%d" % (hinh, n), "model": "%s_%d" % (hinh, n)}
        if n != t: q["tam"] = True
        tiers.append(q)
    rua[k] = {"slot": k, "stats": st, "tiers": tiers}
d["rua"] = rua
# cost: Vỏ Sò mỗi cấp theo bậc, bằng nửa vũ khí; mat: gỗ và đá để tiến hoá từ bậc i; hop: một lần tiến hoá đáng mấy cấp; bend < 1 thì các bậc đầu lên nhanh hơn
d["rule"] = {"cost": [4, 5, 6, 10, 12, 16, 17, 17], "mat": [15, 20, 30, 40, 50, 60, 70], "hop": 4, "bend": 0.7}
P.write_text(json.dumps(d, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
print("gear.json:", len(rua), "ô ×", 8, "bậc")
