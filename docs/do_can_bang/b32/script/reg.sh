#!/usr/bin/env bash
# B3.2: thêm 6 phần b32, tối đa 2 Godot cùng lúc
# reg.sh <thư mục bản chép> <tên> : chạy toàn bộ regression, mỗi phần một thư mục lưu riêng
S=$SCRATCH; D=$1; N=$2; O=$S/log/reg_$N; rm -rf $O; mkdir -p $O
one(){ export XDG_DATA_HOME=$O/x_$1; mkdir -p $XDG_DATA_HOME; cd $D; case $1 in rules|world|b1|b2|b4|b41|b42) T=600 timeout 600 bash tools/ph_test.sh $1;; b32_*) T=600 timeout 600 bash tools/ph_test.sh b32 ${1#b32_};; *) T=600 bash tools/ph_test.sh rua ${1#rua_};; esac > $O/$1.log 2>&1; echo "$1 rc=$?" >> $O/rc.txt; }
export -f one; export O D
printf '%s\n' rules b1 b2 b4 b41 b42 b32_{d2_dem,d2_khac,d3,d1_buff,d1_nguon,d8} world rua_{1..26} rua_{thu_ma,thu_te,thu_ro,thu_ba,thu_hu,cuoi,cuoi2} | xargs -P 2 -I{} bash -c 'one {}'
grep -h -E '^(RUA:|KET QUA|WORLD|THE GIOI)' $O/*.log | wc -l; tail -n1 $O/*.log; cat $O/rc.txt | grep -v 'rc=0'
