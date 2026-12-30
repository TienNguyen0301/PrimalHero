# Bàn giao cho ChatGPT review

Cập nhật 30/12/2026. Repo `TienNguyen0301/PrimalHero`, nhánh `checkpoint/game-source`.

## Đang ở đâu

- **Vừa xong:** đợt ổn định cuối của B4.3.2 trên baseline `a01ac32`: sửa F-4323A-05, F-4323A-06, F-4324-01; đo vòng xoáy thua sau ngày 45; kế hoạch B4.4, B4.5. Các commit **chỉ có ở máy, chưa push**; review theo patch gửi kèm. Đang **dừng chờ nghiệm thu**.
- Bốn công tắc `trail`, `vein`, `alpha`, `chest` trong `game/data/poi.json` đều `false`. `schema_version` vẫn 3. Không đổi combat, lịch đêm, kinh tế.
- **Chưa làm:** chơi tay, điện thoại, web, FPS thiết bị thật. Chưa viết code B4.4, B4.5.

## Cần review gì

1. **Ví và công trình** (`6a45136`, `6fbeb4c`), `save_store.gd` `_whole`, `_built`, `MUST`, `LATE`: có bản lưu **hợp lệ** nào bị coi nhầm là hỏng không? Còn đường nào đè `.bak` lành không?
2. **Phục hồi** (`_fix_build`, `_opt_keys`, `_rua_keys`): phục hồi xong mở lại có luôn lành không? Có làm mất dữ liệu của bản lành không?
3. **Thưởng** (`c68099a`), `tribe.gd` `goal_claimed`, `got_goal`: còn đường nhân đôi không? Dấu mới có chặn nhầm thưởng hợp lệ không?
4. **Endgame**, [ENDGAME_VONG_XOAY](docs/ENDGAME_VONG_XOAY.md): cách đo và mức kết luận có hợp lý không?
5. **Kế hoạch** [B4.4](docs/B44_PLAN.md), [B4.5](docs/B45_PLAN.md): thiếu việc, sai phụ thuộc, tiêu chí yếu?

## Cần chủ dự án quyết

| Việc | Đang làm | Vì sao cần hỏi |
|---|---|---|
| Vòng xoáy thua, thấy từ ngày 34 | giữ nguyên | Một lượt bot kẹt ở trùm vùng 4. Sau ngày 45, P0 thắng 66%, thua liền dài nhất 8. Tám phương án giảm gánh nặng sửa chữa đều hơn, nhưng chưa đủ số để chọn |
| Mười quyết định MD đã có trong code | ghi "chờ duyệt bù" | Master từng ghi PENDING |
| Bật bốn công tắc, dựng bản thử nội bộ | đang tắt, chưa dựng | chưa có bản nào để chơi tay các mục tiêu mới |
| Đầu đàn lớn hơi yếu | giữ nguyên | theo yêu cầu không tăng máu |

## Bằng chứng

| Kiểm | Kết quả |
|---|---|
| Regression source cuối (`f48829b`) | 105 phần, 6.834 kiểm, 0 hỏng, 0 `SCRIPT ERROR` |
| Lỗi bản lưu, đỏ trước | `b43_vi` 255/387, QA độc lập 294/583; nay 0 |
| Lỗi thưởng, đỏ trước | `b43_thuong` 73/119, QA độc lập 36/105; nay 0 |
| 16 tổ hợp công tắc | 257 kiểm, 0 hỏng |
| Quay lui `.1`, `.3` | 0 hỏng: bản mẫu, bản chơi thật, bản đã nhận thưởng |
| Bot bốn kiểu × ba seed, ngày 1–55 | **11/12** tới ngày 55; C seed 11 thua 6 lần liền ở trùm ngày 40. Không chỉnh số |
| Đối chứng code cũ và mới, ngày 46–55 | thua 35% và 29%, không thấy bản sửa làm khó hơn |
| Node sáu cự thú | đỉnh 582, dưới 700 |

Chi tiết: [báo cáo](docs/B432_IMPLEMENTATION_REPORT.md) mục 16. Số thô: [thu_b5/](docs/do_can_bang/b432/thu_b5/), [endgame/](docs/do_can_bang/b432/endgame/). Việc kiểm tiếp: [kế hoạch kiểm thử](docs/B432_TEST_PLAN.md).

## Rủi ro còn lại

- Kiểu chơi xây dựng, ít nâng Kho, có thể kẹt ở trùm vùng 3, 4 (báo cáo 16.6).
- Chưa ai chơi tay các mục tiêu mới và màn khoá bản lưu.
- Bản v3 thiếu `hero`, `seen` hoặc `stats` vẫn coi là lành; chỉ còn `.tmp` lành thì coi như máy mới. Chưa sửa (báo cáo 16.11).
- Lỗi có từ trước, chưa sửa, đã đưa vào B4.4: `_hammer` khi vào đêm trùm giữa lúc gõ búa; `Lambda capture … freed` ban đêm; icon `gold` không tồn tại.

## Luật giữ nguyên

Không merge `main`, không force push, không đổi `VERSION` bản lưu, không sửa combat hay lịch đêm, không dựng bản công khai khi chưa được bảo.
