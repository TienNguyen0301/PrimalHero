#!/usr/bin/env bash
# reg.sh <cây> <tên> [phần...]: chạy regression, tối đa 2 Godot, mỗi phần một thư mục lưu riêng. Không ghi phần nào = chạy hết 52 phần
W=~/lam_viec/ph_b432; export D=$W/$1 O=$W/log/reg_$2; shift 2; mkdir -p $O; : > $O/rc.txt
one(){ export XDG_DATA_HOME=$O/x_$1; rm -rf $XDG_DATA_HOME; mkdir -p $XDG_DATA_HOME; cd $D; s=$(date +%s); case $1 in map_*) a="b43_map ${1#map_}";; b43_*|rules|world|b1|b2|b4|b41|b42) a=$1;; b32_*) a="b32 ${1#b32_}";; *) a="rua ${1#rua_}";; esac; T=600 timeout 600 bash tools/ph_test.sh $a > $O/$1.log 2>&1; echo "$1 rc=$? $(( $(date +%s)-s ))s" >> $O/rc.txt; }
export -f one
[ $# -gt 0 ] || set -- b41 map_{turtle,mammoth,pangolin,triceratops,dragon,deer} b42 b32_{d2_dem,d2_khac,d3,d1_buff,d1_nguon,d8} b1 b2 b4 rules world b43_save rua_{1..26} rua_{thu_ma,thu_te,thu_ro,thu_ba,thu_hu,cuoi,cuoi2} $(cd $D/game/tests; ls test_b43_*.tscn 2>/dev/null | sed 's/test_//;s/.tscn//' | grep -v 'b43_save\|b43_map')
printf '%s\n' "$@" | xargs -P 2 -I{} bash -c 'one {}'; echo XONG >> $O/rc.txt
