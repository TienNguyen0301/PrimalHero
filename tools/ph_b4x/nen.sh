#!/usr/bin/env bash
# nen.sh <ngay|dem> <mẫu,mẫu…> <ra> [glow=1…]: mỗi mẫu một hàng 8 khung → $S/lab/<ra>.png (một lượt Godot cho tất cả)
S=/home/tiennh/lam_viec/ph_b4x/tam; mkdir -p $S/lab; N=$1; M=$2; R=$3; shift 3; T=$(mktemp -d $S/labt.XXXX); trap 'rm -rf "$T"' EXIT; export XDG_DATA_HOME=$T
bash ~/lam_viec/ph_b4x/xep.sh xvfb-run -a -s "-screen 0 800x1000x24" timeout 100 ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --path ~/lam_viec/ph_b4x/vfx/game --resolution 540x960 --fixed-fps 15 res://tests/vfx_lab/nen.tscn -- mau=$M nen=$N ra=$T/k "$@" 2>&1 | grep -a "NEN \|SCRIPT ERROR\|Parse\|ERROR\|error" | sort -u | head -20
i=(); k=0; f=""; for m in ${M//,/ }; do ffmpeg -v error -y -pattern_type glob -i "$T/k_${m}_*.jpg" -vf "crop=300:270,tile=8x1" -frames:v 1 $T/h_$m.png; i+=(-i $T/h_$m.png); f="$f[$k]"; k=$((k+1)); done
if [ $k -gt 1 ]; then ffmpeg -v error -y "${i[@]}" -filter_complex "${f}vstack=inputs=$k" -frames:v 1 $S/lab/$R.png; else cp $T/h_$M.png $S/lab/$R.png; fi
