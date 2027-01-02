#!/usr/bin/env bash
# phim.sh <nhãn> <cây> <đòn> [fps] [kieu=0|1|2 …]: quay đánh thật có tiếng → log/video/<nhãn>.mp4, in mốc TUNG/TRUNG/GUC theo số khung
S=/home/tiennh/lam_viec/ph_b4x/tam; N=$1; C=$2; D0=$3; F=${4:-30}; shift 4; T=$(mktemp -d $S/labt.XXXX); trap 'rm -rf "$T"' EXIT; export XDG_DATA_HOME=$T; L=~/lam_viec/ph_b4x/log/video; mkdir -p $L
bash ~/lam_viec/ph_b4x/xep.sh xvfb-run -a -s "-screen 0 1280x1400x24" timeout 280 ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --path ~/lam_viec/ph_b4x/$C/game --resolution 540x960 --fixed-fps $F --audio-driver Dummy --write-movie $T/a.avi res://tests/phong_vfx_quay.tscn -- don=$D0 "$@" > $T/log 2>&1
grep -a "SCRIPT ERROR\|Parse Error\|at: GD\|SHADER ERROR" $T/log | sort | uniq -c | head; D=$(grep -a BATDAU $T/log | awk '{print $2}'); echo "$N: $(grep -a "^TUNG\|^TRUNG\|^GUC" $T/log | awk -v d=$D '{print $1, $2-d}' | uniq | head -20 | tr '\n' ';')"
ffmpeg -v error -y -ss $(python3 -c "print(${D:-0}/$F)") -i $T/a.avi -c:v libx264 -crf 18 -pix_fmt yuv420p -c:a aac $L/$N.mp4
