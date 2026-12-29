#!/usr/bin/env bash
# xep.sh <lệnh...>: chờ tới lượt rồi mới chạy một lệnh có Godot. Cả máy tối đa 3 lượt cùng lúc; thời gian chờ không tính vào timeout của lệnh bên trong
S=~/lam_viec/ph_b432/slot; mkdir -p $S
while :; do for i in 1 2 3; do exec 9>$S/$i; flock -n 9 && { "$@" 9>&-; exit $?; }; done; sleep 0.4; done
