# Đầu đàn lớn: máu ×2 so ×1 trong ngày chơi thật (Agent C, 31/12/2026)

Tiêu chí: `TIEU_CHI_DAU_DAN.md` (chốt trước, không sửa). **Đây là số của bot, không phải người; headless; chưa áp gì vào source.**

## Kết luận

**×2 qua đủ bốn cửa, theo tiêu chí thì "nên duyệt".** Chờ chủ dự án duyệt. Cửa 4 (đêm thắng) nằm đúng mép ngưỡng.

| Cửa | Ngưỡng | ×1 | ×2 | Kết quả |
|---|---|---|---|---|
| 1. Trung vị giây hạ, vùng 2–4 | 8–25 giây | 6,4 (3,4–11,7) | **13,2** (5,3–22,4) | Đạt |
| 2. Lượt có hero gục (lúc săn) | tăng ≤10 điểm % | 0/40 | 0/40 | Đạt |
| 3. Hạ xong còn ≥25% giờ săn | ≥80% lượt | 40/40 | 40/40 (thấp nhất còn 66%) | Đạt |
| 4a. Đồ mang về cả ngày | giảm ≤10% | | gỗ+đá −2%, Vỏ Sò −2%, Lõi −1% | Đạt |
| 4b. Tỷ lệ thắng đêm | giảm ≤5 điểm % | 36/40 (90%) | 34/40 (85%) | **Đạt, đúng mép (−5,0)** |

Về 4b: hai đêm lật là `x2-d35-B_31-r101` và `x2-d49-B_37-r102` (×1 cùng bản lưu thắng). Chưa thấy cơ chế nào để máu đầu đàn tác động tới đêm; ESTIMATE: dao động của bot. Thêm một đêm thua nữa là cửa này trượt.

## Theo vùng (trung vị (thấp–cao); đồ là trung bình một ngày)

| Vùng (ngày) | n mỗi nhóm | Giây hạ ×1 | Giây hạ ×2 | Còn giờ lúc hạ ×1 / ×2 | Máu hero thấp nhất khi đánh ×1 / ×2 | Gỗ+đá ×1 / ×2 | Lõi ×1 / ×2 | Vỏ Sò ×1 / ×2 | Đêm thắng ×1 / ×2 |
|---|---|---|---|---|---|---|---|---|---|
| 2 (10) | 8 | 7,2 (5,4–11,7) | 16,3 (11,3–22,4) | 81% / 73% | 93% / 100% | 123 / 123 | 2,6 / 2,9 | 237 / 239 | 8 / 8 |
| 3 (20) | 8 | 6,3 (3,9–10,0) | 11,6 (8,5–16,2) | 82% / 77% | 97% / 96% | 205 / 208 | 2,5 / 2,8 | 325 / 328 | 8 / 8 |
| 4 (27, 35) | 16 | 5,8 (3,4–11,5) | 12,6 (5,3–20,4) | 86% / 80% | 94% / 84% | 265 / 259 | 4,1 / 3,9 | 453 / 444 | 12 / 11 |
| Endgame (49) | 8 | 1,2 (0,4–1,9) | 2,5 (1,3–4,4) | 92% / 91% | 100% / 100% | 301 / 291 | 4,6 / 4,1 | 576 / 542 | 8 / 7 |

(Máu thấp nhất là giá trị thấp nhất trong nhóm.)

- Không hero nào gục ở cả 120 lượt (săn lẫn đêm). Máu thấp nhất cả buổi săn: 80% (×1), 64% (×2), 74% (lối kia).
- Bỏ dở: 0/40 ở cả hai. Trễ hoàng hôn: 0.
- Chênh cặp ×2 − ×1 (cùng ngày, bot, rng), ±95%: gỗ+đá vùng 2–4 −2,4 ±11,8; Lõi +0,1 ±0,2; Vỏ Sò −3 ±15. Endgame (n=8): Lõi −0,5 ±0,7 (−11%), Vỏ Sò −34 ±70 (−6%). Riêng Lõi ở Endgame quá 10% nhưng mẫu nhỏ, khoảng chênh chứa 0.
- Endgame: ×2 vẫn hạ trong 1–4 giây. Muốn đầu đàn có ý nghĩa sau ngày 45 phải chỉnh theo vùng (B5).
- ×2 ở vùng 2–4 tốn thêm khoảng 7 giây trong ~100–110 giây săn; không thấy đồ mang về giảm.

## Giá trị phần thưởng (ngày chọn A so với lối kia, cùng bản lưu, ×1)

