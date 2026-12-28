#!/usr/bin/env bash
# run.sh <tên> <cây code> <bản lưu nguồn> <seed> : chơi lại riêng vùng 4
S=$SCRATCH; export XDG_DATA_HOME=$S/x/$1; rm -rf $XDG_DATA_HOME; cp -a $S/bot/$3 $XDG_DATA_HOME; cd $S/$2
EXTRA="from=land n=4 max=7000 thu=1" T=2400 bash tools/ph_test.sh ruaplay $4 lo safe > $S/log/x/$1.log 2>&1
