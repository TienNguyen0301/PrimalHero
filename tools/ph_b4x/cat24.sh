#!/usr/bin/env bash
# cat24.sh <video> <khung đầu> <ra.jpg> [cột=6 hàng=4]: khung liên tiếp, cắt vùng đánh, giữ đúng cỡ 540 (không phóng)
ffmpeg -v error -y -i "$1" -vf "select='between(n,$2,$2+${4:-6}*${5:-4}-1)',crop=400:420:0:60,tile=${4:-6}x${5:-4}" -fps_mode vfr -frames:v 1 -q:v 3 "$3"
