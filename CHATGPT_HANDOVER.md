# Bàn giao cho ChatGPT review

Cập nhật 29/12/2026. Repo `TienNguyen0301/PrimalHero`, nhánh `checkpoint/game-source`.

## Đang ở đâu

- **Vừa xong:** B4.3.2.3-A (chuyển bản lưu, nền thuần hoá thú) trên baseline `775b8bc`. **Chưa commit, chưa push**, nên GitHub chưa có; review theo diff được gửi kèm. Đang **dừng chờ nghiệm thu**.
- **Chưa làm:** `.3-B` (dấu chân, cứu, dắt về, thưởng), `.4` trở đi. Chưa dựng lại bản web nào.
- `trail` trong `game/data/poi.json` vẫn `false`. `schema_version` vẫn 3.

## Cần review gì

1. `game/scripts/save/save_store.gd`: `_look`, `_hold_tame`, `_to_herd`, `validate`. Có đường nào ghi đè file gốc trước khi cất xong không?
2. `game/scripts/progression/progress.gd`: `_herd_in` trong `commit()`. Thú có được báo đúng một lần, huy hiệu không nhân đôi?
3. `game/scripts/turtle/tribe.gd` và trường `trail` trong `mounts.json`: đúng 7 thú cốt truyện, 14 thú dấu chân.
4. **Lựa chọn cần quyết:** bảng chuồng MD-03 chỉ có hiệu lực khi `trail` bật. Áp ngay là tặng sớm thú.
5. "Gate A" không có định nghĩa trong repo; tôi hiểu là 9 ca và luật bất biến ở mục 7 báo cáo.

## Bằng chứng

| Kiểm | Trước | Sau |
|---|---|---|
| 29 bản lưu do code `775b8bc` ghi, mở lúc dấu chân bật | 16 bản mất thú | 0 |
| Bốn trùm × chuồng 0–5 × hai lúc nâng (48 ca) | 26 ca mất | 0 |
| Ca 9: `.3` → code `.1` → code mới, 45 bản | – | không mất con nào |
| Regression source cuối | 60 phần, 2.632 test, 0 hỏng | 61 phần, 2.775 test, 0 hỏng |

Chi tiết: [báo cáo](docs/B432_IMPLEMENTATION_REPORT.md) mục 13. Số thô: [thu_a/](docs/do_can_bang/b432/thu_a/).

## Phần chờ tích hợp ở `.3-B`

- Ca 6 và ca 9 mới kiểm bằng fixture (gọi thẳng `Progress.tame`), chưa có cứu, dắt về và thưởng thật.
- Chữ "Cách có" trên thẻ thú phải đổi theo bảng chuồng mới khi bật dấu chân.

## Rủi ro còn lại

- Quay về code `.1` chơi tiếp rồi lên thẳng bản bật dấu chân thì có thể thiếu con vừa mở mà chưa sang sáng.
- Lỗi có từ trước, chưa sửa: đang gõ búa mà vào đêm trùm rồi sang cự thú mới thì `_hammer` báo lỗi script.
- Chưa thử trên điện thoại và web.

## Luật giữ nguyên

Không merge `main`, không force push, không đổi `VERSION` bản lưu, không sửa combat hay lịch đêm, không dựng bản công khai khi chưa được bảo.
