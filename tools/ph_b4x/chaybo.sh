#!/bin/bash
# chaybo.sh <tên>: 28 lượt B4X rồi hồi quy 127 phần trên cây tien; tóm tắt ở log/ket_<tên>.txt
cd ~/lam_viec/ph_b4x
bash bo.sh tien "test_b4x_bay 4" "test_b4x_bay 5" "test_b4x_bay 6" "test_b4x_bay 7" "test_b4x_chuyen 1" "test_b4x_chuyen 2" "test_b4x_chuyen 2b" "test_b4x_chuyen 3" "test_b4x_chuyen dem" "test_b4x_chuyen di" "test_b4x_chuyen gio" "test_b4x_danh" "test_b4x_danh a" "test_b4x_day" "test_b4x_dia_hinh" "test_b4x_dia_hinh 47" "test_b4x_hanh_trinh" "test_b4x_khong_chu" "test_b4x_nen" "test_b4x_ui" "test_b4x_ui_dan" "test_b4x_vfx" "test_b4x_tat" "test_b4x_sau 8" "test_b4x_sau 16" "test_b4x_sau 28" "test_b4x_sau 41" "test_gieng" "test_kieu" "test_san" "test_trum" > log/bo_$1.txt 2>&1
{ echo "B4X: $(grep -c 'rc=0' log/bo_$1.txt) sạch"; grep -A4 "rc=[1-9]" log/bo_$1.txt; } > log/ket_$1.txt
bash hoiquy.sh tien $1 > log/hq_$1.txt 2>&1
R=$(ls -d log/reg_$1/rc.txt log/reg_hq_$1/rc.txt 2>/dev/null | head -1); { echo "Hồi quy: $(grep -c 'rc=0 ' $R) sạch"; grep -v "rc=0 \|XONG" $R; } >> log/ket_$1.txt; cat log/ket_$1.txt
