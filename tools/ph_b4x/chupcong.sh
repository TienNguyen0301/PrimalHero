#!/bin/bash
# chupcong.sh "<ngày …>": chụp cổng đá trên lưng ở từng ngày, song song
cd ~/lam_viec/ph_b4x; S=/home/tiennh/lam_viec/ph_b4x/tam
for n in $1; do (mkdir -p log/cong_$n; T=$(mktemp -d $S/t.XXXX); trap 'rm -rf "$T"' EXIT; XDG_DATA_HOME=$T timeout 90 bash xep.sh xvfb-run -a -s "-screen 0 1280x1400x24" ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --path tien/game --resolution 540x960 --fixed-fps 30 --audio-driver Dummy res://tests/chup_gieng.tscn -- mode=play tu=$n out=$PWD/log/cong_$n cong=1 thoi=1 > log/cong_$n.txt 2>&1; grep -a "SCRIPT ERROR\|CHUP" log/cong_$n.txt | head -4) & done; wait
