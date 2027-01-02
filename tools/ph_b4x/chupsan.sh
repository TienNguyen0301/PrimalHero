#!/bin/bash
# chupsan.sh <nhãn> <tham số…>: chụp chuyến phụ vào log/san_<nhãn>/
cd ~/lam_viec/ph_b4x; L=$1; shift; S=/home/tiennh/lam_viec/ph_b4x/tam; O=$PWD/log/san_$L; rm -rf $O; mkdir -p $O; T=$(mktemp -d $S/t.XXXX); trap 'rm -rf "$T"' EXIT
XDG_DATA_HOME=$T timeout ${TO:-110} bash xep.sh xvfb-run -a -s "-screen 0 1280x1400x24" ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --path ${CAY:-tien}/game --resolution 405x720 --fixed-fps 20 --audio-driver Dummy res://tests/chup_san.tscn -- mode=play out=$O "$@" > log/san_$L.txt 2>&1
grep -a "SCRIPT ERROR\|CHUP\|KET\|KHONG\|NODE\|==\|  at: .*gd" log/san_$L.txt | head -30; ls $O | tr '\n' ' '
