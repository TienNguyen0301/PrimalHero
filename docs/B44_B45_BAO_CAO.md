# B4.4 hoàn thiện sản phẩm + B4.5 chuẩn bị cân bằng: báo cáo nghiệm thu

30/12/2026, trên baseline `1c2bdc0`. Nhãn: **FACT** đã đo hoặc đã chạy · **ESTIMATE** suy ra, chưa đo · **CHƯA KIỂM** cần người chơi hoặc thiết bị thật.

Không push, không merge `main`, không triển khai web, không dựng bản Alpha. `schema_version` vẫn 3. Bốn công tắc `trail`, `vein`, `alpha`, `chest` trong `game/data/poi.json` vẫn `false`. Không số cân bằng, combat hay lịch đêm nào đổi trong source.

## 1. Commit

| Commit | Nội dung |
|---|---|
| `cd39f87` | Tài liệu: duyệt bù 10 MD, sửa phụ thuộc G7, danh sách âm thanh thiếu |
| `267a677` | Bản thử nội bộ, kiểm gói xuất, script FPS, kịch bản chơi tay, checklist thiết bị |
| `e04a477` | Trang tải web không văng lỗi sau khi game đã gỡ nó |
| `1f49572` | Phục hồi file `.tmp` lành thay vì chơi mới |
| `2fdfe7f` | Buông búa khi dựng lại lưng; icon Vỏ Sò; lambda giữ đá đã xoá |
| `eddd90c` | Chữ và nút tràn ở màn nhỏ; thứ tự nút phục hồi |
| `96524d4` | Finding của reviewer: `.tmp` của bản mới hơn không khoá khi `.bak` lành; vùng chạm nút |
| `552aef5` | Finding của reviewer: gói web cũ, chưa commit hoặc không rõ nguồn bị từ chối |
| `19c0120` | Test: đọc bao ngay khi bao đổi; thêm ca nhặt đồ đúng lúc lên lưng |
| `6892036` | Test: dọn quái tự sinh để `test_b32` chạy nguyên bộ chỉ đo đúng mục tiêu |

Source game chốt ở `96524d4`. Các commit sau chỉ đổi test, công cụ, tài liệu.

## 2. Lỗi đã sửa, đỏ trước xanh sau (FACT)

| Lỗi | Trước | Nay |
|---|---|---|
| Chỉ còn `.tmp` lành: game coi là máy mới rồi ghi đè | 41/58 kiểm hỏng | 72/72 (thêm 14 kiểm). Kiểm hợp lệ và version, cất bản gốc trước, không thay main hay `.bak` lành |
| Đang gõ búa mà vào đêm trùm | lỗi script | sạch |
| Icon `gold` không tồn tại (3 chỗ) | không nạp được | dùng icon có sẵn |
| `Lambda capture … freed` | tái hiện được: hiệu ứng đá trên mai giữ tham chiếu tới đá đã xoá | giữ mã đối tượng. Bot seed 11 đêm 31–38 không còn dòng này |
| Chữ, nút tràn ở 360×640 và 540×960 (5 lỗi) | `test_b44_ui` đỏ | xanh ở 6 cỡ màn |
| Trang tải web văng `TypeError` | 2/4 ca hỏng | 4/4 |

`test_b44_loi`: 11 kiểm, 0 hỏng.

**`hero`, `seen`, `stats`:** đã đánh giá, không sửa. Thiếu các khoá này chỉ mất số thống kê và dấu đã xem hướng dẫn, không mất tiến trình.

## 3. Kiểm toàn bộ trên source cuối (FACT)

| Kiểm | Kết quả |
|---|---|
| Regression | **119 phần, 7.038 kiểm, 0 hỏng, 0 `SCRIPT ERROR`** (gộp hai lượt, xem dưới) |
| 9 ca migration, 16 tổ hợp công tắc | nằm trong regression, 0 hỏng |
| Quay lui `.1` và `.3` | 0 hỏng: bản mẫu 17 + 225 + 225, bản chơi thật 38 + 3 + 3, thưởng, và bản phục hồi từ `.tmp` |
| Node sáu cự thú | đỉnh 582, dưới 700 |

