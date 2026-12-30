# B4.5: đợt xác nhận cuối, bốn nhóm (31/12/2026)

Theo [TIEU_CHI_XAC_NHAN](TIEU_CHI_XAC_NHAN.md) (không sửa). Cách tính chi tiết đã ghi trong `NHAT_KY.md` trước khi có số. Cây đo `g_a` = `4dffde0`, không sửa source.

N1 = P0 + S0 · N2 = P0 + S12 · N3 = P1b + S0 · N4 = P1b + S12. Kẹt = dừng vì thua quá 5 lần liền ở một đêm.

> **Đọc kèm [thăm dò chơi từ ngày 1](../tham_do/THAM_DO.md):** kết luận về S12 dưới đây chỉ đúng khi bắt đầu từ bản lưu giữa trận. Chơi từ ngày 1, S12 không tránh được kẹt ở kiểu C. Phần dưới giữ nguyên như Agent A viết.

## Kết luận
- **Luật P1b không làm giảm kẹt** (FACT). Seed mới: P0 2/64, P1b 2/64. C23: 6/6 và 6/6 khi S0, 0/6 và 0/6 khi S12. C11: P0 2/12, P1b 2/12.
- **Chiến lược S12 là thứ làm giảm kẹt trong số đo này**, nhưng **chưa đủ ngưỡng đã chốt** trên seed mới: kẹt 4/64 (S0) so với 0/64 (S12), +6,25 điểm, KTC 95% [0; 19,2], p = 0,027, lớn hơn 0,025. Không kết luận theo câu hỏi chính.
- Ở regression C23 (bắt buộc, báo riêng) chênh lệch rất rõ: **S0 kẹt 12/12, S12 kẹt 0/12**, bất kể luật.
- C11: không nhóm nào chữa được (N1 1/6, N2 1/6, N3 0/6, N4 2/6); khác biệt ở cỡ này không phân biệt được với nhiễu.
- **Không nhóm nào đạt đủ năm cửa: chưa có phương án đạt.** Cả bốn trượt cửa 2 và 3 (N1 là đối chiếu của cửa 1, 5). Đợt 4 không chạy, **cổng 12/12 chưa đo**.
- Khuyến nghị (ESTIMATE): dữ liệu không ủng hộ việc áp P1b để chống kẹt. Hướng đáng làm tiếp là dẫn người chơi nâng Kho và sửa bàn (khớp việc gợi ý ngữ cảnh), rồi đo lại C11 riêng.

## Số lượt
240 lượt, mỗi lượt một dòng trong `runs.csv`: 34 đoạn dựng, 48 đợt 1, 128 đợt 2, 30 đợt 3. Lượt treo, hỏng, SCRIPT ERROR: **0**. (8 lượt kiểm chuẩn chạy trước, không tính.)

Không chạy được do thiếu bản lưu: chuỗi **C_43 và C_47 (N1) kẹt ở trùm 3, ngày 25** ngay khi dựng, nên thiếu mốc 31 và 46 ở cả bốn nhóm (vùng 4 và Endgame còn 10 bản lưu). Không thay seed. Chuỗi dựng N1: 10/12 tới sáng ngày 46; thua 34/513 đêm; thắng ngày 1-30 92,5%.

Loại sớm sau đợt 2: **N3** (kẹt 2/32 = N1 2/32, thắng Endgame 72,0% so với 75,0%). N3 chỉ có 10 lượt Endgame.

## Bảng theo đoạn
Thắng % = trung bình theo lượt [min-max]. Thu, chi, tồn là gỗ/đá mỗi ngày.

