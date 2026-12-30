#!/usr/bin/env bash
# chuoi.sh: cả đợt theo thứ tự; gọi lại là chạy tiếp. Chạy tách rời: setsid nohup ./chuoi.sh >> chuoi.out 2>&1 &
cd "$(dirname "$0")"
exec 8> .khoa; flock -n 8 || { echo "đang có một chuoi.sh chạy"; exit 1; }
ghi() { echo "- $(date '+%d/%m %H:%M') $*" >> NHAT_KY.md; }
ghi "bắt đầu/chạy tiếp chuoi.sh"
python3 -u chay.py dot1 xay dot2 8>&-; ghi "xong đợt 1, dựng bản lưu, đợt 2"
[ -f con_lai.txt ] || python3 chon.py loai > con_lai.txt
python3 -u chay.py "dot3:$(cat con_lai.txt)" 8>&-; ghi "xong đợt 3 (nhóm $(cat con_lai.txt))"
python3 -I -c "import sys;sys.path.insert(0,'.');import tong;tong.main()" > tong_hop.txt
[ -f dot4.txt ] || python3 chon.py dot4 > dot4.txt
G=$(cat dot4.txt); [ -n "$G" ] && { python3 -u chay.py "dot4:$G" 8>&-; ghi "xong đợt 4 ($G)"; }
python3 -I -c "import sys;sys.path.insert(0,'.');import tong;tong.main()" > tong_hop.txt
ghi "XONG CHUỖI"; echo XONG CHUỖI
