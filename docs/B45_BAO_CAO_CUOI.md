# B4.5: cân bằng cuối và mức sẵn sàng Alpha (31/12/2026)

Baseline `b09c4a0`, source cuối `d6993f8`. Bốn công tắc vẫn `false`, `schema_version` vẫn 3, không số cân bằng nào đổi. Chưa push.
**FACT** = đo hoặc đọc được. **ESTIMATE** = suy ra. Mọi số cân bằng là của bot, không phải người chơi.

## 1. Kết luận

- **Chưa phương án nào đạt.** Không nhóm nào qua đủ năm cửa, cổng bot 12/12 vẫn **CHƯA ĐẠT**. Tiêu chí không bị nới, không áp số nào.
- **Từ bản lưu giữa trận** (đợt chính): hệ số sửa 0,10 (P1b) không giảm kẹt, 2/64 lượt ở cả hai luật. Nâng Kho và sửa bàn trước thì giảm 4/64 → 0/64, nhưng chưa đủ ngưỡng đã chốt (p = 0,027, cần < 0,025).
- **Chơi từ ngày 1** (thăm dò) thì khác: nâng Kho trước chỉ tới ngày 55 ở **9/12** chuỗi, cả ba chuỗi kiểu xây dựng kẹt ở trùm ngày 40. Nó dời chỗ kẹt chứ không chữa.
- **Dấu hiệu rõ nhất là cấp bàn chế tạo:** ở kiểu C, bốn chuỗi sống đều có bàn cấp 5 sáng ngày 28; sáu chuỗi kẹt đều còn cấp 1–2 và thua 9/9 đêm ngày 31–39, kể cả đêm vào với làng lành nguyên. Đây là tương quan, chưa phải nhân quả.
- P1b không chữa được: kiểu C kẹt 3/6 chuỗi so với 5/6 ở luật hiện tại, mẫu quá nhỏ.
- Game nay nhắc nâng Kho và sửa bàn đúng lúc (mục 3), không đổi luật nào. **Chưa có bằng chứng gợi ý này làm giảm kẹt.**
- **Chưa dựng được Alpha:** còn thiếu cổng cân bằng, chơi tay, FPS máy tầm thấp, và quyết định bật công tắc.

## 2. Đo xác nhận: luật hay chiến lược

[Tiêu chí chốt trước](do_can_bang/b45/xac_nhan/TIEU_CHI_XAC_NHAN.md) · [báo cáo đầy đủ](do_can_bang/b45/xac_nhan/XAC_NHAN_B45.md) · [từng lượt](do_can_bang/b45/xac_nhan/runs.csv). 240 lượt, 0 treo, 0 lỗi script. Seed mới 43, 47, 53, bốn kiểu bot.

| | P0, bot hiện tại | P0, nâng Kho và sửa bàn trước | P1b, bot hiện tại | P1b, nâng Kho và sửa bàn trước |
|---|---|---|---|---|
| Kẹt, seed mới | 2/42 | **0/42** | 2/32 | **0/42** |
| Kẹt, C seed 23 (trùm ngày 25) | 6/6 | **0/6** | 6/6 | **0/6** |
| Kẹt, C seed 11 (trùm ngày 40) | 1/6 | 1/6 | 0/6 | 2/6 |
| Thắng vùng 3 | 86% | 91% | 88% | 91% |
| Thắng vùng 4 | 86% | 87% | 91% | 90% |
| Thắng Endgame | 75% | 73% | 72% | 75% |
| Tiền sửa sau đêm thua (ngày thu nhập) | 2,37 | 2,34 | 0,96 | 0,93 |

| Tác dụng lên tỷ lệ kẹt (seed mới, đợt 2, 128 lượt) | Giảm | Khoảng tin cậy 95% | p |
|---|---|---|---|
| Luật P1b | 0 điểm | 0 đến 0 | 0,75 |
| Chiến lược | 6,25 điểm | 0 đến 19,2 | 0,027 |

| Cửa | P0 + chiến lược | P1b | P1b + chiến lược |
|---|---|---|---|
| 1. Endgame giảm thua ≥10 điểm | không (−1,5) | không (−3,0) | không (0,0) |
| 2. Chuỗi thua ≤3 ở ≥90% lượt | không, 83% | không, 85% | không, 83% |
| 3. Không lượt nào thua quá 5 lần một đêm | không, 1/54 | không, 8/44 | không, 2/54 |
| 4. Thua vẫn có giá | đạt | đạt | đạt |
| 5. Đầu game không dễ đi | chưa đo | chưa đo | chưa đo |

P1b với bot hiện tại bị loại sau đợt 2 theo quy tắc đã chốt.

**Vì sao kẹt:** cả 18 lượt kẹt ở trùm ngày 25 đều là kiểu C chưa xây Kho, hết gỗ đá, bàn cấp 2 (FACT). Lực chiến của lượt kẹt không thấp hơn lượt qua được, nên cơ chế chính xác chưa rõ. C seed 11 là ca khác: 3 trong 4 lượt kẹt đã có Kho cấp 3–5, nên Kho không chữa được. Hai trong bốn lượt đó làng lành nguyên suốt nhiều đêm trước trùm, nên đây có thể là trùm khó thật.

