#!/usr/bin/env bash
# chay_do_ngay.sh <cây, vd w> <tên agent cho log>: chép do_ngay_dau vào cây, chạy các lượt trong ds_ngay_dau.txt qua hàng đợi (3 lượt một lúc), rồi gỡ đúng file đã chép
W=~/lam_viec/ph_b432; H=$(cd $(dirname $0); pwd); T=$W/$1/game/tests; cp $H/do_ngay_dau.gd $H/do_ngay_dau.tscn $T/
i=0; while read -r a; do i=$((i+1)); bash $W/chayg.sh $1 do_ngay_dau ${2}_ngay_$i 300 $a & done < $H/ds_ngay_dau.txt; wait
for n in $(seq 1 $i); do grep -hE "^NGAY|DAU|^SAI|SCRIPT ERROR" $W/log/${2}_ngay_$n.log; done
rm -f $T/do_ngay_dau.gd $T/do_ngay_dau.tscn $T/do_ngay_dau.gd.uid
