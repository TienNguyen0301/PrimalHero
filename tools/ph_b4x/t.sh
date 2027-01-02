#!/bin/bash
# t.sh <cây> <test> [tham số]: chạy một test không màn hình, in phần hỏng và dòng tổng
cd ~/lam_viec/ph_b4x; S=/home/tiennh/lam_viec/ph_b4x/tam; T=$(mktemp -d $S/t.XXXX); trap 'rm -rf "$T"' EXIT; L=log/t_$2${3:+_$3}.log
XDG_DATA_HOME=$T timeout ${T_MAX:-400} ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --headless --fixed-fps 60 --path $1/game res://tests/$2.tscn -- "${@:3}" > $L 2>&1 & P=$!
for i in $(seq 1 ${T_MAX:-400}); do sleep 1; kill -0 $P 2>/dev/null || break; if grep -qa "Parse Error\|Compile Error" $L || { case "$2" in test_gieng|test_san) :;; *) false;; esac && grep -a -A1 "SCRIPT ERROR" $L | grep -q "tests/$2.gd"; }; then sleep 1; kill $P; echo "HỎNG: lỗi cú pháp, dừng sớm"; break; fi; done; wait $P; rc=$?
echo "== $2 $3 rc=$rc"; grep -a "HONG\|HỎNG\|SCRIPT ERROR\|Parse Error\|^  *at: .*gd\|FAIL" $L | head -${N:-14} | cut -c1-260; grep -a "test, " $L | tail -1 | cut -c1-200
