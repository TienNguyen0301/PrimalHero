#!/bin/bash
# mo47.sh <ngày bắt đầu> <seed>: bot không đọc chữ, chơi tới hết bản thử
cd ~/lam_viec/ph_b4x; S=/home/tiennh/lam_viec/ph_b4x/tam; T=$(mktemp -d $S/t.XXXX); trap 'rm -rf "$T"' EXIT
XDG_DATA_HOME=$T timeout 240 ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --headless --fixed-fps 60 --path bay/game res://tests/bot_b4x.tscn -- mode=play tu=$1 seed=$2 kieu=mo khongchu=1 max=900 > log/mo47_$1_$2.log 2>&1
echo "## từ ngày $1 seed $2"; grep -a "GIỮ\|THUA\|KET THUC\|LOAY\|SCRIPT" log/mo47_$1_$2.log | uniq -c | cut -c1-210
