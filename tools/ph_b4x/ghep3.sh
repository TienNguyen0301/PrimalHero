#!/bin/bash
# ghép ba bản đá rơi cạnh nhau + dải ảnh
cd ~/lam_viec/ph_b4x; F=vfx/game/assets/fonts/BeVietnamPro-Bold.ttf; O=/mnt/hdd/tiennh/GameFree/PrimalHero/docs/b4x/vfx/hinh
c(){ echo "[$1:v]crop=540:700:0:30,drawtext=fontfile=$F:text='$2':fontsize=32:fontcolor=white:borderw=4:bordercolor=black:x=(w-tw)/2:y=50[v$1]"; }
ffmpeg -v error -y -i log/video/ba_0.mp4 -i log/video/cuoi_1.mp4 -i log/video/cuoi_2.mp4 -filter_complex "$(c 0 'Cartoon cũ');$(c 1 'Chỉ hạt mịn');$(c 2 'Bản lai ba tầng');[v0][v1][v2]hstack=3[o]" -map "[o]" -an -crf 19 $O/da_roi_ba_ban_60.mp4
ffmpeg -v error -y -i $O/da_roi_ba_ban_60.mp4 -vf "select='eq(n,88)+eq(n,106)+eq(n,112)+eq(n,118)+eq(n,126)+eq(n,150)',scale=810:-1,tile=2x3" -fps_mode vfr -frames:v 1 -q:v 3 $O/da_roi_ba_ban.jpg
ls -la $O/da_roi_ba*
