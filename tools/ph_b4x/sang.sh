#!/bin/bash
# sang.sh <ngày> [con]: chụp cảnh sáng rồi ghép tờ vào scratchpad/x/sang_<ngày>.jpg
S=/home/tiennh/lam_viec/ph_b4x/tam; T=$(mktemp -d $S/t.XXXX); O=$(mktemp -d $S/o.XXXX); trap 'rm -rf "$T" "$O"' EXIT
XDG_DATA_HOME=$T timeout 110 xvfb-run -a -s "-screen 0 1280x1400x24" ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --path ~/lam_viec/ph_b4x/bay/game --resolution 360x640 --fixed-fps 20 res://tests/xem_sang.tscn -- $1 $O $2 2>&1 | grep -a "SCRIPT" -A1 | sort | uniq -c | head -4
ffmpeg -v error -y -pattern_type glob -i "$O/s*.jpg" -vf "scale=216:-1,tile=10x$([ $1 = 7 ] && echo 3 || echo 3)" -frames:v 1 $S/x/sang_$1$2.jpg
