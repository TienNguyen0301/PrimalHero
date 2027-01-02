#!/bin/bash
# quay47.sh <nhãn> : quay ngày 4..7 (NG) song song, mỗi ngày một đoạn
cd ~/lam_viec/ph_b4x; for n in ${NG:-4 5 6 7}; do (T_MAX=400 RES=360x640 FPS=15 bash xep.sh bash quay.sh bay $1_n$n tu=$n kieu=lam max=${MX:-95} "${@:2}") & done; wait
