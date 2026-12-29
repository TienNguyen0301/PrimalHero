# B4.3.2 — Báo cáo triển khai `.0` và `.1`

Chủ dự án duyệt ngày 29/12/2026: phương án B+ có điều kiện, **chỉ** `.0` và `.1`, dừng sau `.1`. Gốc thiết kế `ad0aafd`, gameplay gốc `65bcf4a`. Thiết kế: [Master Design](B43_MASTER_DESIGN_PROPOSAL.md).

Nhãn: **FACT** đã đo hoặc đã test · **ESTIMATE** ước tính · **HYPOTHESIS** cần kiểm chứng.

## 1. B4.3.2.0 — nền, bản lưu, đo cửa

### 1.1 Bản lưu (MD-37)

| Tình huống | Trước | Nay |
|---|---|---|
| File chính hỏng | dùng `.bak`, rồi ghi đè file hỏng | chép riêng sang `<tên>.bad-<giờ>` trước lần ghi đầu; cùng một nội dung chỉ cất một bản |
| Cả hai file hỏng | làng mới ghi đè luôn | cất riêng cả hai rồi mới tạo làng mới |
| `schema_version` cao hơn bản game | coi là hỏng, ghi đè | trạng thái `newer`: màn báo, không vào chơi, khoá mọi đường ghi |
| Lần ghi đầu của B4.3 | – | chép `save_rua.pre_b43.json`, không đè nếu đã có; chép dở không để lại bản cụt mang tên thật |
| Chép dự phòng thất bại (hết đĩa) | – | không ghi, báo "Chưa ghi được bản lưu, đừng tắt game" |
| Ghi bản lưu | tin mã lỗi | đọc lại đủ từng chữ file tạm rồi mới thay bản đang có |
| `gear.json`, `mounts.json`… hỏng | vẫn đọc và có thể ghi bản lưu | chưa có dữ liệu thì không đọc, không ghi bản lưu |
| Máy còn `save_rua_that.json` (bản cũ) | chép đè rồi xoá, không kiểm | cất bản đang có, chép đủ mới xoá nguồn; gặp bản mới hơn thì không đụng tới |

`VERSION` giữ 3. Khoá mới nằm trong `rua`: `tame_v`, `trail`, `tamed`, `today`, `mount_pick`, tự kiểm kiểu. Khoá tạm `herd_new` (**thêm ngoài doc**): con thú vừa đủ điều kiện đúng lúc chuyển bản lưu, để sáng đó vẫn được báo; báo xong tự xoá.

**Migration:** thú mở theo cấp chuồng cũ được ghi hẳn vào đàn đúng một lần. 16 bản lưu mẫu: không mất khoá nào, không số nào giảm. **Rollback:** code gốc mở lại cả 16 bản do B4.3 ghi, không mất gì, khoá mới vẫn còn sau khi code cũ ghi lại (48/0).

### 1.2 Khung chung

`hunt_map.gd`, `hunt_poi.gd`, `data/poi.json`, `data/layouts.json`; `Tribe.plan_day`, `night_kind`, `mount_cond`; `Progress.tame`, `trail_*`. **Mọi công tắc đang tắt.** Bản đồ sinh ra có mã băm giống hệt bản gốc trên Cụ Rùa.

**Thay đổi hành vi so với bản gốc:** con thú có tên trong đàn mà chưa đủ điều kiện (chỉ có ở bản lưu rất cũ) nay cưỡi được; trước đây bị ẩn. Đây là hệ quả của "không ai mất thú".

### 1.3 Kết quả test (FACT)

| Phần | Kết quả |
|---|---|
| Regression 53 phần | **2.258 test, 0 hỏng** ([bảng](do_can_bang/b432/regression_0/ket_qua.txt)) |
| `test_b43_save` | 105/0; trên code gốc đỏ 50/90, trên `.0` trước khi sửa theo review đỏ 9/105 |
| `test_b43_map`, sáu cự thú | mỗi con 228 bản đồ, đích nào cũng đi về được |
| Quay lui | 48/0 |
| Cách ly (MD-21) | **đạt**: hai cây chép hẳn asset, import song song, 3.272 file gốc không đổi, test giống lúc chạy một mình |

Đổi một kỳ vọng test cũ: `test_rua` "thú chưa có thì ghi rõ cách có" gỡ thêm con thú khỏi đàn, vì từ nay đã vào đàn là giữ.

Ngưỡng số node của bản đồ: thiết kế ghi 700, bản gốc đã 728 (không kể quái). Test đặt 730; con số 700 chưa đạt được từ trước B4.3.

### 1.4 Cửa đo đêm có tên: **KHÔNG ĐẠT** (FACT)

12 lượt, bản lưu bot, lượng vật liệu gần bằng nhau (rào 270, chòi 275), 3 seed mỗi nhánh. Số là % máu lều thấp nhất.

| Đêm | Dồn vào rào | Dồn vào chòi | Lệch trung bình |
|---|---|---|---|
| 21, Dơi 50% | 81 / 70 / 72 (74,3) | 78 / 75 / 70 (74,3) | **0** |
| 23, Phá Rào | 100 / 100 / 100 | 100 / 100 / 83 (94,3) | **5,7** (cần 10) |

Đêm Dơi không trừng phạt người dồn vào rào; đêm Phá Rào quá dễ để thấy khác biệt. Không chỉnh số để ép đạt. Hệ quả theo Master: **không** làm icon báo đêm, **không** gọi đây là một quyết định chiến lược. Giới hạn: đã hạ cấp rào và chòi so với bản lưu bot để có chỗ cho hai nhánh; 3 seed.

### 1.5 Hiệu năng cơ sở

Vẽ bằng CPU (llvmpipe) trên i5-7500, 540×960. **Không phải FPS điện thoại.** Bản gốc và `.0`: số node bằng nhau ở cả 7 cảnh (888–1.144), luật game trung vị 0,5–1,0 ms mỗi nhịp, 250–353 lượt vẽ, 262–716 nghìn tam giác. Thời gian khung hình lệch theo tải máy lúc đo nên không dùng để so. FPS máy thật: **chưa đo**.

### 1.6 Review độc lập

Một lượt review lớp lưu. Không thấy đường nào mất tiến trình trong điều kiện bình thường. Đã sửa 5 điểm: báo thú mới lúc chuyển bản lưu, bản dự phòng chép dở, đọc lại file tạm, đường `save_rua_that.json`, dữ liệu game hỏng; cùng việc cất trùng file hỏng. Giả thuyết "đĩa đầy làm hỏng cả hai bản" **không tái hiện** được khi ghi thật vào `/dev/full`.

Chưa sửa, có từ trước: khoá cấp một sai kiểu về mặc định (bản gốc còn trong `.bak` và `pre_b43`); bản web mở hai tab có thể đè nhau (HYPOTHESIS); IndexedDB hết hạn mức có thể vẫn báo ghi được (HYPOTHESIS). **Cần nhớ khi bật `trail`:** bản lưu `.0` dừng đúng lúc vừa hạ trùm.
