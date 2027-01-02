#!/usr/bin/env bash
# hàng đợi mô phỏng, hai luồng, ưu tiên thấp
cd ~/lam_viec/ph_b4x/vfx/tools/vfx; B=/home/tiennh/lam_viec/ph_b4x/tam/bk2
m(){ rm -rf $B/$1$3; mkdir -p $B/$1$3; nice -n 10 blender -b --factory-startup -P mo_phong.py -- $1 $B/$1$3 $2 > $B/$1$3.log 2>&1; grep -h "XONG_MO\|Error\|Bake All" $B/$1$3.log; }
(m lua 96 _2; m khoi 72 _2) & (m bui_a 112 _2; m no_b 80 _2) & wait
