#!/usr/bin/env bash
# mot.sh <tên lượt> <bản lưu vd B_7> <rng|-> [tham số bot...]: một lượt ngày 46-55 từ bản lưu trong plan5/endgame/ck. CANH=bot_b4_goc để chạy bot gốc.
W=~/lam_viec/ph_b432; E=$W/plan5/endgame; n=$1; b=$2; r=$3; shift 3
mkdir -p $E/run/$n $W/xdg/c-$n; cp $E/ck/${b}_d46.json $E/run/$n/
[ "$r" != - ] && set -- "$@" rng=$r
XDG_DATA_HOME=$W/xdg/c-$n timeout 1500 ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --headless --fixed-fps 15 --path $W/g_ui/game res://tests/${CANH:-bot_b4}.tscn -- who=${b%_*} seed=${b#*_} from=46 to=55 on=all ck=$E/run/$n "$@" 2>&1 | awk '/SCRIPT ERROR|Parse Error/{e=1} {print; fflush()} e&&/Failed to load|at:/{exit 3}' > $E/log/$n.log
echo "$n rc=${PIPESTATUS[0]}/${PIPESTATUS[1]}"
