#!/bin/bash
# mau.sh <cây> <ảnh ra> <loai:ten>...: chụp bảng mẫu model
S=/home/tiennh/lam_viec/ph_b4x/tam; T=$(mktemp -d $S/t.XXXX); trap 'rm -rf "$T"' EXIT
XDG_DATA_HOME=$T timeout 50 xvfb-run -a -s "-screen 0 1280x1400x24" ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --path ~/lam_viec/ph_b4x/$1/game --resolution 900x1300 res://tests/xem_mau.tscn -- "${@:3}" ra=$2 2>&1 | grep -a "MAU\|ERROR\|  at:" | cut -c1-420
