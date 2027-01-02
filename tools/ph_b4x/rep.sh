#!/bin/bash
# rep.sh <cây> <cảnh> <số>: chạy một cảnh chụp nhỏ để bắt lỗi font
cd ~/lam_viec/ph_b4x; S=/home/tiennh/lam_viec/ph_b4x/tam; T=$(mktemp -d $S/t.XXXX); trap 'rm -rf "$T"' EXIT; export XDG_DATA_HOME=$T
bash xep.sh timeout 170 xvfb-run -a -s "-screen 0 800x1400x24" ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --path $1/game --resolution 200x356 --fixed-fps 8 res://tests/b4x_canh.tscn -- $T $2 > log/rep_$2_$3.log 2>&1
echo "$2 $3: $(grep -a -c 'SCRIPT ERROR' log/rep_$2_$3.log) lỗi; $(grep -a -n 'bắt đầu\|SCRIPT ERROR' log/rep_$2_$3.log | head -2 | cut -c1-90 | tr '\n' '|')"
