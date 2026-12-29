# Bàn giao cho ChatGPT review

Cập nhật 29/12/2026. Repo `TienNguyen0301/PrimalHero`, nhánh `checkpoint/game-source`.

## Đang ở đâu

- **Vừa xong:** toàn bộ MUST còn lại của B4.3.2 trên baseline `a4db891`: F-4323A-04, `.4` mục tiêu và thưởng, `.6` dạy chơi, `.7` Endgame, `.8` kiểm thử tự động. Các commit **chỉ có ở máy, chưa push**; review theo patch gửi kèm. Đang **dừng chờ nghiệm thu**.
- Bốn công tắc `trail`, `vein`, `alpha`, `chest` trong `game/data/poi.json` đều `false`; chỉ bật trong bộ nhớ của test. `schema_version` vẫn 3.
- **Chưa làm:** chơi tay, điện thoại, web, FPS thiết bị thật. Chưa sang B4.4, B4.5. Chưa dựng bản web.

## Cần review gì

1. **F-4323A-04** (`6584e1a`, `120269a`), `save_store.gd` `_whole`, `validate`, `put_back`; `turtle_boot.gd`: còn đường nào đè `.bak` lành, hoặc vào chơi bằng tiến trình đã mất không?
2. **Kế hoạch ngày** (`228e4f2`), `tribe.gd` `plan_day`, `set_today`: thẻ, bản đồ, thưởng có luôn đọc cùng một nguồn không? Mở lại cùng ngày có đổi không?
3. **Thưởng** (`228e4f2`, `54b3bbc`), `progress.gd` `route_pay`, `gear_roll`; `tribe.gd` `_by_kind`: có đường nào nhận hai lần hoặc sai loại không?
4. **Công tắc tắt:** hành vi có đúng như `.3` không?
5. **Endgame** (`053da63`, `4148cbf`): ngày 46+ có cụt không, thưởng đêm có trần không?

## Cần chủ dự án quyết

| Việc | Đang làm | Vì sao cần hỏi |
|---|---|---|
| Vòng xoáy thua sau ngày 45 | giữ nguyên | bot thua 35/120 đêm, có lượt 6 ngày liền; có sẵn từ trước, không do kinh tế mới |
| Đầu đàn lớn hơi yếu | giữ nguyên | đề xuất `goal.A.hp: 2.0`, chưa áp dụng |
| Câu dạy hệ thống chung hiện cả khi công tắc tắt | đang hiện, theo MD-18 | xác nhận giữ hay không |

## Bằng chứng

| Kiểm | Kết quả |
|---|---|
| Regression source cuối (`4885efd`) | 96 phần, 4.883 kiểm, 0 hỏng, 0 `SCRIPT ERROR` |
| Gate A | `b43_khoa` đỏ trước 173/300, nay 500 kiểm, 0 hỏng |
| Bảng mục tiêu | ngày 1–45 khớp từng ô, 46–75 đúng chu kỳ |
| Quay lui `.1`, `.3` | 0 hỏng, cả bản lưu mẫu lẫn bản chơi thật |
| Bot bốn kiểu × ba seed, ngày 1–55 | 12/12 tới ngày 55; thua liền tại một đêm nhiều nhất 1 |
| Node sáu cự thú | đỉnh 582, dưới 700; `.4` thêm nhiều nhất 6 |

Chi tiết: [báo cáo](docs/B432_IMPLEMENTATION_REPORT.md) mục 15. Số thô: [thu_b4/](docs/do_can_bang/b432/thu_b4/). Việc kiểm tiếp: [kế hoạch kiểm thử](docs/B432_TEST_PLAN.md).

## Rủi ro còn lại

- Chưa ai chơi tay các mục tiêu mới.
- Bot chạy trên `5b4deab`, trước commit giao diện `b88f5bb` và bản sửa việc gom ngày 29 `b53a976`.
- Nhận thưởng mục tiêu, quay về code cũ rồi lên lại trong cùng một ngày thì cờ đã nhận bị mất.
- `rua.build` có giá trị con sai kiểu chưa được kiểm.
- Lỗi có từ trước, chưa sửa: `_hammer` khi vào đêm trùm giữa lúc gõ búa; `Lambda capture … freed` ban đêm; icon `gold` không tồn tại trong thông báo nhặt trang bị.

## Luật giữ nguyên

Không merge `main`, không force push, không đổi `VERSION` bản lưu, không sửa combat hay lịch đêm, không dựng bản công khai khi chưa được bảo.