**Cách gộp regression.** Lượt chính ở `552aef5` có hai phần đỏ:
- `gb_thu_mammoth`: gỗ tăng 26, test chờ 25. Test nhìn bao mỗi khung một lần nên sót khúc gỗ nhặt đúng lúc lên lưng. Ca mới trong `test_b44_loi` nhặt gỗ đúng lúc đó: kho tăng bằng bao, không mất, không nhân đôi. Lỗi ở test, không ở game.
- `b44_loi`: file test đang được sửa dở lúc nó chạy.

Sau khi sửa test (`19c0120`), 18 phần dùng hai file này chạy lại đều đạt (708 kiểm). 101 phần còn lại lấy từ lượt chính (6.330 kiểm). Source game giống nhau ở cả hai lượt. Sau đó `test_b32` đổi (`6892036`): chạy nguyên bộ 137/137, chạy từng phần đều đạt.

## 4. Giao diện

Sửa 5 lỗi rõ ràng (mục 2). Những việc cần người chơi hoặc thiết bị quyết, **chưa sửa**:
- Nút thấp hơn 36 dp: tay nắm cột nút 19, đồng hồ và ô tiền 21–23, "Mặc tốt nhất" 27, tab cự thú 28, tab nhân vật 33, tab cửa hàng 35.
- Màu hai nút ở màn phục hồi; bóng thú ở thẻ Dấu chân hơi tối; dòng "Hợp với X" lặp.
- **Tai thỏ iOS Safari: CHƯA KIỂM.** `UiKit.safe` trả 0 trên web, trong khi trang dùng `viewport-fit=cover`, nên có thể bị che.

## 5. Bản thử nội bộ (FACT)

Dựng từ `19c0120` trong cây riêng, bật bốn công tắc chỉ ở bản chép, thư mục lưu `primal-hero-thu`, chỉ nghe `127.0.0.1:8796`, có chữ "BẢN THỬ NỘI BỘ". Không phải bản gửi leader.

- Kiểm gói 48/48: không có test, bản lưu mẫu của test, công cụ đo; máy sạch vào ngày 1, ví 0. Gói phát hành (công tắc tắt) cũng 48/48, và công cụ từ chối đúng gói cũ, gói từ cây chưa commit, gói không rõ nguồn.
- Đã mở trong trình duyệt tích hợp của máy dựng: máy mới vào ngày 1; chỉ còn `.tmp` vào lại ngày 34, bản gốc được cất; bản hỏng hiện màn phục hồi và không tự ghi.
- **Giới hạn:** sau khi nạp mẫu bằng `?nap=…`, console có thể hiện `Failed to save IDB file system`. Bộ nạp ghi file ở khung này, game đổi tên ở khung sau, trúng lúc trình duyệt đang đồng bộ. Một lượt phải chờ lâu bản lưu mới xuống đĩa, nên đừng đóng tab trong phút đầu sau khi nạp mẫu. Lượt đặt sẵn `.tmp` rồi mở game, không qua bộ nạp, không có lỗi này và ghi xong trong khoảng 2 giây.

Cách chạy: [kịch bản chơi tay](B44_KICH_BAN_CHOI_TAY.md). Thiết bị: [checklist](B44_CHECKLIST_THIET_BI.md), mọi ô đang CHƯA KIỂM.

## 6. FPS

**Máy thật (Android, iPhone, web): CHƯA KIỂM.** Số dưới là máy bàn cũ (i5-7500, GPU tích hợp HD 630, cửa sổ 540×960), không thay được thiết bị thật.

| Đêm | FPS trung bình | 1% thấp | Khung chậm nhất |
|---|---|---|---|
| 30 | 67 | 25 | 56 ms |
| 37 | 47 | 18 | 83 ms |
| 39 | 53 | 22 | 62 ms |
| 44 | 44 | 14 | 159 ms |

