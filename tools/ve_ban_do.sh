#!/bin/bash
# Dung lai anh nen man Ban do tu model trong game. Dung: tools/ve_ban_do.sh [so chang 0-4] [thu muc ra]
cd "$(dirname "$0")/../game" || exit 1
G="${GODOT:-$HOME/Applications/godot/Godot_v4.7.2-stable_linux.x86_64}"
timeout "${T:-100}" xvfb-run -a -s "-screen 0 640x480x24" "$G" --path . --resolution 320x240 --audio-driver Dummy res://tests/ve_ban_do.tscn -- "k=${1:--1}" "out=${2:-res://assets/ui/art}"
# anh vua dung con choi: ha mau cho diu mat
O="${2:-res://assets/ui/art}"; O="${O#res://}"
for i in 1 2 3 4 5; do { [ "${1:--1}" = -1 ] || [ "$1" = $((i-1)) ]; } && python3 ../tools/ui/diu_ban_do.py "$O/map_$i.png" "$O/map_$i.png"; done; true
