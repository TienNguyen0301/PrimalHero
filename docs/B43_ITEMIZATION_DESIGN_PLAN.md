# B4.3 — Vật phẩm, săn đồ, sưu tầm, map: phạm vi nghiên cứu

Ghi ngày 29/12/2026 theo định hướng của chủ dự án. **Trạng thái: B4.3.1-R1 (phương án B+) xong ngày 29/12/2026, đã duyệt và triển khai trong B4.3.2, chờ nghiệm thu** tại [B43_MASTER_DESIGN_PROPOSAL.md](B43_MASTER_DESIGN_PROPOSAL.md). Tài liệu này giữ nguyên phạm vi nghiên cứu ban đầu.

Điều kiện bắt đầu B4.3.2: chủ dự án và ChatGPT duyệt các quyết định MD-xx trong Master Design.

## 1. Thứ tự roadmap

1. B3.2: ổn định nền tảng combat. **PAUSED / DEFERRED** 29/12/2026: code đã vào, phần đo cân bằng còn lại chuyển B5 → ChatGPT kiểm tra nhanh.
2. **B4.3.1 và R1 (phương án B+): Multi-Agent phân tích và thiết kế. Không sửa gameplay** → ChatGPT và chủ dự án duyệt thiết kế.
3. **B4.3.2: Multi-Agent triển khai phần gameplay được duyệt.**
4. B4.4: hoàn thiện trải nghiệm sản phẩm.
5. B4.5: cân bằng sơ bộ, kiểm tra khả năng hoàn thành chiến dịch.
6. **ALPHA 1:** build gửi leader chơi từ đầu như người chơi chính thức ([yêu cầu](ALPHA_1_REQUIREMENTS.md)).
7. FEEDBACK: thu thập góp ý thực tế.
8. B4.6: điều chỉnh gameplay theo góp ý được duyệt.
9. B5: cân bằng chuyên sâu sau khi gameplay ổn định.
10. B6: Final QA.

**Endgame được giữ lại** (chủ dự án chốt 29/12/2026). B4.3.1 phải phân tích và đề xuất vị trí của Endgame trong roadmap và có vào phạm vi ALPHA 1 hay không.

Lý do đặt trước B5: không cân bằng kinh tế khi nguồn nhận vật phẩm còn có thể đổi lớn.

## 2. Vấn đề được nêu (giả thuyết, phải kiểm bằng source và số liệu)

Nhận vật phẩm có dấu hiệu quá dễ và quá tuyến tính: chơi qua ngày là lần lượt có đủ. B2 đã giãn mốc mở vũ khí nhưng chưa giải quyết động lực săn tìm, sưu tầm, xây build.

- Vũ khí nhận chắc chắn theo tiến trình.
- Trang bị có nhiều nguồn miễn phí, chủ yếu nâng theo chiều dọc.
- Thiếu độ hiếm tách khỏi bậc tiến hoá; thiếu thuộc tính ngẫu nhiên; thiếu hiệu ứng bộ.
- Thiếu vật phẩm độc quyền theo boss hoặc vùng.
- Thú cưỡi chưa đủ động lực săn bắt, sưu tầm.
- Ít phải chọn hướng phát triển nhân vật.
- Nguy cơ hết mục tiêu sưu tầm quá sớm.
- Chưa đủ động lực chơi lại, farm, tham gia sự kiện.

## 3. Hướng tới

Từ "sinh tồn phòng thủ nâng cấp tuyến tính" sang kết hợp: sinh tồn, phòng thủ làng, săn đồ, săn bắt và thuần hoá thú, sưu tầm, xây build, phát triển bộ lạc lâu dài.

**Giữ nguyên bản sắc:** mobile màn hình dọc, một tay, đơn giản dễ vào, bộ lạc trên lưng cự thú, ngày săn đêm thủ, tận dụng tối đa asset và hệ thống đang có.

## 4. B4.3.1: việc phải làm

### 4.1. Kiểm kê mọi nguồn nhận

6 loại vũ khí; trang bị hero; 21 thú cưỡi; 6 cự thú; trang bị cự thú; kỹ năng; Lõi Thú; rương và phần thưởng; quà miễn phí; cửa hàng, lái buôn, lò rèn; boss, quái đầu đàn, sự kiện.

### 4.2. Đo

