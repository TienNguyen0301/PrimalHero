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

## 2. B4.3.2.1 — lỗi và luật nền

Test tái hiện `test_b43_exploit` viết trước khi sửa: trên code `.0` đỏ **55/94**, sau khi sửa **101/0** (code cũ dừng sớm ở vài nhánh nên ít test hơn).

### 2.1 Lỗi đã sửa

| Lỗi | Trước | Nay | Quyết định |
|---|---|---|---|
| Mất chiến thắng cuối | trùm cuối đã gục, lều sập trong 2,6 giây chờ kết đêm: tính thua, làm lại ba đêm | vẫn là thắng, thưởng một lần. Trùm còn sống mà lều sập thì vẫn thua như cũ | MD-14 |
| Nhân Ngọc | mua trang trí bằng Ngọc vừa nhận rồi tắt app: còn món, nhận lại Ngọc | ảnh chụp buổi sáng không đủ Ngọc thì món đó chưa ghi riêng; sang sáng ghi cả hai | MD-14 |
| Tự cưỡi sai | có con bậc cao hơn là đổi, kể cả khi chậm hơn hoặc người chơi đã chọn con khác | chọn tay (hoặc Cho nghỉ) luôn thắng; chưa từng chọn thì chỉ đổi sang con **nhanh hơn**; con mới có huy hiệu trong tab Thú tới khi xem thẻ | MD-17 |
| Dê Núi vô tác dụng | hứa "Không bị làm chậm", không đòn nào làm chậm người chơi | mỗi mỏ đập xong lúc đang cưỡi thêm 1 món, tối đa **10 món mỗi ngày** | MD-32 |
| Tháp đồng trên Cụ Rùa | đã xây mà về Cụ Rùa thì không bắn | bắn từ giữa làng, mạnh như trên con khác (715 và 715 sát thương trong 6 giây) | MD-14, P7 |

"Mặc tốt nhất" là lệnh tay: lấy con nhanh nhất và trả quyền chọn về cho game.

### 2.2 Luật Alpha

| Thứ | Trước | Nay | Ở đâu |
|---|---|---|---|
| Gói mua | bấm là nhận, không trừ tiền | **tắt** ở cả cổng mua lẫn hàm nhận gói; ẩn Ưu đãi, Nạp ngọc, dấu cộng ở ô Ngọc; quầy Nạp còn lại phần đổi Ngọc, tên là "Đổi" | `shop.json` `sell` |
| Quảng cáo `chest`, `double` | mỗi ngày trong game | **tắt**. Luật phát hành viết sẵn: một lần mỗi **ngày thật UTC**, vặn lùi đồng hồ không được thêm | `shop.json` `ads` |
| Quảng cáo `lost`, `mend`, `wait` | mỗi ngày trong game | giữ, một lần mỗi lượt chơi trong ngày | như trên |
| Đã bấm mua thử "Gỡ quảng cáo" | nhận quà tức thì | dòng mua vẫn còn trong bản lưu, tạm không có tác dụng | – |
| Rương gỗ mua | không giới hạn | 1 mỗi ngày trong game, giá 30 giữ nguyên; rương thưởng không tính | `chests.wood.day_max` |
| Gỗ, đá cửa hàng | 40 giá 18, 40 giá 22 | 10 giá 5, 10 giá 6 | `deal` |
| Cấp thú | riêng từng con, 450 Vỏ Sò mỗi con | chung cả đàn = cấp cao nhất đang có; giá gấp ba, tổng 1.350; cấp mới ghi vào con đang cưỡi | MD-31, `cost.mount` |

Ghi chú UTC: đồng hồ máy có thể vặn **tới** để lấy thêm lượt. Chống được cần máy chủ; hiện hai chỗ này tắt nên chưa ảnh hưởng.

### 2.3 Bản lưu cũ

- Không mất cấp nào: cấp riêng từng con nằm nguyên trong file, bỏ tính năng thì vẫn đọc được như cũ.
- Bản lưu đang cưỡi con không phải bậc cao nhất, hoặc đang cho thú nghỉ: coi là đã chọn tay. Đang cưỡi con bậc cao nhất: coi là game tự chọn, **không** đổi ngay, chỉ đổi khi có con mới nhanh hơn.
- Người đã nuôi nhiều con không được hoàn Vỏ Sò (thiết kế không nêu, xem mục 4).

