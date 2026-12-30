# B4.5 — Chiến đấu và nội dung: số đo của Agent E (30/12/2026)

Bản chép riêng, mã game `1c2bdc0` (combat, lịch đêm, dữ liệu giống hệt source B4.4 cuối). Không ghép gì vào source chính. Headless, bot, bản lưu dựng bằng công thức: **chưa phải số của người chơi thật, chưa kiểm trên thiết bị**.

## Bảng một trang

| Việc | FACT chính | Đủ dữ liệu? | Đề xuất | Rủi ro nếu không làm |
|---|---|---|---|---|
| 1. Đêm sau B3.2 | Đêm thường 12/24/39 giống số B4. Lệch rõ: trùm 13 chậm hơn (16→20 giây), trùm 40 đứng yên nhanh hơn (31→24). Thua: 25 yếu 1/3, 12 đứng yên 2/3. Lửa công trình yếu đi không thấy khác | Đủ để nói "không đêm thường nào đổi rõ"; không đủ để quy 2 đêm lệch cho B3.2 | Không sửa trước Alpha | Đêm 12 vẫn bấp bênh (lều 16–63) |
| 2. MD-27 đêm có tên | Đêm 21 **ngược chiều** (rào 64,6; chòi 55,8). Đêm 23 đúng chiều (+15,2; 5/5) | Đủ: **KHÔNG ĐẠT** | **Chuyển B4.6**, không thử vòng hai | Không, nếu không làm icon báo đêm |
| 3. Tụt sức tiến hoá | Sân đo, vây 50, bàn 5: Ná 50→51 −40%, Cung −33%, Ống thổi 70→71 −30%, Lao −24%. Đêm thật: **không thấy khác rõ** | Đủ cho sân đo; đêm thật chỉ 4 lượt/ô | Ống thổi, Lao: vá hẹp bán kính bậc 8 (**đạt**). Ná, Cung: không phương án nào đạt hết, để B5 | Người chơi ít thấy khi giữ làng; có thể thấy lúc đánh đông ban ngày (chưa đo) |
| 4. Đầu đàn lớn | Hệ số 1: hạ 0,8–12 giây. Không ai gục ở bất kỳ hệ số nào, mất tối đa 25% máu | Đủ về thời gian hạ; chưa đo kèm quái đi cùng, chưa đo người thật | **2,0** (cần duyệt; chưa áp) | Đầu đàn chết nhanh hơn quái thường dọn xong |
| 5. Ba Sừng 9% | Chỉ hơn con nhì ≥10 điểm ở 1/4 ô. Tê Tê, Ma Mút thường bằng hoặc hơn | Đủ cho ngày 34, 39; dao động lều ở build yếu rất lớn | **Giữ 9%** (MD-35 đóng) | Không |

## 0. Cách đo

- Tiêu chí và số lần lặp chốt trước: `do_can_bang/b45/chien_dau/TIEU_CHI.md`. Vì máy quá tải đã cắt số lượt (ghi trong đó, lúc mới có 4 dòng): chuẩn-chơi 6 lượt, phần còn lại 3–4 lượt. MD-27 giữ 5 seed.
- Số trong bảng là trung vị (thấp nhất–cao nhất). Bảng đầy đủ: `do_can_bang/b45/chien_dau/bang_1.md` (đêm), `bang_2.md` (MD-27), `bang_3s.md` (sân), `bang_3d.md` (đêm vũ khí), `bang_4.md` (đầu đàn), `bang_5.md` (cự thú). Số thô: `viec*.jsonl`.
- Bộ đo: `do_e.gd` (bọc `do_dem`), `do_alpha.gd`, `chay.py`, `jobs.py`. Sửa mã trong `g_cb` chỉ để đo, mặc định tắt: ép cự thú, % sườn nóng, lửa kiểu cũ, đếm máu do cự thú (`do_dac_g_cb.patch`).
- Lỗi của bộ đo đã gặp: 16 lượt Ống thổi hỏng vì đổi vũ khí mà không dựng lại món trên tay; đã sửa và chạy lại đủ (`viec3_dem.loi_lan1.txt`).

## 1. Đêm sau B3.2

Hạ trùm (giây), số tài liệu (sau B1, mục 11.3) → nay:

