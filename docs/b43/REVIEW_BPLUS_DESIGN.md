# B4.3.1-R1 — Biên bản phản biện phương án B+

Ngày 29/12/2026. Một lượt `advanced-reviewer` (Opus), chỉ đọc: 5 phút 37 giây, 367.997 token, 64 lượt dùng công cụ. Không chạy Godot hay script. Đối tượng là **bản nháp trước khi sửa**, không phải bản đang nằm trong repo.

**Kết luận của reviewer: PHẢI SỬA TRƯỚC KHI TRÌNH.** Có 22 nhận xét: 4 chặn, 11 quan trọng, 7 nhỏ. Lead kiểm lại căn cứ trong code, dữ liệu, log và **đồng ý cả 22**. Các dòng dưới ghi cách xử lý trong tài liệu; chưa có dòng nào được sửa trong game.

> **Giới hạn:** bản sửa **chưa được review lại**, vì mỗi checkpoint chỉ có một lượt Opus. Phần mới nhất, nên soi kỹ: đêm Phá Rào, mạch theo kho, yêu cầu chuồng mới, hạn 1 rương gỗ, giảm hàng gỗ đá.

## 1. Chặn

| # | Reviewer phát hiện | Căn cứ | Đã sửa thế nào |
|---|---|---|---|
| 1 | "Gia cố cổng đó" không tồn tại: rào ba cổng chung một thanh máu. Đêm "Dồn cổng" không có thứ khắc chế | `turtle_world.gd:422-441` | Bỏ Dồn cổng. Thay bằng **đêm Phá Rào** (không có dơi, mọi con phải qua rào), đối lập với đêm Dơi. Không tách máu rào theo cổng |
| 2 | Vùng 4 thừa đá (329–851), cạn gỗ (14–36); rào, chòi đã trần. Mạch đá trước đêm Dơi là cho thứ đang thừa. Mô hình gộp gỗ đá nên che mất | log `b4_thuong` 3 seed | Mạch gỗ, mạch đá thành **một loại M**, luôn là thứ kho đang thiếu. Mô hình tách gỗ và đá. Bảng đêm nêu công trình cụ thể còn nâng được |
| 3 | Mô hình giả định Chuồng 3 từ ngày 7 (thật: ngày 24–27). Luật "hết dấu thì thành đầu đàn" cho người giữ chuồng thấp tới 48 Lõi | log; `mounts.json` | D chỉ thành M hoặc R, **không bao giờ thành A**. MD-03 hạ theo bậc thú. Số thú tính lại theo hai nhịp chuồng |
| 4 | Cửa hàng bán 40 gỗ, 40 đá mỗi ngày; cả chiến dịch là 3.600 vật liệu với 1.800 Vỏ Sò. Bốn tài liệu không nhắc | `shop.json` `deal`; `progress.gd:621-646` | Quyết định mới **MD-40**: còn 10 mỗi loại mỗi ngày |

## 2. Quan trọng

| # | Reviewer phát hiện | Đã sửa thế nào |
|---|---|---|
| 5 | "Không kiểu nào trội" chỉ đúng khi ngày mạch thu 35%; ở 25% thì thợ săn trội hẳn xây dựng | Bỏ giả định đó, mọi lối 25%. Mạch ×2,0, rương bỏ 12/12. Quét 9 tổ hợp: 8 không trội, 1 có, ghi rõ. Nói rõ R, A là **thêm quái** nên quái rơi nhiều hơn |
| 6 | Hạn 3 rương gỗ là 11,4 cấp mỗi ngày, R vẫn vô nghĩa; đồ hay đứng cấp 10 chờ tiến hoá | Hạn **1**. Bốn ô đều chờ tiến hoá thì R thành M. Tần suất chưa biết, đo ở B4.5 |
| 7 | "Đầu đàn là nguồn Lõi chủ động duy nhất" sai | Sửa thành nguồn lớn nhất tự đi lấy được; liệt kê cửa hàng, lò rèn, lái buôn |
| 8 | Rồng mở sau ngày 40, không gặp đêm Dơi nào | Bỏ cặp Rồng – đêm Dơi; phần Rồng của MD-35 sang B5 |
| 9 | "Về sớm hay săn tới chuông" đúng luật nhưng thường do bao đầy quyết định | Gắn HYPOTHESIS; số quyết định mỗi ngày sửa thành 1 chắc chắn, thêm 1–2 khi có lý do. Trần bao ghi là phần mô hình **chưa tính** |
| 10 | Cửa kiểm đứng sau mốc dùng tới nó; `do=chuan` đặt nhà cao hơn thực tế | Chuyển lên `.0`, dùng bản lưu bot, ghi sẵn cách làm khi trượt. Bảng luân phiên không còn phụ thuộc kiểu đêm |
| 11 | Người thuần thú "không bị kẹt" chưa chứng minh; quên 350 vật liệu cho Chuồng 3 | Hạ xuống HYPOTHESIS, trừ 350, thêm lượt bot ngày 6–13 ở `.3` |
| 12 | Thiếu người giữ `turtle_main.gd`, `unlocks.json`, `turtle.json`; `.1` cần file của Lead; `.2` và `.3` không độc lập thật | Bổ sung bảng sở hữu; Lead đặt mọi móc ở `.0`; mặc định làm tuần tự |
| 13 | File phiên bản mới hơn: chỉ khoá ghi thì người chơi vẫn chơi cả buổi mà không lưu được | Không cho vào chơi; khoá đặt trong `SaveStore.save` |
| 14 | Mốc Lõi, `mount_pick`, ô rương ghi trước chưa định nghĩa đủ | Danh sách `rua.tamed` riêng, bản lưu cũ không nhận bù; `mount_pick` vào `rua`; chọn ô theo ngày, có luật khi ô đầy |
| 15 | Cấp thú chung làm mất 9.000 Vỏ Sò chỗ tiêu, tài liệu nói nhẹ | Nêu số; giá đề xuất gấp ba; định nghĩa chỗ ghi; thêm rủi ro 11 (Vỏ Sò dư) |

