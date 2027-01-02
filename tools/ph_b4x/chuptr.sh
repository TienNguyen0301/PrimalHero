#!/bin/bash
# chuptr.sh "<15 27 40 45>" [tham số]: chụp đêm trùm vào log/trum/<ngày>/
cd ~/lam_viec/ph_b4x; S=/home/tiennh/lam_viec/ph_b4x/tam; NG=$1; shift
for n in $NG; do T=$(mktemp -d $S/t.XXXX); O=$PWD/log/trum/$n; rm -rf $O; mkdir -p $O; ( XDG_DATA_HOME=$T timeout ${TM:-200} bash xep.sh xvfb-run -a -s "-screen 0 1280x1400x24" ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --path tien/game --resolution ${RES:-405x720} --fixed-fps 20 --audio-driver Dummy res://tests/chup_trum.tscn -- mode=play tu=$n den=$n out=$O "$@" > log/trum/$n.txt 2>&1; echo "== $n"; grep -a "ERROR\|TRUM\|KET\|at: .*gd" log/trum/$n.txt | head -14 | cut -c1-220; rm -rf $T ) & done; wait
