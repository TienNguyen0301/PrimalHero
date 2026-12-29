#!/usr/bin/env bash
# chay_12.sh: bốn kiểu × ba seed, ngày 1 tới 55, chia đoạn để mỗi đoạn chỉ giữ chỗ trong hàng đợi vài phút.
# Biến: CAY (cây chạy, mặc định g_bot) · TEN (tiền tố log, mặc định b4; đổi khi source đổi) · KIEU="A B C D" · SEED="7 11 23"
#       SONG (số chuỗi song song, mặc định 2) · ON (all|trail|off, mặc định all) · MOC="1 16 31 46" · TOI=55 · FPS=15 · LAI=1 để chạy lại đoạn đã đạt
# Đoạn đã có "BOT KẾT THÚC ĐẠT" thì bỏ qua, nên gọi lại là chạy tiếp. Đoạn hỏng thì dừng chuỗi đó, không chỉnh gì.
export W=~/lam_viec/ph_b432 D=$(cd "$(dirname "$0")" && pwd)
export CAY=${CAY:-g_bot} TEN=${TEN:-b4} ON=${ON:-all} MOC=${MOC:-"1 16 31 46"} TOI=${TOI:-55} FPS=${FPS:-15} LAI=${LAI:-0}

chuoi() {  # chuoi <kiểu> <seed>
	local k=$1 sd=$2 ck=$W/log/${TEN}_ck m=($MOC) i tu to n
	for i in "${!m[@]}"; do
		tu=${m[$i]}; (( tu > TOI )) && break
		to=$(( i + 1 < ${#m[@]} ? m[i+1] - 1 : TOI )); (( to > TOI )) && to=$TOI
		n=f-$TEN-$k$sd-d$tu
		if [ "$LAI" != 1 ] && grep -q "BOT KẾT THÚC ĐẠT" $W/log/$n.log 2>/dev/null; then echo "$n đã đạt, bỏ qua"; continue; fi
		bash $W/xep.sh bash $D/chay_fps.sh $FPS $n 1800 who=$k seed=$sd from=$tu to=$to on=$ON ck=$ck
		grep -q "BOT KẾT THÚC ĐẠT" $W/log/$n.log || { echo "$k seed $sd DỪNG ở đoạn từ ngày $tu: $(grep -E '^BOT (DỪNG|TREO|LỖI)|SCRIPT ERROR' $W/log/$n.log | head -2 | cut -c1-300)"; return 1; }
	done
	echo "$k seed $sd xong tới ngày $TOI"
}
export -f chuoi
for sd in ${SEED:-7 11 23}; do for k in ${KIEU:-A B C D}; do echo "$k $sd"; done; done | xargs -P ${SONG:-2} -n 2 bash -c 'chuoi "$0" "$1"'
python3 -I $D/tong_hop.py $W/log f-$TEN-
