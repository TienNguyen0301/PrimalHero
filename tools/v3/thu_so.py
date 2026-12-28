"""Chép chỗ ngồi và chỗ đặt mí mắt của thú cưỡi vào game/data/mounts.json. Chạy: python3 tools/v3/thu_so.py <thư mục chứa mount_*.json do props_ph_thu.py ghi ra>
Lợn Gai, Tê Giác lấy số từ props_ph_v4b.py; các con còn lại lấy từ file .json."""
import json, sys, os, glob
import os, sys
if not os.environ.get("SINH_THU"):  # khoá: JSON đang có mới là nguồn chuẩn, chạy thẳng sẽ ghi đè lệch
    sys.exit("Đang khoá. Xem thử: python3 tools/sinh.py thu_so")
P = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../../game/data/mounts.json"); d = json.load(open(P)); I = d["items"]
def g(v, k=1.0): return [round(v[0] * k, 4), round(v[2] * k, 4), round(-v[1] * k, 4)]
I["boar"]["eye"] = dict(p=g((.355, -1.63, 1.42), .58), n=g((.42, -1, .12)), r=round(.125 * .58, 4), lid="#8a5c3a")
I["rhino"]["eye"] = dict(p=g((.515, -1.545, 1.27), .60), n=g((.72, -1, .10)), r=round(.150 * .60, 4), lid="#8d8496")
for f in sorted(f for f in glob.glob(sys.argv[1] + "/mount_*.json") if not f.endswith("_khan.json")): q = json.load(open(f)); I[os.path.basename(f)[6:-5]].update(q)
json.dump(d, open(P, "w"), ensure_ascii=False, indent=1); print(len([1 for v in I.values() if "eye" in v]), "con có mí mắt")
