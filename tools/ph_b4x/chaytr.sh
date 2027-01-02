#!/bin/bash
# chaytr.sh <cảnh> [tham số]: chạy một cảnh test không vẽ hình, tối đa 40 giây, in dòng quan trọng
cd ~/lam_viec/ph_b4x; T=$(mktemp -d /home/tiennh/lam_viec/ph_b4x/tam/t.XXXX); trap 'rm -rf "$T"' EXIT; c=$1; shift
XDG_DATA_HOME=$T timeout ${TM:-40} bash xep.sh ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --headless --path tien/game --fixed-fps 20 res://tests/$c.tscn -- "$@" 2>&1 | grep -a "ERROR\|CHUP\|KET\|at: .*gd\|TRUM" | head -${DG:-20} | cut -c1-200
