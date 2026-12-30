# Lượt thăm dò của Lead: N2 (luật P0, sửa bàn và nâng Kho trước) từ ngày 1 tới 55
Ghi 31/12/2026 trước khi chạy. KHÔNG thuộc thiết kế đã chốt (tiêu chí nói không nhóm nào đạt cửa 3 thì không chạy đợt 4), nên **không dùng để tuyên bố đạt cửa nào hay qua cổng 12/12**.
Câu hỏi: người chơi làm theo hai gợi ý mới ngay từ đầu, không đổi luật nào, thì có tới được ngày 55 không, và ngày 1–30 có dễ đi không.
Mẫu: bốn kiểu × seed 43, 47, 53, chia đoạn 1–15, 16–30, 31–45, 46–55, so với chuỗi dựng N1 cùng seed (10/12 tới sáng 46). Báo đủ 12, không chạy lại vì kết quả.
Thu Dec 31 03:52:18 AM +07 2026

## Bổ sung: kiểu C với hệ số sửa 0,10 (P1b), từ ngày 1
Ghi trước khi chạy, SAU khi đã thấy kết quả N2: 9/12 tới ngày 55, cả ba C kẹt ở trùm ngày 40 sau khi thua 27/27 đêm thường ngày 31–39. Vì chọn kiểu C sau khi thấy số nên đây là thăm dò, không gộp vào số chính.
Câu hỏi: hệ số sửa 0,10 có phá được vòng "hỏng, sửa không kịp, thua tiếp" không?
Mẫu: C seed 43, 47, 53; N3 (P1b, bot cũ) và N4 (P1b, nâng Kho và sửa bàn trước), chia đoạn như trên. Đối chiếu sẵn có: N1 (kẹt ngày 25 ở seed 43, 47; seed 53 tới sáng 46) và N2 (kẹt ngày 40 cả ba). Báo đủ 6 chuỗi, không chạy lại vì kết quả.
Thu Dec 31 04:30:53 AM +07 2026
