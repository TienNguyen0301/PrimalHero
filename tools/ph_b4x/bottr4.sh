#!/bin/bash
# bottr4.sh <cây> "<ngày…>" "<hạt giống…>": máy đánh từng đêm trùm, nhiều hạt; log riêng từng cặp
cd ~/lam_viec/ph_b4x; mkdir -p log/trum
mot() { T=$(mktemp -d /home/tiennh/lam_viec/ph_b4x/tam/t.XXXX); trap 'rm -rf "$T"' EXIT; XDG_DATA_HOME=$T timeout 170 ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --headless --fixed-fps 60 --path $1/game res://tests/bot_trum.tscn -- seed=$3 tu=$2 den=$2 mode=play hen=150 > log/trum/$1.$2.$3.log 2>&1; }
export -f mot
for n in $2; do for s in $3; do bash xep.sh bash -c 'mot "$@"' _ $1 $n $s & done; done; wait
for n in $2; do for s in $3; do f=log/trum/$1.$n.$s.log; echo "$n/$s: ngã $(grep -ac 'TRUM nga' $f) | $(grep -a 'TRUM ngay' $f | cut -c1-160) $(grep -a 'KET THUC\|SCRIPT ERROR' $f | cut -c1-80 | head -2 | tr '\n' ' ')"; done; done
