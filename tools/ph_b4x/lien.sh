#!/bin/bash
# lien.sh: bot chơi liền từ ngày 4 tới hết bản thử, ba kiểu song song
cd ~/lam_viec/ph_b4x; S=/home/tiennh/lam_viec/ph_b4x/tam
b(){ T=$(mktemp -d $S/t.XXXX); XDG_DATA_HOME=$T timeout 400 ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --headless --fixed-fps 60 --path bay/game res://tests/bot_b4x.tscn -- mode=play tu=4 "${@:2}" > log/lien_$1.log 2>&1; rm -rf $T; }
export -f b; export S
bash xep.sh bash -c 'b con chon=con max=600' & bash xep.sh bash -c 'b tru chon=tru max=600 seed=3' & bash xep.sh bash -c 'b mo kieu=mo khongchu=1 max=900' & wait
for k in con tru mo; do echo "## $k"; grep -a "GIỮ\|THUA\|KET THUC\|LOAY HOAY\|SCRIPT\|  ngày .*tới hết\|B4X kiểu" log/lien_$k.log | sort | uniq -c | sort -k2 | head -24 | cut -c1-240; done
