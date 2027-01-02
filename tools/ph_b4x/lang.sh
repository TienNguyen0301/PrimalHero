#!/usr/bin/env bash
# lang.sh <nhãn> <tham số lang...>: chụp bếp trong làng thật → <scratch>/lab/lang_<nhãn>.png
S=/home/tiennh/lam_viec/ph_b4x/tam; N=$1; shift; T=$(mktemp -d $S/labt.XXXX); trap 'rm -rf "$T"' EXIT; export XDG_DATA_HOME=$T
bash ~/lam_viec/ph_b4x/xep.sh xvfb-run -a -s "-screen 0 800x1000x24" timeout 260 ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --path ~/lam_viec/ph_b4x/vfx/game --resolution 450x800 --fixed-fps 24 res://tests/vfx_lab/lang.tscn -- ra=$T/k "$@" > $T/log 2>&1; grep -a "LANG \|SCRIPT ERROR\|Parse\|^ERROR\|at: " $T/log | head -12
mkdir -p $S/lab/lang_$N; cp $T/k_*.jpg $S/lab/lang_$N/; ffmpeg -v error -y -pattern_type glob -i "$T/k_*.jpg" -vf "crop=iw*.56:ih*.40:iw*.20:ih*.18,scale=420:-2,tile=3x2" -frames:v 1 $S/lab/lang_$N.png
