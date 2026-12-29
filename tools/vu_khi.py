#!/usr/bin/env python3
# Sinh phần "fam" trong game/data/weapons.json: 6 loại vũ khí × 8 bậc (docs/Y_TUONG_VU_KHI_8_BAC.md).
# Sửa số, tên, mô tả ở đây rồi chạy lại: python3 tools/vu_khi.py. Đừng sửa tay phần "fam" trong json.
import json, os
P = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../game/data/weapons.json")

# bậc: (tên bộ, màu khung, hiệu ứng ghép vào đòn đánh, màu trúng, màu vệt, câu mô tả)
SETS = [
    ("Gỗ Đá", "#9aa3a8", {}, "#fff0b8", "#ffd98f", ""),
    ("Xương", "#6fbf4a", {"knock_add": 0.7}, "#ffe0a8", "#e8dcc0", "Hất văng nhẹ"),
    ("Pha Lê", "#3f8fe0", {"element": "ice"}, "#a8ecff", "#9fe4ff", "Làm chậm"),
    ("Sừng Sét", "#9a55e0", {"chain": 3}, "#fff27a", "#c9a6ff", "Giật lan 3 con"),
    ("Than Lửa", "#f0922e", {"element": "fire"}, "#ff9a3a", "#ff7a24", "Đốt cháy"),
    ("Nham Thạch", "#d8423a", {"element": "fire", "radius_add": 0.7, "cloud": 2.5, "gas": "burn"}, "#ff7a3a", "#ff5a24", "Nổ rộng, để lại đất nóng"),
    ("Ngọc Cổ", "#25b39a", {"jade": 1, "radius_add": 0.7}, "#7ff0c8", "#5fe0b8", "Bắn kèm viên ngọc tự tìm quái"),
    ("Cự Thú", "#f0a08a", {"spirit": 6}, "#ffe08a", "#ffd35a", "Cứ 6 phát, hồn cự thú lao ra"),
]
# giá Vỏ Sò mỗi cấp và số Lõi Thú để tiến hoá lên bậc kế
COST = [8, 10, 12, 20, 24, 32, 34, 34]
CORE = [2, 3, 4, 5, 6, 8, 10]
# mốc mở bậc 2 tới 8: cờ trong bản lưu làng, và tên con phải hạ
GATE = [["won", "Vua Sừng Đá"], ["meo", "Bọ chúa"], ["won2", "Thạch Vương"], ["veo", "Thằn lằn than đầu đàn"], ["won3", "Gùm"], ["gam", "Bọ bazan khổng lồ"], ["won4", "Hoả Gầm"]]