| Đoạn | Nhóm | Lượt | Kẹt | Thắng % | Chuỗi max | Chuỗi ≤3 | Lực | Thu | Chi | Tồn |
|---|---|---|---|---|---|---|---|---|---|---|
| Vùng 3 (21-30) | N1 | 12 | 2 | 85,8 [10-100] | 7 | 83% | 3545 | 136/117 | 136/114 | 32/54 |
| Vùng 3 (21-30) | N2 | 12 | 0 | 91,1 [33-100] | 6 | 92% | 3668 | 149/133 | 150/127 | 33/65 |
| Vùng 3 (21-30) | N3 | 12 | 2 | 88,3 [30-100] | 7 | 83% | 3604 | 138/125 | 139/123 | 29/57 |
| Vùng 3 (21-30) | N4 | 12 | 0 | 91,4 [38-100] | 4 | 92% | 3683 | 150/133 | 150/129 | 31/60 |
| Vùng 4 (31-40) | N1 | 10 | 0 | 85,9 [53-100] | 5 | 80% | 7161 | 162/167 | 152/139 | 42/188 |
| Vùng 4 (31-40) | N2 | 10 | 0 | 87,3 [60-100] | 4 | 90% | 7183 | 165/171 | 153/140 | 46/199 |
| Vùng 4 (31-40) | N3 | 10 | 0 | 91,3 [70-100] | 4 | 90% | 7301 | 163/180 | 153/148 | 55/199 |
| Vùng 4 (31-40) | N4 | 10 | 0 | 90,0 [30-100] | 4 | 90% | 7190 | 169/179 | 156/147 | 51/196 |
| Endgame (46-55) | N1 | 20 | 0 | 74,5 [10-100] | 8 | 80% | 9632 | 164/117 | 166/136 | 41/173 |
| Endgame (46-55) | N2 | 20 | 0 | 73,0 [10-100] | 6 | 80% | 9647 | 176/126 | 175/146 | 48/177 |
| Endgame (46-55) | N3 | 10 | 0 | 72,0 [20-100] | 6 | 80% | 9661 | 179/134 | 178/143 | 56/211 |
| Endgame (46-55) | N4 | 20 | 0 | 74,5 [10-100] | 7 | 80% | 9696 | 184/138 | 182/143 | 57/234 |
| C11 (34-40) | N1 | 6 | 1 | 67,6 [0-88] | 12 | 83% | 5821 | 169/224 | 186/209 | 148/12 |
| C11 (34-40) | N2 | 6 | 1 | 65,2 [50-78] | 6 | 67% | 5921 | 213/224 | 215/211 | 134/7 |
| C11 (34-40) | N3 | 6 | 0 | 64,0 [25-100] | 6 | 50% | 5681 | 176/203 | 185/188 | 126/6 |
| C11 (34-40) | N4 | 6 | 2 | 67,1 [25-100] | 7 | 67% | 5894 | 196/239 | 203/229 | 163/6 |
| C23 (21-28) | N1 | 6 | 6 | 26,7 [20-30] | 7 | 0% | 1774 | 83/22 | 85/24 | 0/0 |
| C23 (21-28) | N2 | 6 | 0 | 62,5 [50-75] | 3 | 100% | 2128 | 148/94 | 147/92 | 11/18 |
| C23 (21-28) | N3 | 6 | 6 | 30,0 [20-40] | 7 | 0% | 1873 | 77/22 | 79/24 | 0/0 |
| C23 (21-28) | N4 | 6 | 0 | 63,1 [33-88] | 4 | 83% | 2178 | 150/99 | 150/96 | 13/17 |

## Câu hỏi chính (seed mới, chỉ đợt 2 vì N3 bị loại nên đợt 3 không đủ bốn nhóm)
32 tầng (bản lưu × đoạn), 128 lượt. Dương = giảm (tốt hơn). p một phía; ngưỡng 0,025. KTC 95% bootstrap theo 12 chuỗi.

| Chỉ số | N1 / N2 / N3 / N4 | Tác dụng luật (KTC), p | Tác dụng chiến lược (KTC), p | Tương tác (KTC) |
|---|---|---|---|---|
| Kẹt, % lượt (chính) | 6,25 / 0 / 6,25 / 0 | 0 [0; 0], 0,75 | +6,25 [0; 19,2], 0,027 | 0 [0; 0] |
| Đêm thua, % | 17,5 / 15,7 / 15,8 / 14,5 | +1,5 [-1,7; 4,3], 0,21 | +1,6 [-1,7; 6,2], 0,19 | +0,5 [-5,7; 6,8] |
| Chuỗi thua, đêm | 1,47 / 1,22 / 1,38 / 0,91 | +0,20 [-0,13; 0,53], 0,15 | +0,36 [0,04; 0,86], 0,026 | -0,22 [-0,86; 0,42] |

p nhạy (chỉ trộn trong cùng mức yếu tố kia, không dùng để kết luận): kẹt luật 1,00, chiến lược 0,061; đêm thua 0,19 và 0,19; chuỗi 0,12 và 0,025.

