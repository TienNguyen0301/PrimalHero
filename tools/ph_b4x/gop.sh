#!/bin/bash
# gop.sh <thư mục> <ra.jpg> <đòn> <đòn> [đòn]: ghép 12 khung đầu của 2-3 dải cạnh nhau
cd $1; i=(); f=""; n=0; l=""; for d in "${@:3}"; do i+=(-i $d.jpg); f+="[$n]crop=iw:ih*${H:-0.75}:0:0,scale=${W:-900}:-1[v$n];"; l+="[v$n]"; n=$((n+1)); done; ffmpeg -v error -y "${i[@]}" -filter_complex "$f${l}hstack=$n" -q:v 3 $2
