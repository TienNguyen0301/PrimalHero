# B4.3.2 — Báo cáo triển khai `.0` tới `.8`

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

Ngưỡng số node của bản đồ: thiết kế ghi 700, bản gốc đã 728 (không kể quái). **Đính chính:** `test_b43_map` đang đặt ngưỡng 730, tức là đã nới 700 để test xanh. Dòng "đạt" đó chỉ có nghĩa là không nặng hơn bản gốc, **không** phải đạt ngưỡng thiết kế. Cách sửa ở mục 6.3.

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

Một lượt review lớp lưu. Không thấy đường nào mất tiến trình trong điều kiện bình thường. Đã sửa 5 điểm: báo thú mới lúc chuyển bản lưu, bản dự phòng chép dở, đọc lại file tạm, đường `save_rua_that.json`, dữ liệu game hỏng; cùng việc cất trùng file hỏng. Giả thuyết "đĩa đầy làm hỏng cả hai bản" **không tái hiện** được. **Đính chính:** bản trước ghi "đã ghi thật vào `/dev/full`" là sai, vì Godot từ chối mở file đó nên phép thử chỉ là lỗi không mở được file. Đã thử lại trên ổ đĩa 1 MB lấp đầy thật (mục 8): code gốc `ad0aafd` và `9828377` đều giữ nguyên cả hai bản.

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
| Gói mua | bấm là nhận, không trừ tiền | **tắt** ở cả cổng mua lẫn hàm nhận gói; ẩn Ưu đãi, Nạp ngọc, dấu cộng ở ô Ngọc trong các màn (**còn sót** dấu cộng ở ô Ngọc ngoài màn chơi, xem 8.4); quầy Nạp còn lại phần đổi Ngọc, tên là "Đổi" | `shop.json` `sell` |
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

1. **Đêm có tên không đạt.** Đã quyết: hoãn tới B4.5, xem mục 5.
2. Có hoàn Vỏ Sò cho người đã nuôi nhiều con thú trước khi cấp thành chung không? Đã quyết: **không hoàn** trong giai đoạn phát triển hiện tại.
3. Bật `trail` ở `.3`: bản lưu dừng đúng lúc vừa hạ trùm có thể thiếu con vừa mở; ca kiểm và hướng xử lý ở mục 7.
4. Ngưỡng 700 node của thiết kế đã vượt từ bản gốc (728). Ngưỡng 700 giữ nguyên; cách đánh giá ở mục 6.
5. Rương Ngọc mở xong tắt app vẫn mở lại được kết quả khác. Có từ trước, thiết kế để tới trước khi bán thật.

## 5. Quyết định của chủ dự án sau `.1` (29/12/2026)

- **MD-27: DEFERRED TO B4.5.** Chấp nhận kết quả không đạt. Không chỉnh hệ số, không đo thêm, không làm lịch bảy đêm, không icon hay UI báo đêm. Giữ nguyên lịch đêm và điều kiện mở khoá cốt truyện. Tài liệu, công cụ, số đo giữ lại (`do_can_bang/b432/dem_co_ten/`).
- Ở B4.5 xét **cơ chế khắc chế thật** giữa loại quái, vũ khí, cự thú và công trình, không chỉ tăng giảm máu hay sát thương. Vẫn không đạt thì chuyển sang B4.6, sau góp ý Alpha.
- Hoãn MD-27 không phải lý do thu hẹp hệ thống B+ khác.
- Không hoàn Vỏ Sò cho cấp thú cũ. Không mở lại B3.2, không đổi combat hay hệ số kinh tế.
- `.2`, `.3` **chưa được bắt đầu**: chờ ChatGPT review source `.0`, `.1`, rồi chủ dự án cấp quyền.

Chủ dự án xác nhận: hoãn **toàn bộ** MD-27, gồm cả việc sửa ba cặp đêm trùng và câu thoại sáng dự báo đêm.

## 6. Đề xuất đánh giá hiệu năng cho `.2`

**Đã xác nhận ngày 29/12/2026:** giữ mục tiêu 700 node; tách hai dòng test (6.3); cho phép nghiên cứu gộp lưới (6.4). **Chưa phê duyệt:** các mức lệch 5%, 10% ở 6.2, vẫn là đề xuất. Chưa sửa code hay test nào; `.2` chưa được bắt đầu.

**Trạng thái lúc viết mục này: CHƯA ĐẠT** (706–728 ở vùng 3, 4, 5). Từ `.2`: đạt ở vùng 1–5 kể cả lúc khai thác hết, chưa đạt từ ngày 46 (mục 10). **Sau phương án A: đạt ở mọi vùng** (mục 12).

### 6.1 Mốc hiện nay (FACT, đo trên `618bab4`)

Bản đồ nhiều node nhất của mỗi vùng, cả 6 cự thú, không kể quái. Chạy headless trên i5-7500: đếm node thì đúng trên mọi máy, còn mili giây **không phải số của điện thoại** và chưa gồm việc nạp lên GPU.

| Vùng | Tổng node | Lưới | Bộ hoạt hình | Node chuyển động | Thân + hình va chạm | Dựng, trung vị (ms) | Gỡ, trung vị (ms) |
|---|---|---|---|---|---|---|---|
| 1 | 466–472 | 168–174 | 2 | 0 | 82 | 14,5–15,0 | 2,6–2,7 |
| 2 | 641–647 | 269–275 | 13 | 12 | 84 | 14,3–14,9 | 3,6–4,2 |
| 3 | **707–713** | 289–295 | 12 | 15 | 84 | 15,8–16,1 | 4,0–4,6 |
| 4 | **706–712** | 309–315 | 12 | 15 | 82 | 15,6–16,0 | 4,1–4,7 |
| 5 | **722–728** | 283–289 | 11 | 15 | 80 | 18,8–19,5 | 3,8–4,3 |

- Quái thêm 107–234 node ở các bản đồ này.
- Script chạy mỗi khung trong bản đồ: 1 `_process`, 0–1 `_physics_process`. Luật game nằm ở `turtle_world.gd`, xem bằng thời gian luật.
- Lượt vẽ, ba cảnh săn: 254–296 (`hieu_nang_b4320.txt`).
- Xuống đất 120 lần liền ở vùng 5: node **0** tăng, node mồ côi **0**. Vật thể không phải node tăng 76, tài nguyên tăng 2, bộ nhớ tăng khoảng 4,5 MB, theo từng nấc. **Vấn đề mở: chưa xác định nguyên nhân**, `.2` phải tìm hiểu.
- **Chưa đo:** rò rỉ khi chuyển vùng (đổi cảnh quanh lưng), hiệu năng điện thoại. "Node chuyển động" đo lúc tắt vòng lặp luật game nên chưa gồm dân làng đang đi làm.

### 6.2 Tiêu chí đề xuất

| Chỉ số | Đạt khi | Loại |
|---|---|---|
| Tổng node, không kể quái | **dưới 700 ở mọi vùng, mọi cự thú** | Ngưỡng thiết kế, giữ nguyên |
| Node chuyển động, bộ hoạt hình | không quá mốc của vùng đó, trừ tối đa 1 thú động | So mốc |
| Script chạy mỗi khung | không thêm `_process` cho từng vật; thứ mới dùng chung một nơi cập nhật | So mốc |
| Va chạm | không quá mốc; cảnh trang trí không có thân va chạm | So mốc |
| Lượt vẽ | không quá mốc 5% ở cùng cảnh, cùng góc máy | So mốc |
| Thời gian dựng, gỡ | không quá mốc 10%, trung vị 30 lần | So mốc |
| Thời gian luật mỗi nhịp | không quá mốc 10% | So mốc |
| Rò rỉ sau 120 lần xuống đất và sau khi đi qua cả 5 vùng hai lượt | node và node mồ côi tăng đúng 0; vật thể khác không tăng đều | Bắt buộc |

Cách đo thời gian: bản cũ và bản mới chạy **xen kẽ**, mỗi bên 3 lượt, lấy trung vị; lệch dưới mức dao động giữa các lượt cùng bản thì ghi "không kết luận". Các ngưỡng 5%, 10% là HYPOTHESIS, **chưa được phê duyệt**. Không suy ra FPS điện thoại; việc đó cần máy thật (MD-23).

### 6.3 Test

`test_b43_map` đang dùng ngưỡng 730. Việc **đầu tiên** của `.2` là tách thành hai dòng:
1. **Ngưỡng thiết kế 700:** in ĐẠT hoặc CHƯA ĐẠT kèm số từng vùng, không bao giờ đổi con số.
2. **Chống regression:** so với mốc từng vùng ở bảng trên, vượt là hỏng. Dòng này xanh **không** được dùng để tuyên bố đạt mục tiêu 700.

`.2` nghiệm thu khi dòng 1 đạt. Không đạt thì báo cáo ghi KHÔNG ĐẠT và chủ dự án quyết, không tự nới.

### 6.4 Hướng bớt node trong phạm vi `.2`

Được phép nghiên cứu gộp lưới cây, đá, **ưu tiên MultiMesh nếu phù hợp**. Điều kiện: không ảnh hưởng khai thác, va chạm, culling hay chất lượng hình ảnh; mỗi điều phải có test hoặc ảnh so trước và sau.

Ở vùng 5, 27 cây và 15 tảng đá dùng chung hai model, nhưng mỗi cây tách 3 lưới, mỗi tảng 7 lưới: **186 trong 289 lưới**. Gộp mỗi model thành một lưới nhiều mặt thì bớt khoảng 144 node, vùng 5 còn khoảng 584 (ESTIMATE). Số lượt vẽ có thể không giảm. Cần kiểm hiệu ứng rung lúc chặt và mờ khi che nhân vật vì có thể đang đụng từng lưới con.

Không làm trong `.2`: viết lại cách dựng bản đồ, giữ sẵn bản đồ trong bộ nhớ, đổi hệ va chạm.

Số thô và script: `do_can_bang/b432/ban_do/` (muốn chạy lại thì chép hai cặp `.gd`, `.tscn` vào `game/tests/`).

## 7. Tiêu chí kiểm thử migration cho `.3`

**Chủ dự án đồng ý 9 ca này ngày 29/12/2026.** Ca 1 và ca 7 đã đỏ trên `775b8bc`, nay xanh ở `.3-A` (mục 13), chờ nghiệm thu.

**Rủi ro đã thấy trong code (nay đã tái hiện, mục 11):** lúc hạ trùm, game ghi cờ thắng xuống đĩa ngay nhưng con thú chỉ được ghi vào đàn sáng hôm sau. Nếu bản lưu dừng đúng ở đó rồi mở bằng bản có bật dấu chân, con thú **cần chuồng** mà đã đủ điều kiện sẽ không tự về nữa. Bản lưu như vậy có thể đã được tạo bởi `.1`, nên sửa chỗ ghi lúc hạ trùm là chưa đủ; cần thêm một lần chuyển khi `tame_v` từ 1 lên 2. Bảy con theo cốt truyện không dính vì luôn suy ra từ cờ.

| # | Lưu ở lúc nào | Mở lại phải thấy |
|---|---|---|
| 1 | Ngay sau khi hạ trùm, trước màn thưởng; lần lượt từng trùm, chuồng cấp 0 tới 5 | mọi con đã đủ điều kiện lúc lưu |
| 2 | Trước khi nhận thú cốt truyện | nhận đúng một lần, có báo |
| 3 | Sau khi nhận thú | còn nguyên, không báo lại |
| 4 | Các ca 1–3, tải và lưu lại 5 lần | lần 2 tới 5 giống hệt lần 1 |
| 5 | Dấu chân tắt → bật → tắt → bật, lưu giữa mỗi bước | không con nào mất; con đang theo dấu mà đã có thì tự bỏ theo dấu |
| 6 | Vừa bắt được bằng dấu chân rồi tắt app trước và sau ảnh chụp buổi sáng | hoặc chưa bắt và chưa có thưởng, hoặc đủ cả hai |
| 7 | Vừa nâng chuồng lên cấp mở thú rồi tắt app | chuồng và thú cùng lùi hoặc cùng còn |
| 8 | Bản lưu trước B4.3, `.0` (còn `herd_new`), `.1`; 16 bản mẫu | đàn không nhỏ đi |
| 9 | Bản do `.3` ghi, mở bằng code `.1` | không mất con nào |

**Điều luôn phải đúng ở mọi ca:**
- Đàn sau khi mở lại chứa đủ đàn trước đó; cấp thú chung không giảm; con đang cưỡi và quyền chọn tay giữ nguyên.
- Không nhân đôi: `mounts` là bảng theo mã nên không thể trùng, vì vậy phải kiểm những chỗ **có thể** đếm hai lần: danh sách `tamed`, mốc Lõi 4, 8, 12, quà bù, số huy hiệu mới.
- Con về do tắt dấu chân không vào `tamed`, không tính mốc Lõi.
- Chạy lại migration không đổi kết quả: bản đã chuyển, chuyển lần nữa phải giống hệt.
- Bản lưu gốc được giữ trước khi chuyển và quay lui được về code cũ.

**Bắt buộc tái hiện trước khi sửa:** ca 1 phải chạy đỏ trên code `.1` có bật công tắc rồi mới được sửa. Không tái hiện được thì ghi lại và không sửa theo suy đoán.

## 8. Cổng bảo vệ bản lưu trước `.2`

Review độc lập ở `9828377`: `.0`, `.1` được chấp thuận có điều kiện, cần bản vá này. Logic chỉ sửa ở `progression/progress.gd`; lời báo lỗi ghi sửa ở `ui/hud.gd`, `ui/kit_screen.gd`, `turtle/shop_screen.gd`. `save_store.gd` không đổi, dạng bản lưu không đổi.

### 8.1 Lỗi xác nhận được (FACT)

