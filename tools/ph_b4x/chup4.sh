#!/bin/bash
# chup4.sh <cây> <thư mục ra> <đòn,đòn> [tham số]: chụp dải 16 khung của phong_vfx, mỗi lượt Godot một nhóm đòn
S=/home/tiennh/lam_viec/ph_b4x/tam; T=$(mktemp -d $S/t.XXXX); trap 'rm -rf "$T"' EXIT; export XDG_DATA_HOME=$T; mkdir -p "$2"
bash ~/lam_viec/ph_b4x/xep.sh timeout 110 xvfb-run -a -s "-screen 0 1280x1400x24" ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --path ~/lam_viec/ph_b4x/$1/game --resolution 540x960 --fixed-fps 30 --audio-driver Dummy res://tests/phong_vfx.tscn -- don=$3 out=$2 "${@:4}" 2>&1 | grep -a "SCRIPT ERROR\|SHADER ERROR\|Parse\|ERROR: .*shader\|^DO" -A2 | head -12
