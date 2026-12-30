# B4.3.2 — Kế hoạch kiểm thử

Lập 29/12/2026 cho batch `.4`, `.6`, `.7`, `.8`. Cập nhật 30/12/2026. Kết quả: [báo cáo](B432_IMPLEMENTATION_REPORT.md) mục 15, 16.

## 1. Tự động (đã có script)

Cần Godot 4.7.2 và đủ asset. Mỗi bộ: `bash tools/ph_test.sh <tên> [phần]`; không ghi phần thì chạy hết.

| Bộ | Kiểm gì |
|---|---|
| `b43_khoa`, `b43_thu`, `b43_save`, `b43_ghi` | Gate A: bản lưu hỏng, khoá ghi, chuyển đổi, ghi đĩa lỗi; đọc lại file thật |
| `b43_vi [khac\|quet\|vi\|nha]`, `b43_vi_lang` | F-4323A-05, F-4323A-06: từng loại ví, từng công trình, phục hồi rồi mở lại |
| `b43_thuong` | F-4324-01: thưởng R, A và 8 Vỏ Sò qua `.1`, `.3`, đổi công tắc |
| `b43_qa5 [luu\|thuong\|cong]` | QA độc lập cho cả ba lỗi; `cong` là 16 tổ hợp công tắc. Phần `them` dò ngoài phạm vi, **còn đỏ có chủ ý** (báo cáo 16.11) |
| `b43_gateb*`, `b43_dau`, `b43_chon` | Gate B: vòng dấu chân, chọn thú, thưởng MD-25 |
| `b43_rot` | bảng 1–45, 46–75, dự phòng, chốt ngày, mở lại, công tắc |
| `b43_reward` | thưởng từng loại, một lần, tổ hợp công tắc, mốc sáng, mỏ nhỏ |
| `b43_poi4 [cự thú]` | bốn mục tiêu trên bản đồ thật; gục, về trễ |
| `b43_luat` | thẻ, xem trước và bản đồ cùng một số |
| `b43_thoai`, `b43_day` | dạy một lần, mũi tên, ẩn Nạp, huy hiệu |
| `b43_cuoi` | hết ngày 45, chơi tự do, trần thưởng đêm |
| `b43_nut [cự thú]` | số node, dưới 700, `.4` thêm không quá 30 |
| `b43_quay_lui`, `b43_gateb_lui`, `b43_lui_thuong`, `b43_qa5_cu` | code `.1`, `.3` mở bản lưu mới rồi mở ngược lại (cần hai cây code) |

Bot bốn kiểu, ngày 1–55: `docs/do_can_bang/b432/thu_b4/chay_12.sh`, gộp bằng `tong_hop.py`.

## 2. Chơi tay (CHƯA làm)

Dùng bản dựng riêng có bật bốn công tắc; không dùng bản lưu đang chơi thật.

| # | Việc | Đạt khi |
|---|---|---|
| 1 | Chơi mới tới hết ngày 13, không ai chỉ | tự hiểu vì sao có hai lối, chọn được theo ý mình |
| 2 | Đọc thẻ chọn đường 2 giây | nói đúng loại thưởng của mỗi lối |
| 3 | Đi đủ bốn loại mục tiêu | tìm được đích, không phải hỏi |
| 4 | Đầu đàn lớn | thấy đáng đánh; hiện bot hạ rất nhanh |
| 5 | Tắt app giữa ngày, giữa đêm, lúc nhận thưởng | mở lại đúng mốc sáng, không mất, không nhân đôi |
| 6 | Bản lưu hỏng: màn khoá | hiểu hai nút, không bấm nhầm |
| 7 | Vùng 2 tự chọn công trình | không thấy bị ép, không lạc |
| 8 | Ngày 45–55 | biết mình đang chơi tự do; thua một đêm vẫn gượng dậy được. Ghi lại chuỗi thua, có biết sửa bàn chế tạo trước không, có dùng nút "Sửa hết công trình" không |

## 3. Thiết bị thật (CHƯA làm)

- Android tầm thấp và tầm trung, iOS Safari, web: FPS ngày 41–45 trên Rồng Sấm và Hươu, 30 phút liền.
- Chữ không tràn, nút bấm vừa ngón ở 360 × 640 và máy có tai thỏ.
- Bản lưu trên web (bộ nhớ trình duyệt): đóng tab giữa ngày, hết dung lượng.

## 4. Cổng trước khi bật công tắc

1. Reviewer nghiệm thu mục 15, 16.
2. Chơi tay mục 2 đạt, nhất là việc 4, 5, 8.
3. FPS mục 3 đạt.
4. Bật `vein`, `alpha`, `chest` **cùng lúc**; `trail` bật riêng được.
