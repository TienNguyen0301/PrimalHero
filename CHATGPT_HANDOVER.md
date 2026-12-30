# Bàn giao cho ChatGPT review

Cập nhật 30/12/2026. Repo `TienNguyen0301/PrimalHero`, nhánh `checkpoint/game-source`.

## Đang ở đâu

- **Vừa xong:** B4.4 (phần code và phần tự động) và B4.5 (chuẩn bị, chỉ đo) trên baseline `1c2bdc0`. Các commit **chỉ có ở máy, chưa push**; review theo patch gửi kèm. Đang **dừng chờ nghiệm thu**.
- Bốn công tắc `trail`, `vein`, `alpha`, `chest` trong `game/data/poi.json` đều `false`. `schema_version` vẫn 3. Không đổi combat, lịch đêm, kinh tế trong source.
- **Chưa làm:** chơi tay, FPS và giao diện trên điện thoại, web, iOS Safari. Tất cả ghi CHƯA KIỂM.

Đọc trước: [báo cáo B4.4 + B4.5](docs/B44_B45_BAO_CAO.md).

## Cần review gì

1. **Phục hồi `.tmp`** (`1f49572`, sửa thêm ở `96524d4`), `save_store.gd`: còn đường nào ghi đè file `.tmp` duy nhất không? Có lúc nào `.tmp` chưa commit thay main hoặc `.bak` lành không? Bản của version mới hơn xử lý đúng không?
2. **Búa, lambda, icon** (`2fdfe7f`): `_make_back` buông búa có làm mất vật liệu đã góp không?
3. **UI** (`eddd90c`, `96524d4`): vùng chạm nút, thứ tự nút phục hồi.
4. **Bản thử và kiểm gói** (`267a677`, `552aef5`): có đường nào đụng bản lưu thật, hoặc để lọt gói cũ, gói bật công tắc không?
5. **Cân bằng**, [B45_KINH_TE](docs/B45_KINH_TE.md) và [B45_CHIEN_DAU](docs/B45_CHIEN_DAU.md): cách đo, mức kết luận, đề xuất.

## Cần chủ dự án quyết

Bảng tám câu hỏi kèm khuyến nghị: [báo cáo mục 12](docs/B44_B45_BAO_CAO.md).

## Bằng chứng

| Kiểm | Kết quả |
|---|---|
| Regression source cuối | 119 phần, 7.038 kiểm, 0 hỏng, 0 `SCRIPT ERROR` |
| `.tmp` lành bị ghi đè, đỏ trước | 41/58 hỏng; nay 72/72 |
| Quay lui `.1`, `.3`; 9 ca migration; 16 tổ hợp công tắc | 0 hỏng |
| Node sáu cự thú | đỉnh 582, dưới 700 |
| Bot bốn kiểu × ba seed, ngày 1–55 | **11/12, cổng B4.5 chưa đạt**; C seed 23 thua 6 lần liền ở trùm ngày 25 |
| Gói bản thử và gói công tắc tắt | mỗi gói 48/48 kiểm |
| Năm phương án giảm sửa chữa và hiện trạng, 367 lượt | chưa phương án nào qua đủ cửa |

Số thô: [b45/](docs/do_can_bang/b45/). Bản đo trước, lúc lập kế hoạch: [thu_b5/](docs/do_can_bang/b432/thu_b5/), [endgame/](docs/do_can_bang/b432/endgame/).

## Rủi ro còn lại

- Kiểu chơi xây dựng, ít nâng Kho, có thể kẹt ở trùm vùng 3, 4 (báo cáo mục 8, 10).
- Chưa ai chơi tay các mục tiêu mới. iOS Safari có thể bị tai thỏ che.
- Sau khi reviewer độc lập đọc, tám finding đã sửa nhưng chưa được đọc lại.

## Luật giữ nguyên

Không merge `main`, không force push, không đổi `VERSION` bản lưu, không sửa combat hay lịch đêm, không dựng bản công khai khi chưa được bảo.
