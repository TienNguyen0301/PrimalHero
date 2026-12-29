# Bàn giao cho ChatGPT review

Cập nhật 29/12/2026. Repo `TienNguyen0301/PrimalHero`, nhánh `checkpoint/game-source`.

## Đang ở đâu

- **Vừa xong:** phương án A, commit `c39a457`, trên baseline `493d503`. Đang **dừng chờ review**.
- **Chưa làm:** `.3` (dấu chân, bắt thú), `.4` trở đi. Chưa dựng lại bản web nào.
- **Mục tiêu 700 node: đạt ở mọi vùng.** Đỉnh ngày chơi thật 713 → 585.

## Cần review gì

`git diff 493d503 c39a457 -- game`: một file code, bốn file test.

1. `game/scripts/turtle/harvest.gd`: mảnh cây, đá, thạch anh diễn xong thì gỡ hẳn thay vì ẩn. Gốc cây và đá vụn ở lại.
2. Có còn tween, callback hay nhát đánh nào chạm vào mảnh đã gỡ không? Bảng rà tham chiếu ở mục 12.2.
3. Nhát cuối ném lại mảnh đỉnh đang bay (0,56 giây so với 0,62 giây). Bản cuối giữ cả hai lượt để không lệch hình.
4. Hai test cũ (`test_b43_tuyen`, `test_rua`) đổi từ "mảnh đang ẩn" sang "mảnh đã gỡ". Có hợp lý không?

## Bằng chứng

| Kiểm | Kết quả |
|---|---|
| 71 ảnh trước/sau | 0 điểm ảnh khác |
| 3.061 khung nhật ký người chơi và dân chặt | giống hệt |
| 37 ngày chơi mô phỏng | đỉnh 585; số nhát không đổi |
| Rò rỉ, 46 lần chặt hết rồi dựng lại | không |
| Regression source cuối | 60 phần, 2.632 test, 0 hỏng |

Chi tiết: [báo cáo](docs/B432_IMPLEMENTATION_REPORT.md) mục 12. Số thô: [phuong_an_a/](docs/do_can_bang/b432/phuong_an_a/). Cách chạy test: [REVIEW_GUIDE.md](REVIEW_GUIDE.md) mục 4 (repo không có asset nên không chạy được game từ bản clone).

## Điều cần biết khi đọc số

- Số node không kể quái. 700 là mục tiêu hiệu năng, không phải giới hạn kỹ thuật; test không nới.
- `test_b43_dinh` đo lúc đã hết mỏ (571). Đỉnh thật là 585, nằm giữa lúc khai thác.
- Stress nhân tạo vẫn 785: mọi cây đá bị đúng một nhát rồi bỏ, phương án A không giảm trường hợp này.
- Món nhặt được dao động giữa các lần chạy ở cả bản cũ lẫn bản mới.
- Chưa đo FPS trên điện thoại.

## Chờ quyết định trước `.3`

- MD-03 (yêu cầu cấp chuồng mới), MD-25 (thú chở đồ, mốc thưởng Lõi): còn PENDING.
- Trần node đề nghị: 40 cho `.3`, 30 cho `.4`. Dư hiện nay ít nhất 114.
- Kế hoạch `.3` và 9 ca migration: báo cáo mục 11. Lỗi mất thú ở ca 1 và ca 7 đã tái hiện đỏ, chưa sửa, hiện không ảnh hưởng người chơi vì công tắc dấu chân đang tắt.

## Luật giữ nguyên

Không merge `main`, không force push, không đổi `VERSION` bản lưu, không sửa combat hay lịch đêm, không dựng bản công khai khi chưa được bảo.
