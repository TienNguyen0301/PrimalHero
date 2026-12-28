#!/usr/bin/env bash
# đồ cự thú: đổi từng món trong một ô rồi đo cùng đêm, AFK (dung), 3 seed
S=$SCRATCH; G=~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64; cd $S/sau/game
run(){ x=$(mktemp -d -p $S/tg); XDG_DATA_HOME=$x timeout 600 $G --headless --fixed-fps 60 --path . res://tests/do_dem.tscn -- "$@" 2>&1 | grep -a '^DEM \|SCRIPT ERROR' | head -1; rm -rf $x; }
for d in 26 39; do
  run ngay=$d do=chuan xuat=$S/tg/goc$d.json seed=7 >/dev/null
  python3 -I - $S/tg $d <<'PY'
import json,sys
D,d=sys.argv[1],sys.argv[2]; o=json.load(open(f"{D}/goc{d}.json"))
print("ngày",d,"đang mặc",o["tworn"],"cấp",o["tgear"],file=sys.stderr)
alt={"shell":{"shell_spike","shell_plate"},"head":{"head_horn","head_crown"},"feet":{"feet_spike","feet_stone"},"back":{"back_catapult","back_ballista"}}
json.dump(o,open(f"{D}/v_{d}_goc.json","w"))
for slot,ids in alt.items():
    other=(ids-{o["tworn"].get(slot)}) & set(o["tgear"])
    for i in other:
        p=json.loads(json.dumps(o)); p["tworn"][slot]=i; json.dump(p,open(f"{D}/v_{d}_{i}.json","w"))
p=json.loads(json.dumps(o)); p["tworn"]={}; json.dump(p,open(f"{D}/v_{d}_khong.json","w"))
PY
  for f in $S/tg/v_${d}_*.json; do n=$(basename $f .json); for s in 7 11 23; do echo "$n $(run ngay=$d do=file file=$f cach=dung seed=$s)"; done; done
done > $S/tg/kq.txt
python3 -I - $S/tg/kq.txt <<'PY'
import json,sys,collections
r=collections.defaultdict(list)
for l in open(sys.argv[1]):
    n,_,j=l.strip().partition(" DEM ")
    if j: r[n].append(json.loads(j))
    else: print("lỗi:",l.strip()[:200])
for n,v in r.items():
    print(n, "thắng %d/%d"%(sum(x["giu"] for x in v),len(v)), "lều min",[x["leu_min"] for x in v], "giây",[round(x["dem_s"]) for x in v], "máu hero mất",[x["mat_mau"] for x in v])
PY
