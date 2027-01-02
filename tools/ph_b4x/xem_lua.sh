#!/usr/bin/env bash
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; export XDG_DATA_HOME=$T; S=/home/tiennh/lam_viec/ph_b4x/tam
xvfb-run -a -s "-screen 0 800x1000x24" timeout 90 ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --path ~/lam_viec/ph_b4x/vfx/game --resolution 480x480 --fixed-fps 20 res://tests/xem_lua.tscn -- $1 2>&1 | grep -i "error\|HONG" | head
ffmpeg -v error -y -pattern_type glob -i "$S/lua_*.jpg" -vf "select=lt(n\,8),tile=4x2" -frames:v 1 $S/lua_xem.png