**Giới hạn:** ở seed mới, kẹt chỉ đến từ hai chuỗi (C seed 43, 47). Hai chuỗi này không tới được ngày 31, nên vùng 4 và Endgame chỉ còn 10 bản lưu và nhẹ hơn thực tế. Hai thói quen đi chung, chưa tách được Kho với bàn.

### Thăm dò: chơi từ ngày 1

Tôi thêm ngoài thiết kế đã chốt, ghi trước khi chạy, không dùng để tuyên bố đạt cửa. [Chi tiết](do_can_bang/b45/tham_do/THAM_DO.md).

| Số chuỗi kẹt | P0, bot hiện tại | P0, nâng Kho và sửa bàn trước | P1b, bot hiện tại | P1b, nâng Kho và sửa bàn trước |
|---|---|---|---|---|
| Kiểu A, B, D | 0/9 (tới ngày 45) | 0/9 (tới ngày 55) | không đo | không đo |
| Kiểu C (xây dựng) | 2/3 | 3/3 | 1/3 | 2/3 |

## 3. Gợi ý theo ngữ cảnh (source mới)

| | Nâng Kho | Sửa bàn chế tạo |
|---|---|---|
| Khi nào | hôm qua hoặc hôm nay bao đầy phải bỏ lại đồ; hoặc tiền sửa cả làng vượt một chuyến; hoặc quá nửa việc nâng kế tiếp vượt một chuyến | bàn hỏng làm mất từ 10% lực chiến |
| Ai nói | Trưởng làng: "Mỗi chuyến chẳng mang được mấy mà việc làng thì nhiều. Dựng Kho to hơn, đỡ phải đi lại." | Róc: "Bàn chế tạo hỏng, vũ khí của mình yếu đi nhiều. Sửa được bàn thì đánh khoẻ lại." |

- Từ ngày 4, mỗi sáng nhiều nhất một câu, bàn trước Kho. Hai câu cách nhau ít nhất 2 ngày, cùng loại cách 3 ngày, **tối đa 2 lần** cho tới khi tình trạng đổi. Nhường thoại truyện và bài học lần đầu.
- Vẫn hiện ở chỗ dễ kẹt: sáng "chưa có Đá Tim", sáng về lại đêm đầu của ba đêm vây, và sau khi thua trùm rồi bấm "Chuẩn bị thêm".
- Soi trên bản lưu bot thật: 2–4 lần trong cả chiến dịch; trúng cả hai chuỗi từng kẹt (C seed 23 và 37, Kho còn cấp 0).
- MD-18: chỉ thoại và mũi tên, không dải chữ. MD-34: không khoá gì, không đổi thứ tự xây. **Tự thêm ngoài MD-34:** riêng ngày vừa nhắc sửa bàn, mũi tên chỉ bàn trước nhà hỏng khác nếu đủ đồ.
- Ngưỡng 10%, mốc ngày 4, nhịp nhắc là **tự đề xuất**, chờ người chơi thật ([kịch bản đoạn 5](B44_KICH_BAN_CHOI_TAY.md)).

## 4. Chiến đấu

- **Đầu đàn máu ×2:** 120 lượt một-ngày, [đủ bốn cửa](do_can_bang/b45/dau_dan/DAU_DAN_X2.md). Hạ 6,4 → 13,2 giây (vùng 2–4), hero gục 0/40 ở cả hai, còn ít nhất 66% giờ săn, đồ mang về −1 đến −2%. Đêm thắng 36/40 → 34/40, **đúng mép cửa** (−5 điểm). Chưa áp.
- **Đã chốt theo chủ dự án:** MD-27 không đạt, chuyển B4.6. Ba Sừng giữ 9%. Cân bằng tiến hoá vũ khí hoãn B5.

## 5. Kiểm thử

| Kiểm | Kết quả |
|---|---|
| Regression source cuối | **121 phần, 7.143 kiểm, 0 hỏng, 0 `SCRIPT ERROR`** |
| Trong đó: 9 ca migration, 16 tổ hợp công tắc, node | 0 hỏng, đỉnh dưới 700 |
| Quay lui `.1` và `.3` | 0 hỏng |
| Gợi ý mới (`test_b45_goi_y`) | đỏ trước (35/70 hỏng), nay 98/98 |
| Gói công tắc tắt, máy sạch | 49/49; vào ngày 1, ví trống |
| Bản thử nội bộ `d6993f8` | 49/49; mở trong trình duyệt, gợi ý Kho hiện đúng, không lỗi console |

**Tám finding cũ:** bảy đã đóng; một còn hở (script chưa `git add` vẫn lọt vào gói mà báo sạch), đã vá. **Reviewer độc lập** (một lượt, đọc source gợi ý, tám finding cũ và bản vá): không P0, P1; hai P2, năm P3, **đã sửa cả bảy** trong `d6993f8`; reviewer chưa đọc lại sau khi sửa.

