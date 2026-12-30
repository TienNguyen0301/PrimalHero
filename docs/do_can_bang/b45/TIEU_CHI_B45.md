# Tiêu chí chọn phương án giảm gánh nặng sửa chữa (chốt TRƯỚC khi đo, 30/12/2026)

Lead viết trước khi có số nào của đợt này. Không sửa sau khi đã xem số; nếu buộc phải đổi thì ghi rõ và coi là thăm dò.

## Phương án
P0 hiện tại · P1b hệ số sửa 0,10 · P2nửa thua chỉ hỏng một nửa công trình đang lành · P3 trần giá sửa 150 gỗ/110 đá · P4b dân tự sửa hai nhà mỗi sáng · P5 giữ vật liệu đã góp sửa khi thua tiếp (**thêm theo yêu cầu "giữ vật liệu đã góp sửa"**).
Chiến lược bot (chỉ chạy với P0, để tách luật game khỏi thói quen bot): S0 hiện tại · S1 sửa bàn chế tạo trước · S2 nâng Kho tới cấp 3 trước · S1+S2.

## Mẫu
- Seed MỚI, chưa từng dùng: 31, 37 (dự phòng 41 chỉ khi lượt dựng bản lưu bị lỗi bot, không phải vì kết quả). Seed cũ 7, 11, 23 không dùng để chọn.
- Dựng bản lưu: P0, bốn kiểu × seed 31, 37, từ ngày 1; lấy bản lưu sáng ngày 31 và ngày 46. Lượt nào không tới được mốc thì ghi là kết quả của P0 và dùng mốc cuối có được.
- Đoạn vùng 4: ngày 31–40, 8 bản lưu × 1 lượt mỗi phương án (thêm ca hồi quy C seed 11 từ sáng ngày 34: 4 lượt mỗi phương án, báo riêng, không gộp).
- Đoạn Endgame: ngày 46–55, 8 bản lưu × 2 lượt mỗi phương án.
- Đơn vị thống kê là LƯỢT, không phải đêm. Hoán vị phân tầng theo bản lưu, một phía so với P0.

## Cửa đạt (phải đủ cả năm)
1. Giảm tỷ lệ đêm thua ≥10 điểm % so với P0 ở Endgame, p < 0,01 (đã chia cho 5 phương án); và không tệ hơn P0 ở vùng 4.
2. Chuỗi ngày thua ≤3 ở ≥90% số lượt.
3. Không lượt nào thua quá 5 lần tại một đêm.
4. Thua vẫn có giá: sau đêm thua đầu đợt, lực tụt ≥15% HOẶC tiền sửa ≥0,75 ngày thu nhập.
5. Không làm đầu game dễ đi rõ: tính trên lý thuyết và ngày 1–30, tỷ lệ thắng đổi ≤5 điểm %.

Nhiều phương án cùng đạt thì chọn luật đơn giản nhất theo thứ tự: P1b, P3, P5, P2nửa, P4b. Không phương án nào đạt thì báo "chưa có phương án đạt", nêu gần đạt nhất, KHÔNG nới cửa.

## Báo cáo
Báo TẤT CẢ lượt, kể cả lượt hỏng. Lượt treo do bot: cất log, sửa bot, chạy lại một lần, ghi rõ.
