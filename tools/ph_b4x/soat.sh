#!/bin/bash
# soat.sh <cây> [file gd...]: chỉ soát cú pháp, in lỗi gốc, không chạy game (dưới một phút)
cd ~/lam_viec/ph_b4x; S=/home/tiennh/lam_viec/ph_b4x/tam; T=$(mktemp -d $S/t.XXXX); trap 'rm -rf "$T"' EXIT
XDG_DATA_HOME=$T timeout 60 ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --headless --path $1/game --check-only --script ${2:-res://scripts/turtle/turtle_world.gd} 2>&1 | grep -a -A1 "Parse Error\|Compile Error" | grep -v "^--" | paste - - | grep -v "external class member\|depended scripts\|Could not parse global\|Could not resolve class" | sed 's/SCRIPT ERROR: //' | sort -u | cut -c1-260 | head -8
