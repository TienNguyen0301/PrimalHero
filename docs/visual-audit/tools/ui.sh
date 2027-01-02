#!/bin/bash
# ui.sh <nhãn> <WxH> <thư mục ra> <tham số…>: chụp các màn bằng va_ui (bản lưu tạm)
A=~/lam_viec/ph_b4x/audit; N=$1; R=$2; O=$3; shift 3; mkdir -p $O; T=$(mktemp -d ~/lam_viec/ph_b4x/tam/va.XXXX); trap 'rm -rf "$T"' EXIT
XDG_DATA_HOME=$T bash ~/lam_viec/ph_b4x/xep.sh timeout ${TO:-400} xvfb-run -a -s "-screen 0 1280x1700x24" ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --path $A/game --resolution $R --fixed-fps 30 --audio-driver Dummy res://tests/${CANH:-va_ui}.tscn -- mode=play nh=$N out=$O "$@" > $T/log 2>&1
echo "== $N rc=$?"; grep -a "SCRIPT ERROR\|Parse Error\|CHUP XONG\|KHONG\|KET\|NGAY \|  at: .*gd" $T/log | sort | uniq -c | head -${DONG:-14}
