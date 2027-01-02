#!/usr/bin/env bash
# quay_ss.sh <thư mục game> <tên> <cảnh> <tham số...>: quay liên tục một mạch ở 360x640, 24 hình/giây, ra log/video/<tên>.mp4
D=$1; N=$2; C=$3; shift 3; O=~/lam_viec/ph_b4x/log/video; T=$(mktemp -d); trap 'rm -rf "$T"' EXIT; export XDG_DATA_HOME=$T
xvfb-run -a -s "-screen 0 1280x1400x24" timeout ${T_MAX:-1500} ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --path $D --resolution 360x640 --write-movie $T/a.avi --fixed-fps 24 res://tests/$C.tscn -- mode=play "$@" > $O/$N.log 2>&1
ffmpeg -y -loglevel error -i $T/a.avi -c:v libx264 -crf 23 -preset veryfast -pix_fmt yuv420p -c:a aac -b:a 96k $O/$N.mp4; ffprobe -v error -show_entries format=duration -of csv=p=0 $O/$N.mp4