| Trùm, ngày | Chuẩn | Đứng yên | Tối ưu |
|---|---|---|---|
| 5 | 15 → 15,3 | 15 → 15,9 | 10 → 10,2 |
| 13 | 16 → **20,2** | 16 → **19,8** | 11 → 13,4 |
| 25 | 31 → 28,9 | 32 → 28,9 | 25 → 24,5 |
| 40 | 24 → 26,8 | 31 → **23,6** | 23 → 23,6 |
| 45 | 26 → 26,6 | 26 → 26,5 | 25 → 25,1 |

- Đêm thường, lều thấp nhất % (chơi / đứng yên): ngày 12: 48 (16–63), 6/6 thắng / 2 (1–20), 1/3. Ngày 24: 75 (62–78) / 86. Ngày 39: 98 (87–100) / 77 (75–81). So bảng B4 (12: 6–63, 1/3; 24: 65–81 / 86–89; 39: 73–100 / 41–71): không đêm nào lệch rõ.
- Build yếu: 13 và 40 thắng 6/6; 25 thắng 5/6 (lượt thua lều còn 2%).
- **Lửa công trình:** A/B bật lại "ăn theo hero" như trước D1, đứng yên, 3 lượt/ô. Ngày 39: 83 → 77 điểm lều (6 điểm, dưới ngưỡng 10). Ngày 45: 100 → 100; hạ trùm 25 → 26 giây (tối ưu 22 → 23). Kết luận: yếu đi rất ít. Cách giả lập là cận trên gần đúng (nhân hệ số vũ khí chính).
- Giới hạn: số cũ đo trước cả B2, B4.x nên hai đêm lệch **không quy được cho B3.2**. Không đo lại cây trước B3.2.

## 2. MD-27 (một vòng)

Thành phần thử `do_can_bang/b45/chien_dau/nights_md27.json` (diff `nights_md27.diff`): đêm 21 có 58/72 con là Dơi; đêm 23 có 88 con đất. "Rào" = rào 5 + chòi 2 (450 vật liệu), "Chòi" = rào 3 + chòi 4 (455).

| Đêm | Rào (5 seed) | Chòi (5 seed) | Lệch | Dự đoán | Kết quả |
|---|---|---|---|---|---|
| 21 Dơi | 72/53/67/64/67 | 64/53/59/50/53 | rào +8,8 | chòi hơn | **Sai chiều** |
| 23 Phá Rào | 92/100/98/85/89 | 83/63/81/79/82 | rào +15,2 | rào hơn | Đạt (5/5, không bão hoà) |

Cả hai nhánh giữ lều 10/10. Cửa đòi cả hai đêm nên **không đạt, chuyển B4.6**. HYPOTHESIS: hero và Đài pha lê xử lý dơi đủ tốt, còn rào cao vẫn chặn phần quái đất; muốn có đêm Dơi thật cần cơ chế mới (đụng combat).

## 3. Tụt sức khi tiến hoá

Sân đo, sát thương/giây, bàn 5 (8 giây, seed 1–2). Một mục tiêu và trùm luôn tăng 9–10% như thường.

| Ca | Trước | Sau, hiện tại | Sau, có vá |
|---|---|---|---|
| Ná 50→51, vây 50 | 2.376 | 1.432 | 2.672 (chain 2 ở bậc 6) |
| Cung 50→51, vây 50 | 2.684 | 1.794 | 2.954 |
| Ống thổi 70→71, vây 50 / nhóm 20 | 5.079 / 5.398 | 3.531 / 4.205 | 5.330 / 6.954 (bán kính 2,2) |
| Lao 70→71, vây 50 / nhóm 20 | 7.368 / 8.881 | 5.621 / 9.129 | 7.883 / 9.129 (bán kính 2,35) |

**Đêm thật** (ngày 39 cho 50/51, ngày 44 cho 70/71; một món và ba món; 4 lượt/ô): giây dọn đêm lệch ≤10%, lều thấp nhất không tụt ≥10 điểm với khoảng tách nhau. Theo tiêu chí chốt: **người chơi không thấy khi giữ làng**. Số build yếu dao động rất lớn (lều 0–100), không kết luận được gì nhỏ hơn mức đó.

