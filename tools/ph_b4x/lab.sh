#!/usr/bin/env bash
# lab.sh <cây> <phương pháp> <dem|ngay> [thêm tham số lab...]: chụp 8 khung, ghép thành một ảnh <scratch>/lab/<cây>_<pp>_<nền>.png
S=/home/tiennh/lam_viec/ph_b4x/tam; mkdir -p $S/lab; C=$1; P=$2; N=$3; shift 3; T=$(mktemp -d $S/labt.XXXX); trap 'rm -rf "$T"' EXIT; export XDG_DATA_HOME=$T
bash ~/lam_viec/ph_b4x/xep.sh xvfb-run -a -s "-screen 0 800x800x24" timeout 110 ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --path ~/lam_viec/ph_b4x/$C/game --resolution 400x400 --fixed-fps 24 res://tests/vfx_lab/lab.tscn -- pp=$P nen=$N ra=$T/k khung=8 buoc=0.125 gan=1 "$@" 2>&1 | grep -a "LAB \|SCRIPT ERROR\|Parse\|ERROR" | head
ffmpeg -v error -y -pattern_type glob -i "$T/k_*.jpg" -vf "tile=4x2" -frames:v 1 $S/lab/${C}_${P}_$N.png