### 2.4 Kết quả test

| Phần | Kết quả |
|---|---|
| Regression 54 phần | **2.359 test, 0 hỏng** ([bảng](do_can_bang/b432/regression_1/ket_qua.txt)) |
| `test_b43_exploit` | 101/0 (trên `.0`: đỏ 55/94) |
| `test_b43_save`, gồm 16 bản lưu mẫu | 105/0 |
| Quay lui: code gốc `ad0aafd` mở 16 bản do `.1` ghi | 48/0 |
| Quét tràn chữ mọi màn, cả bản Alpha lẫn bản đủ nút | 0 chỗ |

Lượt đầu có 3 chỗ hỏng, đều là kỳ vọng cũ (thử mua gói giả, đọc cấp riêng của Lợn Gai); sửa test rồi chạy lại đúng hai phần đó. Đã xem ảnh chụp Cửa hàng, tab Thú và thẻ thú.

Không đụng `combat/`, `weapons.json`, `gear.json`, máu trùm, `nights.json`, số thưởng.

Kỳ vọng test cũ đã đổi, đều do luật được duyệt:

| Test | Đổi gì |
|---|---|
| `test_rua` thú | tự cưỡi theo tốc độ thay vì theo bậc; chọn tay đi qua `Progress.ride`; lợi thế Dê Núi |
| `test_rua` cửa hàng | gỗ 10 giá 5; ô Ngọc không có dấu cộng |
| `test_rua` gói mua, nhân đôi, cột nút, quét tràn chữ | bật công tắc trong lúc thử để luật cũ vẫn được kiểm, xong tắt lại; quét thêm bản Alpha |
| `test_b42` rương gỗ | bỏ hạn trong lúc thử công thức hoàn với nhiều rương liên tiếp |

### 2.5 Phần tự thêm ngoài doc

Dòng "Cấp thú: Dùng chung cả đàn" trên thẻ thú; tên quầy "Đổi"; chữ "Mai mở tiếp" ở nút rương gỗ khi hết lượt; con số 10 món mỗi ngày của Dê Núi (doc chỉ ghi "có trần").

## 3. Còn là HYPOTHESIS

- Các hệ số thử nghiệm: trần 10 món của Dê Núi, 1 rương gỗ, 10 gỗ và 10 đá, giá cấp thú 135. Chưa chạy batch cân bằng với các số này.
- Gỗ sẽ thiếu hơn trước ở người từng mua đều cửa hàng (thiết kế ước tính mua đều cho thêm 3.600 vật liệu cả chiến dịch, nay còn khoảng 900). Chưa đo ảnh hưởng tới ngày hoàn thành.
- Vỏ Sò dư nhiều hơn vì bớt chỗ tiêu (cấp thú 9.450 → 1.350, rương gỗ có hạn).
- Tự cưỡi theo tốc độ có thể chọn con húc yếu hơn; chưa ai chơi thử.
- FPS điện thoại, hai tab web, hạn mức IndexedDB: chưa đo.

## 4. Rủi ro và câu hỏi trước `.2`

1. **Đêm có tên không đạt.** Cần quyết: giữ như đêm thường, hay cho chỉnh số riêng cho hai đêm rồi đo lại. `.5` phụ thuộc câu này.
2. Có hoàn Vỏ Sò cho người đã nuôi nhiều con thú trước khi cấp thành chung không? Bản lưu thật hiện chưa phát hành rộng nên đề xuất **không**.
3. Bật `trail` ở `.3`: bản lưu dừng đúng lúc vừa hạ trùm có thể thiếu con vừa mở; phải nhận thú trước khi ghi ở chỗ hạ trùm.
4. Ngưỡng 700 node của thiết kế đã vượt từ bản gốc (728). `.2` thêm cảnh thì phải bớt chỗ khác hoặc đổi ngưỡng sau khi đo trên máy thật.
5. Rương Ngọc mở xong tắt app vẫn mở lại được kết quả khác. Có từ trước, thiết kế để tới trước khi bán thật.
