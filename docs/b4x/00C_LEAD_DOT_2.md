# B4X — Lead gỡ mâu thuẫn, đợt 2 (31/12/2026)

Bổ sung và thay 00B ở chỗ khác nhau. Trạng thái: ĐỀ XUẤT, chờ duyệt.

| # | Mâu thuẫn / phát hiện | Lead chọn | Vì sao |
|---|---|---|---|
| 1 | Đổi độ dài vùng làm lệch độ khó đêm vùng 2 (`tribe.gd` `foe_k`), trùm của bản lưu ngày 5, vùng 4 `cn` 13–15; dữ liệu và khoảng 20 file test khoá theo lịch cũ (02 §8, đã kiểm trong mã) | **Lịch theo bản lưu:** bản lưu mới ghi `rua.cal = 2`; thiếu khoá = lịch cũ 5/8/12/15/5 giữ nguyên từng số. `LENS`, `LAST`, dữ liệu ngày đọc qua một hàm theo `cal` | Bản lưu cũ không phải chuyển đổi gì. Test cũ vẫn là lưới an toàn |
| 2 | Cung (04), Boomerang (05), bọ pha lê (04) trong slice | Chỉ **Ná, Lao, bậc 1**. Cung trao sáng ngày 8 | Vùng 1 dài 7 ngày, bậc 2 và Cung đòi hạ trùm |
| 3 | Mốc hành vi bậc 2 không tới được trong slice | Hành vi lõi có **ngay từ bậc 1**: Ná chạy thì bắn nhanh, Lao đứng 0,6 giây thì ném nặng. Mốc 2/4/7 để chương sau | Vũ khí phải khác nhau từ ngày 2, không phải từ ngày 8 |
| 4 | 10 thẻ nét | **8 thẻ**: Đá nảy, Nổ xác, Đánh lưng, Phá đòn, Đà chạy, Né sát, Đứng vững, Giữ lều. Mang 3 (ô mở: lần lên cấp đầu, ngày 3, ngày 5) | Đủ lựa chọn cho 7 ngày; ít thứ phải cân bằng |
| 5 | Trả máu quái ngày về 2–3 phát | Trong slice: chỉ hệ số nhỏ ở ngày 4–7, đo rồi chốt. Toàn chiến dịch: trình duyệt riêng | Ngày 1–3 đang đúng mục tiêu; từ ngày 10 mới hỏng nặng |
| 6 | Quái thường "tro vỡ rồi chạy" (07) | **Không** trong slice; chỉ trùm không chết | Tốn hoạt cảnh, dễ yếu tay, không quyết định thành bại của chương |
| 7 | VFX ba vũ khí + chuỗi lên bậc | Lớp chung + Ná/Sỏi khổng lồ + Lao/Rừng lao + khoảnh khắc trùm | Khớp #2 |
| 8 | Khựng khung | Chỉ khựng riêng con trúng đòn; không đụng `time_scale` | Giữ quyết định "quay chậm chỉ khi hạ trùm" |
| 9 | Máy bắn đá trao bằng truyện | Đồng ý trong lịch mới | Món đồ thành phần thưởng của ngày đá lở |
| 10 | Khuôn K ngày 6 | Giữ; quá ngân sách thì dùng B | 02 §8.6 |
