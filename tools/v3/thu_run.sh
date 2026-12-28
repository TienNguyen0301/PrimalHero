#!/usr/bin/env bash
# Dựng thú cưỡi mới: thu_run.sh <thư mục tờ> <thư mục ra> <mt_...>   (3 máy cùng lúc)
cd "$(dirname "$0")" || exit 1; export SRC=$1 OUT=$2; shift 2; mkdir -p "$OUT"
one() { nice -n 5 python3 turn3d.py "$SRC/$1_turnaround.png" "$1" "$OUT/$1.npz" && nice -n 5 timeout 200 blender -b -t 1 -P turn3d_bl.py -- "$OUT/$1.npz" "$1" "$OUT/mount_${1#mt_}.glb" 2>&1 | grep -E "^XONG|^RIG|^MAT|Error|error|line [0-9]"; }
export -f one; printf '%s\n' "$@" | xargs -P3 -I{} bash -c 'one {}'
