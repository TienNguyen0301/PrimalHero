#!/bin/bash
# choi.sh <tên> <ngày> [bot...]: bot chơi có hình, lưu JPG mỗi N giây thay vì quay phim (nhẹ máy hơn)
cd ~/lam_viec/ph_b4x; T_MAX=${T_MAX:-420} RES=${RES:-270x480} FPS=${FPS:-15} bash xep.sh bash quay.sh ${CAY:-lead} $1 kieu=lam tu=$2 max=${M:-300} "${@:3}"
