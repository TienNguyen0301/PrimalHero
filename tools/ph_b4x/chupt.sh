#!/bin/bash
# chupn.sh "<ngày>…" [tham số]: chụp từng ngày, ghép một dải ảnh log/ngay/<ngày>.jpg
cd ~/lam_viec/ph_b4x; S=/home/tiennh/lam_viec/ph_b4x/tam; mkdir -p log/ngay; NG=$1; shift
mot() { n=$1; shift; T=$(mktemp -d $S/t.XXXX); trap 'rm -rf "$T"' EXIT; mkdir -p $T/o
XDG_DATA_HOME=$T timeout 150 xvfb-run -a -s "-screen 0 1280x1400x24" ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --path tien/game --resolution ${RES:-405x720} --fixed-fps 30 --audio-driver Dummy res://tests/chup_ngay.tscn -- mode=play tu=$n out=$T/o "$@" 2>&1 | grep -a "SCRIPT ERROR\|CHUP\|KET\|KHONG\|  at: .*gd" | head -6
ffmpeg -v error -y -pattern_type glob -i "$T/o/*.jpg" -vf "tile=${COT:-9}x1:padding=4" -frames:v 1 log/ngay/$n.jpg; }
export -f mot; export S
for n in $NG; do bash xep.sh bash -c 'mot "$@"' _ $n "$@" & done; wait
