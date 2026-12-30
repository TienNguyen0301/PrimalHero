# Tiêu chí và số lần lặp của Agent E (chốt trước khi chạy, 30/12/2026)

Chung: mọi đêm đo là `do_e` (= `do_dem`), bản lưu dựng lại bằng code `b45/chien_dau` (= `1c2bdc0`), `do=file`, seed 1..3 lặp 2 (6 lượt/ô) trừ khi ghi khác. Báo trung vị (thấp nhất–cao nhất). Không kết luận từ một lượt. Khác biệt thắng/thua dưới 2/6 lượt coi là nhiễu.

1. Đêm sau B3.2: ngày 5,12,13,24,25,39,40,45; chuẩn (choi, dung) 6 lượt; yếu (13,25,40) 6 lượt; tối ưu (5,13,25,40,45) 3 lượt. "Lệch rõ" so số tài liệu: trung vị hạ trùm lệch >20% và số cũ nằm ngoài khoảng đo, hoặc lều thấp nhất lệch ≥15 điểm, hoặc thắng/thua lệch ≥2/6. Lửa công trình: A/B `lua=cu` ngày 39,40,45 chuẩn-dung và ngày 39,45 tối ưu-dung, 6 lượt; "yếu đi có ảnh hưởng" khi lều thấp nhất trung vị chênh ≥10 điểm.
2. MD-27: cửa đúng B45_PLAN 3.1 (ghi riêng trong `TIEU_CHI_MD27` ở mục dưới trước khi chạy), 5 seed, một vòng.
3. Tụt sức: sân đo (seed 1,2; 6 tình huống; không bàn và bàn 5). Sửa đạt khi ở bước chuyển không tình huống đông quái nào giảm >5%, đơn/trùm lệch ≤3%, bậc khác của vũ khí đó không mạnh thêm quá 15%, vũ khí khác không đổi. Đêm thật (ngày 39 cho 50/51, 44 cho 70/71; 6 lượt): "người chơi thấy được" khi giây dọn đêm lệch ≥10% hoặc lều thấp nhất ≥10 điểm hoặc hạ trùm ≥15%, khoảng không chồng nhau.
4. Đầu đàn: hệ số 1/1,5/2/3, hero chuẩn và yếu, đứng yên và né, 4 seed. Khoảng hợp lý: hạ trong 8–25 giây với hero chuẩn né (ngắn hơn trùm đêm cùng vùng), hero chuẩn né không gục, hero yếu đứng yên gục ≤1/4.
5. Ba Sừng: ngày 34, 39; chuẩn-dung và yếu-choi; 6 cự thú + Ba Sừng 7% và 5%; 4 lượt (seed 1..4). "Vượt trội" khi lều thấp nhất trung vị của Ba Sừng 9% hơn cự thú đứng nhì ≥10 điểm ở ≥2/4 ô không bão hoà (không phải mọi cự thú đều ≥95).
(Sửa trước khi đọc số: sân đo 10 giây, 5 tình huống: bỏ hàng 6, vì máy tải cao.)

## Cắt số lượt (sau khi thấy máy quá tải, trước khi đọc số; chỉ mới có 4 dòng ngày 5)
Đêm: chuẩn-choi giữ 6 lượt; chuẩn-dung, yếu, lửa A/B còn 3 (seed 1..3); tụt sức đêm thật 4 lượt; Ba Sừng 3 seed; đầu đàn 3 seed; sân đo 8 giây, 2 seed. MD-27 giữ 5 seed.
