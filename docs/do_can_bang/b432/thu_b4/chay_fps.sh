#!/usr/bin/env bash
# chay_fps.sh <fps> <tên log> <giây> [tham số bot]: như chay.sh (dừng ở lỗi script) nhưng cho đổi --fixed-fps.
# CAY=<cây> chọn cây khác (mặc định g_bot).
# Vật lý vẫn 60 nhịp/giây game nên luật không đổi; fps thấp chỉ bớt số khung vẽ. Gọi qua xep.sh để xếp hàng với các agent khác.
W=~/lam_viec/ph_b432; fps=$1; n=$2; s=$3; shift 3; mkdir -p $W/xdg/$n
XDG_DATA_HOME=$W/xdg/$n timeout $s ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --headless --fixed-fps $fps --path $W/${CAY:-g_bot}/game res://tests/bot_b4.tscn -- "$@" 2>&1 | awk '/SCRIPT ERROR|Parse Error/{e=1} {print; fflush()} e&&/Failed to load|at:/{exit 3}' > $W/log/$n.log; echo "$n rc=${PIPESTATUS[0]}/${PIPESTATUS[1]}"