| Finding mới | Sửa |
|---|---|
| P2: nâng Kho xong sáng sau vẫn bị giục | nâng Kho là xoá dấu bao đầy |
| P2: `ph_test.sh` nhận tên test lạ mà báo đạt | tên lạ thoát lỗi |
| P3: cờ gợi ý hỏng kiểu gây lỗi script | coi như chưa nhắc, tự ghi lại đúng |
| P3: ba đêm vây không bao giờ được nhắc | câu lặp lại không chặn gợi ý |
| P3: "quá nửa" tính cả đúng một nửa | tính lại |
| P3: kiểm một file `.pck` lẻ luôn đỏ; tên file có dấu lọt bộ lọc | đã vá cả hai |

## 6. Sẵn sàng Alpha

[Bảng đầy đủ](ALPHA_READINESS.md). **Chưa dựng được Alpha.**

| Chặn | Chờ ai |
|---|---|
| Chơi tay ngày 1–13, 34–40, 45–55 và một lượt trọn 45 ngày | người chơi |
| FPS ≥30 ở đêm 30, 37, 39, 44 trên máy **tầm thấp**, và lượt 30 phút | thiết bị, cho phép đo |
| iPhone Safari (tai thỏ, tiếng, FPS) | thiết bị, cho phép mở cổng LAN |
| Bật bốn công tắc | chủ dự án, sau hai cổng trên |
| Cổng bot 12/12 | quyết định 1–3 ở mục 7 |

**Thiết bị:** Xiaomi Redmi Note 8 (Snapdragon 665, RAM 3,7 GB, Android 11, 1080×2340, 60 Hz, Chrome 159) đang cắm vào máy, mới đọc cấu hình, **chưa đo**. Máy bàn (i5-7500, HD 630) và máy tầm trung không thay được tiêu chí này.

## 7. Bảng khuyến nghị cuối, chờ duyệt

| # | Quyết định | Khuyến nghị | Căn cứ |
|---|---|---|---|
| 1 | Hệ số sửa 0,25 hay 0,10 | **Giữ 0,25** | Từ giữa trận không giảm kẹt; từ ngày 1 vẫn có chuỗi sập dù tiền sửa đã rẻ |
| 2 | Bước đo tiếp để qua cổng 12/12 | **Duyệt một đợt đo mới, chơi từ ngày 1**: bot nâng bàn chế tạo trước vùng 4, so với bot hiện tại, seed mới, tiêu chí chốt trước | Cấp bàn tách hẳn chuỗi sống với chuỗi kẹt. Không đổi luật hay số nào |
| 3 | Thêm gợi ý **nâng** bàn chế tạo | Chờ kết quả bước 2; hiện game chỉ nhắc **sửa** bàn | Nếu bước 2 đúng thì đây là cách chữa không đụng cân bằng |
| 4 | Gợi ý nâng Kho | Giữ để chơi tay; cân nhắc không nhắc khi rào hỏng hoặc chưa dựng | Dồn Kho trước từ ngày 1 không tránh được kẹt |
| 5 | Đầu đàn `goal.A.hp` | **Duyệt 2,0** | Đủ bốn cửa; cửa đêm thắng sát mép |
| 6 | Endgame: 1/5 số lượt thua liền hơn 3 đêm | Để B5 | Không nhóm nào cải thiện được |
| 7 | Máy tầm thấp | Xác nhận Redmi Note 8 | Đúng vai theo Master 11.6 |
| 8 | Bản lưu Alpha | Dùng địa chỉ riêng cho Alpha | Máy leader từng mở bản công khai cùng địa chỉ sẽ nạp bản lưu cũ |

## 8. Commit

| Commit | Nội dung |
|---|---|
| `79dfe31` | docs(b45): device checklist per real phone, adb measuring script, playtest steps for new hints |
| `0926ee1` | test(b45): retry breaking the B4.4 reviewer fixes, red test for untracked scripts in web builds |
| `162dfa1` | test(b45): red test, package check accepts a web build missing a pck |
| `dcd1819` | fix(b45): package check catches untracked scripts and missing packs |
| `87ded01` | feat(b45): contextual morning hints for warehouse capacity and broken workbench |
| `ef407e9` | fix(b45): show the hints when stuck at a boss, space them out |
| `d6993f8` | fix(b45): stop the warehouse hint after upgrading, survive damaged hint flags, unknown test names fail |
| `8f80dc7` | docs(b45): confirmation runs P0/P1b against play strategy, 240 runs on new seeds |
| `aa49ee9` | docs(b45): large pack leader hp x2 measurement |
| `02ee199` | docs(b45): master design decisions MD-27, MD-35, playtest steps for the hints |
| `f88840e` | docs(b45): exploratory campaigns from day 1, builder stuck with a low workbench |
| (commit cuối) | báo cáo này, mức sẵn sàng Alpha, bàn giao |
