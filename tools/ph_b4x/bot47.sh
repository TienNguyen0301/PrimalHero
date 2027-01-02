#!/bin/bash
# bot47.sh <giây tối đa> <tham số thêm...>: bot chơi ngày 4..7 song song, mỗi ngày một lượt, in nhật ký gọn
cd ~/lam_viec/ph_b4x; X=$1; shift
for n in ${NG:-4 5 6 7}; do (T_MAX=$X bash xep.sh bash t.sh bay bot_b4x tu=$n mode=play max=${MX:-260} "$@" > log/s$n.txt 2>&1) & done; wait
for n in ${NG:-4 5 6 7}; do echo "##### ngày $n"; cat log/s$n.txt; grep -a "bước\|xong\|đêm\|ngày\|KET\|LOAY" log/t_bot_b4x_tu=$n.log | head -${DG:-22} | cut -c1-200; done