**Lối kia trong mẫu này chỉ là M (mạch) hoặc D (dấu chân), không có lượt nào là R (rương):** các ngày "RA" trong lịch ra M vì trang bị trong bản lưu đang chờ tiến hoá (FACT theo `cap_loai` của bot). Chưa so được A với R.

| | Vùng 2–4 (32 cặp) | Endgame (8 cặp) |
|---|---|---|
| Lõi Thú | **+2,0** (lối kia 1,3/ngày) | +2,5 (lối kia 2,1) |
| Vỏ Sò | +21 ±23 (+6%) | +34 ±43 |
| Gỗ | −25 ±19 | −17 ±71 |
| Đá | +23 ±23 | +5 ±36 |
| Gỗ+đá | −2 ±35 (−1%) | −13 ±69 |

- Thưởng thật của A là 2 Lõi (cộng kinh nghiệm); không đổi theo máu. Chênh gỗ/đá là do loại mỏ của lối kia, không phải do đầu đàn.
- Quy đổi (ESTIMATE): 2 Lõi ≈ 1,5 ngày thu Lõi của một ngày không chọn A ở vùng 2–4 (≈1,2 ngày ở Endgame). So với giá tiến hoá vũ khí (2/3/4/5/6/8/10 Lõi theo bậc): khoảng 2/3 lần tiến hoá ở bậc 2, 1/4 lần ở bậc 6. Lõi không dùng để nâng cấp thường; +21 Vỏ Sò chưa bằng một cấp vũ khí bậc 6 (32).

## Cách đo

- Cây `g_c` (nhánh `b45/dau_dan`, gốc `4dffde0`), bot `bot_b4.gd` giữ nguyên, thêm `tests/do_dau_dan.gd/.tscn` (tham số `ahp`, `loi`; patch `do_dau_dan.patch`). Luật P0.
- Công tắc mục tiêu bật hết (`on=all`), đủ quái ×1,35 của ngày A.
- 120 lượt một-ngày (`danh_sach_luot.txt`): ngày 10, 20, 27, 35, 49 × 4 kiểu bot × 2 lượt × 3 nhóm (A ×1, A ×2, lối kia ×1), chạy xen kẽ. Lượt 1: bản lưu seed 31, rng 101; lượt 2: seed 37, rng 102 (C_37 không tới ngày 27+, dùng lại C_31 với rng 102). Ngày 10, 20, 27, 35 lấy bản lưu `plan6/kinh_te/ck`; ngày 49 lấy từ chuỗi `run/end-P0-S0-*-r101` (chép ra `nguon/`). Cả 120 lượt chạy xong, không treo, không lỗi script.
- Kiểm trước: máu đầu đàn 6800 ở ×1 (đúng `basalt_king`), 13600 ở ×2; một lượt ×1 của bộ đo ra gỗ/đá trùng lượt `bot_b4` gốc (124/173; lượt gốc chạy lại sau đó ra số khác, vì bot không tất định).
- `giay_ha` tính từ đòn đầu trúng đầu đàn tới lúc chết. "Còn giờ" là giờ ban ngày còn lại lúc hạ. Đồ mang về = mọi lần ví tăng từ sáng tới sáng hôm sau.

## Giới hạn

- Bot đánh đầu đàn ngay đầu buổi và biết né; người chơi có thể để muộn, đứng ăn đòn, bỏ cuộc. "Không ai gục" và "không bỏ dở" chưa đúng cho người.
- Mỗi ô (ngày × bot) chỉ 2 lượt; một lượt riêng lẻ lệch rất lớn (ví dụ gỗ+đá cùng bản lưu 120 và 316). Bot chỉ xuống đất lần nữa nếu còn ≥45 giây, nên đồ cả ngày nhảy theo ngưỡng này. Kết luận 4a dựa trên trung bình cả nhóm (khoảng ±5%); khác biệt dưới mức đó không thấy được.
- Không đo ngày 11, 18, 28, 34; không đo vùng 1.
- Đầu đàn ở Endgame đo một ngày (49), 8 lượt mỗi nhóm.

## Kết luận đã chốt của chủ dự án (không đo thêm)

- MD-27: không đạt, chuyển B4.6.
- Ba Sừng: giữ 9%.
- Cân bằng tiến hoá vũ khí: hoãn tới B5.

## Tệp

`runs.csv` (từng lượt), `bang.txt` (bảng đầy đủ), `log/`, `chay.py`, `tong.py`, `do_dau_dan.gd`, `do_dau_dan.patch`, `nguon/`.
