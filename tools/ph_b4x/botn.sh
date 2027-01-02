#!/bin/bash
# botn.sh "<ngày> <ngày>…" [tham số]: bot chơi từng ngày riêng, song song theo lượt Godot
cd ~/lam_viec/ph_b4x; NG=$1; shift
for n in $NG; do (T_MAX=${TM:-170} bash xep.sh bash t.sh bay bot_b4x tu=$n den=$n mode=play max=${MX:-330} "$@" > log/s$n.txt 2>&1) & done; wait
for n in $NG; do echo "##### ngày $n"; grep -a "rc=\|SCRIPT\|at:" log/s$n.txt | head -8; grep -a "bước\|xong \|vào đêm\|hết đêm\|THUA\|KET THUC\|săn .* giây" log/t_bot_b4x_tu=$n.log | head -${DG:-18} | cut -c1-170; done