## Năm cửa (so với N1)
| Cửa | N1 | N2 | N3 | N4 |
|---|---|---|---|---|
| 1. Endgame đêm thua giảm ≥10 điểm, p<0,01; vùng 3, 4 không tệ hơn | đối chiếu | KHÔNG: -1,5 (p 0,70); v4 +1,5; v3 +5,3 | KHÔNG: -3,0 (p 0,78); v4 +5,4; v3 +2,5 | KHÔNG: 0,0 (p 0,55); v4 +4,1; v3 +5,6 |
| 2. Chuỗi ≤3 ở ≥90% lượt (Endgame+v4; trong ngoặc thêm v3) | KHÔNG 80% (81%) | KHÔNG 83% (86%) | KHÔNG 85% (84%) | KHÔNG 83% (86%) |
| 3. Không lượt nào kẹt, kể cả C11, C23 | KHÔNG 9/54 | KHÔNG 1/54 | KHÔNG 8/44 | KHÔNG 2/54 |
| 4. Thua vẫn có giá | ĐẠT: tụt 42%, 2,37 ngày (25 đợt) | ĐẠT: 42%, 2,34 (23) | ĐẠT: 41%, 0,96 (14) | ĐẠT: 42%, 0,93 (26) |
| 5. Ngày 1-30 đổi ≤5 điểm | đối chiếu | chưa đo | chưa đo | chưa đo |

Cửa 3 không tính hai chuỗi dựng N1 bị kẹt (tính thêm thì N1 càng trượt).

## Vì sao kẹt (soi 22 lượt có dòng `BOT DỪNG`)
**Vùng 3, trùm ngày 25, kiểu C (18 lượt: 2 chuỗi dựng, 4 lượt v3, 12 lượt C23).**
- FACT: tất cả chưa xây Kho (mang 30), hết gỗ đá, bàn cấp 2, thua 6 lần liền trong ngày 25. Mọi lượt đều thuộc S0.
- FACT: ở C23, lực đầu đêm trùm của lượt kẹt (1.728-2.182) **không thấp hơn** lượt S12 qua được (1.745-2.100). N3 vẫn kẹt 6/6 dù làng lành ở đêm trùm đầu tiên. S12 có Kho cấp 3, thu khoảng gấp đôi (C23: 148-150 gỗ so với 77-83).
- ESTIMATE: Kho là khác biệt chính giữa hai phía (bàn cùng cấp 2). Cơ chế làm thắng trùm khi lực ngang nhau **chưa xác định được** từ log. S12 gộp hai thói quen nên không tách được Kho với bàn.

**Vùng 4, trùm ngày 40, C11 (4 lượt).**
- FACT: 1 lượt N1 (Kho 1, làng hỏng 6 nhà, lực đầu đêm 3.734) và 3 lượt S12 (N2 1, N4 2; Kho 3-5, lực 6.400-6.700) đều thua 6 đêm, gỗ đá gần 0.
- ESTIMATE: thiếu sức trước trùm và không còn gì để nâng thêm; Kho không đủ để chữa ca này.

## Giới hạn
- Kẹt ở seed mới chỉ đến từ **2 chuỗi** (C_43, C_47), đúng hai chuỗi đã kẹt khi dựng bằng N1. Bằng chứng mỏng.
- C11, C23 mỗi ca chỉ một bản lưu; 6 lượt khác nhau ở rng, không phải mẫu độc lập.
- Vùng 4 và Endgame vắng hai bản lưu yếu nhất, nên nhẹ hơn thực tế.
- Chuỗi dựng chỉ bằng N1: **chưa đo S12 chơi từ ngày 1** (cửa 5, 12/12). Không biết S12 có tránh được kẹt kiểu C_43, C_47 từ đầu hay không, ngoài việc các lượt v3 xuất phát từ sáng 21 đã qua được.
- Bot không phải người chơi: không dùng quảng cáo, cửa hàng.

## Khác với dự tính (FACT)
- `g_a` thiếu asset không theo dõi (`.import`, models, ui, audio): đã chép thêm bằng `cp -rn` từ `w/game/assets` (chỉ đọc `w`). Lần kiểm chuẩn đầu hỏng vì việc này, đã bỏ log.
- timeout mỗi lượt 3600 giây thay vì 1800; không lượt nào chạm.
- Từ 00:45 chạy 3 luồng theo Lead.

## File
`runs.csv`, `tong_hop.txt`, `log.tar.gz` (và `log/`), `chay.py`, `tong.py`, `chon.py`, `soi.py`, `chuoi.sh`, `chuoi.out`, `NHAT_KY.md`, `ck/`, `run/`, `ca_C11/`, `ca_C23/`.
Chạy lại: `python3 tong.py > tong_hop.txt`; đo tiếp: `./chuoi.sh` (bỏ qua lượt đã xong).
