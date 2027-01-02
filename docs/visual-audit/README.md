# VISUAL AUDIT V1: PRIMALHERO (BEASTBACK)

Audit toàn bộ giao diện và hình ảnh của bản chơi 45 ngày. **Chỉ xem và ghi lại: không sửa mã game, không thay asset, không tạo lại hình nào.**

- **Commit baseline:** `51c6609ef1c4d97c7baaa8681c991299aba6daf1` (`b4x/tien_trinh`)
- **Nhánh audit:** `audit/visual-assets-v1`
- **Ngày:** 02/01/2027 · Godot 4.7.2 GL Compatibility · giao diện gốc 1080×1920

## Đọc theo thứ tự
| File | Nội dung |
|---|---|
| [ASSET_REGEN_QUEUE.md](ASSET_REGEN_QUEUE.md) | 35 asset cần ChatGPT tạo lại: hình hiện tại, công dụng thật, thông số |
| [UI_UX_AUDIT.md](UI_UX_AUDIT.md) | Lỗi giao diện theo màn |
| [ASSET_AUDIT.md](ASSET_AUDIT.md) | Lỗi vũ khí, trang bị, vật phẩm, sinh vật, công trình |
| [VISUAL_CONSISTENCY.md](VISUAL_CONSISTENCY.md) | VFX, ánh sáng, nền đất, độ đồng nhất |
| [ASSET_MANIFEST.csv](ASSET_MANIFEST.csv) | 631 dòng, mỗi asset một mã duy nhất |
| [findings.json](findings.json) | Dữ liệu gốc của mọi finding |
| `contact-sheets/` · `screenshots/` · `reference-assets/` | 49 bảng ghép · 753 ảnh · ảnh gốc của asset cần tạo lại |

## Kết quả
- Đã kiểm **71 màn/trạng thái giao diện** ở các ngày 1, 3, 9, 14, 25, 40, 45, sau 45 và ba tỷ lệ màn hình khác; thêm cảnh trận thật ở `screenshots/tran/`.
- Đã kiểm **630 asset**, gồm đủ 288 model. 119 asset không được mã gọi tới nên chỉ liệt kê, không chấm.
- **71 finding:** P0 0 · P1 4 · P2 37 · P3 30.
- Theo loại: lỗi UI, sửa source 20, lỗi VFX 13, lỗi icon/texture 11, đề xuất thẩm mỹ 9, lỗi model 8, lỗi dữ liệu/mô tả 6, lỗi animation 4.
- **35 asset đề xuất tạo lại:** Công trình 10, Thẻ nét 7, Trang bị 6, Icon giao diện 4, Trùm 3, Đạn 1, Quái 1, Quái tinh anh 1, Gói cửa hàng 1, Asset mới đề xuất 1. Phần còn lại sửa bằng mã, dữ liệu, ánh sáng hoặc kết xuất lại từ model có sẵn.

Năm người soát (A giao diện, B vật phẩm, C sinh vật, D công trình và môi trường, E VFX và đồng nhất) nêu 78 mục; F mở lại ảnh và mã, bỏ 5, gộp 5, thêm 3. Mức cuối của từng mục kèm lý do ở dòng "Kiểm chéo".