| Lỗi trên `9828377` | Hệ quả |
|---|---|
| `commit()` đổi `_snap` trước khi biết ghi được hay chưa | game coi mốc sáng chưa nằm trên đĩa là đã chốt; `new_game()` cũng vậy |
| `settle()` trừ Ngọc và ghi món vào `_snap` rồi bỏ qua kết quả ghi; `buy_look()` vẫn trả `true` | người chơi thấy đã mua, không có báo lỗi; thoát app thì món mất, Ngọc trở lại |
| `buy_pack()` (đang tắt) bỏ qua kết quả ghi | như trên, không báo |
| Lời báo "Chưa ghi được bản lưu, đừng tắt game" tự tắt sau 2,4 giây kể cả khi màn khác đang che | người chơi có thể không bao giờ thấy |

**Không thấy cách tạo Ngọc.** 60 ván × 30 bước ngẫu nhiên (nhặt, mua, chốt sáng, đĩa hỏng, hết hỏng, thoát rồi mở lại) trên code cũ: tổng Ngọc cộng giá món đã mua luôn khớp mốc sáng trên đĩa. Món và Ngọc luôn cùng lùi hoặc cùng còn, vì nằm chung một file.

### 8.2 Hành vi mới

- `_snap` chỉ đổi khi file đã ghi xong. Mốc sáng ghi hỏng nằm riêng ở `_wait` và được ghi bù ở lần ghi sau; hỏng nhiều mốc thì chỉ bù mốc mới nhất.
- **Mua bằng Ngọc có từ sáng:** ghi trước, trừ tiền và giao món sau. Ghi hỏng thì không giao, không trừ, báo "Chưa ghi được bản lưu nên chưa mua, Ngọc còn nguyên". Bấm lại được.
- **Mua bằng Ngọc vừa nhặt:** như cũ, giao ngay, ghi khi sang sáng; thoát trước đó thì về mốc sáng, không món, không Ngọc vừa nhặt.
- **Gói mua (đang tắt):** tiền thật đã trả nên vẫn giao, có báo, và ghi bù đúng một lần.
- **Lời báo:** mua hỏng thì dòng báo hiện ngay trên màn đang mở (dùng lại `warn()` có sẵn). Lời báo chốt sáng hỏng đợi đóng màn che rồi mới bắt đầu tắt dần.
- Vẫn chỉ lưu buổi sáng: ghi bù là ghi đúng ảnh chụp lúc sáng đó, không kèm thứ kiếm được sau đó. Mua giữa ngày chỉ ghi thêm món và phần Ngọc bị trừ.

### 8.3 Test

`tests/test_b43_ghi.gd`, viết trước khi sửa. Lỗi là lỗi thật của hệ thống file, đọc kết quả từ file, có ca mở lại bằng **một tiến trình game khác**, ca tiến trình bị giết ngay sau khi ghi hỏng, và ca bấm nút mua thật trong Cửa hàng, màn Nhân vật.

| Lỗi dựng | Cách dựng |
|---|---|
| Không mở được file tạm | có thư mục chiếm tên file tạm |
| Không đổi tên được, không chép được `.bak` | khoá thư mục (`chmod 555`) |
| Không đổi tên được, vẫn chép được `.bak` | gắn file bản lưu lên chính nó, đổi tên báo "resource busy" |
| Ghi dở rồi hết chỗ | ổ đĩa tmpfs 1 MB lấp đầy, bản lưu 92 KB |
| Đủ chỗ cho bản mới, thiếu cho `.bak` | như trên |

| Phần | Kết quả |
|---|---|
| `test_b43_ghi` trên `9828377` | **đỏ 27/91** ([danh sách](do_can_bang/b432/regression_ghi/do_tren_9828377.txt)) |
| `test_b43_ghi` sau khi sửa | **97/0** (code cũ chưa có tên nút mua nên bỏ qua 6 test sau đó) |
| `test_b43_save` | 105/0 |
| `test_b43_exploit` | 101/0 |
| Regression 55 phần | **2.456 test, 0 hỏng** ([bảng](do_can_bang/b432/regression_ghi/ket_qua.txt)) |
| Quay lui: `ad0aafd` và `9828377` mở 16 bản do bản vá ghi | 48/0 và 48/0 |

Không đổi kỳ vọng của test cũ. `test_b43_save` chỉ sửa lời của hai dòng từng gọi nhầm lỗi không mở được file là "đĩa đầy".

### 8.4 Giới hạn chưa kiểm chứng

- **Mất điện** giữa lúc ghi: chưa thử. Game đẩy dữ liệu ra hệ điều hành nhưng không ép xuống đĩa (`fsync`), nên file vừa đổi tên có thể rỗng sau khi mất điện; khi đó dựa vào `.bak`.
- **Bản web:** trình duyệt ghi xuống IndexedDB sau, hàm ghi có thể trả thành công dù chưa bền. Chưa kiểm. **Windows, Android:** chưa kiểm; test đổi tên và đĩa đầy chỉ chạy trên Linux có `unshare`, máy khác sẽ in "BO QUA".
- Khi đổi tên hỏng, `.bak` có thể thành bản sao của bản chính, tức là mất thế hệ cũ hơn; bản chính vẫn nguyên và đọc được.
- Hỏng đĩa kéo dài qua nhiều ngày rồi thoát: mất tiến trình từ mốc cuối cùng ghi được. Có báo mỗi sáng, game không chặn chơi tiếp.
- Mở rương Ngọc, đổi Ngọc ra Vỏ Sò giữa ngày rồi thoát: cả hai cùng lùi về sáng, như trước. Mở lại được kết quả rương khác vẫn là việc để trước khi bán thật.
- **Còn sót từ `.1`, chưa sửa vì ngoài phạm vi bản vá:** ô Ngọc ngoài màn chơi (`turtle_hud.gd`) vẫn vẽ dấu cộng. Chạm vào chỉ mở quầy Đổi, không mua được gì.
- Bản vá này đã được review độc lập và chấp thuận (`1d8cb6c`).

## 9. B4.3.2.2 — bản đồ

Chủ dự án duyệt trên `1d8cb6c`, chỉ `.2`. Không đổi combat, vũ khí, trang bị, cửa hàng, quảng cáo, lịch đêm; không bật dấu chân.

### 9.1 Đã làm

| Phần | Nội dung |
|---|---|
| Bốn khung | `data/layouts.json`: ba lối tây (A), ba lối chéo (B), **vòng cung (C)**, **bãi giữa (F)**. Trước đây năm bố cục chỉ có hai hình đường |
| Biến thể | mỗi khung hai biến thể, thêm lật bắc nam: 16 bản đồ mới, cộng bố cục viết tay giữ lại ở ngày 1 và 3 |
| Điểm neo | mỗi biến thể có chỗ riêng cho: mục tiêu (rương, Đá Tim), lồng, cụm canh; ổ theo khung |
| Rặng | hai rặng mỗi bản đồ, một gỗ một đá, xếp sít để chắn lối: đi vòng hoặc chặt mở đường. Dùng chính 24 mỏ nhỏ sẵn có, **không thêm mỏ, không thêm món** |
| Bảng ngày | `HuntMap.base(day, route)` tra bảng 45 ngày; sau ngày 45 xoay tám cặp. Kẹt ở ngày trùm thì hôm sau đổi biến thể |
| Thứ tự luật | khung gốc → đặt quái, mỏ, rương, Đá Tim, lồng, ổ → lật → chia quái và thưởng → sự kiện |
| Hai lối | tên nơi riêng cho lối nguy hiểm; mở thêm ở **ngày 41, 42** (không có sự kiện) |
| Gộp lưới | cây, đá chưa ai chặt là một lưới; nhát đầu mới thay bằng model có mảnh rời (`harvest.gd`) |

Tắt: đặt `on.A/B/C/F` (và `open5`) thành `false` trong `layouts.json` là về đúng bố cục cũ, có test.

### 9.2 Khác biệt khi chơi (FACT)

Đo bằng chính bộ tìm đường của game, trên bản đồ dựng xong:

- Từ chỗ xuống tới mục tiêu: 59–87 m tuỳ bản đồ. Đi hết mỏ lớn rồi về: 216–307 m.
- Khung nào cũng có rặng bắt đi vòng thêm ít nhất 6,4 m, nhiều nhất 15,8 m giữa hai điểm; 4–16 cặp mỏ phải đổi đường.
- Hai khung khác nhau chung nhiều nhất 20% mặt đường.
- **Nhịp ngày gần như giữ nguyên:** trung vị chuyến trọn, cũ → mới: một lối 252 → 251 m, an toàn 257 → 249 m, nguy hiểm 272 → 250 m. Dải khoảng cách cũng gần dải cũ; cái mới là hình đường, chỗ chắn và vị trí mục tiêu, không phải ngày dài hơn.
- Chưa đo: người chơi có **thấy** khác không. Cần chơi thử.

### 9.3 Test

| Phần | Kết quả |
|---|---|
| `test_b43_map`, sáu cự thú × mọi ngày × mọi lối: tới và về được mọi điểm, ít nhất 30 mỏ | 66/0 |
| `test_b43_tuyen` (mới): luật bảng ngày, thưởng, xem trước khớp bản đồ, kẹt ngày trùm, sập lều, lỡ Bụp, mở lại game, qua vùng, sau ngày 45, tắt công tắc, gộp lưới | 34/0 |
| `test_b43_ro` (mới): 120 lần xuống đất ở ba vùng, hai lượt qua năm vùng | 4/0 |
| Regression 57 phần | **2.548 test, 0 hỏng** ([bảng](do_can_bang/b432/ban_do_2/ket_qua.txt)) |
| Quay lui: `1d8cb6c` mở 16 bản do bản này ghi | 48/0. Dạng bản lưu không đổi |

Kỳ vọng `test_b43_map` đổi đúng như mục 6.3: một dòng mục tiêu 700, một dòng so mốc từng vùng. Không đổi kỳ vọng test cũ nào khác.

### 9.4 Mục tiêu 700 node lúc đầu ngày: ĐẠT

**Đính chính 29/12/2026:** bảng dưới chỉ đúng cho **đầu ngày, làng mẫu, ngày 1–45**. Nó không gồm lúc đang khai thác, làng nâng hết trần, và ngày 46 trở đi. Kết luận đầy đủ ở **mục 10: chưa đạt từ ngày 46**. Câu "năm con kia ít hơn 6" cũng sai: phép đo cũ thay hình cự thú mà không dời làng; đo đúng thì mỗi con lệch nhau tới 72 node.

Bản đồ nhiều node nhất của mỗi vùng, không kể quái (cự thú Rùa; năm con kia ít hơn 6):

| Vùng | `1d8cb6c` | Khung mới, chưa gộp lưới | Bản này |
|---|---|---|---|
| 1 | 472 | 469 | **288** |
| 2 | 649 | 654 | **416** |
| 3 | 714 (chưa đạt) | 718 | **495** |
| 4 | 720 (chưa đạt) | 727 | **490** |
| 5 | 728 (chưa đạt) | 748 | **535** |

Trước tối ưu, test mới đỏ 18 dòng, ba dòng mỗi cự thú ([mốc](do_can_bang/b432/ban_do_2/moc_truoc_toi_uu.txt)). Số node tăng dần khi chặt vì cây, đá bị chặt mới tách mảnh; chặt hết cả bản đồ thì về gần mức cũ.

Hình ảnh: chụp sáu bước chặt của cây, đá, thạch anh trên cùng nền, **trùng từng điểm ảnh** với bản cũ. Va chạm, rung, vết chém, đổ, vỡ, mờ khi che người giữ nguyên. Không dùng MultiMesh vì từng cây phải mờ và đổi hình riêng.

### 9.5 Hiệu năng

Máy i5-7500, llvmpipe. **Không suy ra FPS điện thoại.** Số thô: [hieu_nang.txt](do_can_bang/b432/ban_do_2/hieu_nang.txt).

| Chỉ số | Kết quả |
|---|---|
| Lượt vẽ, cùng bản đồ cùng góc máy | giảm 18–23% ở cả năm vùng (ví dụ vùng 5: 202 → 165) |
| Lượt vẽ, bản đồ mới | 151–168, bản cũ 189–202 |
| Tam giác, cùng bản đồ | tăng 1–4% |
| Tam giác, bản đồ mới | vùng 1, 4 giảm 7–11%; vùng 2, 3, 5 **tăng 14–37%** ở năm góc đã đo, vì rặng dồn cây đá vào một chỗ |
| Va chạm | 80–82, không đổi |
| Node chuyển động lúc luật chạy | không kết luận: dao động theo quái, hai bản chồng lên nhau |
| Dựng bản đồ | không chậm hơn: bản mới nhanh hơn ở 14/15 cặp đo liền nhau |
| Gỡ, thời gian luật | không kết luận: lệch nhỏ hơn dao động giữa các lượt |
| Nhát chặt đầu tiên của mỗi cây | 0,4 ms trên máy này |
| Tạo lưới gộp | một lần mỗi model mỗi phiên; đã thử trên template web phát hành: tạo LOD chạy được, 25 ms cho một lưới cầu mẫu |

### 9.6 Rò rỉ: đã tìm ra +76 vật thể, 4,5 MB

**Không phải do bản đồ.** Vừa vào vùng rồi để yên 30 giây, không dựng gì, bản cũ và bản mới đều tăng đúng như nhau: 149 vật thể, 7 tài nguyên, 7,2 MB; 30 giây tiếp theo tăng 0. Lần đo ở `.1` chạy đúng lúc đó nên thấy tăng từng nấc. Trong lúc đó game nạp thêm icon trang bị, thú, đồ cự thú (thấy bảy icon mới trong 20 giây đầu); chưa truy hết từng vật thể, nhưng số tăng dừng hẳn và không phụ thuộc số lần dựng bản đồ. Xuống đất 480 lần liền thì chững ở một mức.

Đo sau khi đã yên, cả hai bản:

| Phép thử | Node | Node mồ côi | Vật thể | Tài nguyên | Bộ nhớ |
|---|---|---|---|---|---|
| 120 lần xuống đất, vùng 2, 4, 5 | 0 | 0 | 0 | 0 | 0 KB |
| Hai lượt qua năm vùng, dựng mọi bản đồ | 0 | 0 | 0 | 0 | +48 KB (bản cũ +47) |

Phần +48 KB chưa rõ là gì; nhỏ và có sẵn từ trước.

### 9.7 Tự thêm hoặc hiểu theo cách riêng, cần xem

1. **Ngày 41, 42 có thêm lối nguy hiểm** nên có thể lấy gỗ đá ×1,5 và một rương, theo luật sẵn có của lối nguy hiểm. Công thức không đổi nhưng tổng đồ tối đa của hai ngày đó tăng. Tắt bằng `open5`.
2. Rặng dùng lại mỏ nhỏ, là cách tôi chọn để có vật chắn mà vẫn giữ luật "cây đá nào cũng khai thác được".
3. Tên nơi của lối nguy hiểm là tên tôi đặt theo gợi ý trong thiết kế.
4. Ngày 1 và 3 giữ bố cục viết tay để không đụng phần hướng dẫn.
5. Nơi có suối, rặng bị suối cắt nên hở một chỗ ở lòng suối; test cho phép điều này chỉ với nền có suối.

### 9.8 Chưa làm

- Điểm neo cho dấu chân, mạch và đầu đàn: đi cùng tính năng ở `.3`, `.4`.
- Khung thứ năm, sáu; bảng tên nơi khi vào; cảnh quanh lưng; trọng tâm gỗ hay đá theo ngày.
- Đo trên điện thoại thật (MD-23).
- Còn từ `.1`: dấu cộng ở ô Ngọc ngoài màn chơi.

### 9.9 Rủi ro trước `.3`

- Tam giác tăng ở vùng 2, 3, 5 cần xem trên máy yếu.
- `.3` thêm điểm trên bản đồ: phải tránh rặng (`_open_spot` đã tránh) và chạy lại `test_b43_tuyen`, `test_b43_map`.
- Lối rặng có thể gây khó chịu nếu người chơi không hiểu là chặt được. Cần góp ý khi chơi thử.
- Các mức lệch 5%, 10% ở mục 6.2 vẫn chưa được phê duyệt; bản này không dùng chúng để tuyên bố đạt.

## 10. Kiểm chứng bổ sung `.2` (29/12/2026)

Yêu cầu của review trước `.3`. Giữ `open5 = true`, giữ mọi bố cục, không cân bằng, không đụng lịch đêm hay combat.

**Cập nhật: phương án A đã được duyệt và làm xong, xem mục 12.** Mục 10 giữ nguyên số đo tại `493d503`, trước phương án A.

**Kết luận lúc đó: cổng 700 CHƯA ĐẠT từ ngày 46.** Vùng 1–5 đạt kể cả khi khai thác hết, nhưng phần dư ở vùng 3, 4, 5 quá mỏng cho `.3`. Không nới ngưỡng; đang chờ quyết định ở 10.4.

### 10.1 Node theo tiến độ khai thác (FACT)

Làng nâng hết trần của vùng, cự thú mặc đủ đồ, cự thú nặng nhất đã mở, bản đồ nặng nhất của vùng, không kể quái. Cột 25–75%: đi mỏ gần trước / đập đá trước.

| Vùng | Cự thú | Đầu ngày | 25% | 50% | 75% | Hết mỏ | Hết mỏ + cây của dân | Stress nhân tạo |
|---|---|---|---|---|---|---|---|---|
| 1 | Cụ Rùa | 322 | 340/367 | 377/392 | 404/410 | 426 | 426 | 494 |
| 2 | Cụ Rùa | 447 | 468/492 | 493/532 | 532/553 | 569 | 602 | 670 |
| 3 | Cụ Rùa | 526 | 555/571 | 590/605 | 614/623 | 639 | 678 | **744** |
| 4 | Ba Sừng | 514 | 555/559 | 583/599 | 611/626 | 642 | 682 | **750** |
| 5 | Rồng Sấm | 538 | 576/583 | 595/608 | 622/626 | 642 | 683 | **751** |
| Ngày 46+ | Hươu Thần, Rồng Sấm | 564 | 600/609 | 624/642 | 655/660 | 676 | **717** | **785** |

- Vì sao tăng: cây, đá chưa ai chặt là một lưới; bị nhát đầu thì tách mảnh (+4 mỗi cây, +7 mỗi tảng). Đổ xong mảnh chỉ **ẩn đi chứ không gỡ**, nên vẫn còn +2 mỗi cây, +5 mỗi tảng tới hết ngày.
- Phép tính khớp với chặt thật từng mỏ ở mọi vùng. Đo tới ngày 105: không ngày nào nặng hơn ngày 49.

### 10.2 Người chơi đạt được tới đâu (FACT)

Người máy chơi cả ngày bằng vật lý thật: cưỡi thú nhanh nhất, đi theo đường game chỉ, chặt đúng nhịp, đầy bao thì về cất, sạch mỏ thì đi cùng dân, tới chuông. Tắt quái nên đây là **cận trên** của người chơi thật. **Dọn sạch mọi mỏ là làm được:** hầu hết lượt chạy mất 55–98 giây trong ngày 100–130 giây.

Đỉnh node đo được:

| Cự thú | Vùng 2 | Vùng 3 | Vùng 4 | Vùng 5 | Ngày 46+ |
|---|---|---|---|---|---|
| Cụ Rùa | 600 | 681 | 677 | 659 | 693 |
| Ma Mút | 580 | 635 | 633 | 611 | 634 |
| Tê Tê | chưa mở | 657 | 658 | 635 | 669 |
| Ba Sừng | chưa mở | chưa mở | 692 | 673 | **707** |
| Rồng Sấm | chưa mở | chưa mở | chưa mở | 679 | **713** |
| Hươu Thần | chưa mở | chưa mở | chưa mở | chưa mở | **710** |

- Vùng 1: 426. Vùng 3, 4 cao hơn phép tính vì có đĩa lửa trên đất (đo được tới 10, mã cho tối đa 14).
- Chơi kỹ hơn, nhặt hết đồ rồi mới đi tiếp, vẫn vượt ở ngày 49: Ba Sừng 700, Rồng Sấm 702, Hươu Thần 706.
- Làng mẫu chưa nâng hết: 681 ở ngày 49, chưa vượt. Vượt cần làng gần hết trần.
- **Stress nhân tạo** là mọi cây đá bị đúng một nhát rồi bỏ. Không có lợi gì cho người chơi và chưa mô phỏng xem có làm kịp trong ngày không, nên không tính vào cổng, chỉ ghi lại.

### 10.3 Dự phòng cho `.3` và `.4`

Số node tối đa được phép là 699. Phần dư tính theo mức cao hơn giữa đo và tính, cộng đủ 14 đĩa lửa ở nơi có lửa.

| Vùng | Dư hiện nay | Dư nếu làm phương án A |
|---|---|---|
| 1 | 273 | 411 |
| 2 | 97 | 253 |
| 3 | **7** | 150 |
| 4 | **3** | 161 |
| 5 | **16** | 145 |
| Ngày 46+ | **−18** | 126 |

Nhu cầu (ESTIMATE, chưa có code): `.3` khoảng 25 node (con thú 13, dấu chân vẽ chung 2, vòng và dấu chỉ 5–10; bầy canh là quái nên không tính); `.4` khoảng 10–15 (rương 5, mạch dùng mỏ sẵn có, đầu đàn là quái). Đề nghị trần **40 cho `.3`, 30 cho `.4`**. Với mức dư hiện nay, `.3` làm vượt 700 ở cả vùng 3, 4, 5.

### 10.4 Phương án, chờ quyết định

| | Làm gì | Đỉnh sau khi làm | Đổi gì với người chơi | Rủi ro |
|---|---|---|---|---|
| **A (đề nghị)** | Mảnh cây, đá đã ẩn thì gỡ luôn thay vì để ẩn: 4 dòng trong `harvest.gd` | ngày 46+: 573; vùng 3: 549; vùng 4: 538; vùng 5: 554 | không | thấp: phải sửa một dòng test đang đòi mảnh còn nằm đó |
| B | Bớt mỏ, bớt dân hoặc bớt sự kiện từ ngày 46 | chưa đo | có, bớt đồ | trái yêu cầu giữ bố cục |
| C | Gộp nhà và đồ trên lưng cự thú lúc đi săn | chưa đo | không | lớn hơn A, đụng cả sáu cự thú |

A đã **thử trên bản chép**, cổng xanh cả sáu vùng; **chưa đưa vào code**: [bản vá](do_can_bang/b432/khai_thac/phuong_an_A.patch). Nếu duyệt, còn phải làm: so ảnh sáu bước chặt trùng điểm ảnh, đo thời gian lúc gỡ, chạy lại regression. A không giảm stress nhân tạo.

### 10.5 Mỏ, số món, rặng, tìm đường

| Kiểm | Kết quả |
|---|---|
| Số mỏ, 74 lối | 30–34, bằng đúng bố cục cũ từng ngày |
| Tổng món 45 ngày, mọi lối | gỗ 12.704, đá 9.801, **bằng đúng** bố cục cũ |
| Đập thật mọi mỏ | số món văng ra đúng số đã ghi |
| Món người chơi nhận được | nhặt đủ thì gần bằng số ghi (242/243, 137/142); đồ nằm đất 10 giây rồi tan nên chạy ngay sang mỏ khác thì chỉ được khoảng 40–65%. Luật cũ, không đổi |
| Chặt 230 mỏ trong rặng, 16 bố cục | sau từng mỏ, lưới tìm đường giống hệt dựng lại từ đầu; khối chặn mất thật; đường không bao giờ dài ra; chặt hết thì đi thẳng qua |
| Ngày 46–61 (trước đây chưa quét) | mọi mỏ tới và về được |

### 10.6 Hai lỗi đã sửa, test đỏ trước

1. **Phép đo coi "không có đường" là 0 m** (`_quang` trong `test_b43_tuyen`, không phải code game). Nay trả vô cực. Đo lại toàn bộ mục 9.2: **mọi số y nguyên**, vì trên các bản đồ thật đường nào cũng có. Trong game, không có đường thì báo khoảng cách chim bay, không bao giờ là 0 m.
2. **Cứu người gỡ nhầm thêm một vật cản** (`turtle_world.gd`, có từ `ec87d3a`): phá lồng xong, một tường ranh giới góc đông nam cũng bị xoá khỏi danh sách tìm đường. Tường thật vẫn chặn nên không lọt ra ngoài, nhưng mũi tên có thể chỉ xuyên qua góc đó. Bỏ một dòng thừa.

### 10.7 Test

- Mới: `test_b43_khai` (mỏ, món, rặng, tìm đường, cứu người) 15/0; `test_b43_dinh` (cổng 700 lúc khai thác) **11 xanh, 1 đỏ có thật** ở ngày 46+, để đỏ tới khi có quyết định.
- Regression: **59 phần, 2.576 test, 1 hỏng**, đúng dòng đỏ ở trên ([bảng](do_can_bang/b432/khai_thac/ket_qua.txt), ghi 2.575 vì một ca của `test_b43_khai` thêm sau và chạy riêng, xanh). Không đổi kỳ vọng test cũ nào.
- Số thô và script: [khai_thac/](do_can_bang/b432/khai_thac/). Chưa đo trên điện thoại; 700 là số node, không phải FPS.

## 11. Kế hoạch `.3` (đợt A đã làm, xem mục 13)

### 11.1 Đã tái hiện lỗi mất thú (FACT)

Đi đúng luồng game (Đá Tim → đêm trùm → hạ trùm → tắt app ngay), rồi mở file đó với dấu chân bật. Bốn trùm × chuồng 0–5 × hai kiểu, 48 ca: **26 ca mất thú**, trong đó 17 ca có thể gặp thật (các ca còn lại là cấp chuồng chưa xây được lúc đó). [Từng ca](do_can_bang/b432/khai_thac/mat_thu.txt).

| Tình huống | Mất con nào |
|---|---|
| Hạ Thạch Vương, chuồng 3 / 4 có từ sáng | antelope / antelope, zebra |
| Hạ Gùm, chuồng 4 trở lên | ankylo |
| Hạ Hoả Gầm, chuồng 4 / 5 | deer / deer, tricera |
| **Mới phát hiện:** nâng chuồng ngay trong ngày trùm | mọi con dấu chân mà cấp chuồng mới vừa mở, ví dụ chuồng 1 → 2 mất goat, leafbird |

Hiện không ai bị: công tắc dấu chân đang tắt. Bảy con cốt truyện không mất ở ca nào. Vua Sừng Đá không dính vì lúc đó chưa xây được chuồng.

Nguyên nhân: mốc trùm ghi cờ và cấp chuồng xuống đĩa giữa chừng, còn đàn chỉ ghi sáng hôm sau.

### 11.2 Cách sửa đề nghị

1. **Bản lưu đã có:** thêm một lần chuyển `tame_v` 1 → 2, ghi vào đàn mọi con đủ điều kiện theo bảng chuồng cũ đã đóng băng (`OLD_PEN`), báo qua `herd_new`. Không tặng thừa: ở `.1`, `.2` người chơi đã có sẵn các con đó. **`VERSION` giữ 3.**
2. **Bản lưu mới:** khi dấu chân tắt, mọi lần `commit()` ghi luôn đàn đang có, không đợi sáng. Chặn cả ca 5 và ca 7.
3. **Giữ bản gốc:** bản chép trước khi chuyển hiện chỉ làm khi chưa có `tame_v`, nên phải thêm một bản chép riêng cho lần 1 → 2.

### 11.3 Thứ tự làm và 9 ca

