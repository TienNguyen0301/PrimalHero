#!/bin/bash
# canh.sh <cây> <cảnh> <file.jpg>: chụp 15 nhịp của một cảnh diễn
cd ~/lam_viec/ph_b4x; T=$(mktemp -d /home/tiennh/lam_viec/ph_b4x/tam/t.XXXX); trap 'rm -rf "$T"' EXIT; export XDG_DATA_HOME=$T
bash xep.sh timeout 200 xvfb-run -a -s "-screen 0 800x1400x24" ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --path $1/game --resolution ${RES:-405x720} --fixed-fps ${FPS:-20} res://tests/b4x_canh.tscn -- $T $2 > log/canh_$2.log 2>&1
grep -a "cảnh\|cờ:\|SCRIPT ERROR\|Parse Error" -A1 log/canh_$2.log | head; ffmpeg -v error -y -pattern_type glob -i "$T/c_*.jpg" -vf "scale=300:-1,tile=8x2" -frames:v 1 -q:v 3 $3
