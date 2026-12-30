#!/usr/bin/env bash
# Một chỗ đo duy nhất (bash xepdo.sh chay_het.sh), một Godot mỗi lúc; gọi lại là chạy tiếp.
cd ~/lam_viec/ph_b432/plan6/chien_dau; export TRONG_CHO=1
for p in "viec3_san viec3_san" "viec4 viec4" "viec3_dem viec3_dem"; do set -- $p; python3 chay.py $1.json $2.jsonl 1; done
[ -f luu/ngay23_chuan.json ] || for d in 21 23; do XDG_DATA_HOME=$(mktemp -d /tmp/e6_XXXX) ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --headless --fixed-fps 60 --path ~/lam_viec/ph_b432/g_cb/game res://tests/do_dem.tscn -- ngay=$d do=chuan seed=7 xuat=$PWD/luu/ngay${d}_chuan.json >/dev/null 2>&1; done
python3 chay.py viec2.json viec2.jsonl 1
echo HET