**Ống thổi, Lao — `va_blow_spear_bac8.patch`** (`blow.8.radius` 2,2; `spear.8.radius` 2,35; sinh bằng `tools/vu_khi.py`):
- Đạt: ở 70→71 không tình huống đông nào giảm (vây 50 +3 đến +7%); một mục tiêu, trùm không đổi; bậc khác, vũ khí khác không đổi.
- Bậc 8 (cấp 71–80) mạnh hơn hiện tại ở đông quái: nhóm 20 khoảng +65% với Ống thổi, Lao không tăng ở 2,35; vây 50 Ống thổi +51%, Lao +40%.
- Bán kính 2,05 cho Ống thổi không đủ (−21%); 2,4 và 2,7 thì buff nhiều hơn cần.
- Chưa đo đêm thật có vá. Cấp 80 của đúng bán kính 2,2 chưa đo (nằm giữa 2,05 và 2,4).

**Ná, Cung — `va_sling_bow_bac67.patch`** (giữ giật lan 2 ở bậc 6, 7):
- Chỉ vá bậc 6 thì tụt dời sang 60→61 (Ná vây 50 sân trần 576→315). Vá 6+7 hết tụt ở 50→51, 60→61, 70→71.
- **Không đạt tiêu chí tác dụng phụ:** bậc 6, 7 mạnh hơn hiện tại tới khoảng +90% ở đông quái. Giật lan 1 thì 50→51 vẫn giảm 10–14%.
- Đề xuất: để B5, hoặc chỉ ghi trên thẻ tiến hoá. Nếu chủ dự án muốn hết tụt ngay thì đây là vá có sẵn, chấp nhận buff bậc 6–7.
- Thấy thêm: bậc 8 Ná mạnh hơn bậc 7 rất nhiều (vây 50 sân trần 385→1.320). Để B5.

**`test_b32` trên bản có vá:** vá blow/spear hỏng 3, đúng 3 câu khẳng định luật B3.2 "bậc 8 về bán kính gốc". Vá sling/bow hỏng thêm 2 câu về giật lan bậc 6–7 (dự kiến) và 2 câu **"ngọc bậc 7 nảy 4"** của Ná, Cung (ngọc chỉ nảy 2 lần thay vì 4): tác dụng phụ cần xem trước khi dùng vá này. Áp vá nào cũng phải duyệt đổi test.

**Lead kiểm lại hai bản vá** bằng `test_b32` đã sửa (`6892036`): vá blow/spear hỏng đúng 3 câu trên; vá sling/bow hỏng đúng 4 câu trên, nên việc ngọc nảy ít đi là tác dụng phụ thật: giật lan đánh dấu các con đã trúng, đạn hết con mới để nảy sang. Câu `xbow bậc 7, nảy 4` mà E thấy hỏng là **lỗi test**: chạy nguyên bộ thì quái tự sinh ra gần sân đo và đạn nảy sang chúng. Test cũ hỏng 6/6 khi chạy nguyên bộ, test sửa 137/137.

## 4. Đầu đàn lớn

Một đầu đàn, sân trống, hero đứng yên hoặc né, có dùng kỹ năng, 3 seed. Giây hạ, hero chuẩn né:

| Vùng, ngày, con | ×1,0 | ×1,5 | ×2,0 | ×3,0 |
|---|---|---|---|---|
| 1, ng.5, Tê Giác (lịch không có ngày A) | 0,9 | 2,5 | 3,0 | 6,8 |
| 2, ng.10, Bọ chúa | 5,0 | 9,7 | 10,5 | 17,5 |
| 3, ng.18, Thằn lằn than | 6,7 | 11,3 | 13,7 | 20,1 |
| 4, ng.27, Bazan khổng lồ | 6,1 | 8,4 | 12,4 | 24,7 |
| 4, ng.34, Bazan khổng lồ | 4,0 | 5,5 | 8,0 | 12,1 |
| Sau 45, Thằn lằn than | 0,9 | 0,9 | 1,1 | 2,2 |

- Hero yếu ×3: hạ 4–43 giây, gục 0/36, mất tối đa 25% máu. **Hero không nguy hiểm ở mọi hệ số** (đầu đàn đánh yếu hơn hồi/giáp; tăng máu không đổi điều này).
- Khoảng hợp lý (8–25 giây, ngắn hơn trùm đêm): vùng 2–4 là ×2–×3. ×3 ở vùng 2–4 đã sát trùm đêm (15–29 giây). **Đề xuất ×2,0**: vùng 2–4 được 8–14 giây.
- Sau ngày 45 và vùng 1 thì hệ số nào cũng không đủ; muốn xử lý phải chỉnh theo vùng (B5).
- Giới hạn: không có đám quái ×1,35 đi kèm ngày A; hero đứng sẵn trong tầm. Ở chế độ né có vài lượt đầu đàn bỏ cuộc (119 giây) do hero chạy quá xa, không tính vào trung vị.

