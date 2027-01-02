#!/bin/bash
# gopn.sh <ra> <ngày>…: ghép dải ảnh các ngày, mỗi ngày một hàng
cd ~/lam_viec/ph_b4x/log/ngay; R=$1; shift; I=""; F=""; i=0; for n in $@; do I="$I -i $n.jpg"; F="$F[$i]scale=1800:-1[a$i];"; L="$L[a$i]"; i=$((i+1)); done
ffmpeg -v error -y $I -filter_complex "$F${L}vstack=$i" -frames:v 1 $R.jpg
