#!/usr/bin/env bash
# quay.sh <cây> <tên> <tham số bot...>: quay bot chơi thành ~/lam_viec/ph_b4x/log/video/<tên>.mp4 (chạy không cần màn hình, thư mục lưu riêng)
set -e; D=~/lam_viec/ph_b4x/$1; O=~/lam_viec/ph_b4x/log/video; N=$2; shift 2; mkdir -p $O; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export XDG_DATA_HOME=$T; F=${FPS:-30}
xvfb-run -a -s "-screen 0 1280x1400x24" timeout ${T_MAX:-900} ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --path $D/game --resolution ${RES:-540x960} --write-movie $T/a.avi --fixed-fps $F res://tests/bot_b4x.tscn -- mode=play quay=1 "$@" > $O/$N.log 2>&1 || true
ffmpeg -y -loglevel error -i $T/a.avi -c:v libx264 -crf 24 -preset veryfast -pix_fmt yuv420p -c:a aac -b:a 96k $O/$N.mp4
