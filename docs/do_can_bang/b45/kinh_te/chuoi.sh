#!/usr/bin/env bash
# chuoi.sh: chạy liền các lô theo thứ tự ưu tiên của Lead; gọi lại là chạy tiếp
cd "$(dirname "$0")"
python3 -u chay.py smoke end c11 c37 c37b v4 send sv4 v3 kho
python3 -I tong.py > tong_hop.txt
S=$(grep -E '^P[0-9][a-z]* .*n_end' tong_hop.txt | grep -v '^P0 ' | awk -F'|' '$2~/-> ĐẠT/ && $3~/-> ĐẠT/ && $4~/-> ĐẠT/ && $5~/-> ĐẠT/' | awk '{printf "%s,",$1}')
echo "PHƯƠNG ÁN QUA CỬA 1-4: [${S%,}]"
# cửa 5 (ngày 1-30) chỉ quyết định với phương án đã qua cửa 1-4
[ -n "$S" ] && python3 -u chay.py "som:${S%,}"
python3 -u chay.py c11b
python3 -I tong.py > tong_hop.txt
echo XONG CHUỖI
