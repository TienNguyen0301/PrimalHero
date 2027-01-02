#!/bin/bash
# loi.sh <cây>: nhập dự án, in mọi lỗi cú pháp kèm file:dòng
T=$(mktemp -d /home/tiennh/lam_viec/ph_b4x/tam/t.XXXX); trap 'rm -rf "$T"' EXIT
XDG_DATA_HOME=$T timeout 200 ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --headless --path ~/lam_viec/ph_b4x/$1/game --import 2>&1 | grep -a -A1 "Parse Error\|Compile Error\|SHADER ERROR" | grep -v "^--" | paste - - | grep -v "depended scripts\|external class member\|Could not parse global\|Could not resolve class" | sed 's/SCRIPT ERROR: //;s/ *at: GDScript::reload//' | sort -u | head -30
