#!/bin/bash
# bottr.sh "<15 27 40 45>" [tham số]: máy đánh đêm trùm, mỗi đêm một Godot, in phần TRUM
cd ~/lam_viec/ph_b4x; NG=$1; shift
for n in $NG; do (T_MAX=${TM:-170} bash xep.sh bash t.sh tien bot_trum tu=$n den=$n mode=play hen=150 "$@" > log/trum/b$n.txt 2>&1) & done; wait
for n in $NG; do head -3 log/trum/b$n.txt | cut -c1-160; grep -a "TRUM\|SOI" log/t_bot_trum_tu=$n.log | cut -c1-${W:-180} | tail -${DG:-9}; done