# loại: tên, kiểu bay (stone: bám mục tiêu; bomb: rơi xuống nổ), số gốc, kỹ năng, nội tại
FAM = {
    "sling": dict(name="Ná", kind="stone", base_damage=20, cooldown=0.8, radius=0.0, speed=18, arc=0.35, fly="tumble", size=0.8, skill="boulder", hero="roc", passive=dict(k="stun", every=5, sec=0.7), ptext="Phát thứ 5 làm choáng"),
    "spear": dict(name="Lao", kind="bomb", base_damage=30, cooldown=1.6, radius=2.0, speed=13, arc=1.3, fly="arrow", size=0.85, skill="javelins", hero="bup", passive=dict(k="big", mult=1.3), ptext="Đau hơn 30% với đầu đàn và trùm"),
    "bow": dict(name="Cung", kind="stone", base_damage=18, cooldown=0.85, radius=0.0, speed=22, arc=0.25, fly="arrow", size=0.95, skill="rain", hero="veo", passive=dict(k="pierce", n=1, mult=0.6), ptext="Tên xuyên thêm 1 con"),
    "xbow": dict(name="Nỏ", kind="stone", base_damage=36, cooldown=1.5, radius=1.2, speed=19, arc=0.3, fly="arrow", size=1.15, knock=1.4, skill="volley", hero="gam", passive=dict(k="push", add=0.9), ptext="Hất văng xa hơn"),
    "rang": dict(name="Boomerang", kind="bomb", base_damage=17, cooldown=1.6, radius=1.6, speed=11, arc=0.5, fly="flat", size=1.0, skill="whirl", hero="meo", passive=dict(k="back", mult=1.2), ptext="Lượt bay về trúng thêm lần nữa, đau hơn 20%"),
    "blow": dict(name="Ống thổi", kind="bomb", base_damage=15, cooldown=1.8, radius=1.7, speed=18, arc=0.5, fly="arrow", size=1.2, element="poison", skill="darts", hero="", passive=dict(k="spread", r=2.6), ptext="Quái dính độc chết thì lây sang con bên"),
}
NAMES = {
    "sling": ["Ná Gỗ", "Ná Hàm Thú", "Ná Băng Nhũ", "Ná Sừng Đôi", "Ná Than Hồng", "Ná Miệng Núi", "Ná Mặt Nạ", "Ná Cụ Rùa"],
    "bow": ["Cung Cành Cây", "Cung Xương Sườn", "Cung Băng", "Cung Sừng Sét", "Cung Phượng Tro", "Cung Lưỡi Dung Nham", "Cung Trăng Ngọc", "Cung Hươu Thần"],
    "xbow": ["Nỏ Gỗ", "Nỏ Xương", "Nỏ Pha Lê", "Nỏ Trống Sấm", "Nỏ Thần Lửa", "Nỏ Núi Lửa", "Nỏ Thần Điện", "Nỏ Ba Sừng"],
    "spear": ["Lao Đá", "Lao Nanh", "Lao Băng", "Lao Lôi", "Lao Lửa", "Lao Địa Tâm", "Lao Tế Thần", "Lao Ma Mút"],
    "blow": ["Ống Tre", "Ống Xương Rỗng", "Ống Nấm Băng", "Ống Sét Cóc", "Ống Khói Lửa", "Ống Lưu Huỳnh", "Ống Sáo Cổ", "Ống Rồng Sấm"],
    "rang": ["Boomerang Gỗ", "Boomerang Xương", "Boomerang Băng", "Boomerang Rìu Sấm", "Boomerang Cánh Lửa", "Boomerang Lưỡi Núi", "Boomerang Nhật Thực", "Boomerang Tê Tê"],
}
GIU = {("sling", 5): {"chain": 2}, ("bow", 5): {"chain": 2}}  # hiệu ứng bậc trước giữ lại một phần (B3.2 D4); bậc 7 giữ bán kính nổ của bậc 6 (D3) nằm ngay trong SETS
SHOT = {"sling": "pr_ball", "bow": "pr_arrow", "xbow": "pr_bolt", "blow": "pr_dart"}  # lao và boomerang bay chính nó
WAY = {"sling": "Bắn sỏi từng con, nhịp nhanh", "spear": "Cắm xuống, đau cả vùng", "bow": "Bắn nhanh, tên bay xa", "xbow": "Chậm mà nặng, hất văng cả đám", "rang": "Bay vòng, trúng cả lúc đi lẫn lúc về", "blow": "Phi tiêu độc, ngấm cả bầy"}


# Mốc nhận từng loại (B2), theo thứ tự nhận. Ná có từ đầu. "flag" là cờ cốt truyện; "day" là sớm nhất; "sure" là ngày trao kể cả chưa có bàn chế tạo.
UNLOCK = {
    "spear": dict(day=2, sure=6, need="Xây bàn chế tạo, từ ngày 2"),
    "bow": dict(flag="won", need="Hạ Vua Sừng Đá"),
    "rang": dict(flag="meo", need="Cứu Mèo ở Hang Pha Lê"),
    "blow": dict(flag="won2", need="Hạ Thạch Vương"),
    "xbow": dict(flag="won3", need="Hạ Gùm"),
}

def build():
    out = {}
    for k, f in FAM.items():
        t = []
        for i, (sn, _c, fx, hit, trail, say) in enumerate(SETS):
            o = dict(name=NAMES[k][i], icon=f"wp_{k}_{i + 1}", model=f"wp_{k}_{i + 1}", tier=i + 1, hit=hit, trail=trail, desc=WAY[k] + (". " + say if say else ""))
            o["shot"] = f"{SHOT[k]}_{i + 1}" if k in SHOT else o["model"]
            e = dict(fx) | GIU.get((k, i + 1), {})
            if k == "blow" and "element" in e: e["also"] = e.pop("element")  # ống thổi luôn có độc, hiệu ứng của bậc cộng thêm
            r = e.pop("radius_add", 0.0)
            if r: o["radius"] = round(f["radius"] + r, 2)
            kn = e.pop("knock_add", 0.0)
            if kn: o["knock"] = round(f.get("knock", 0.5) + kn, 2)
            t.append(o | e)
        out[k] = dict(range=6.0, one=True, element="") | f | dict(tiers=t)
    return out


if __name__ == "__main__":
    d = json.load(open(P, encoding="utf-8"))
    d["fam"] = build()
    d["fam_order"] = ["sling", "spear", "bow", "xbow", "rang", "blow"]
    d["fam_set"] = [dict(name=s[0], color=s[1]) for s in SETS]
    d["fam_rule"] = dict(step=10, per_level=0.025, evolve=1.10, glow=5, side_cd=2.0, love=1.15, cost=COST, core=CORE, gate=GATE, unlock=UNLOCK)
    json.dump(d, open(P, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
    print(sum(len(q["tiers"]) for q in d["fam"].values()), "món")