- Ngày sớm nhất và ngày trung bình nhận từng món; tỉ lệ nhận; số vật phẩm mỗi ngày.
- Thời gian hoàn thành bộ sưu tập; thời gian đạt trần nâng cấp.
- Tỉ lệ trùng và giá trị của món trùng.
- Khác biệt giữa ít farm, bình thường, tối ưu.
- Động lực chơi tiếp sau ngày 45.

### 4.3. Phân tích

| Nhóm | Cần xem xét |
|---|---|
| A. Vũ khí | Giữ 6 loại nền tảng; biến thể, nội tại hoặc độ hiếm; phân biệt cấp nâng, bậc tiến hoá, độ hiếm; nguồn săn riêng; mảnh hoặc chế tạo để không phụ thuộc hẳn may mắn |
| B. Trang bị hero | Độ hiếm; thuộc tính phụ; hiệu ứng bộ 2 và 4 món; build sát thương, tốc đánh, độc, chí mạng, phòng thủ, di chuyển; xử lý món trùng; dùng lại asset |
| C. Thú cưỡi | Săn theo vùng; dấu chân hoặc sự kiện thú hiếm; thuần hoá; kỹ năng hoặc nội tại riêng; bộ sưu tập; nguyên liệu từ thú trùng |
| D. Cự thú | Điều kiện mở; nhiệm vụ riêng; sức mạnh và vai trò khác nhau; không nhất thiết có RNG hay độ hiếm |
| E. Nguồn thưởng | Cốt truyện, săn ngày, thủ đêm, boss vùng, đầu đàn, lò rèn, sự kiện, cửa hàng, rương, Endgame |
| F. Kinh tế, thương mại | Động lực xem quảng cáo có thưởng; giá trị rương; Battle Pass; sự kiện giới hạn; trang phục; nguyên liệu. Không bắt buộc nạp tiền hay gặp may mới qua cốt truyện |

Không mặc định phải làm tất cả.

### 4.4. Map, di cư, farm (bổ sung 29/12/2026)

Định hướng nghiên cứu, **chưa phải thiết kế đã duyệt**:

- Độ lặp của map giữa các ngày trong cùng một vùng; map bán ngẫu nhiên.
- Tính hợp lý của hành trình di cư; khả năng chọn hướng đi của cự thú.
- Thời gian farm, mật độ tài nguyên, khác biệt gameplay giữa các vùng.
- Mối liên hệ giữa map, săn đồ và thuần hoá thú.

### 4.5. Endgame (bổ sung 29/12/2026)

- Người chơi làm gì sau ngày 45; mục tiêu nào còn lại sau khi đủ đồ, đủ thú.
- Endgame đặt ở đâu trong roadmap: trước hay sau ALPHA 1, trước hay sau B5. ALPHA 1 cần tối thiểu phần nào.
- Liên hệ với săn đồ, thuần hoá, sưu tầm, map; chỗ dùng Hươu Thần (nay chỉ mở sau trùm cuối nên chưa có đêm nào để dùng).
- Chỉ phân tích và đề xuất, chưa phải thiết kế đã duyệt.

### 4.6. So sánh ít nhất ba phương án

1. Cải tiến tối thiểu hệ thống hiện tại.
2. Thêm độ hiếm và săn đồ ở mức vừa phải.
3. Loot RPG chuyên sâu.

Chấm theo: chiều sâu gameplay; giữ chân; thương mại hoá; chi phí phát triển; số asset mới; độ phức tạp UI; khả năng cân bằng; tương thích bản lưu cũ; rủi ro tới kết quả B1–B4. Ưu tiên giải pháp hợp quy mô indie.

## 5. B4.3.2: triển khai

Chỉ làm sau khi báo cáo B4.3.1 được duyệt. **Không tự quyết** tỉ lệ rơi, số cấp độ hiếm, số biến thể, chỉ số, giá bán, cơ chế monetization.

## 6. Đầu vào đã có sẵn

- [GAME_PROGRESSION_AND_BALANCE.md](GAME_PROGRESSION_AND_BALANCE.md): mục 12 (B2, nguồn nhận), 13 (B4, trang bị và cự thú), 14–15 (B4.1, B4.2).
- Backlog liên quan: đổi được kết quả rương Ngọc khi thoát giữa ngày; Lõi Thú và Vỏ Sò tích luỹ khi đánh lại trùm; lệch kinh tế gỗ, đá, Vỏ Sò.