Lần đo này máy vẫn còn một việc khác chạy cùng. Hai lần đo trước, lúc máy bận hơn, chỉ được 16–32 FPS, nên số phụ thuộc nhiều vào tải máy. Số thô: [fps](do_can_bang/b45/fps/). Các khung giật ở đêm 37 và 44 là chỗ cần nhìn kỹ khi đo điện thoại.

## 7. Reviewer độc lập (một lượt, chỉ đọc)

Không có P0, P1. Hai P2 và sáu P3, đã xử lý cả tám trong `96524d4` và `552aef5`: `.tmp` của bản mới hơn làm khoá nhầm khi `.bak` lành, vùng chạm nút còn sót khi ẩn, thiếu ca tắt máy giữa chừng, test UI bỏ qua chế độ lạ, gói web cũ lọt kiểm. Kết luận "chấp nhận có điều kiện"; reviewer **chưa đọc lại** sau khi sửa vì đợt này chỉ một lượt. Lead tự kiểm bằng test đỏ trước, xanh sau.

## 8. Bot bốn kiểu × ba seed trên source cuối (FACT)

Ngày 1–55, công tắc bật trong bộ nhớ, không quảng cáo, không cửa hàng. **11/12 lượt tới ngày 55. Cổng B4.5 (12/12, không quá 5 lần thua tại một đêm) CHƯA ĐẠT.** 0 `SCRIPT ERROR`, 0 dòng `Lambda`, không về trễ, không gục, không lượt nào phải chạy lại.

| Kiểu | Tới ngày 55 | Ngày có thua 1–45 | Ngày có thua 46–55 | Thua liền nhiều nhất tại một đêm |
|---|---|---|---|---|
| A thám hiểm | 3/3 | 5/135 | 8/30 | 1 |
| B thợ săn | 3/3 | 8/135 | 12/30 | 1 |
| C xây dựng | **2/3** | 7/115 | 4/20 | **6** |
| D thuần thú | 3/3 | 2/135 | 1/30 | 1 |

**Lượt hỏng: C seed 23, thua 6 lần liền ở trùm ngày 25.** Ba ca kẹt đã thấy đều là kiểu C ít nâng Kho:

| Ca | Kẹt ở | Kho | Lực | Còn dư |
|---|---|---|---|---|
| C seed 11, đợt trước (`f48829b`) | trùm ngày 40 | cấp 1 | | 4.292 Vỏ Sò |
| C seed 37, lượt dựng bản lưu của phép đo mục 10 (`1c2bdc0`) | trùm ngày 25 | cấp 0, bao 30; 0 gỗ, 0 đá khi vào trùm | 2.132 | 1.145 Vỏ Sò |
| C seed 23, đợt này | trùm ngày 25 | cấp 0; cuối ngày nào từ 16 tới 25 cũng 0 gỗ, 0 đá | 2.070 | 907 Vỏ Sò |

- **C seed 23 không chỉ là gánh nặng sửa chữa.** Bốn trong sáu lần thua xảy ra khi làng đã sửa xong hết. Lều vẫn cấp 2–4 và lực thấp vì bao 30 không đủ vật liệu để nâng cấp. Giảm giá sửa một mình có thể không cứu được ca này.
- C seed 11 lần này qua được: bot không tất định, đây là điểm khó có may rủi, không phải ngõ cụt chắc chắn.
- Kiểu C chọn lối mạch 90 lần, chỉ xong 62, vì mạch đòi 80–160 món mà bao chỉ 30.
- **ESTIMATE:** người chơi có thể nâng Kho sớm hơn bot. Chưa có người chơi nào kiểm.

Số thô: [bot_b44/](do_can_bang/b45/bot_b44/).

## 9. Đo combat và nội dung (FACT, chỉ đo)

Bot, headless, trên bản chép riêng. Chi tiết và số thô: [B45_CHIEN_DAU](B45_CHIEN_DAU.md). Tiêu chí chốt trước khi chạy; một số ô bị cắt còn 3–4 lượt vì máy quá tải.

