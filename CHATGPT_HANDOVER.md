# Bàn giao cho ChatGPT review

Cập nhật 29/12/2026. Repo `TienNguyen0301/PrimalHero`, nhánh `checkpoint/game-source`.

## Đang ở đâu

- **Vừa xong:** toàn bộ B4.3.2.3 (Gate A bổ sung, dấu chân, chọn thú, thưởng, Gate B) trên baseline `3e161ab`. Các commit **chỉ có ở máy, chưa push**; review theo patch gửi kèm. Đang **dừng chờ nghiệm thu**.
- **Chưa làm:** `.4` trở đi, mới có [kế hoạch](docs/B4324_PLAN.md). Chưa dựng lại bản web nào.
- `trail` trong `game/data/poi.json` vẫn `false`; dấu chân chỉ bật trong bộ nhớ của test. `schema_version` vẫn 3.

## Cần review gì

1. **F-4323A-02, F-4323A-03** (`7b03bf2`, `349f275`), `game/scripts/save/save_store.gd`: `_whole`, `_state`, `_look`, `load_save`, `save`. Có đường nào còn đè `.bak` lành không?
2. **Vòng dấu chân** (`d914afe`), `game/scripts/turtle/hunt_poi.gd`: về trễ, gục, chuyển ngày có lọt thú không?
3. **Thưởng MD-25** (`0e48786`), `Progress.tame`, `_tame_pay`: có đường nào thưởng hai lần, hoặc thưởng xuống đĩa trước mốc sáng?
4. **Lỗi sang sáng** (`35ebf76`), `turtle_main.gd` `_quiet_fade`: lỗi có từ trước, ngoài danh sách yêu cầu, để riêng một commit.

## Cần quyết định

| Việc | Đang làm | Vì sao cần hỏi |
|---|---|---|
| Bản lưu hỏng một phần, không có `.bak` lành | vẫn vào chơi, cờ trùm trống, file gốc cất riêng, có báo | cách khác là khoá hẳn |
| Lối nào có dấu chân | lối an toàn của mọi ngày hai lối | MD-04 chưa duyệt |
| MD-32, thưởng Dê Núi | đã có trong code từ `.1`, chưa duyệt | duyệt bù hoặc gỡ trước khi bật `trail` |
| Trước khi làm `.4` | – | MD-04, MD-28, MD-29, MD-11 và luật tắt một phần công tắc |

## Bằng chứng

| Kiểm | Kết quả |
|---|---|
| Gate A bổ sung | đỏ trước 36/63 và 56/213, sau sửa 0 |
| 9 ca migration | xanh; ca 6 và ca 9 bằng gameplay thật |
| Gate B | xanh; chơi thật trên cả sáu cự thú |
| Bot ưu tiên Chuồng 3, 3 seed, bật và tắt dấu chân | Chuồng 3 ngày 7–8, hạ Thạch Vương ngày 13, không kẹt |
| Đỉnh node | 586, dưới 700; `.3` thêm 18–22 node |
| Regression source cuối | 87 phần, 3.886 test, 0 hỏng, 0 `SCRIPT ERROR` |

Chi tiết: [báo cáo](docs/B432_IMPLEMENTATION_REPORT.md) mục 14. Số thô: [thu_b/](docs/do_can_bang/b432/thu_b/).

## Rủi ro còn lại

- Chưa chơi bằng tay, chưa thử trên điện thoại và web.
- Bầy canh gần như không gây nguy hiểm (máu thấp nhất 92%).
- Quay về code `.1` chơi tiếp rồi lên thẳng bản bật dấu chân thì có thể thiếu con vừa mở mà chưa sang sáng.
- Lỗi có từ trước, chưa sửa: đang gõ búa mà vào đêm trùm rồi sang cự thú mới thì `_hammer` báo lỗi script.

## Luật giữ nguyên

Không merge `main`, không force push, không đổi `VERSION` bản lưu, không sửa combat hay lịch đêm, không dựng bản công khai khi chưa được bảo.
