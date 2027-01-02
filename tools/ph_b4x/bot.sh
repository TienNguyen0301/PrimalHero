#!/bin/bash
# bot.sh <tên> <tham số bot...>: bot chơi không hình, log/bot_<tên>.log
cd ~/lam_viec/ph_b4x; T=$(mktemp -d /home/tiennh/lam_viec/ph_b4x/tam/t.XXXX); trap 'rm -rf "$T"' EXIT; export XDG_DATA_HOME=$T
bash xep.sh timeout ${T_MAX:-160} ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --headless --fixed-fps 30 --path ${CAY:-lead}/game res://tests/bot_b4x.tscn -- "${@:2}" > log/bot_$1.log 2>&1
echo "== $1"; grep -a "^ *\[ .*\(HẾT\|đêm\|xong\)\|SCRIPT\|KẸT\|LOAY\|không tiến" log/bot_$1.log | cut -c1-170 | tail -${N:-16}; tail -1 log/bot_$1.log | cut -c1-170
