#!/usr/bin/env bash
# two.sh <cây> <tên log> <lệnh ph_test...> mỗi dòng stdin: "cây|tên|tham số"; tối đa P tiến trình
R=$W; export R
one(){ IFS='|' read -r t n a <<< "$1"; export XDG_DATA_HOME=$R/xdg/$n; rm -rf $XDG_DATA_HOME; mkdir -p $XDG_DATA_HOME; cd $R/$t; T=${T:-600} timeout 600 bash tools/ph_test.sh $a > $R/log/$n.log 2>&1; echo "$n rc=$?"; }
export -f one; xargs -P ${P:-2} -I{} bash -c 'one "{}"'
