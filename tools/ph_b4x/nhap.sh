#!/bin/bash
# nhap.sh <cây>: nhập asset và class_name mới, in lỗi
T=$(mktemp -d /home/tiennh/lam_viec/ph_b4x/tam/t.XXXX); trap 'rm -rf "$T"' EXIT
XDG_DATA_HOME=$T timeout 110 ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --headless --path ~/lam_viec/ph_b4x/$1/game --import 2>&1 | grep -a "ERROR\|Parse" | sort -u | head
