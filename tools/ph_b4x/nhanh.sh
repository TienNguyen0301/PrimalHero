#!/usr/bin/env bash
# nhanh.sh <nhãn> <cây> <kieu> [đòn=soi_chay]: chụp mọi khung (30 fps) của một lần tung chiêu trong trận thật, hero đang chạy → $S/lab/<nhãn>/k_*.jpg và dải <nhãn>.jpg
S=/home/tiennh/lam_viec/ph_b4x/tam; N=$1; rm -rf "$S/lab/${N:?}"; mkdir -p $S/lab/$N; T=$(mktemp -d $S/labt.XXXX); trap 'rm -rf "$T"' EXIT; export XDG_DATA_HOME=$T
bash ~/lam_viec/ph_b4x/xep.sh xvfb-run -a -s "-screen 0 800x1000x24" timeout 110 ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --path ~/lam_viec/ph_b4x/$2/game --resolution 540x960 --fixed-fps 30 --audio-driver Dummy res://tests/phong_vfx_quay.tscn -- don=${4:-soi_chay} kieu=$3 buoi=${5:-ngay} chup=$S/lab/$N/k 2>&1 | grep -a "SCRIPT ERROR\|Parse Error\|SHADER ERROR\|^DAI" | sort | uniq -c | head
ffmpeg -v error -y -framerate 30 -start_number 9 -i $S/lab/$N/k_%03d.jpg -vf "crop=400:420:0:60,tile=6x4" -frames:v 1 -q:v 3 $S/lab/$N.jpg
