#!/usr/bin/env bash
# tran.sh <nhãn> <cây> <đòn,đòn...> [tham số]: dải 16 khung của đòn trong phòng thử chiến đấu → <scratch>/lab/tran_<nhãn>/
S=/home/tiennh/lam_viec/ph_b4x/tam; N=$1; C=$2; D=$3; shift 3; T=$(mktemp -d $S/labt.XXXX); trap 'rm -rf "$T"' EXIT; export XDG_DATA_HOME=$T
bash ~/lam_viec/ph_b4x/xep.sh xvfb-run -a -s "-screen 0 1280x1400x24" timeout 200 ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --path ~/lam_viec/ph_b4x/$C/game --resolution 540x960 --fixed-fps 30 --audio-driver Dummy res://tests/phong_vfx.tscn -- don=$D out=$S/lab/tran_$N do=1 "$@" > $T/log 2>&1; grep -a "SCRIPT ERROR\|Parse\|lượt\|calls" $T/log | head; ls $S/lab/tran_$N
