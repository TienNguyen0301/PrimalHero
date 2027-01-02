#!/bin/bash
# nv.sh <nhãn> <phần>...: chụp màn Nhân vật (bot_rua mode=shots part=…)
cd ~/lam_viec/ph_b4x; S=/home/tiennh/lam_viec/ph_b4x/tam; O=$S/nv_$1; mkdir -p $O; shift
for p in "$@"; do (T=$(mktemp -d $S/t.XXXX); trap 'rm -rf "$T"' EXIT; XDG_DATA_HOME=$T timeout 300 bash xep.sh xvfb-run -a -s "-screen 0 1080x1920x24" ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --path bay/game --resolution 540x960 --fixed-fps 30 res://tests/bot_rua.tscn -- mode=shots part=$p out=$O > $O/$p.log 2>&1; grep -a "SCRIPT ERROR\|Parse Error\|  at: .*gd" $O/$p.log | sort | uniq -c | head -12) & done; wait; ls $O
