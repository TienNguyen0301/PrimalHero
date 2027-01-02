# B4X — Hướng Lead chốt sau đợt nghiên cứu 1 (31/12/2026)

Dùng làm khung cho đợt 2. Trạng thái: ĐỀ XUẤT, chờ chủ dự án duyệt trong Master Design. Agent được bác lại nếu có căn cứ trong mã.

1. **Hướng A "Đường của Cụ Rùa"** (01, mục 3): mỗi chương là một chuyến phiêu lưu có đầu mối nhiều ngày; mỗi ngày MỘT chuyện nhớ được, MỘT nơi có hình học riêng; thứ mang về nhìn thấy trên lưng thú và đổi trận đêm. Mượn từ roguelite: thẻ lên cấp đổi cách đánh. Mượn từ làng sống: người cứu được là người phát đầu mối.
2. **Câu hỏi lớn toàn game** (07): "Viên đá trong tay mình là của ai?" Trùm đòi đá vì bầy của nó cần hơi ấm. Cụ Rùa **ủ** đá rồi trao, không ăn.
3. **Độ dài vùng đề xuất: 7 / 8 / 12 / 13 / 5 = 45** (nay 5/8/12/15/5). Trùm ngày 7, 15, 27, 40, 45. Lấy 2 ngày từ vùng 4 đang rỗng cho vùng 1 đang dồn cục. FACT: mã đếm ngày theo từng vùng (`tribe.gd` `LENS`, `cn()`), bản lưu đã qua vùng 1 không bị lệch ngày trong vùng; `LAST := 5` và `unlocks.json` cần rà.
4. **Vertical Slice = trọn chương 1 Rừng Sỏi, 7 ngày, chơi từ bản lưu mới**, kết bằng sáng ngày 8 thấy cửa Hang Pha Lê. Lý do: đây là nơi người chơi bỏ game sớm nhất, không cần bản lưu dựng sẵn hay nhảy cóc, thứ làm ra dùng thẳng cho game thật. Cung truyện Hang Pha Lê của 07 giữ làm chương 2. Khoảnh khắc "lấy đá, ổ con non tối đi" được đưa một bản nhỏ vào cuối chương 1 để câu hỏi lớn bật ra ngay phiên đầu.
5. **Địa hình** (03): 6 khuôn hình học thật trên nền phẳng (K vòng khoá, B bậc, R hẻm rượt, D đầm cầu, T tổ, X xác cự thú; V dung nham để sau), đường chính chạy bắc–nam. Camera giữ 59°: tầm nhìn khoảng 19 m phía trên hero nên không dựa vào mốc cao từ xa; dùng lướt máy quay đầu ngày và vệt dẫn.
6. **Một ngày thám hiểm không đồng hồ mỗi chương** (xin phép chủ dự án). Ngày thường giữ 100–125 giây.
7. **UI** (06): mỗi ngày tối đa một hệ mới, mở bằng việc trong truyện; HUD và tab mọc dần; một hàng đợi thông báo, im khi đang đánh; cảnh nhận món 3 hạng; dải chấm chương; tổng kết đêm hé ngày mai.
8. **Nhịp**: chữa "quá nhanh" bằng báo trước, khoảnh khắc và hậu quả thấy được; không tăng máu, không tăng giờ farm, không làm chậm hero.
9. Quái "tro vỡ rồi chạy đi" thay vì chết: thử trong slice, giữ cú văng trước; yếu tay thì bỏ.
