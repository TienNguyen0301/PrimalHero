#!/bin/bash
# t47.sh: bốn phần test ngày 4..7 song song, in gọn
cd ~/lam_viec/ph_b4x; for k in ${NG:-4 5 6 7}; do (T_MAX=70 N=12 bash xep.sh bash t.sh bay test_b4x_bay $k > log/b$k.txt 2>&1) & done; wait; for k in ${NG:-4 5 6 7}; do cat log/b$k.txt; done
