#!/bin/bash
# chupg.sh [tham số]: chụp chuyến Giếng Đá ở cây tien vào log/gieng/
cd ~/lam_viec/ph_b4x; S=/home/tiennh/lam_viec/ph_b4x/tam; rm -rf log/gieng; mkdir -p log/gieng; T=$(mktemp -d $S/t.XXXX); trap 'rm -rf "$T"' EXIT
XDG_DATA_HOME=$T timeout 200 bash xep.sh xvfb-run -a -s "-screen 0 1280x1400x24" ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --path tien/game --resolution ${RES:-540x960} --fixed-fps 30 --audio-driver Dummy res://tests/${CANH:-chup_gieng}.tscn -- mode=play tu=${NG:-9} out=$PWD/log/gieng "$@" > log/gieng.txt 2>&1
grep -a "SCRIPT ERROR\|CHUP\|KET\|KHONG\|NODE\|==\|got\|  at: .*gd" log/gieng.txt | head -40; ls log/gieng
