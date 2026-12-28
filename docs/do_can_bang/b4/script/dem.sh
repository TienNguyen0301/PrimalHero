#!/usr/bin/env bash
# dem.sh <cây> <ngày> <build chuan|max|yeu> <cách choi|dung> <seed> [nha]
S=$SCRATCH; export XDG_DATA_HOME=$(mktemp -d -p $S); cd $S/$1/game
r=$(timeout 420 ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --headless --fixed-fps 60 --path . res://tests/do_dem.tscn -- ngay=$2 do=$3 cach=$4 seed=$5 ${6:+nha=$6} 2>&1)
rm -rf "$XDG_DATA_HOME"
line=$(echo "$r" | grep -a '^DEM ' | head -1); [ -n "$line" ] || line="DEM {\"loi\":true}"
echo "$1 ${6:-none} ${line#DEM }"
echo "$r" | grep -a 'SCRIPT ERROR' | head -2 >&2
