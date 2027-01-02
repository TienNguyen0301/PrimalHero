#!/usr/bin/env bash
S=/home/tiennh/lam_viec/ph_b4x/tam/n1v3; T=$S/x_chup; mkdir -p $T; export XDG_DATA_HOME=$T; rm -f $S/*.jpg
xvfb-run -a -s "-screen 0 800x1400x24" timeout 400 ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --path ~/lam_viec/ph_b4x/level/game --resolution 270x480 --fixed-fps 12 res://tests/tam_chup.tscn > $S/x_log 2>&1
grep -i "mouth\|SCRIPT ERROR\|Parse" $S/x_log | head -30
cd $S && ffmpeg -v error -y -pattern_type glob -i '*.jpg' -vf "scale=${3:-220}:-1,tile=${1:-9x3}" -frames:v 1 ${2:-sheet}.png