Bước 1: viết `test_b43_thu` đủ 9 ca, chạy đỏ. Bước 2: ba sửa đổi trên, commit riêng, công tắc vẫn tắt. Bước 3: chỉ khi 9 ca xanh mới làm dấu chân, cứu, dắt về. Bước 4: chạy lại cổng 700, tuyến đường, bản đồ. Quay lui: tắt `trail` thì 14 con tự mở như cũ.

| Ca | Kiểm gì | Trạng thái |
|---|---|---|
| 1 | bốn trùm × chuồng 0–5, lưu ngay sau khi hạ | **đã đỏ** |
| 2, 3 | trước và sau khi nhận thú cốt truyện: báo đúng một lần | chưa viết |
| 4 | tải, lưu lại 5 lần, lần 2–5 giống hệt lần 1 | chưa viết |
| 5 | dấu chân tắt → bật → tắt → bật | chưa viết, dự đoán đỏ nếu thiếu sửa đổi 2 |
| 6 | tắt app trước và sau ảnh chụp sáng ngay sau khi bắt | chưa viết, cần code `.3` |
| 7 | nâng chuồng rồi tắt app | **đã đỏ** (nâng trong ngày trùm) |
| 8 | bản trước B4.3, `.0`, `.1`, 16 bản mẫu | chưa viết, dùng bản mẫu sẵn có |
| 9 | bản `.3` ghi, mở bằng code `.1` | chưa viết, dùng `b43_quay_lui.gd` |

### 11.4 Đã duyệt (29/12/2026)

- Trần 40 node cho cả `.3`.
- MD-03: Chuồng 1 cho bậc 1, Chuồng 2 cho bậc 2–3, Chuồng 3 từ bậc 4.
- MD-25: mỗi thú chở 12 gỗ + 12 đá; 1 Lõi ở mốc 4, 8, 12. Chưa trao ở đợt A.

## 12. Phương án A: gỡ hẳn mảnh đã diễn xong (29/12/2026, `c39a457`)

Chủ dự án duyệt trên baseline `493d503`. Chỉ đổi `game/scripts/turtle/harvest.gd`, bốn chỗ. Không đổi vũ khí, combat, bản lưu, lịch đêm, bố cục hay số món.

**Kết quả: đỉnh ngày chơi thật từ 713 còn 585, dưới mục tiêu 700 ở mọi vùng. Hình trước và sau trùng từng điểm ảnh.** 700 là mục tiêu hiệu năng, không phải giới hạn kỹ thuật; test vẫn giữ nguyên 700.

### 12.1 Đã đổi gì

| Chỗ | Trước | Sau |
|---|---|---|
| `_fell()` | cây đổ và thu nhỏ xong thì ẩn `_hinge` | ẩn rồi `queue_free()` cả tán lẫn vết chém |
| `_throw()` cuối đường bay | ẩn mảnh đá, thạch anh | ẩn rồi `queue_free()` mảnh đó |
| `_throw()` đầu hàm | bỏ qua mảnh đã ẩn | bỏ qua mảnh đã gỡ hoặc đã ẩn |
| `hit()` vòng lặp `_bits` | đọc thẳng `visible` | kiểm mảnh còn tồn tại trước |

Gốc cây và đá vụn ở lại. Mỗi mỏ hết còn 2 node (gốc model và lưới gốc), trước là 5 với cây, 8 với đá.

### 12.2 Rà tham chiếu

| Tham chiếu | Vì sao an toàn |
|---|---|
| `_hinge`, `_cut` | chỉ dùng trong `_process` (dừng khi `gone`), `_leaves` và `hit` (thoát ngay khi `gone`), và `_tw` của `_fell`; lệnh gỡ là bước cuối của `_tw` |
| `_land` | chạy ở giữa `_tw`, trước lúc gỡ, và chỉ dùng vị trí của cả cây |
| `_bits` | `_throw`, vòng lặp trong `hit`; cả hai kiểm `is_instance_valid` trước |
| Tween của mảnh | tạo bằng `b.create_tween()` nên mảnh bị gỡ thì tween tự dừng |
| `_paint`, `_fade_blockers` | duyệt con đang có trong cây node, không giữ danh sách cũ |
| Dân làng | luôn gọi `hit(…, 9, 9)` nên cây của dân không bao giờ hết, không mảnh nào bị gỡ |

**Trường hợp dễ sai:** nhịp chặt 0,56 giây ngắn hơn đường bay 0,62 giây của mảnh đỉnh, nên nhát cuối ném lại đúng mảnh đang bay. Bản nháp ở 10.4 bỏ qua lần ném thứ hai, làm lệch hình vài khung. Bản cuối giữ cả hai lượt như cũ: lượt đầu xong thì gỡ, lượt sau tự dừng.

### 12.3 Đỉnh node ngày chơi thật (FACT)

37 lượt mô phỏng trọn ngày, cùng danh sách với mục 10.2, không kể quái. Làng hết trần, cự thú đủ đồ.

| Vùng | Trước | Sau | Lượt nặng nhất sau khi sửa | Dư tới 699 |
|---|---|---|---|---|
| 1 | 426 | 326 | Cụ Rùa, ngày 5 | 373 |
| 2 | 600 | 473 | Cụ Rùa, ngày 13 | 226 |
| 3 | 681 | 551 | Cụ Rùa, ngày 22 | 148 |
| 4 | 692 | 538 | Ba Sừng, ngày 28 | 161 |
| 5 | 679 | **585** | Rồng Sấm, ngày 42, lối nguy hiểm | 114 |
| Ngày 46+ | **713** | **585** | Rồng Sấm, Hươu Thần, ngày 46 | 114 |

- Đỉnh nay nằm **giữa lúc khai thác**, vì cây đang đổ và đá đang vỡ còn đủ mảnh. Trước đây nó nằm cuối ngày.
- `test_b43_dinh` đo trạng thái đã hết mỏ và cho 571. Ngày thật cao hơn (585) vì lý do trên, nên **dự phòng phải tính theo 585**.
- Vùng 3, 4 có thể thêm vài đĩa lửa so với lượt đo (mã cho tối đa 14).
- Stress nhân tạo (mọi cây đá bị đúng một nhát rồi bỏ) **không giảm, vẫn 785**, vì khi đó chưa mảnh nào diễn xong. Không tính vào mục tiêu.
- Dự phòng 114 đủ cho ước tính `.3` (25, trần đề nghị 40) và `.4` (10–15, trần đề nghị 30). Đây là ESTIMATE, chưa có code.

### 12.4 So trước và sau

| Kiểm | Kết quả |
|---|---|
| Ảnh cây, đá, thạch anh từ nhát đầu tới lúc yên, 71 ảnh | **0 điểm ảnh khác**; chụp bản cũ hai lần cũng 0, nên phép so tin được |
| Nhật ký 3.061 khung: người chơi chặt 4 cây, 4 đá đúng nhịp, rồi dân chặt 25 giây | **giống hệt**: lưới đang hiện, VFX, đồ rơi, tiếng được gọi, túi, khối chặn |
| Thời gian và số nhát, 37 ngày | số nhát bằng nhau ở mọi lượt; thời gian sạch mỏ bằng nhau hoặc lệch 1 giây ở lượt không nhặt đồ |
| Món nhặt được | dao động giữa các lần chạy ở **cả hai** bản. Chạy xen kẽ 6 lượt mỗi bản: cũ 399–421, mới 377–433 (trung bình 412 và 406) |
| Va chạm, tìm đường | `test_b43_khai`, `test_b43_tuyen`, `test_rua` xanh |
| Rò rỉ: chặt hết rồi dựng lại 46 lần | node, node mồ côi, vật thể, tài nguyên không tăng; bộ nhớ +1 KB, bằng bản cũ |
| Thời gian khung lúc gỡ (headless) | lâu nhất 2,45–2,86 ms, bản cũ 2,58–3,00 ms |

Nhật ký khoá đồng hồ thật và tắt tiếng để hai lần chạy so được với nhau; danh sách tiếng được gọi vẫn ghi đủ. Chưa đo FPS trên điện thoại.

### 12.5 Test

- Mới: `test_b43_manh`, 56 test: ba loại × bốn nhịp chặt, người chơi, dân làng, dọn bản đồ giữa lúc đang diễn, chặt hết rồi dựng lại. Trên `493d503`: 15 đỏ. Sau khi sửa: 0. Dòng "số node còn lại" lúc đầu tôi ghi sai kỳ vọng (quên gốc model), đã sửa thành **đúng bằng** gốc cộng 1.
- Hai test cũ đổi cách kiểm: `test_b43_tuyen`, `test_rua` trước đòi mảnh đá "đang ẩn", nay đòi "đã gỡ". Mục 10.4 báo một test là thiếu.
- **Regression trên source cuối: 60 phần, 2.632 test, 0 hỏng.** Dòng 700 ở ngày 46+ từ đỏ thành xanh mà không nới.
- Số thô, script: [phuong_an_a/](do_can_bang/b432/phuong_an_a/).

## 13. B4.3.2.3-A: chuyển bản lưu và nền thuần hoá thú (29/12/2026, `39cf09a` và bản sửa F-4323A-01)

Trên baseline `775b8bc`. `trail` vẫn `false`, chưa có thưởng, chưa có gameplay dấu chân. `schema_version` vẫn 3.

### 13.1 Đã đổi gì

| File | Đổi |
|---|---|
| `save/save_store.gd` | `rua.tame_v` lên 2. Bản dưới 2 được ghi đủ đàn theo `OLD_PEN` đóng băng, đúng một lần. Trước lần ghi đầu, cất file gốc sang `save_rua.pre_tame2.json`; cất hỏng thì không ghi |
| `progression/progress.gd` | `commit()` gọi `_herd_in()`: khi `trail` tắt, con vừa đủ điều kiện vào đàn cùng mốc với cờ trùm và cấp chuồng; ghi tên vào `herd_new` để sáng sau báo một lần. Con đang theo dấu mà đã có thì thôi theo |
| `turtle/tribe.gd` | phân loại theo trường `trail` trong dữ liệu, không suy từ cấp chuồng |
| `data/mounts.json` | trường `trail` ở đúng 14 con, giá trị là cấp chuồng MD-03. `pen` giữ nguyên |

Không thêm node nào vào cảnh.

### 13.2 Quyết định đã duyệt (chủ dự án, 29/12/2026)

- **Bảng chuồng MD-03 chỉ có hiệu lực khi `trail` bật.** Đang tắt thì vẫn theo bảng cũ. Lý do: áp ngay lúc này là tặng sớm thú cho mọi người chơi (Chuồng 1 có ngay Dê Núi và Đà Điểu Lá, Chuồng 3 có cả bậc 8), tức là đổi kinh tế trước khi có dấu chân.
- **Gate A** (nghiệm thu `.3-A`): 9 ca và các luật bất biến ở mục 7, trên bản lưu mẫu và trên game chạy với `trail` tắt. Ca 6 và ca 9 được kiểm bằng fixture (gọi thẳng `Progress.tame`).
- **Gate B** (nghiệm thu `.3-B`): **bắt buộc** kiểm lại ca 6 và ca 9 bằng gameplay thật. Cách kiểm tôi đề nghị: theo dấu, cứu, dắt về, nhận thưởng, tắt app trước và sau mốc ghi; bản lưu do lượt chơi đó tạo ra phải mở được bằng code `.1`; chưa qua thì chưa bật `trail`.

Cách làm tôi tự chọn, đã nêu trong patch gửi reviewer:

- `pre_tame2` không đè bản đã cất. Gặp một bản lưu cũ khác thì cất thêm `-2`, trùng nội dung thì thôi.
- Chế độ cũ (`save.json`) cũng được cất một bản khi nâng `tame_v`, dù không có đàn để chuyển. Giống cách `pre_b43` đang làm.

### 13.3 Gate A

Đỏ trước: 29 bản lưu do **chính code `775b8bc`** ghi theo luồng game thật (Đá Tim, đêm trùm, hạ trùm hoặc vừa nâng chuồng, tắt app), mở lúc `trail` bật: **16 bản mất thú** (6 ca 1, 10 ca 7). Các mức chuồng chưa xây được ở thời điểm đó thì không có bản lưu; công cụ `do_mat_thu` ép đủ chuồng 0–5 cho cả bốn trùm: trước 26/48 ca mất, sau 0/48.

| Ca | Kết quả | Kiểm bằng |
|---|---|---|
| 1 | xanh | 29 bản lưu trên, `do_mat_thu`, chạy game thật trùm 2 và 4 |
| 2, 3 | xanh | báo một lần, một huy hiệu, `trail` tắt và bật |
| 4 | xanh | 45 bản lưu × 5 lần × tắt/bật. So theo giá trị: lần đầu ghi `0`, lần sau ghi `0.0` |
| 5 | xanh | tắt → bật → tắt → bật |
| 6 | xanh **phần fixture** | gọi thẳng `Progress.tame`, tắt trước và sau mốc ghi. **Chờ tích hợp:** cứu, dắt về, thưởng đi kèm thú |
| 7 | xanh | như ca 1, gồm lúc chuồng vừa đủ đồ mà cảnh dựng nhà chưa diễn xong |
| 8 | xanh | bản trước B4.3, `.0` còn `herd_new`, `.1`, 16 bản mẫu |
| 9 | xanh **phần fixture** | 45 bản `.3` → code `.1` mở, ghi lại → code mới mở lại. Con bắt được là do gọi `tame`. **Chờ tích hợp:** bản lưu do dấu chân thật tạo ra |

Ngoài 9 ca: 7/14 đúng kể cả khi đổi mọi cấp chuồng thành 0–5 (`goat`, `leafbird` có trong đó); đổi bảng chuồng trong dữ liệu không đổi kết quả chuyển; ví, Lõi, trang bị, `tamed` không đổi; cấp chung, chọn tay, `off`; cất gốc hỏng, ghi hỏng rồi ghi bù; lần ghi đầu đi qua mua bằng Ngọc hoặc app xuống nền.

### 13.4 Test cũ đổi kỳ vọng

