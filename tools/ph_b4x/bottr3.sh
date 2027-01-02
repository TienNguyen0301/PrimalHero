#!/bin/bash
# bottr3.sh <ngày> [hạt giống…]: cùng một đêm trùm, nhiều hạt giống
cd ~/lam_viec/ph_b4x; n=$1; shift
for s in ${@:-1 2 3}; do (T_MAX=160 bash xep.sh bash t.sh tien bot_trum seed=$s tu=$n den=$n mode=play hen=150 > log/trum/h$n.$s.txt 2>&1) & done; wait
for s in ${@:-1 2 3}; do echo "$(grep -a 'cho dat' log/t_bot_trum_seed=$s.log | cut -c1-70) | ngã $(grep -a 'TRUM nga' log/t_bot_trum_seed=$s.log | sed 's/.*luc \([0-9.]*\), mau \([0-9]*%\).*/\1s:\2/' | tr '\n' ' ')| $(grep -a 'TRUM ngay' log/t_bot_trum_seed=$s.log)"; done
