#!/bin/bash
# bo.sh <cây> "test [tham số]" ...: chạy nhiều test song song, tối đa 3 cùng lúc (qua xep.sh)
cd ~/lam_viec/ph_b4x; C=$1; shift
for k in "$@"; do bash xep.sh bash t.sh $C $k & done; wait
