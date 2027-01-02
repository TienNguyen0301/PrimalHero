#!/bin/bash
# botg.sh "<tham số;tham số;…>": mỗi bộ tham số một lượt bot Giếng Đá, song song
cd ~/lam_viec/ph_b4x; E=$(bash loi.sh ${CAY:-tien}); [ -n "$E" ] && { echo "$E" | head -8; exit 1; }
S=/home/tiennh/lam_viec/ph_b4x/tam; IFS=';' read -ra L <<< "$1"; i=0
for q in "${L[@]}"; do i=$((i+1)); (T=$(mktemp -d $S/t.XXXX); trap 'rm -rf "$T"' EXIT; XDG_DATA_HOME=$T timeout 70 bash xep.sh ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --headless --fixed-fps 60 --path ${CAY:-tien}/game res://tests/bot_gieng.tscn -- mode=play max=${MX:-300} $q > log/botg_$i.log 2>&1) & done; wait
i=0; for q in "${L[@]}"; do i=$((i+1)); echo "##### $q"; grep -a "SCRIPT ERROR\|GIENG\|xong \|LOAY\|KET THUC\|SOI\|QUA 4\|  at: .*gd" log/botg_$i.log | cut -c1-210 | head -${DG:-14}; done