Chỉ hai file, đều do `tame_v` từ 1 lên 2:

| Chỗ | Đổi | Vì sao |
|---|---|---|
| `test_b43_save` `_luu_truoc`, "làng mới tạo" | `tame_v` 1 → 2 | làng mới vào thẳng bản mới nhất |
| `test_b43_save` `_chuyen_thu`, "không tính là bắt" | 1 → 2 | bản trước B4.3 đi thẳng lên 2 |
| `test_b43_save` `_luu_truoc`, `_dia_day` | chuỗi thay thế tìm `"tame_v": 2` | chỉ là cách dựng "bản chưa có `tame_v`"; điều kiểm không đổi |
| `b43_quay_lui` | viết lại thành ba bước, thêm 29 bản lưu mới | trước chỉ có code mới → code cũ. `trail` không còn cố định là `goat`, vì con đã có thì tự thôi theo dấu |

`test_rua` không phải sửa: thiết kế dự kiến đổi `:824`, `:1046`–`:1058`, nhưng `trail` tắt giữ nguyên bảng cũ.

### 13.5 Review độc lập

Một lượt, chỉ đọc. Không có lỗi cao hay vừa. Một lỗi thấp do thay đổi này: `herd_new` sai kiểu trong bản `tame_v` 1 làm việc chuyển dừng giữa chừng. Đã tái hiện đỏ, đã sửa, có test. Ba lỗ hổng test đã bù, gồm kiểm `poi.json` đang tắt hết.

**Reviewer bên ngoài:** xác minh patch của `39cf09a`, 57/57 file, 29/29 bản lưu mẫu; yêu cầu sửa một lỗi, F-4323A-01 (mục 13.8).

### 13.6 Regression

**Tại `39cf09a`: 61 phần, 2.775 test, 0 hỏng** (trước đó 60 phần, 2.632). Phần mới `test_b43_thu` 143 test. Ngoài ra ca 9 chạy riêng 332 kiểm, 0 hỏng. Mã băm source trước và sau khi chạy giống nhau. Cổng 700 node (`test_b43_dinh`) vẫn 12/12.

**Sau khi sửa F-4323A-01 (source cuối): 61 phần, 2.830 test, 0 hỏng**, không có `SCRIPT ERROR` trong log nào. Tăng 55 test, đều ở `test_b43_thu` (143 → 198). `test_b43_save` 105, `test_b43_dinh` 12/12. Ca 9 chạy lại đủ ba bước: 17 + 180 + 135 = 332 kiểm, 0 hỏng. Bốn trùm × chuồng 0–5 × hai lúc nâng: 48 ca, 0 ca mất thú. Mã băm source trước và sau khi chạy giống nhau.

Số thô, script: [thu_a/](do_can_bang/b432/thu_a/).

### 13.7 Rủi ro còn lại

*Ghi tại `3e161ab`. Chữ "Cách có", `rua.build` sai kiểu và `rua.flags` sai kiểu trên bản `tame_v` 2 đã xử lý ở mục 14.*

- **Quay lui rồi lên lại:** nếu quay về code `.1`, hạ trùm hoặc nâng chuồng, tắt app trước buổi sáng, rồi lên **thẳng** bản bật dấu chân, các con vừa mở lúc đó có thể thiếu, vì bản lưu đã mang `tame_v` 2. Lên bản đang tắt dấu chân thì được bù. Bản gốc vẫn còn ở `pre_tame2`.
- **Lỗi có từ trước, chưa sửa vì ngoài phạm vi:** đang gõ búa mà vào đêm trùm, thắng và sang cự thú mới, thì `TurtleWorld._hammer` cầm nhà đã xoá và báo lỗi script. Tái hiện được trên code `.1`. Test `.3-A` né bằng `tw.ham = {}`, có ghi chú.
- **Chữ "Cách có" trên thẻ thú** vẫn theo chuồng cũ. Đúng khi `trail` tắt, phải đổi cùng lúc bật ở `.3-B`.
- Hết đĩa thì không cất được bản gốc, nên cũng không lưu được: đúng yêu cầu, người chơi thấy "Chưa ghi được bản lưu, đừng tắt game".
- Chưa thử trên điện thoại và trên web.
- **`rua.build` sai kiểu, `trail` tắt** (`null`, chuỗi; hoặc chuồng không phải bảng): việc chuyển đàn vẫn trọn, nhưng `Tribe.lv` báo lỗi script lúc `commit()`, như mọi chỗ khác trong game đọc cấp nhà. Đọc code thì bản lưu kiểu này trước `.3-A` cũng lỗi ngay khi vào làng; chưa sửa vì ngoài F-4323A-01.
- **`rua.flags` sai kiểu trên bản đã là `tame_v` 2:** không qua bước chuyển nên không được làm sạch, giữ nguyên như trước.

### 13.8 F-4323A-01 (P2): cờ sai kiểu làm việc chuyển đứt giữa chừng, đã sửa

**Lỗi (FACT, tái hiện trên `39cf09a`):** bản `tame_v` 1 có `rua.flags` là `null`, chuỗi, số hoặc `true` thì `_to_herd` lỗi tại `.has()`, `validate` đi tiếp, `tame_v` thành 2 và được ghi xuống đĩa cùng cờ hỏng. Với mảng, ví dụ `["won","meo"]`, `.has()` chạy được nên **không báo lỗi mà tặng nhầm** 3 con.

**Sửa, chỉ trong `save_store.gd`:**

1. Cờ không phải bảng thì thành `{}` trước khi xét con nào. Không còn biết đã hạ trùm nào, nên chỉ nhận các con không cần cờ; con đã có giữ nguyên cấp.
2. `_to_herd` tính xong cả danh sách rồi mới ghi vào đàn, và trả `true` khi xong trọn. Đứt giữa chừng thì đàn và `herd_new` chưa đổi.
3. `_rua_keys` chỉ nâng `tame_v` khi nhận `true`; không thì giữ số cũ để lần mở sau chuyển lại.

Cách cất file gốc, `.bak` và thứ tự khôi phục không đổi. Tiến trình trùm trong bản cờ hỏng không khôi phục được từ chính file đó; bản gốc từng chữ vẫn nằm ở `pre_tame2`.

| Kiểm | `39cf09a` | Sau sửa |
|---|---|---|
| `_herd_xau`, 5 kiểu cờ hỏng × dấu chân bật/tắt: bộ nhớ, **đĩa**, bản cất, mở lại, khôi phục | 16 kiểm hỏng, nhiều lỗi script | 0, không lỗi script |
| Cố ý chèn lỗi script vào giữa bước chuyển | – | đĩa giữ `tame_v` 1, đàn không đổi, bản gốc đã cất; mở lại bằng code sạch thì chuyển trọn |

Phép chèn lỗi làm trên bản chép riêng, không nằm trong source. Test thường trực kiểm thêm: khi bước chuyển báo chưa xong, `_rua_keys` không nâng `tame_v`.

## 14. B4.3.2.3 hoàn chỉnh: Gate A bổ sung, thuần hoá thú, Gate B (29/12/2026)

Trên `3e161ab`. `trail` vẫn `false` trong `poi.json`, `schema_version` vẫn 3. Chỉ bật dấu chân trong bộ nhớ của test. Không push, không merge `main`, không dựng web. **Chờ reviewer nghiệm thu.**

### 14.1 Commit

| Commit | Nội dung |
|---|---|
| `aafd84a` | Khung chung: chốt con theo dấu mỗi sáng (`rua.trail_on`) |
| `7b03bf2` | Sửa F-4323A-02, F-4323A-03 |
| `7e4b7b7` | Kế hoạch `.4`, chỉ tài liệu: [B4324_PLAN.md](B4324_PLAN.md) |
| `d914afe` | Vòng dấu chân: ba vết, lồng, bầy canh, dắt về |
| `0e48786`, `5ad1805` | Chọn thú, thẻ chọn đường, chữ "Cách có", thưởng MD-25; bỏ một câu báo trùng |
| `349f275` | Gate A: thiếu khoá cũng là hỏng (review độc lập tìm ra) |
| `fdbff43`, `b6484d8`, `e6a4063` | Test và số liệu Gate B, bot |
| `35ebf76` | Lỗi có từ trước do Gate B tìm ra: sang sáng thì bị đưa xuống đất |

### 14.2 Gate A bổ sung (FACT)

| Phát hiện | Trước | Sau |
|---|---|---|
| **F-4323A-02**: `flags` hỏng kiểu, `.bak` lành | `save()` chép bản hỏng đè lên `.bak` | đọc `.bak`; file hỏng được cất nguyên từng chữ sang `.bad-<giờ>`; bản hỏng không bao giờ thành `.bak` |
| **F-4323A-03**: thiếu `tame_v`, chuyển đàn hỏng | mang `tame_v` 2 do `fresh()` điền sẵn | lấy số từ chính bản lưu, thiếu là 0; chỉ lên 2 khi `_to_herd` xong trọn |
| **Cùng loại, review tìm ra**: thiếu hẳn `flags`, `build`, `rua`, `wallet`…, hoặc `mounts`, `weapons`, `gear` sai kiểu | coi là lành, đè `.bak` | coi là hỏng một phần, xử lý như trên |

Bản lưu nay có thêm trạng thái "hỏng một phần" (`_whole` trong `save_store.gd`). Khoá thêm sau trong bản 3 (`mounts`, `tgear`, `tamed`) mà thiếu thì vẫn là bản cũ lành; 16 bản lưu mẫu đều được nhận là lành.

**Tự chọn, cần reviewer xem:** không có `.bak` lành thì vẫn vào chơi bằng phần đọc được, cờ trùm để trống, không đoán; mọi file gốc được cất trước lần ghi đầu; người chơi thấy "Bản lưu hỏng một phần, không có bản sao tốt. Bản gốc đã cất riêng." Cách khác là khoá hẳn, như với bản lưu mới hơn.

Đỏ trước, xanh sau, có kiểm file trên đĩa: 36/63 kiểm hỏng rồi 0; lượt hai 56/213 hỏng rồi 0. Log: `thu_b/gate_a_*.txt`.

### 14.3 Thuần hoá thú

Vòng chơi: thấy vết đầu → theo đủ ba vết đúng thứ tự → tới lồng → hạ cụm quái có sẵn gần lồng nhất → chạm lồng thì vỡ → thú chạy theo → **tự** về lưng cự thú (trong ngày hoặc hoàng hôn) thì nhận. Trễ hoặc gục thì hôm đó thôi, sáng mai dấu lại hiện. Cứu dở mà lên lưng rồi xuống lại trong ngày thì làm nốt được.

Không thêm quái, model, cơ chế dụ hay đuổi. Không thêm điểm ghi giữa ngày: trạng thái chỉ nằm trong bộ nhớ, thú, ví, Lõi và `tamed` đổi trong một lượt gọi `Progress.tame` rồi xuống đĩa ở mốc sáng.

| Việc | Cách làm |
|---|---|
| Chọn thú | tab Thú: nút "Theo dấu", dải "Đang theo dấu", tách "Hôm nay" và "Ngày mai" khi khác nhau. Con chưa đủ điều kiện vẫn bấm được, báo còn thiếu gì |
| Mặc định | con đầu tiên đủ điều kiện mà chưa có, theo thứ tự bậc trong `mounts.json` |
| Đổi con | có hiệu lực từ sáng hôm sau, kể cả khi mở lại game hoặc đổi cự thú buổi sáng |
| Thẻ xem trước | hỏi đúng hàm `HuntPoi.plan` mà bản đồ dùng |
| "Cách có" | sinh từ dữ liệu theo `trail`; tắt thì y như cũ |
| MD-03 | chỉ khi `trail` bật; tắt thì bảng cũ và tự mở như cũ |
| MD-25 | 12 gỗ, 12 đá mỗi con; 1 Lõi ở con thứ 4, 8, 12. Số nằm trong `mounts.json` khoá `tame` |

**Tự chọn, cần duyệt:**

1. "Lối phù hợp" là **lối an toàn của ngày có hai lối** (29 ngày trong 45). MD-04 chưa duyệt; bảng luân phiên của `.4` sẽ thay luật này.
2. Còn dấu chân thì mũi tên vàng chỉ dấu trước, rồi mới tới việc ngày và câu "Bao đầy".
3. Bật dấu chân thì vài mỏ nhỏ rải thêm đổi vị trí để chừa chỗ cho lồng; tổng gỗ đá trên bản đồ không đổi.
4. Chưa từng chọn thú bằng tay thì con mới bắt nhanh hơn được cưỡi luôn, giống luật thú tự mở.
5. Chữ thêm ngoài doc: "Dấu chân X! Lần theo tiếp", "X chạy theo bạn. Về rùa kịp giờ!", "Đưa X về rùa", "Thuần được X".

### 14.4 Gate B (FACT)

| Kiểm | Kết quả |
|---|---|
| Ca 1–5, 7, 8 | xanh: `test_b43_thu` 420, `test_b43_save` 105, `do_mat_thu` 48 ca, 0 mất thú |
| **Ca 6, chơi thật** | xanh, 38 kiểm: đi bằng cần, đánh thật, dắt về; tắt app trước và sau mốc sáng, mua bằng Ngọc giữa ngày |
| **Ca 9, chơi thật** | xanh: bản lưu do chính lượt ca 6 tạo ra → code `.1` mở và ghi → code mới mở lại, không mất thú, không thưởng lại. Kèm 332 kiểm bằng bản mẫu |
| Mốc 4, 8, 12, chống nhân đôi | 67 kiểm, 0 hỏng |
| Tắt, bật công tắc | 31 kiểm, 0 hỏng |
| Về muộn, gục, cứu dở, chuyển ngày | 57 kiểm, 0 hỏng |
| Đường đi và về, sáu cự thú | 37 bản đồ mỗi con, tới được và về được |
| Chơi thật cả vòng, sáu cự thú | 430 kiểm, 0 hỏng, không miễn sát thương |