| Việc | Kết quả | Đề xuất, chưa áp |
|---|---|---|
| Các đêm sau B3.2 | Đêm 12, 24, 39 không đổi rõ. Trùm 13 chậm hơn (16 → 20 giây), trùm 40 đứng yên nhanh hơn (31 → 24). Số cũ đo trước cả B2, B4 nên không quy được cho B3.2 | Không sửa trước Alpha |
| MD-27 đêm có tên | **Không đạt.** Đêm 21 ngược dự đoán (rào hơn chòi 8,8 điểm lều); đêm 23 đúng (rào hơn 15,2; 5/5 seed) | Chuyển B4.6 |
| Tụt sức khi tiến hoá | Sân đo, vây 50 con: Ná −40%, Cung −33% (50→51); Ống thổi −30%, Lao −24% (70→71). Một mục tiêu và trùm vẫn tăng. Đêm thật: không thấy khác vượt nhiễu, 4 lượt mỗi ô | Xem mục 12 |
| Đầu đàn lớn | Hero chuẩn né: 0,9–6,7 giây. Hệ số ×2: 8–14 giây ở vùng 2–4; vùng 1 và sau ngày 45 vẫn 1–3 giây. Không hệ số nào làm hero gục | `goal.A.hp` 2,0 |
| Ba Sừng 9% | Hơn con đứng nhì từ 10 điểm lều chỉ ở 1/4 ô | Giữ 9% |

Rồng Sấm bị ép vào đêm 34 và 39 thì hero chuẩn thua 6/6. Rồng thật ra chỉ mở ở vùng 5 nên **chưa kết luận là yếu**; cần đo ở vùng 5.

## 10. Phương án giảm gánh nặng sửa chữa (FACT, chỉ đo)

**Chưa phương án nào đạt. Không áp số nào vào source, không nới cửa.** Tiêu chí chốt trước khi đo: [TIEU_CHI_B45](do_can_bang/b45/TIEU_CHI_B45.md). Chi tiết: [B45_KINH_TE](B45_KINH_TE.md).

| Phương án | Endgame: đêm thắng | 1. Giảm thua ≥10 điểm, p < 0,01 | 2. Chuỗi thua ≤3 ở ≥90% lượt | 3. Không quá 5 lần thua một đêm | 4. Thua vẫn có giá | Lượt kẹt, mọi đoạn (thăm dò) |
|---|---|---|---|---|---|---|
| P0 hiện tại | 80% | – | 81% | không | có | 5/41 |
| **P1b** hệ số sửa 0,25 → 0,10 | 81% | **không** (+1,4; p 0,46) | đạt 100% | **đạt** | đạt | **0/41** |
| P2nửa: thua chỉ hỏng một nửa | 89% | **không** (+9,3; p 0,11) | đạt 100% | không (ca C11) | đạt | 3/41 |
| P4b: dân sửa hai nhà mỗi sáng | 90% | **không** (+10,0; p 0,08) | đạt 90% | không | đạt | 7/37 |
| P3: trần giá sửa 150/110 | 83% | **không** (+2,9; p 0,37) | không 86% | không | đạt | 2/41 |
| P5: giữ vật liệu đã góp | 76% | **không** (−3,6; p 0,71) | không 71% | không | đạt | 5/37 |

- Endgame: 14 lượt mỗi phương án, ngày 46–55. Vùng 4: 7 lượt. Seed mới 31, 37. Cửa 5 (đầu game) chưa đo vì không phương án nào qua bốn cửa đầu.
- **Cỡ mẫu nhỏ (ESTIMATE):** muốn p < 0,01 thì phải chênh khoảng 16 điểm. "Không đạt" không có nghĩa là vô dụng.
- **Vòng xoáy nhẹ hơn đợt trước:** hiện tại thắng 80% ở Endgame, đợt trước 66%. Seed và bản lưu khác nhau.
- **Kho và bàn chế tạo quan trọng không kém giá sửa.** Vẫn luật hiện tại, chỉ đổi thói quen bot sang sửa bàn trước và nâng Kho lên cấp 3: 0/29 lượt kẹt, ca C seed 37 từ sáng ngày 21 thắng 88% thay vì 53%. Ở Endgame thì không khác.
- Giữ vật liệu đã góp (P5) không thấy lợi ở Endgame, vùng 4 và ca C seed 11.
- Kho thấp, làng hỏng hết ở ngày 46: không kẹt cứng, vì sửa bàn chỉ 28 gỗ và phần góp được cộng dồn. Nhưng bot kiểu B vẫn có lượt thua cả 10 đêm.

