#!/bin/bash
# chupd.sh: chụp các dấu đất trên bốn nền, ngày và đêm, vào log/dau/
cd ~/lam_viec/ph_b4x; S=/home/tiennh/lam_viec/ph_b4x/tam; rm -rf log/dau; mkdir -p log/dau/n log/dau/d
for m in n d; do T=$(mktemp -d $S/t.XXXX); ( XDG_DATA_HOME=$T timeout 120 bash xep.sh xvfb-run -a -s "-screen 0 1280x1400x24" ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --path tien/game --resolution 720x960 --fixed-fps 30 --audio-driver Dummy res://tests/chup_dau.tscn -- out=$PWD/log/dau/$m dem=$([ $m = d ] && echo 1) 2>&1 | grep -a "ERROR\|KET\|at: .*gd\|error" | head -12; rm -rf $T ) & done; wait; ls log/dau/*
