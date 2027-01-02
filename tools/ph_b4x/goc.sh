#!/bin/bash
# goc.sh <cây> <ngày> <file ghép.jpg> x,z ...: chụp các chỗ bằng máy quay lúc chơi rồi ghép một ảnh
cd ~/lam_viec/ph_b4x; T=$(mktemp -d /home/tiennh/lam_viec/ph_b4x/tam/t.XXXX); trap 'rm -rf "$T"' EXIT; export XDG_DATA_HOME=$T
bash xep.sh timeout ${GOC_MAX:-90} xvfb-run -a -s "-screen 0 800x1400x24" ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --path $1/game --resolution 540x960 --fixed-fps 20 res://tests/b4x_goc.tscn -- $T $2 "${@:4}" > log/goc_$2.log 2>&1
grep -a "lượt vẽ\|SCRIPT ERROR\|Parse Error" -A1 log/goc_$2.log | grep -v "^--" | head -30
ffmpeg -v error -y -pattern_type glob -i "$T/g$2_*.jpg" -vf "scale=405:-1,tile=5x2" -frames:v 1 -q:v 3 $3
