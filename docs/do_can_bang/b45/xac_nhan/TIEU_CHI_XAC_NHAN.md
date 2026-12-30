# Tiêu chí đợt xác nhận cuối B4.5 (chốt 30/12/2026, TRƯỚC khi chạy lượt nào)

Lead viết. Không sửa sau khi đã có số; buộc phải đổi thì ghi ngày giờ, lý do, và phần đổi chỉ tính là thăm dò.

## Câu hỏi
Tỷ lệ kẹt giảm nhờ **luật** (hệ số sửa 0,25 → 0,10) hay nhờ **chiến lược** (sửa bàn chế tạo trước, nâng Kho tới cấp 3)?

| Nhóm | Luật | Chiến lược |
|---|---|---|
| N1 | P0 | S0 hiện tại |
| N2 | P0 | S12 ưu tiên sửa bàn, nâng Kho |
| N3 | P1b | S0 |
| N4 | P1b | S12 |

Bot và luật đo giữ nguyên như `4dffde0`, không chỉnh thêm trong đợt này.

## Mẫu
- Seed mới 43, 47, 53, bốn kiểu bot: 12 chuỗi dựng bản lưu bằng N1, từ ngày 1. Lấy mốc sáng 21, 31, 46. Chuỗi không tới mốc nào thì ghi là kết quả của N1, mốc đó thiếu bản lưu ở CẢ bốn nhóm, không thay seed.
- Mỗi bản lưu chạy đủ cả bốn nhóm, cùng `rng`.
- Regression bắt buộc, báo riêng, không gộp: C seed 11 từ sáng 34 tới 40; C seed 23 từ sáng 21 tới 28. Mỗi nhóm 6 lượt.

| Đợt | Nội dung | Lượt tối đa |
|---|---|---|
| 1 | regression C11, C23 | 48 |
| 2 | vùng 3 (21–30), vùng 4 (31–40), mỗi bản lưu 1 lượt; Endgame (46–55) 1 lượt | 144 |
| 3 | Endgame lượt 2 | 48 |
| 4 | nhóm tốt nhất: 12 chuỗi ngày 1–55 bằng chính nhóm đó (cửa 5 và cổng bot 12/12) | 12 |

**Loại sớm**, xét sau đợt 2: loại một nhóm (trừ N1) khi số lượt kẹt ở seed mới không ít hơn N1 **và** tỷ lệ thắng Endgame không hơn N1. Nhóm bị loại vẫn báo đủ số đã chạy.
Đợt 4 chọn nhóm: đạt cửa 2, 3, 4, ít lượt kẹt nhất ở seed mới, rồi thắng Endgame cao nhất. Không nhóm nào đạt cửa 3 thì không chạy đợt 4.

## Đo
- **Kẹt** = lượt dừng vì thua quá 5 lần liền ở một đêm.
- Câu hỏi chính, tính trên seed mới: tác dụng của luật = (N1+N2) so với (N3+N4); tác dụng của chiến lược = (N1+N3) so với (N2+N4). Hoán vị phân tầng theo bản lưu và đoạn, một phía, kết luận khi p < 0,025 (hai câu hỏi). Báo kèm khoảng tin cậy và cả bốn ô; chỉ dùng các đợt cả bốn nhóm cùng chạy.
- Phụ: tỷ lệ thắng, chuỗi thua, lực chiến, tài nguyên thu, chi, tồn.

## Cửa đạt, giữ nguyên như `TIEU_CHI_B45.md`, so với N1
1. Giảm tỷ lệ đêm thua ≥10 điểm % ở Endgame, p < 0,01; không tệ hơn N1 ở vùng 4 (và vùng 3).
2. Chuỗi thua ≤3 ở ≥90% số lượt.
3. Không lượt nào thua quá 5 lần tại một đêm, kể cả C11 và C23.
4. Thua vẫn có giá: lực tụt ≥15% hoặc tiền sửa ≥0,75 ngày thu nhập.
5. Ngày 1–30 tỷ lệ thắng đổi ≤5 điểm %.

Không nhóm nào đủ năm cửa thì ghi "chưa phương án đạt". Báo TẤT CẢ lượt. Lượt treo do bot: cất log, chạy lại một lần cùng tham số, ghi rõ. Không chọn lại seed.
