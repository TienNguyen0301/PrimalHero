#!/usr/bin/env bash
# Dung model tu to nhieu goc: turn_run.sh <thu muc to> <thu muc ra> <ten...>   (3 may cung luc)
cd "$(dirname "$0")" || exit 1; SRC=$1; export SRC OUT=$2; shift 2; mkdir -p "$OUT"
one() { python3 turn3d.py "$SRC/$1_turnaround.png" "$1" "$OUT/$1.npz" && o=$(python3 -c "from turn_cfg import CFG;print(CFG['$1']['out'].split('/')[-1])") && nice -n 5 timeout 200 blender -b -t 1 -P turn3d_bl.py -- "$OUT/$1.npz" "$1" "$OUT/$o.glb" 2>&1 | grep -E "^XONG|^RIG|Error|error|line [0-9]"; }
export -f one; printf '%s\n' "$@" | xargs -P3 -I{} bash -c 'one {}'
