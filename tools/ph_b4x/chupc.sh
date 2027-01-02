#!/bin/bash
# chupc.sh "<ngày…>": chụp màn Cổng Đá, kết quả, bản đồ → log/cong.png
cd ~/lam_viec/ph_b4x; mkdir -p log/cong; rm -f log/cong/*; E=$(bash loi.sh tien); [ -n "$E" ] && { echo "$E" | head -5; exit 1; }
c() { T=$(mktemp -d /home/tiennh/lam_viec/ph_b4x/tam/t.XXXX); XDG_DATA_HOME=$T timeout 100 bash xep.sh xvfb-run -a -s "-screen 0 1280x1400x24" ~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64 --path tien/game --resolution 405x720 --fixed-fps 20 --audio-driver Dummy res://tests/chup_cong.tscn -- mode=play tu=$1 out=$PWD/log/cong 2>&1 | grep -a "SCRIPT ERROR\|XONG\|at: .*gd" | head -5; rm -rf $T; }
for d in $1; do c $d & done; wait
python3 - <<'P'
from PIL import Image
import glob
L=sorted(glob.glob('log/cong/*.jpg')); im=[Image.open(f) for f in L]; w,h=im[0].size; c=5; o=Image.new('RGB',(w*c,h*((len(im)+c-1)//c)))
for i,x in enumerate(im): o.paste(x,(w*(i%c),h*(i//c)))
o.save('log/cong.png'); print(L)
P