### 4.1. Trong ngày chơi thật (31/12/2026)

120 lượt một-ngày, đủ quái ×1,35 đi kèm, ngày 10, 20, 27, 35, 49, bốn kiểu bot, ×1 và ×2 chạy xen kẽ trên cùng bản lưu. Tiêu chí [chốt trước](do_can_bang/b45/dau_dan/TIEU_CHI_DAU_DAN.md), chi tiết và số thô: [DAU_DAN_X2](do_can_bang/b45/dau_dan/DAU_DAN_X2.md).

| Cửa | ×1 | ×2 | Kết quả |
|---|---|---|---|
| Trung vị giây hạ vùng 2–4, trong 8–25 giây | 6,4 | 13,2 | đạt |
| Lượt có hero gục lúc săn, tăng không quá 10 điểm | 0/40 | 0/40 | đạt |
| Hạ xong còn ≥25% giờ săn ở ≥80% lượt | 40/40 | 40/40 | đạt |
| Đồ mang về cả ngày, giảm không quá 10% | | gỗ+đá −2%, Vỏ Sò −2%, Lõi −1% | đạt |
| Đêm thắng, giảm không quá 5 điểm | 36/40 | 34/40 | đạt **đúng mép** (−5,0) |

- Phần thưởng thật là +2 Lõi, bằng khoảng 1,5 ngày thu Lõi ở vùng 2–4 (ESTIMATE).
- Sau ngày 45, ×2 vẫn hạ trong 1–4 giây: muốn có ý nghĩa phải chỉnh theo vùng ở B5.
- **Khuyến nghị: duyệt ×2,0.** Chưa áp vào source. Bot biết né và đánh ngay đầu buổi, nên nguy cơ với người thật vẫn CHƯA KIỂM.

## 5. Ba Sừng

3 seed/ô. Lều thấp nhất %:

| Ô | Rùa | Ma Mút | Tê Tê | Ba Sừng 9 / 7 / 5 | Rồng* | Hươu* |
|---|---|---|---|---|---|---|
| 34 chuẩn đứng yên | 94 | 94 | 100 | 81 / 80 / 80 | 1 (0/3) | 41 |
| 34 yếu chơi | 55 | 4 (1/3) | 42 (2/3) | 60 / 54 / 20 | 3 (1/3) | 16 |
| 39 chuẩn đứng yên | 79 | 79 | 100 | 81 / 71 / 71 | 1 (0/3) | 2 (1/3) |
| 39 yếu chơi | 31 (2/3) | 4 (1/3) | 40 | 77 / 38 / 58 | 4 (1/3) | 48 |

\* Rồng, Hươu chưa mở ở vùng 4; chỉ là phép ép để so.

- Sát thương nét riêng (nghìn máu/đêm): Ba Sừng 9%: 42–68; 7%: 33–58; 5%: 23–44; Ma Mút 7–15; Tê Tê 7–12. Con số lớn nhưng không thành lều cao hơn tương ứng.
- Ba Sừng có lợi nhất cho **build yếu** (3/3 thắng ở mọi mức). Hạ xuống 5% đánh đúng nhóm này. Giữ 9%.
- **Phát hiện phụ (B5):** Rồng ép ở vùng 4 thua 6/6 đêm chuẩn. Rồng là cự thú thật của vùng 5 và chưa được so ở đó; chưa kết luận là Rồng yếu.

## Chờ chủ dự án

1. MD-27: **đã chốt** chuyển B4.6.
2. Ống thổi, Lao bậc 8: duyệt bán kính 2,2 và 2,35 (kèm đổi 3 câu trong `test_b32`).
3. Ná, Cung bậc 6–7: để B5 (khuyến nghị) hay chấp nhận buff.
4. `goal.A.hp`: 2,0 hay giữ 1,0. Đã đo xác nhận (mục 4.1): khuyến nghị 2,0.
5. MD-35: **đã chốt** giữ 9%.
