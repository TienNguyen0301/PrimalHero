# Checklist thiết bị thật (B4.4) — mọi ô đang CHƯA KIỂM

Điền `ĐẠT` / `HỎNG (ghi lỗi)` chỉ khi đã thử trên thiết bị thật. Giả lập, headless, máy bàn thu nhỏ cửa sổ **không** tính.

Lưu ý phạm vi hiện tại: bản thử chỉ nghe `127.0.0.1` và chỉ có preset Web. Muốn thử trên điện thoại cần chủ dự án cho phép mở trong mạng LAN (HTTPS) hoặc nối cáp chuyển cổng (Android: `adb reverse tcp:8796 tcp:8796`, giữ nguyên localhost). Chưa có app Android/iOS đóng gói.

Máy: Android thấp ______ · Android vừa ______ · iPhone (Safari) ______ · Web máy bàn ______

| # | Việc | Đạt khi | Android thấp | Android vừa | iOS Safari | Web máy bàn |
|---|---|---|---|---|---|---|
| 1 | Cài/mở lần đầu (xoá dữ liệu trang trước) | thanh tải chạy hết, vào ngày 1; ghi số giây | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM |
| 2 | Mở lần hai | vào lại đúng làng, nhanh hơn | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM |
| 3 | Tai thỏ, thanh điều hướng, góc bo | không nút/chữ nào bị che | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM | — |
| 4 | Màn 360×640 và dài (19,5:9) | không tràn chữ, nút vừa ngón | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM |
| 5 | Đóng tab / vuốt tắt **giữa ngày** | mở lại đúng sáng hôm đó | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM |
| 6 | Chuyển sang app khác 5 phút rồi quay lại | không trắng màn, không mất tiếng vĩnh viễn | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM |
| 7 | Hết dung lượng khi sang sáng | báo "Chưa ghi được bản lưu", bản cũ còn nguyên | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM |
| 8 | Chế độ ẩn danh / riêng tư | vào được; biết là tiến trình mất khi đóng (có báo hay không: ghi) | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM |
| 9 | Xoay ngang rồi dọc lại | không vỡ bố cục, không nạp lại | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM | — |
| 10 | Âm thanh | im trước lần chạm đầu, có tiếng sau đó; công tắc gạt im lặng (iOS) | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM |
| 11 | Chơi 30 phút liền | không tụt dần, không nóng bất thường, không bị trình duyệt nạp lại | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM |
| 12 | FPS đêm 30, 37, 39, 44 (`?fps=all&giay=30`, chụp màn kết quả) | ≥30 FPS; ghi TB và 1% thấp | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM |
| 13 | FPS 30 phút (`?fps=all&giay=60&phut=30`) | vòng cuối không thấp hơn vòng đầu quá 10% (ngưỡng tự đề xuất) | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM |
| 14 | Màn bản lưu hỏng (`?nap=hong`) | hai nút đọc được, không bấm nhầm | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM |
| 15 | Bộ nhớ trình duyệt bị dọn (iOS xoá sau 7 ngày không mở) | ghi lại hành vi | — | — | CHƯA KIỂM | — |

Web: thanh FPS bị chặn trên theo tần số màn hình (không tắt được vsync).