Cả vòng mất 16–28 giây khi cưỡi thú, 21–33 giây khi đi bộ (đồng hồ game); ban ngày 100–130 giây, còn dư ít nhất 67 giây. Bầy canh gần như không gây nguy hiểm: máu thấp nhất còn 92%. Nếu muốn việc bắt thú căng hơn thì đây là chỗ cần chỉnh ở batch cân bằng.

Cố ý phá code để thử test: bỏ kiểm bầy canh, bỏ thứ tự vết, bỏ cả hai lớp chặn về trễ và gục; cả ba đều bị `test_b43_dau` bắt.

**Lỗi P2 có từ trước, đã sửa (`35ebf76`):** đứng ở lối xuống lúc đêm xong, bấm "Sang ngày mới" thì bị đưa thẳng xuống đất, mất buổi sáng ở làng và dấu chân hôm đó, kể cả khi `trail` tắt. Nay giữ yên hero tới khi màn tối hẳn, cùng cách `_next_day` đã dùng. Đỏ 2/4, xanh 4/4. Đây là phần **ngoài danh sách yêu cầu**, để riêng một commit cho dễ bỏ.

### 14.5 Bot ưu tiên Chuồng 3 (FACT, `349f275`)

Từ ngày 1, không quảng cáo, không cửa hàng, dừng khi hạ Thạch Vương. Không chỉnh kinh tế.

| Seed | Dấu chân | Chuồng 1 / 2 / 3 (ngày) | Hạ Thạch Vương | Đêm thua | Thú bắt được |
|---|---|---|---|---|---|
| 7 | bật | 6 / 6 / 8 | ngày 13 | 1 (ngày 12) | 5 |
| 11 | bật | 6 / 6 / 8 | ngày 13 | 1 (ngày 12) | 5 |
| 23 | bật | 6 / 6 / 7 | ngày 13 | 0 | 5 |
| 7 | tắt | 6 / 6 / 7 | ngày 13 | 0 | – |
| 11 | tắt | 6 / 6 / 8 | ngày 13 | 1 (ngày 12) | – |
| 23 | tắt | 6 / 6 / 8 | ngày 13 | 1 (ngày 12) | – |

- **Cả sáu lượt qua Thạch Vương ngay lần đầu**, không kẹt, không về muộn, không gục.
- Dồn cho Chuồng làm kho gần cạn: sáng ngày 7 còn 0–18 món; ngày 8–13 có 0–52 gỗ, 0–115 đá.
- Ba seed không đủ để nói dấu chân giúp hay hại sức mạnh.
- Bot né hai lỗi có từ trước: lỗi sang sáng (nay đã sửa) và lỗi `_hammer` (mục 13.7, chưa sửa). Lượt đầu chưa né chỉ bắt được 0–1 thú, không dùng số đó.
- Bot dừng ở ngày 13, nên mốc 8 và 12 thú mới kiểm bằng test, chưa bằng bot.

### 14.6 Node (FACT)

| | Trước `.3` | Dấu chân bật | Giới hạn |
|---|---|---|---|
| Đỉnh ngày chơi thật | 585 (ngày 42, lối nguy hiểm) | **586** (Rồng Sấm, ngày 41, lối an toàn) | dưới 700 |
| Node thêm của `.3` | – | 18–22 | 40 |

Đo 14 ngày có lồng, chọn quanh các lượt nặng nhất đã biết, bật và tắt cùng ngày. Lối nguy hiểm không có dấu chân nên giữ 585. Dư tới 699: 113, còn đủ 30 cho `.4`. Số thô: `thu_b/node_dau_chan.txt`.

### 14.7 Regression source cuối

**87 phần, 3.886 test, 0 hỏng, không có `SCRIPT ERROR`** trong log nào, chạy một lần trên source cuối (`35ebf76`). Mã băm source trước và sau khi chạy giống nhau. Lần trước 61 phần, 2.830 test; phần tăng là `test_b43_dau`, `test_b43_chon`, Gate B, và test Gate A bổ sung (`test_b43_thu` 198 → 420). `test_b43_dinh` 12/12.

Chạy thêm ngoài bộ, cùng source: 48 ca mất thú, 0 ca mất; ca 9 bản mẫu 17 + 180 + 135; ca 9 chơi thật 38 + 3 + 3; đều 0 hỏng.

Test cũ đổi kỳ vọng, một chỗ: `test_b43_thu` `_xau_dia` từng đòi đọc file chính khi nó hỏng cờ mà `.bak` lành đang có. Nay đúng phải là đọc `.bak`; ca không có `.bak` được tách thành một kiểm riêng.

Số thô: `thu_b/regression_cuoi.txt`, `thu_b/migration_cuoi.txt`.

### 14.8 Agent đã chạy

| Agent | Việc | Kết quả |
|---|---|---|
| Lead (Opus) | Gate A, khung chung, tích hợp, lỗi sang sáng, đo node, regression | các commit trên |
| Gameplay (Sonnet, worktree `gp`) | `hunt_poi`, `turtle_guide`, `zones`, `test_b43_dau` | 58 kiểm + sáu cự thú, 0 hỏng |
| UI & Rewards (Sonnet, worktree `ui`) | tab Thú, thẻ đường, thưởng, `test_b43_chon` | 63 kiểm, 0 hỏng; đỏ trước 20 kiểm |
| QA (Sonnet, worktree `qa`) | Gate B, bot | tìm ra lỗi sang sáng |
| Planning (Sonnet, chỉ đọc) | kế hoạch `.4` | [B4324_PLAN.md](B4324_PLAN.md) |
| `advanced-reviewer` (Opus, chỉ đọc) | bản lưu và thưởng, một lượt | một P2 (thiếu khoá), đã sửa; sáu điểm còn lại đạt |

Tối đa hai luồng sửa source cùng lúc: UI & Rewards chỉ bắt đầu sau khi Lead commit Gate A.

### 14.9 Chưa kiểm và rủi ro

- Chưa chơi bằng tay, chưa thử trên điện thoại và web. Cảm giác vòng bắt thú chưa có ai đánh giá.
- `test_b43_dau` dịch hero tới từng điểm và hạ quái bằng mã; chơi thật do ca 6, ca 9 và vòng sáu cự thú của QA kiểm.
- Quay lui về `.1`, mở thêm thú, tắt trước buổi sáng rồi lên thẳng bản bật dấu chân: vẫn có thể thiếu con vừa mở (mục 13.7).
- `_hammer` chưa sửa, ngoài phạm vi.
- **MD-32:** thưởng Dê Núi (+1 món mỗi mỏ, trần 10 mỗi ngày) đã ở trong code từ `618bab4` (`.1`) dù MD-32 còn chờ duyệt. Batch này không đụng tới. Cần chủ dự án duyệt bù hoặc bảo gỡ trước khi bật `trail`, vì khi đó Dê Núi có từ Chuồng 1.
- ESTIMATE: `.4` thêm khoảng 11 node, chưa có code.

## 15. Batch lớn: Gate A F-4323A-04, `.4`, `.6`, `.7`, `.8` (29/12/2026)

Trên `a4db891`. Source game chốt ở `b53a976`; sau đó chỉ có test và tài liệu. Không push, không merge `main`, không dựng web, không đổi combat, vũ khí, trang bị, lịch đêm. `schema_version` vẫn 3. Bốn công tắc `trail`, `vein`, `alpha`, `chest` trong `poi.json` **đều `false`**; chỉ bật trong bộ nhớ của test và bot. **Dừng chờ reviewer nghiệm thu.**

### 15.1 Commit

| Commit | Nội dung |
|---|---|
| `6584e1a` | Gate A: F-4323A-04 |
| `eb0fdf4` | Khung chung: kế hoạch ngày, dữ liệu mục tiêu, móc trong `turtle_world` |
| `227c05d` | Quyết định đã duyệt vào Master Design |
| `236d94d` | `.6` thoại sáng một lần; `.7` thoại kết |
| `930c9e6` | `.4` mạch, rương, đầu đàn lớn trên bản đồ; dấu chân theo lối D |
| `a9e4944` | `.6` mũi tên thôi ép xây từ vùng 2, ẩn Nạp, huy hiệu tab Thú |
| `ce89817` | Test `.4` viết trước khi có luật (đỏ) |
| `053da63` | `.7` nhãn "Chơi tự do", trần thưởng đêm, test cuối |
| `228e4f2` | `.4` bảng ngày, luật từng lối, thưởng, thẻ chọn đường |
| `4148cbf` | `.7` đồ mọc 46+ ngang vùng 5, chặn thưởng đêm khi kinh tế mới bật |
| `e34d2ac` | Test: `shut()` hết lặp vô hạn |
| `564b9bd`, `a1b6181` | Bot bốn kiểu chơi |
| `120269a` | Gate A: bản lưu mất ngày, ví hoặc số sai kiểu; trả lại bản thật khi file chính hỏng một phần |
| `54b3bbc` | `.4` mỏ nhỏ theo hệ số lối thường |
| `905e18f`, `5b4deab` | Test quay lui kiểu mới; mục tiêu ở ngày sự kiện và tới ngày 75 |
| `b88f5bb` | `.6` ẩn Ưu đãi và Nạp trên HUD tới trùm đầu, huy hiệu nút Nhân vật và thẻ đường |
| `b53a976` | `.4` lối mạch ngày 29 hiện hai việc gom trùng nhau |
| `4885efd` | Test đếm node nhận tham số rỗng của `ph_test.sh` |

### 15.2 Gate A: F-4323A-04 (FACT)

| Tình huống | Trước | Nay |
|---|---|---|
| `tame_v` 2, thiếu `mounts`, `rua.tamed` hoặc `tgear`, `.bak` lành | coi là lành, `save()` đè lên `.bak` | hỏng: đọc `.bak`, cất file hỏng, không đè `.bak` |
| Bản cũ thật (`tame_v` dưới 2), thiếu các khoá đó | chuyển đổi | vẫn chuyển đổi |
| `tamed` không phải danh sách, có phần tử sai kiểu, lạ hoặc trùng | đếm sai mốc Lõi | hỏng, xử lý như trên |
| Hỏng một phần, không có `.bak` lành | vào chơi bằng tiến trình đã mất | **khoá ghi**, không tự vào chơi; giữ nguyên file gốc; người chơi phải tự chọn |
| Báo "đã cất" | báo cả khi chép lỗi | chỉ báo khi chép xong và đọc lại đúng |
| Mất `rua.day` hoặc `wallet.gold`, số sai kiểu (`null`, chữ) | coi là lành, hoặc vỡ rồi lặng lẽ về bản mới | hỏng, xử lý như trên |

Hai dòng cuối bảng do `advanced-reviewer` và Lead tìm thêm. Test `test_b43_khoa` đọc lại nội dung file trên đĩa: trước sửa hỏng 173/300, sau sửa 500 kiểm, 0 hỏng.

**Giới hạn còn lại:** `rua.build` có giá trị con sai kiểu chưa được kiểm.

### 15.3 `.4` Mục tiêu và thưởng (FACT)

- **Một nguồn duy nhất:** `Tribe.plan_day` tính, `set_today` chốt vào `rua.today` sau quà sáng; thẻ, bản đồ và thưởng đều đọc từ đó. Mở lại cùng ngày không tính lại. Không dùng RNG chung.
- **Bảng 1–45** khớp `B4324_PLAN.md` từng ô: 29 ngày hai lối, 20 D, 14 M, 16 R, 8 A. **46–75** theo chu kỳ sáu ngày; hai lối không bao giờ cùng loại.
- **Dự phòng:** D hết con thì M, lối kia đã M thì R. R hết ô cần nâng thì M; lối kia đã M thì giữ R và đổi hai món thành Vỏ Sò. Không bao giờ chuyển thành A.
- **Công tắc:** kinh tế mới chỉ chạy khi `vein`, `alpha`, `chest` cùng bật. Tắt một cái: 7.200 bản ghi luật ngày trùng từng byte với bản khung, 254 bản đồ × 14 tổ hợp trùng md5 với `.3`.

| Loại | Gỗ, đá | Trang bị | Lõi | Khác |
|---|---|---|---|---|
| D dấu chân | như lối thường | – | theo MD-25 | thú |
| M mạch | loại thiếu ×2, loại kia ×0,8 | – | – | |
| R rương | như lối thường | 2 lượt vào ô ghi trên thẻ | – | 20 Vỏ Sò |
| A đầu đàn lớn | như lối thường | – | +2 | tách khỏi lợn đầu đàn |

Không loại nào hơn loại khác ở mọi cột. Tổng mỏ đo trên bản đồ thật so với lối thường: D 1,00; R 0,996–1,004; A 0,996–1,008; M 0,77–2,09 tuỳ loại gỗ hay đá.

**Tự chọn, ngoài chữ của kế hoạch:** trần quái một bản đồ tăng 24 → 40 để đầu đàn không đẩy mất quái thường (tắt công tắc thì không đổi); gục ở lối R rồi xuống lại vẫn mở được rương một lần nhưng mất chấm chỉ đường.

### 15.4 `.6` Dạy chơi (FACT)

- Thoại sáng một lần cho: chọn đường, từng loại D, M, R, A (vì sao nên chọn), theo dấu thú, điểm kỹ năng, tiến hoá, lò rèn, đổi thú. Cờ ghi cùng mốc sáng nên mở lại không lặp.
- Từ vùng 2 mũi tên chỉ gợi ý công trình **mới**, không ép thứ tự và không ép nâng cấp (MD-34).
- Ưu đãi và Nạp ẩn tới khi hạ trùm đầu, cả trong màn lẫn trên HUD. Huy hiệu "!" ở nút Nhân vật, tab Thú, thẻ đường. Không thêm dải chữ.
- **Cần chủ dự án xác nhận:** các câu dạy hệ thống chung (kỹ năng, tiến hoá, lò rèn, đổi thú) hiện cả khi bốn công tắc tắt, theo MD-18. "!" ở nút Nhân vật chỉ có trên thanh ngoài màn chơi.

