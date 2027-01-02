#!/usr/bin/env bash
# thu_lua.sh <lưới> <số khung> <kịch bản...>: mô phỏng thử song song
cd ~/lam_viec/ph_b4x/vfx/tools/vfx; B=/home/tiennh/lam_viec/ph_b4x/tam/bk2; L=$1; N=$2; shift 2
for k in "$@"; do rm -rf $B/lm_$k; blender -b --factory-startup -P lua_mong.py -- $B/lm_$k $L $k $N > $B/lm_$k.log 2>&1 & done; wait; grep -h "XONG_LUA\|Error" $B/lm_?.log
