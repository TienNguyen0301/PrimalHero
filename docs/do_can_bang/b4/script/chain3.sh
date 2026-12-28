#!/usr/bin/env bash
# chain3.sh <b2thu|b4> <seed> <who> <route> : b2thu chạy lại vùng 3–5, b4 chạy cả 5 vùng; từ vùng 3 cưỡi cự thú mới nhất
S=$SCRATCH; export XDG_DATA_HOME=$S/bot/$1_$3_$2; L=$S/log/chain/$1_$3_$2
if [ $1 = b4 ]; then rm -rf $XDG_DATA_HOME; mkdir -p $XDG_DATA_HOME; cd $S/b4tree
  T=900 bash tools/ph_test.sh ruaplay $2 $3 $4 > ${L}_v1.log 2>&1
  EXTRA="from=cave max=9000" T=1500 bash tools/ph_test.sh ruaplay $2 $3 $4 > ${L}_v2.log 2>&1
else cd $S/b2tree; fi
for n in 3 4 5; do EXTRA="from=land n=$n max=9000 thu=1" T=2400 bash tools/ph_test.sh ruaplay $2 $3 $4 > ${L}_v$n.log 2>&1; done