### 15.5 `.7` Endgame (FACT)

- Hạ trùm cuối: thoại kết, chuyển sang "Chơi tự do". Không đòi đủ 21 thú.
- Ngày 46+ vẫn có bản đồ và hai lối; thú chưa bắt vẫn ra trên lối D cho tới khi hết.
- Khi kinh tế mới bật: đồ mọc sẵn bằng vùng 5; phần Vỏ Sò đêm tăng theo ngày dừng ở mức ngày 45 (`shop.json` `earn.night_cap`). Tắt thì y như `.3`.
- Không có vùng, trùm hay chế độ mới. **Sổ bộ lạc (SHOULD): hoãn.**

### 15.6 Đỏ trước, xanh sau (FACT)

| Bộ | Trước | Sau |
|---|---|---|
| `b43_khoa` (Gate A) | hỏng 173/300; thêm ca ngày, ví, số `null` thì `SCRIPT ERROR` | 500 kiểm, 0 hỏng |
| `b43_rot` (bảng ngày) | hỏng 77 | 103, 0 hỏng |
| `b43_reward` (thưởng) | hỏng 97; mỏ nhỏ lệch 5/22 bản đồ | 132, 0 hỏng |
| `b43_poi4` (mục tiêu trên bản đồ) | hỏng 11/19 | 40, 0 hỏng |
| `b43_nut` (node) | hỏng 4/7 | 64, 0 hỏng |
| `b43_day` (dạy chơi) | hỏng 5/10, 2/7, 6/11, 5/14 theo phần | 55, 0 hỏng |
| `b43_luat` (hai việc gom) | hỏng 1: ngày 29 | 24, 0 hỏng |

### 15.7 Regression, quay lui, node trên source cuối (FACT)

- **Regression `4885efd`: 96 phần, 4.883 kiểm, 0 hỏng, không có `SCRIPT ERROR`.** Mã băm `game/scripts`, `data`, `scenes`, `tests` trước và sau khi chạy giống nhau. Gồm Gate A, Gate B và mọi bộ cũ. Lần `.3`: 87 phần, 3.886 kiểm.
- Lượt trước trên `b88f5bb`: 95 phần đạt, `b43_nut` vỡ vì `ph_test.sh` truyền tham số rỗng (lỗi test, đã sửa).
- **Quay lui** `.1` và `.3`: mỗi bản ghi 17, đọc 225, mở lại 225 kiểm, 0 hỏng, trên source cuối. Bản lưu do game chơi thật tạo ra: 38 + 3 + 3 mỗi bản, 0 hỏng, chạy trên `b88f5bb` (bản sửa sau đó không đụng bản lưu).
- Code cũ bỏ `rua.today`; bản mới mở lại thì tính lại. ~~Giới hạn: nhận thưởng mục tiêu, quay về code cũ rồi lên lại trong cùng một ngày thì cờ đã nhận bị mất.~~ Đã sửa ở mục 16.3 (F-4324-01).
- **Node:** đỉnh khi bật 582 (Rồng Sấm, Hươu, ngày 57), dưới 700. `.4` thêm nhiều nhất **6** trên một bản đồ, ngân sách 30. Không kể quái.

| Cự thú | Rùa | Voi | Tê Tê | Ba Sừng | Rồng Sấm | Hươu |
|---|---|---|---|---|---|---|
| Đỉnh khi bật | 558 | 510 | 538 | 572 | 582 | 582 |

Lỗi engine trong nhật ký, đều có từ trước batch: `Parameter "material" is null` (`harvest.gd:65`, chỉ khi chạy không màn hình) và `Lambda capture at index 0 was freed` (ban đêm; có trong cả 13 nhật ký bot `.3`). Chưa tìm nguồn cái thứ hai.

### 15.8 Bot bốn kiểu chơi, ba seed, ngày 1–55 (FACT)

Không quảng cáo, không cửa hàng, bốn công tắc bật trong bộ nhớ. Chạy trên `5b4deab`, trước commit giao diện `b88f5bb` và bản sửa việc gom ngày 29 (`b53a976`).

**12/12 lượt tới hết ngày 55.** Không lượt nào kẹt, không về trễ, không `SCRIPT ERROR`. Thua liền tại **cùng một đêm** nhiều nhất 1 lần (cho phép 5).

| Kiểu | Đêm thua ngày 1–45 (3 lượt) | Đêm thua ngày 46–55 (3 lượt, 30 đêm) | Lực ngày 45 | Lực ngày 55 | Thú ngày 55 | Phút game mỗi lượt |
|---|---|---|---|---|---|---|
| A thám hiểm | 5 | 6 | 9.475 | 7.740 | 21 | 125–128 |
| B thợ săn | 3 | 19 | 14.470 | 8.787 | 21 | 112–116 |
| C xây dựng | 9 | 8 | 8.900 | 8.736 | 8 | 117–130 |
| D thuần thú | 5 | 2 | 9.511 | 9.314 | 21 | 117–122 |

**Vòng xoáy thua sau ngày 45: 35/120 đêm thua, có lượt thua 6 ngày liền** (B seed 23, C seed 23). Mỗi đêm là một đêm khác nhau nên không phạm ngưỡng "năm lần tại một đêm", nhưng người chơi sẽ thấy như bị kẹt.
- Nguyên nhân đọc được từ nhật ký: thua một đêm thì cả làng hỏng, tiền sửa ăn hết gỗ đá, lực tụt (ví dụ 15.040 → 8.336), đêm sau thua tiếp.
- **Không do kinh tế mới.** Đối chứng 4 seed, cùng một bản lưu ngày 46 của kiểu B: bật thua 20/40 đêm, tắt thua 24/40. Mẫu nhỏ, chỉ một kiểu chơi, nên chỉ kết luận được là không thấy kinh tế mới làm tệ hơn.
- Không chỉnh thông số nào.

**Số lần chọn và xong mục tiêu:**

| Kiểu | D | M | R | A |
|---|---|---|---|---|
| A | 42/42 | 21/21 | 54/54 | – |
| B | 42/42 | – | 42/42 | 33/33 |
| C | 2/2 | **73/111** | – | – |
| D | 42/42 | – | 54/54 | 21/21 |

Kiểu C xong mạch 73/111: đã soi kỹ seed 7 (9/35), do bot không xây Kho nên bao chỉ 30 món trong khi việc đòi 80–160. Kiểu A có Kho thì xong hết.

**Tăng trung bình mỗi ngày theo loại lối** (bỏ ngày thua; đã trừ phần tiêu nên Lõi âm là do tiêu):

| Loại | Số ngày | Lõi | Cấp trang bị | Thú | Vỏ Sò | Giây game |
|---|---|---|---|---|---|---|
| D | 116 | −1,57 | +3,74 | **+1,00** | +15 | 131 |
| M | 117 | −0,02 | +2,12 | +0,03 | +183 | 141 |
| R | 132 | **+1,10** | **+5,67** | +0,02 | **+305** | 135 |
| A | 47 | +0,83 | +3,19 | 0 | +133 | 131 |

Không loại nào thắng mọi cột: R không cho thú và không thêm gỗ đá; thú chỉ có ở D; gỗ đá nhiều nhất ở M (theo luật và số đo mỏ, 15.3). Lưu ý: bảng này lẫn thói quen tiêu của từng kiểu bot, nên **không** dùng để so giá trị Lõi hay Vỏ Sò của từng loại. R đáng theo dõi khi chơi tay vì đứng đầu ba cột.

**Thú sau ngày 45:** kiểu A, B, D đều đủ 21 con; `b43_cuoi` kiểm rằng sau ngày 45 vẫn bắt được đủ 14 con dấu chân, hết con thì lối D chuyển loại.

Số thô: `do_can_bang/b432/thu_b4/` (`bot_12_luot.txt`, `bot_bang.md`, `doi_chung_46_55.txt`, `node_sau_cu_thu.txt`, `regression_cuoi.txt`, `quay_lui_cuoi.txt`).

### 15.9 Kết quả từng agent

| Agent | Việc | Kết quả |
|---|---|---|
| Lead (Opus) | bản lưu, khung chung, `turtle_world`, tích hợp, regression, tài liệu | các commit trên |
| A (Sonnet) | bảng ngày, luật, thưởng, thẻ | `228e4f2`; tự báo mỏ nhỏ ăn theo hệ số bù |
| B (Sonnet) | mục tiêu trên bản đồ | `930c9e6` |
| C (Sonnet) | dạy chơi, HUD, huy hiệu | `a9e4944`, `b88f5bb` |
| D (Sonnet) | Endgame | `053da63` |
| E (Sonnet) | test viết trước, đối chiếu công tắc tắt | `ce89817` |
| F (Sonnet) | bot, công cụ đo | `564b9bd`, `a1b6181` |
| `advanced-reviewer` (Opus, chỉ đọc) | bản lưu và thưởng, một lượt | hai lỗi bản lưu, đã sửa ở `120269a` |

Không dùng `architect`. Tối đa hai luồng sửa source cùng lúc, ba Godot cùng lúc.

### 15.10 MUST, SHOULD

- **MUST xong:** F-4323A-04; `.4`; `.6`; `.7` tối thiểu; `.8` phần tự động.
- **SHOULD hoãn:** Sổ bộ lạc. **Không làm theo yêu cầu:** MD-27, MD-33, MD-35, MD-10, MD-36, biến thể trang bị.

### 15.11 Chưa kiểm và rủi ro

- **Chưa kiểm:** chơi tay, điện thoại thật, bản web, FPS trên thiết bị. Chưa có ai đánh giá các mục tiêu có vui không. Việc cần làm: [B432_TEST_PLAN](B432_TEST_PLAN.md).
- Lối mạch đòi gom 80–160 món một loại như số có sẵn của `.3`. Không xây Kho (bao 30) thì không xong được việc ngày, dù vẫn mang về đủ bao.
- Lỗi có từ trước, chưa sửa: thông báo nhặt trang bị gọi icon `gold` không tồn tại; `_hammer` khi vào đêm trùm giữa lúc gõ búa.

### 15.12 Cần chủ dự án quyết

1. **Vòng xoáy thua sau ngày 45** (15.8): giữ, hay giảm tiền sửa khi thua, hay để làng không hỏng hết?
2. **Đầu đàn lớn hơi yếu:** hero mẫu bất tử hạ trong 1–10 giây. Đề xuất `goal.A.hp: 2.0` (code đã đọc khoá này). Chưa áp dụng.
3. Các câu dạy hệ thống chung hiện cả khi công tắc tắt (15.4): giữ hay không?

## 16. Ổn định cuối: bản lưu, thưởng, Endgame, QA (30/12/2026)

Trên `a01ac32`. Source game chốt ở `6fbeb4c`; `f48829b`, `69a0b18` chỉ sửa test và bot; sau đó chỉ có tài liệu và số đo. Không push, không merge `main`, không dựng web, không đổi combat, lịch đêm hay thông số kinh tế. `schema_version` vẫn 3, bốn công tắc vẫn `false`. **Nghiệm thu 30/12/2026:** reviewer chấp thuận source của cả ba finding (migration 29/29, bảo vệ bản lưu 24/24, sáu ca phục hồi rồi mở lại) và cho sang B4.4. **Không** ghi B4.3.2 đã qua toàn bộ cổng phát hành: tiêu chí bot 12/12 còn thiếu một lượt, chuyển thành cổng B4.5.

### 16.1 Commit

| Commit | Nội dung |
|---|---|
| `c68099a` | F-4324-01: giữ dấu đã nhận thưởng qua `.1`, `.3` và khi đổi công tắc |
| `6a45136` | F-4323A-05, F-4323A-06: ví thiếu loại, công trình hỏng, mất khoá tiến trình là hỏng |
| `d9769ed` | Test độc lập của QA: bản lưu, thưởng, 16 tổ hợp công tắc |
| `6fbeb4c` | Sửa finding của reviewer: phục hồi xong thì lần mở sau phải lành; mất ngày vào vùng là hỏng |
| `f48829b` | Test: đóng màn lên cấp khi chờ chim cứu |
| `69a0b18` | Bot: xuống đất lại sau khi chọn "Chuẩn bị thêm" (16.6) |

### 16.2 F-4323A-05, F-4323A-06: bản lưu (FACT)

| Tình huống | Trước | Nay |
|---|---|---|
| Đời B4.3 thiếu một trong sáu loại ví (`gold`, `stone`, `wood`, `bone`, `gem`, `core`) | lành, đè `.bak` tốt | hỏng: đọc `.bak`, cất file hỏng, không đè `.bak` |
| Bản v3 trước B4.3 | | bắt buộc `gold`, `stone`, `wood`, `bone`; thiếu `gem`, `core` vẫn lành, vì các bản đó chưa ghi đủ hai loại này |
| Công trình đã có mà `null`, thiếu `lv`, `lv` không nguyên hoặc ngoài 0–5, `paid` hay `broken` sai kiểu | lành | hỏng, xử lý như trên |
| Công trình chưa từng xây, chưa có khoá | lành | vẫn lành |
| Mất khoá tiến trình; đã vào vùng N mà mất ngày vào vùng (`chN`) | lành | hỏng |
| Không còn `.bak` lành | | khoá ghi, giữ nguyên file gốc; chỉ phục hồi sau khi người chơi xác nhận và cất xong bản gốc |
| Sau phục hồi | có thể `SCRIPT ERROR`, hoặc bị khoá lại ở lần mở sau | số ngoài khoảng được làm sạch, mở lại là bản lành |

Không hạ nhầm bản cũ: 29/29 bản lưu mẫu migration đạt; quét 895 bản lưu khác nhau có trên máy, mọi khoá tuỳ chọn đều đúng kiểu, chỉ 25 bản test dựng tay thiếu `chN`.