## Thứ tự nên xử lý
1. [UI-01](UI_UX_AUDIT.md) (P1) Đồ cự thú ghi "Chế được" cả khi thiếu nguyên liệu
2. [UI-02](UI_UX_AUDIT.md) (P1) Lựa chọn "Giữ lại / Thả đi" chỉ có icon và phần trăm, không hiểu được gì, mất gì
3. [AS-01](ASSET_AUDIT.md) (P1) Lửa chậu than là khối vàng cứng; Bếp lửa không ra bếp
4. [VC-01](VISUAL_CONSISTENCY.md) (P1) Tảng đá khai thác trong rừng săn nhìn như khối kính mờ, khác hẳn icon đá
5. [UI-12](UI_UX_AUDIT.md) (P2) Hai ô 'gỗ 60 / đá 60' hiện trong popup không liên quan
6. [UI-13](UI_UX_AUDIT.md) (P2) Thông báo dài bị cắt ở mép màn hoặc tràn khỏi khung
7. [AS-05](ASSET_AUDIT.md) (P2) Ảnh 3 skin bán Ngọc bị cắt khung, thiếu viền, lệch hẳn 5 skin còn lại
8. [VC-12](VISUAL_CONSISTENCY.md) (P2) Đêm trùm: đám khói xám trắng to phủ kín trùm
9. [AS-10](ASSET_AUDIT.md) (P2) Hoả Gầm luôn quay lưng về camera trong trận, nhìn như cái đèn lồng
10. [VC-07](VISUAL_CONSISTENCY.md) (P2) Bậc 4 "Giật lan 3 con": Lao, Ống thổi đánh đàn đứng sát thì không thấy sét nào
11. [UI-05](UI_UX_AUDIT.md) (P2) Đêm đầu: bong bóng "Cả hai phía!" đè lên thanh máu Lều, che số máu
12. [AS-09](ASSET_AUDIT.md) (P2) Ba trùm sau (Thạch Vương, Gùm, Hoả Gầm) dùng một động tác đánh cho mọi chiêu, cử động rất nhẹ
13. [UI-11](UI_UX_AUDIT.md) (P2) Số sát thương, dấu "!" và icon trạng thái chồng lên nhau, đọc không ra
14. [VC-11](VISUAL_CONSISTENCY.md) (P2) Kỹ năng đánh liên tục làm cả đàn quái chớp trắng toát, mất hình
15. [AS-03](ASSET_AUDIT.md) (P2) 7 hình icon bị dùng chung cho Thẻ nét và Thẻ số (và cả chỉ số, nhiệm vụ)

## Giới hạn của đợt này
- Ảnh giao diện y hệt nhau giữa các ngày (ví dụ các tab Cửa hàng) chỉ giữ một bản, ở ngày sớm nhất.
- Ảnh chụp bằng máy ảo không có card đồ hoạ: đúng shader và ánh sáng của game, **không** nói gì về FPS.
- Chưa bấm thử trên điện thoại, chưa xem chuyển động liên tục; animation chấm qua dải khung tĩnh.
- Ảnh kỹ năng gọi thẳng hiệu ứng, chưa chấm được độ khớp với động tác hero.
- Ảnh trong `screenshots/tran/` các mục `thu-cuoi`, `cu-thu`, `lang`, `vung`, `su-kien` chụp từ cảnh thử dùng **lịch ngày cũ 1.5**: chỉ dùng để chấm hình, số ngày và lịch mở khoá trong đó không phải của bản mới.
- Đồ và cấp ở các mốc ngày là bộ dựng sẵn giống người vừa chơi tới đó, không phải bản lưu của người thật.

## Chụp lại
Công cụ ở `tools/`. Để không đụng mã game, các cảnh chụp không nằm trong `game/`:
1. Chép `tools/va_ui.*`, `tools/va_asset.*` vào `game/tests/` của một bản chép riêng.
2. Thêm `Progress.s.tutorial = 2` ngay đầu khối `if int(a.get("tu", "1")) > 1:` trong `game/tests/bot_b4x.gd`, nếu không bàn tay dạy kéo sẽ hiện giữa màn.
3. `ui.sh <nhãn> <RxC> <thư mục ra> tu=<ngày> nhom=chinh|popup|popup2|hud|thieu|max|dai` cho giao diện; `asset.sh model|nguoi|nha|dong|hang <thư mục ra>` cho model.
4. `danh_muc.py` → `ghep.py` (contact sheet) → `chon_anh.py` (chọn, bỏ trùng, nén JPG) → `bao_cao.py` (sinh CSV và bốn báo cáo từ `findings.json`).

**Trạng thái: chờ chủ dự án và ChatGPT nghiệm thu.**
