#!/usr/bin/env bash
# show.sh <số mục> <biến thể> <nhãn> [dem=1]: chụp phòng bày, 20 khung/giây → $S/lab/<nhãn>.jpg
S=/home/tiennh/lam_viec/ph_b4x/tam; T=$(mktemp -d $S/labt.XXXX); trap 'rm -rf "$T"' EXIT; export XDG_DATA_HOME=$T; rm -rf "$S/lab/${3:?}"
xvfb-run -a -s "-screen 0 800x1000x24" timeout 75 ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --path ~/lam_viec/ph_b4x/vfx/game --resolution 540x960 --fixed-fps 20 --audio-driver Dummy res://tests/vfx_show/quay.tscn -- phong=show kich=$1 bt=$2 quay=${Q:-0.78} buoc=0.05 ra=$S/lab/$3 $4 2>&1 | grep -a "SAN\|SCRIPT ERROR\|SHADER ERROR" -A1 | head -8
ffmpeg -v error -y -pattern_type glob -i "$S/lab/$3/*.jpg" -vf "crop=540:470:0:180,scale=300:-1,tile=8x${R:-2}" -frames:v 1 -q:v 3 $S/lab/$3.jpg; rm -rf "$S/lab/$3"
