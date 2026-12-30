# Checklist thiết bị thật (B4.4) — mọi ô đang CHƯA KIỂM

Điền `ĐẠT` / `HỎNG (ghi lỗi)` chỉ khi đã thử trên thiết bị thật. Giả lập, headless, máy bàn thu nhỏ cửa sổ **không** tính.

## Quy tắc thiết bị

- Tiêu chí **≥30 FPS** ở đêm 30, 37, 39, 44 là cho máy **TẦM THẤP** (Master 11.6 trong [đề xuất Master B4.3](B43_MASTER_DESIGN_PROPOSAL.md), MD-23). Kết quả máy tầm trung hay máy bàn **không được dùng thay**: máy tầm trung là đo thêm.
- Giả lập, headless, máy bàn thu nhỏ cửa sổ **không** tính.
- Một lượt đo có chữ "CẢNH BÁO: vẽ bằng phần mềm" là bỏ.

## Cách nối bản thử (cần chủ dự án cho phép)

Bản thử chỉ nghe `127.0.0.1` và chỉ có preset Web, chưa có app đóng gói.

### Android: cáp, giữ nguyên localhost

```
bash tools/ban_thu.sh chay <đích>                      # nếu chưa chạy
adb devices                                            # người chạy tự lấy serial
bash tools/do_android.sh may <serial> --dong-y         # thông tin máy, chỉ đọc
bash tools/do_android.sh mo  <serial> ngan --dong-y    # đêm 30, 37, 39, 44
bash tools/do_android.sh mo  <serial> dai --dong-y     # lượt 30 phút
bash tools/do_android.sh don <serial> --dong-y         # gỡ cổng
```
Thay `--dong-y` bằng `--kho` để xem lệnh trước mà không chạm điện thoại. Cần bật "Gỡ lỗi USB" trên máy (chủ máy tự bật).

### iPhone (Safari): qua mạng LAN

Đọc từ mã, **chưa thử trên iPhone**:

- Không cần header COOP/COEP: preset Web có `variant/thread_support=false`.
- Không bắt buộc HTTPS để chạy: `game/web/trang_tai.html` bỏ qua cảnh báo thiếu "Secure Context" khi không dùng luồng, và có đoạn thay AudioWorklet cho trang HTTP.
- `ban_thu.sh chay` (`phuc_vu.py`) chỉ nghe `127.0.0.1` nên iPhone không vào được.

Đường ngắn nhất, cùng Wi-Fi, chỉ nghe đúng địa chỉ LAN, tắt bằng Ctrl+C ngay khi đo xong:

```
ip=$(hostname -I | cut -d' ' -f1)
python3 -I -m http.server 8797 --bind "$ip" --directory <đích>/game/build/web
```
Trên iPhone mở `http://<ip>:8797/?fps=all&giay=30`, chụp màn kết quả. Địa chỉ này có bộ nhớ riêng, không đụng bản đang chơi.

Qua HTTP thì tiếng đi đường dự phòng (ScriptProcessor), khác bản phát hành. **Mục 10 (âm thanh)** và số FPS dùng để nghiệm thu nên đo lại qua HTTPS: `python3 -I tools/web_serve.py 8797 <đích>/game/build/web <cert.pem> <key.pem>` (chứng chỉ tự ký như trong `tools/web.sh serve`, thêm `-addext "extendedKeyUsage=serverAuth"`; Safari sẽ cảnh báo, người thử bấm chấp nhận). Lệnh này nghe trên **mọi** giao diện mạng.

**Cần chủ dự án cho phép:** mở một cổng trong mạng LAN (HTTP hoặc HTTPS), và nếu tường lửa chặn thì mở cổng đó. Không mở cổng ra Internet.

## Thiết bị

| Mục ghi | Android tầm thấp | Android tầm trung (đo thêm) | iPhone | Web máy bàn |
|---|---|---|---|---|
| Tên máy | Xiaomi Redmi Note 8 (**ứng viên, chưa được chủ dự án xác nhận**) | ______ | ______ | ______ |
| Chip | `trinket` (Snapdragon 665) | ______ | ______ | CPU ______ · GPU ______ |
| RAM | 3,7 GB | ______ | ______ | ______ |
| Android / iOS / HĐH | Android 11 | ______ | ______ | ______ |
| Trình duyệt, phiên bản | Chrome 159 | ______ | Safari ______ | ______ |
| Độ phân giải | 1080×2340 | ______ | ______ | cửa sổ ______ |
| Tần số quét | 60 Hz | ______ | ______ | ______ |
| Pin % đầu → cuối, có cắm sạc? | ______ | ______ | ______ | — |
| Nhiệt đầu → cuối | ______ | ______ | ______ | — |
| Ngày, giờ đo | ______ | ______ | ______ | ______ |
| Mã bản thử (commit) | ______ | ______ | ______ | ______ |
| Người đo | ______ | ______ | ______ | ______ |
| Trạng thái | **CHƯA KIỂM** | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM |

Thông số Redmi Note 8 là máy Lead nhìn thấy cắm vào máy dựng; chưa chạy bản thử nào trên nó.

## FPS (`?fps=all&giay=30`)

Mỗi ô ghi: FPS TB / 1% thấp / khung chậm nhất (ms). Đạt khi FPS TB ≥30; 1% thấp và khung chậm nhất ghi để soi giật (chưa có ngưỡng được duyệt).

| Lượt | Android tầm thấp | Android tầm trung | iPhone | Web máy bàn |
|---|---|---|---|---|
| Đêm 30 | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM |
| Đêm 37 | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM |
| Đêm 39 | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM |
| Đêm 44 | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM |
| 30 phút: vòng đầu (`?fps=all&giay=60&phut=30`) | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM |
| 30 phút: vòng cuối | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM | CHƯA KIỂM |

Web: FPS bị chặn trên theo tần số màn hình (không tắt được vsync).

## Kiểm chức năng

| # | Việc | Đạt khi | Android tầm thấp | Android tầm trung | iOS Safari | Web máy bàn |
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
