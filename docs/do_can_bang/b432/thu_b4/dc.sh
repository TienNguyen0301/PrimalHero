# dc.sh <kiểu> <seed...>: đối chứng ngày 46-55 từ cùng bản lưu, kinh tế mới bật (all) và tắt (trail)
W=~/lam_viec/ph_b432; k=$1; shift; D=$W/g_ui/docs/do_can_bang/b432/thu_b4
for s in "$@"; do for o in all trail; do echo "$k $s $o"; done; done | CAY=g_ui xargs -P 3 -n 3 bash -c 'bash ~/lam_viec/ph_b432/xep.sh bash '$D'/chay_fps.sh 15 f-dc-$0$1-$2 1500 who=$0 seed=$1 from=46 to=55 on=$2 ck=$HOME/lam_viec/ph_b432/log/dc_ck_$2'