## 3. Nhỏ

| # | Nội dung | Xử lý |
|---|---|---|
| 16 | Dẫn sai số dòng `save_store.gd` | đã sửa |
| 17 | Lợn đầu đàn không ra ở ngày cứu người | đã sửa |
| 18 | D có bốn ngày chọn đường liền ở cuối (38, 39, 41, 42) | ghi là ngoại lệ cố ý; test chỉ kiểm ngày 3–39 |
| 19 | Vài ngày mạch không theo luật kiểu đêm | hết, vì mạch không còn theo kiểu đêm |
| 20 | Đếm sát thương lều bỏ sót khỉ ném đá | thêm `enemy_impact` |
| 21 | Dồn cổng có thể làm quái kẹt; đo FPS thiếu đêm 27, 32 | bỏ Dồn cổng nên lý do không còn; đo đêm 30, 37, 39, 44 |
| 22 | Đếm sai số đêm giữ nguyên | bản mới: sửa 7, giữ 38 |

## 4. Tám câu hỏi giao cho reviewer

| Câu | Trả lời của reviewer (bản nháp) | Sau khi sửa |
|---|---|---|
| Có thêm chiều sâu thật không? | Luân phiên và quyền chọn thú là thật; đêm có tên chủ yếu là icon | Đêm có tên phải qua đo ngắn mới được làm |
| Lựa chọn giả? | Mạch đá vùng 4; mạch gỗ cho rào ngày 32; rương so với cửa hàng; Rồng cho đêm Dơi; về sớm khi bao đầy | Bốn cái đầu đã bỏ hoặc sửa; cái cuối ghi là giả thuyết |
| Chiến lược thống trị? | Giữ chuồng thấp; mua gỗ đá và rương; thợ săn trội xây dựng | Hai cái đầu bị chặn; cái thứ ba hết trong mô hình ở 8/9 tổ hợp |
| Thuần thú có bị yếu quá không? | Khó kẹt hẳn, lập luận chưa đủ | HYPOTHESIS, có lượt bot riêng |
| Hệ cũ nào mất giá? | Vỏ Sò, đá cuối game | Ghi thành rủi ro, theo dõi ở B4.5 |
| Phạm vi có quá lớn không? | `.1`, `.4` có vẻ thấp giờ; đêm có tên nên là SHOULD tới khi qua cửa | Nâng giờ hai mốc; phần **đo** là MUST, phần **làm** có điều kiện |
| Phụ thuộc, người giữ file? | Thiếu ba file, phép đo đứng sai chỗ | Đã bổ sung, đã chuyển |
| Save, exploit, hiệu năng? | Lỗi ghi đè có thật; exploit mới lớn nhất là dấu chân thành đầu đàn | Đã bịt trong thiết kế; chưa tái hiện lỗi ghi đè |

## 5. Lead kiểm lại gì sau khi sửa

- Chạy lại mọi [script](mo_hinh_bplus/); số trong bốn tài liệu lấy từ lần chạy này.
- Năm đêm đổi thành phần đều đạt tổng máu lệch dưới 2%, số con tăng không quá 8%.
- **Chưa kiểm:** mọi thứ cần chạy game. Không có số đêm nào sau B3.2.
