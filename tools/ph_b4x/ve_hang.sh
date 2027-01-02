#!/usr/bin/env bash
# vẽ khung chính thức, hai tiến trình; khung nào có rồi thì bỏ qua nên chạy lại được. ve_hang.sh <bộ>...
cd ~/lam_viec/ph_b4x/vfx/tools/vfx; B=/home/tiennh/lam_viec/ph_b4x/tam/bk2
CO=${CO:-256}; TT=${TT:-2}
v(){ until grep -q XONG_MO $B/$1.log 2>/dev/null; do sleep 4; done; for p in $(seq 0 $((TT-1))); do PHAN=$p/$TT nice -n 8 blender -b $B/$1/scene.blend -P ve_khung.py -- $2 $3 $B/f_$1 $CO $4 $5 > $B/vf_$1_$p.log 2>&1 & done; wait; echo "$1 $(ls $B/f_$1 | wc -l) khung"; grep -h Error $B/vf_$1_*.log | head -3; }
for b in "$@"; do case $b in no_a) v no_a no_a dam 8 2-38:32;; bui_a) v bui_a_2 bui_a dam 8 2-32:32;; lua) v lua_2 lua mem 4 42-105:64;; khoi) v khoi_2 khoi mem 8 3-58:32;; no_b) v no_b_2 no_b dam 8 2-38:32;; esac; done
