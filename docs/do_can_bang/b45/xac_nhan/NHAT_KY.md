# Nhật ký đợt xác nhận cuối B4.5 (Agent A)

## Chốt cách tính TRƯỚC khi có số (bổ sung chi tiết, không đổi TIEU_CHI_XAC_NHAN.md)
- Cây `g_a` = `4dffde0`, không sửa source. Cây thiếu asset chưa theo dõi (.import, models, ui, audio) nên đã chép thêm bằng `cp -rn` từ `w/game/assets` (chỉ đọc `w`).
- rng: đợt 1 = 101..106; đợt 2 = 101; đợt 3 = 102.
- p chính: hoán vị mọi lượt trong tầng (bản lưu, đoạn), đúng chữ tiêu chí. Kèm p nhạy (chỉ trộn trong cùng mức yếu tố kia), không dùng để đổi kết luận. KTC: bootstrap theo chuỗi (12 bản lưu gốc).
- Cửa 2 tính trên Endgame+vùng 4 như định nghĩa đợt trước (kèm số khi thêm vùng 3); cửa 3 trên mọi lượt kể cả C11, C23; cửa 4 trên Endgame.
- Đợt 4: ngày 1-55 chia 1-15, 16-30, 31-45, 46-55 như chuỗi dựng.
- Treo/lỗi: log lần 1 cất ở `log_treo/`, chạy lại đúng một lần. timeout mỗi lượt 3600 giây (đợt trước 1800; chỉ là chặn trên thời gian máy).

## Diễn biến
- 30/12 23:40 kiểm chuẩn 8 lượt (smoke.out): log không SCRIPT ERROR; S12 nâng Kho lên 3 trong khi S0 giữ 1 (C11); cùng 8 nhà hỏng ở C11, giá sửa N1 339 gỗ, N4 131 gỗ. Lần chạy đầu hỏng do thiếu .import, đã bỏ log.
- 30/12 23:40 bắt đầu/chạy tiếp chuoi.sh
- 31/12 00:45 Lead cho lên 3 luồng (B, C, D xong); ghi 3 vào file luong. Tiêu chí và thứ tự đợt giữ nguyên.
- 31/12 03:18 xong đợt 1, dựng bản lưu, đợt 2
- 31/12 03:18 sau đợt 2, N1: kẹt seed mới 2/32, thắng Endgame 75.0% (10 lượt) -> giữ
- 31/12 03:18 sau đợt 2, N2: kẹt seed mới 0/32, thắng Endgame 73.0% (10 lượt) -> giữ
- 31/12 03:18 sau đợt 2, N3: kẹt seed mới 2/32, thắng Endgame 72.0% (10 lượt) -> LOẠI SỚM
- 31/12 03:18 sau đợt 2, N4: kẹt seed mới 0/32, thắng Endgame 74.0% (10 lượt) -> giữ
- 31/12 03:47 xong đợt 3 (nhóm N1,N2,N4)
- 31/12 03:48 xét đợt 4, N1: cửa 2 KHÔNG (80% (30 lượt Endgame+v4); kể cả v3: 81%); cửa 3 KHÔNG (9 lượt kẹt / 54 (kể cả C11, C23); thua tại một đêm tối đa 6); cửa 4 ĐẠT (lực tụt 42%, tiền sửa 2.37 ngày thu nhập (25 đợt))
- 31/12 03:48 xét đợt 4, N2: cửa 2 KHÔNG (83% (30 lượt Endgame+v4); kể cả v3: 86%); cửa 3 KHÔNG (1 lượt kẹt / 54 (kể cả C11, C23); thua tại một đêm tối đa 6); cửa 4 ĐẠT (lực tụt 42%, tiền sửa 2.34 ngày thu nhập (23 đợt))
- 31/12 03:48 xét đợt 4, N4: cửa 2 KHÔNG (83% (30 lượt Endgame+v4); kể cả v3: 86%); cửa 3 KHÔNG (2 lượt kẹt / 54 (kể cả C11, C23); thua tại một đêm tối đa 6); cửa 4 ĐẠT (lực tụt 42%, tiền sửa 0.93 ngày thu nhập (26 đợt))
- 31/12 03:48 không nhóm nào đạt cửa 2, 3, 4: KHÔNG chạy đợt 4
- 31/12 03:49 XONG CHUỖI
- 31/12 03:51 viết XAC_NHAN_B45.md, nén log (240 lượt; 0 treo, 0 SCRIPT ERROR)