### 16.3 F-4324-01: thưởng (FACT)

- **Nguyên nhân:** cờ nhận thưởng nằm trong `rua.today`; `.1`, `.3` hoặc việc đổi cụm công tắc thay cả khối này.
- **Sửa:** ghi thêm `rua.goal_paid` (ngày đã nhận) và `rua.goal_got` (các mục tiêu đã nhận 8 Vỏ Sò trong ngày), nằm ngoài `today` nên code cũ không xoá. Hai khoá ghi cùng mốc sáng với phần thưởng. Không tăng `schema_version`, không thêm điểm ghi giữa ngày.
- **Hai việc khác nhau:** tắt app trước mốc sáng thì mất cả thưởng lẫn dấu, chơi lại ngày đó và nhận lại **một lần**: đúng thiết kế lưu buổi sáng. Thưởng đã vào mốc sáng thì không nhận thêm lần nào.
- Phủ R (trang bị, 20 Vỏ Sò), A (2 Lõi) và 8 Vỏ Sò hoàn thành mục tiêu.

### 16.4 Đỏ trước, xanh sau (FACT)

| Bộ | Trên `a01ac32` | Trên `f48829b` |
|---|---|---|
| `b43_vi` (ví, công trình; Agent A) | 387 kiểm, 255 hỏng, 1.921 `SCRIPT ERROR` | 638 kiểm (4 phần), 0 hỏng, 0 `SCRIPT ERROR` |
| `b43_thuong` (thưởng; Agent B) | 119 kiểm, 73 hỏng | 119 kiểm, 0 hỏng |
| `qa5 luu` (QA độc lập) | 583 kiểm, 294 hỏng | 828 kiểm, 0 hỏng |
| `qa5 thuong` (QA độc lập) | 105 kiểm, 36 hỏng | 105 kiểm, 0 hỏng |
| `qa5 cong` (16 tổ hợp) | 257 kiểm, 0 hỏng (chưa bắt được lỗi, là lưới chặn) | 257 kiểm, 0 hỏng |
| Quay lui thưởng thật qua `.1`, `.3` | 7 kiểm, 2 hỏng ở mỗi bản | 0 hỏng |
| Finding của reviewer | 17 hỏng | 0 hỏng |

Các bộ đọc lại nội dung file trên đĩa và so mã băm `.bak`. `b43_vi`, `qa5 luu` có nhiều kiểm hơn lúc đỏ vì thêm ca, và vì ca hỏng dừng sớm.

### 16.5 Regression và quay lui trên source cuối (FACT)

- **Regression `f48829b`: 105 phần, 6.834 kiểm, 0 hỏng, 0 `SCRIPT ERROR`.** Mã băm `scripts`, `data`, `scenes`, `tests` trước và sau giống nhau. Gồm Gate A, Gate B, 9 ca migration, 16 tổ hợp công tắc và node sáu cự thú. Lượt trước (`4885efd`): 96 phần, 4.883 kiểm.
- **Quay lui `.1` và `.3`**, mỗi bản: bản lưu mẫu ghi 17, đọc 225, mở lại 225 kiểm; bản chơi thật 38 + 3 + 3; thưởng của QA 3 + 2 + 7; thưởng của Agent B với công tắc code cũ tắt và bật, 2 + 2 + 6 mỗi kiểu. Tất cả 0 hỏng.
- **Node:** đỉnh khi bật vẫn 582 (Rồng Sấm, Hươu), dưới 700; `.4` thêm nhiều nhất 6.

**Test chập chờn đã làm rõ:** `gb_hong` "gục: chim cõng về" thỉnh thoảng đỏ. Tái hiện được trên chính `a01ac32`: test không đóng màn chọn nâng cấp nên đồng hồ dừng. Sửa ở phần dựng cảnh của test, không nới điều kiện kiểm.

### 16.6 Bot bốn kiểu × ba seed trên source cuối (FACT)

Không quảng cáo, không cửa hàng, công tắc bật trong bộ nhớ. **Kết quả: 11/12 lượt tới hết ngày 55. Một lượt không đạt: C seed 11 thua 6 lần liền ở trùm ngày 40** (cho phép 5). 0 `SCRIPT ERROR`, không về trễ. Đợt trước (15.8) là 12/12.

| Kiểu | Tới ngày 55 | Đêm thua ngày 1–45 | Đêm thua ngày 46–55 | Ngày thua liền dài nhất | Thua liền tại một đêm |
|---|---|---|---|---|---|
| A thám hiểm | 3/3 | 3/135 | 12/30 | 9 (ngày 47–55) | 1 |
| B thợ săn | 3/3 | 10/135 | 24/30 | 9 (ngày 47–55) | 1 |
| C xây dựng | **2/3** | 19/130 | 10/20 | 7 (ngày 34–40) | **6** |
| D thuần thú | 3/3 | 3/135 | 6/30 | 2 | 1 |

**Vì sao C seed 11 kẹt.** Kho chỉ cấp 1 nên bao nhỏ; đá cuối ngày bằng 0 suốt ngày 31–40; tổng cấp trang bị dừng ở 40; còn 4.292 Vỏ Sò không tiêu được. Thua đêm 34 thì cả làng hỏng, sáu ngày sau không sửa kịp, tới trùm kho vẫn 0 gỗ, 0 đá. Lặp lại bốn lần từ sáng ngày 40: ba lần qua sau 2–3 lần thua, một lần kẹt. Vậy đây là điểm khó có may rủi, không phải ngõ cụt chắc chắn. **Không chỉnh thông số nào.**

**Vòng xoáy có cả trước ngày 45:** C seed 11 ngày 34–40, B seed 11 ngày 37–40. Mục 15.8 chỉ nêu sau ngày 45.

**Đợt này thua sau ngày 45 nhiều hơn đợt trước (52/110 so với 35/120). Có phải do bản sửa không? Không thấy dấu hiệu:**
- 1.226 bản lưu của bot nạp bằng code `a01ac32` và code mới cho bản lưu và lực chiến giống hệt.
- Cùng bốn bản lưu ngày 46: code cũ thua 84/240 đêm (35%), code mới 47/160 (29%), p = 0,35.
- Bot không tất định, cùng seed vẫn ra khác; so theo lượt giữa hai đợt p = 0,19.

**Hai lượt phải chạy lại vì lỗi của bot, không phải của game.** C seed 11 (ngày 13) và C seed 23 (ngày 25) đứng yên 900 giây sau khi thua trùm hai lần rồi chọn "Chuẩn bị thêm": bot chờ sang ngày mới, còn game về sáng cùng ngày đúng thiết kế. Từ cùng bản lưu, bot cũ treo 3/3, bot sửa (`69a0b18`) treo 0/3. Mỗi lượt chạy lại **một lần** từ đầu đoạn hỏng; kết quả ở bảng trên là của lần đó. Trong ba lần thử bot sửa ở ngày 25, một lần cũng thua 6 lần liền ở trùm vùng 3.

Số thô: `do_can_bang/b432/thu_b5/` (`bot_bang.md`, `bot/`, `bot_treo/`, `doi_chung.txt`).

### 16.7 Vòng xoáy thua sau ngày 45: chỉ đo (FACT)

Đo trên bản chép riêng, **không đưa gì vào source**. Bốn bản lưu sáng ngày 46, chạy ngày 46–55, 96 lượt, gồm 8 lượt bot gốc để đối chiếu. Chi tiết: [ENDGAME_VONG_XOAY](ENDGAME_VONG_XOAY.md).

| Phương án | Lượt | Đêm thắng | Chuỗi thua dài nhất | Lực trung bình | Ngày hết gỗ hoặc đá |
|---|---|---|---|---|---|
| P0 hiện tại | 16 | 66% | 8 | 10.405 | 29% |
| P1a hệ số sửa 0,15 | 8 | 74% | 7 | 11.188 | 21% |
| P1b hệ số sửa 0,10 | 8 | 79% | 2 | 11.375 | 6% |
| P2thủ chỉ hỏng phòng thủ và lều | 8 | 78% | 5 | 11.828 | 6% |
| P2vk giữ bàn chế tạo và lò rèn | 8 | 71% | 4 | 11.590 | 28% |
| P2nửa hỏng một nửa | 16 | 84% | 5 | 11.509 | 11% |
| P3 trần giá sửa 150 gỗ, 110 đá | 8 | 83% | 2 | 11.574 | 1% |
| P4a giảm 50% khi thua liền | 8 | 71% | 7 | 11.106 | 30% |
| P4b dân tự sửa hai nhà mỗi sáng | 8 | 81% | 3 | 11.871 | 19% |

- **Vì sao xoáy:** sửa hết làng tốn 1,6–3,3 ngày thu nhập. P0 thua 15% số đêm khi làng lành, 75% khi còn nhà hỏng (tương quan). Bàn chế tạo sửa chỉ 28 gỗ nhưng khi hỏng làm mất 37–43% lực.
- **Kết luận dùng được:** cả tám phương án giảm gánh nặng đều thắng nhiều hơn P0.
- **Chưa kết luận được phương án nào tốt nhất.** P2nửa dẫn đầu ở seed 1–2 (91%) nên mới được chạy thêm; ở seed 3–4 chỉ còn 76% so với 69% của P0 (p = 0,31).
- **Giới hạn:** bot không tất định nên cùng seed vẫn ra khác; bot sửa bàn chế tạo sau rào, chòi, đài và không dùng nút "Sửa hết công trình". ESTIMATE: người chơi thật bị nhẹ hơn, chưa đo. Ngày 1–45 chưa chạy lại.

### 16.8 Reviewer độc lập (một lượt, chỉ đọc)

Không có finding mức chặn.

| # | Finding | Xử lý |
|---|---|---|
| 1 | Phục hồi xong mà số vẫn ngoài khoảng (`chN` âm, ví trên 1e12, `tamed` có thú không còn trong đàn) thì lần mở sau lại bị khoá. Không mất dữ liệu | sửa ở `6fbeb4c`, đỏ trước, xanh sau |
| 2 | Test quét chạm đúng các giá trị đó nhưng không mở lại để kiểm | sửa: mỗi ca phải mở lại và là bản lành; thêm ca ví 1e13, ca mất đàn |
| 3 | Đã vào vùng N mà mất hẳn khoá `chN` vẫn coi là lành, đè `.bak` tốt và vào lại vùng từ đầu | sửa ở `6fbeb4c` |
| 4 | Bản dev `a01ac32` chỉ có cờ cũ được chuyển thành đã nhận cả R lẫn A; tắt công tắc trong cùng ngày thì mở rương thiếu 8 Vỏ Sò | **không sửa**, reviewer cũng khuyên không cần: chỉ bản dev bật công tắc mới gặp |
| 5 | Test trùng mục tiêu chỉ quét khi công tắc bật | sửa: quét thêm khi tắt hết, không có cặp trùng |

### 16.9 Kế hoạch B4.4, B4.5

Chỉ có tài liệu, không có code: [B44_PLAN](B44_PLAN.md), [B45_PLAN](B45_PLAN.md). Gồm gói việc, phụ thuộc, người giữ file, tiêu chí, test bắt buộc. **ESTIMATE, tin thấp:** B4.4 15–30 giờ, B4.5 18–38 giờ, chưa gồm giờ chơi thử, giờ chờ duyệt và phần lớn giờ máy.

Đối chiếu tài liệu với source thấy mười quyết định (MD-09, 13, 15, 17, 26, 30, 31, 37, 38, 40) **đã có trong code nhưng Master còn ghi PENDING**. Nay ghi "đã có trong code, chờ duyệt bù", không tự coi là đã duyệt.

### 16.10 FACT, ESTIMATE, còn cần người

- **FACT, tự động đã kiểm:** 16.2–16.7.
- **ESTIMATE:** bản `a01ac32` chỉ có cờ cũ mà bị `.1` hoặc `.3` ghi lại trước khi code mới đọc lần đầu thì vẫn mất cờ. Đọc code không thấy đường chơi nào ghi đĩa sau khi nhận thưởng rồi săn lại cùng ngày.
- **CHƯA KIỂM, cần người:** chơi tay các mục tiêu, màn khoá bản lưu, điện thoại thật, bản web, FPS, đóng tab giữa ngày; ngày 46–55 có thấy kẹt không. Xem [B432_TEST_PLAN](B432_TEST_PLAN.md).

### 16.11 Giới hạn còn lại

- **Tiêu chí bot "không quá năm lần thua liền tại một đêm" chưa đạt ở 1/12 lượt** (16.6). Không có thay đổi kinh tế nào được phép trong đợt này nên để cho B4.5.
- Bản v3 thiếu `hero`, `seen` hoặc `stats` vẫn coi là lành và lấy mặc định. Chỉ còn file `.tmp` lành, mất cả file chính lẫn `.bak`, thì coi như máy mới. Hai việc này QA tìm thêm, ngoài phạm vi hai blocker, **chưa sửa**.
- Đổi công tắc giữa ngày có thể sinh mục tiêu mới và trả thêm 8 Vỏ Sò cho mục tiêu mới đó. Chỉ xảy ra khi đổi cấu hình.
- Lỗi có từ trước, chưa sửa, đã đưa vào B4.4 gói G1: `_hammer` khi vào đêm trùm giữa lúc gõ búa; icon `gold` không tồn tại trong thông báo nhặt trang bị.

### 16.12 Cần chủ dự án quyết

1. **Vòng xoáy thua:** duyệt hướng giảm gánh nặng sửa chữa hay giữ nguyên? Áp từ ngày 1 hay chỉ sau ngày 45? Đợt này đã thấy xoáy từ ngày 34 và một lượt kẹt ở trùm vùng 4. (B4.5 D1)
2. **Duyệt bù** mười quyết định đã có trong code (B4.5 D7).
3. **Bật bốn công tắc khi nào** và có cho dựng bản thử nội bộ để chơi tay không (B4.4 D1, D2).