**Lệch so với tiêu chí:** 7 bản lưu thay vì 8 (C seed 37 kẹt thật ở trùm ngày 25, không thay seed); nhóm C seed 37 thêm sau khi đã thấy số nên chỉ là thăm dò. 4 lượt bị treo do **lỗi bot** (mẹo lách đẩy vào góc nhà). Game vẫn nhận cần, và từ đúng chỗ đó đi theo mũi tên tới được ô sửa. Đã sửa bot, chạy lại cả 4; log gốc còn giữ.

## 11. Finding còn lại

| Mức | Việc | Ở đâu |
|---|---|---|
| Cổng B4.5 | Bot 11/12, một lượt thua quá 5 lần ở trùm ngày 25 | mục 8 |
| Cổng B4.4 | Kiểm tay G2, FPS máy thật G5 | mục 4, 6 |
| P3 | iOS Safari có thể bị tai thỏ che; nhiều nút thấp hơn 36 dp | mục 4 |
| P3 | Bản thử web: đóng tab trong phút đầu sau khi nạp mẫu có thể mất bản lưu mẫu | mục 5 |
| Cân bằng | Tụt sức khi tiến hoá, đầu đàn lớn chết nhanh, MD-27 không đạt | mục 9 |
| Công cụ | Bot đo có thể đứng yên ở góc nhà (4/64 lượt của một ca). Bản sửa mới ở nhánh đo, chưa đưa vào `bot_b4.gd` của source | mục 10 |
| Nội dung | Thiếu file âm thanh | [danh sách](AM_THANH_CON_THIEU.md) |

## 12. Quyết định cần chủ dự án

> Bảng này là của ngày 30/12/2026. Bảng khuyến nghị hiện hành: [báo cáo cuối B4.5](B45_BAO_CAO_CUOI.md) mục 7.

| # | Câu hỏi | Khuyến nghị |
|---|---|---|
| 1 | Giảm gánh nặng sửa chữa | Chưa chọn phương án. Cho đo xác nhận **P1b kèm nhắc nâng Kho, sửa bàn trước** trên seed mới, tiêu chí là số lượt kẹt; P1b chỉ đổi một số |
| 2 | MD-27 đêm có tên | Chuyển B4.6 |
| 3 | Ống thổi, Lao bậc 8: bán kính 2,2 và 2,35 | Chưa duyệt vội: hết tụt sức nhưng đánh đông mạnh hơn hiện tại khoảng 40–65%, chưa đo đêm thật |
| 4 | Ná, Cung bậc 6–7 | Để B5: bản vá làm ngọc nảy ít đi |
| 5 | Đầu đàn lớn `goal.A.hp` | 2,0 |
| 6 | MD-35 Ba Sừng | Giữ 9% |
| 7 | Máy đo FPS, nền tảng Alpha | Chọn một máy Android **tầm thấp** (bắt buộc: tiêu chí ≥30 FPS, MD-23) và một iPhone; máy tầm trung là đo thêm, không thay được. Ứng viên tầm thấp: Redmi Note 8 (chưa xác nhận, [checklist](B44_CHECKLIST_THIET_BI.md)) |
| 8 | Bật bốn công tắc trong source chính | Chỉ sau khi G2 và G5 đạt |

**Chờ người chơi và thiết bị:** chơi tay ngày 1–13, 34–40, 45–55 theo [kịch bản](B44_KICH_BAN_CHOI_TAY.md); FPS Android, web, iOS Safari theo [checklist](B44_CHECKLIST_THIET_BI.md). Tất cả đang **CHƯA KIỂM**.
