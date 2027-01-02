#!/bin/bash
# dai.sh <thư mục> <số cột> [lọc]: ghép ảnh trong log/<thư mục> thành dai.png
cd ~/lam_viec/ph_b4x/log/$1; rm -f dai.png; C=$2; L=$(ls *${3:-}*.jpg); N=$(echo "$L" | wc -l); R=$(( (N+C-1)/C )); rm -rf .d; mkdir .d; i=0; for f in $L; do i=$((i+1)); ln -s ../$f .d/$(printf %03d $i).jpg; done
ffmpeg -v error -y -i .d/%03d.jpg -vf "scale=${W:-324}:-1,tile=${C}x$R" -frames:v 1 dai.png; rm -rf .d; echo $N ảnh
