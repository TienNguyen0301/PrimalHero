# B4.5 — Giảm gánh nặng sửa chữa: số đo (30/12/2026)

Agent D đo và viết, Lead kiểm lại số thô và sửa những chỗ ghi **[Lead]**. Không luật nào ở đây có trong source chính. Số thô: `do_can_bang/b45/kinh_te/`.

> **Đợt xác nhận 31/12/2026 ([báo cáo cuối](B45_BAO_CAO_CUOI.md)) thay kết luận về P1b bên dưới:** đo từ giữa trận, P1b không giảm số lượt kẹt; chơi từ ngày 1 thì có dấu hiệu giúp kiểu C nhưng mẫu quá nhỏ. Chưa phương án nào đạt. Giữ phần dưới làm hồ sơ đợt thăm dò.

## Kết luận (một trang)

**Chưa có phương án đạt.** Không phương án nào qua đủ cửa 1–4, nên cửa 5 không chạy. Không nới cửa.

| Phương án | 1. Endgame −≥10 điểm, p<0,01; vùng 4 không tệ hơn | 2. Chuỗi ≤3 ở ≥90% lượt | 3. Không quá 5 thua tại một đêm | 4. Thua vẫn có giá | 5 | Số cửa (1–4) |
|---|---|---|---|---|---|---|
| P1b hệ số 0,10 | KHÔNG: +1,4 (p 0,46); v4 +6,5 | đạt 100% | đạt (max 3) | đạt: tụt 42%, 0,92 ngày | chưa đo | 3 |
| P2nửa | KHÔNG: +9,3 (p 0,11); v4 +5,4 | đạt 100% | KHÔNG (max 6, chỉ ở ca C11) | đạt: 25%, 1,21 ngày | chưa đo | 2 |
| P4b dân sửa 2 nhà | KHÔNG: +10,0 (p 0,076); v4 −1,2 | đạt 90% | KHÔNG (max 6) | đạt nhờ tiền (tụt 2%, 1,89 ngày) | chưa đo | 2 |
| P3 trần 150/110 | KHÔNG: +2,9 (p 0,37); v4 −6,3 | KHÔNG 86% | KHÔNG | đạt: 42%, 0,89 ngày | chưa đo | 1 |
| P5 giữ phần đã góp | KHÔNG: −3,6 (p 0,71); v4 −10,7 | KHÔNG 71% | KHÔNG | đạt: 43%, 2,30 ngày | chưa đo | 1 |
| P0 (đối chiếu) | – | 81% | max 6 | 40%, 2,48 ngày | – | – |

- **Gần đạt nhất: P1b** (thiếu đúng cửa 1). FACT: không lượt nào bị dừng vì 6 lần thua (0/41; P0 5/41). Nhưng ở Endgame tỷ lệ thắng gần như không đổi (81% so với 80%). Không đề xuất áp như "phương án đã đạt".
- **P4b, P2nửa thắng Endgame cao nhất** (90%, 89% so với 80%), chưa đủ ý nghĩa thống kê.
- **Cỡ mẫu không đủ cho cửa 1** (ESTIMATE): độ lệch giữa lượt khoảng 10–22 điểm, 14 lượt mỗi bên, nên muốn p<0,01 cần hiệu ứng khoảng 16 điểm. "Không đạt" không chứng minh các phương án vô dụng.
- **P0 lần này nhẹ hơn đợt trước**: Endgame thắng 80% (đợt trước 66%), seed khác và 7 bản lưu khác.

## Lệch so với tiêu chí (FACT)
1. **7 bản lưu thay vì 8**: C seed 37 ở P0 thua thật 6 lần liền ở trùm ngày 25 (`BOT DỪNG`, không phải treo), không có mốc 31/46. Không thay bằng seed 41. Endgame 14 lượt, vùng 4 7 lượt mỗi phương án.
2. **Nhóm c37 (từ sáng 25) và c37b (từ sáng 21) thêm sau khi đã thấy số**: thăm dò, không gộp, không dùng để chọn.
3. **Bot treo 4 lượt** (c37-P0-r103, c37-P2nua-r104, c37-P3-r103, c37b-P0-S1-r101; log gốc ở `log_treo/`). **[Lead]** Đã tái hiện và rõ nguyên nhân: mẹo lách của bot xoay hướng đẩy vào góc nhà rồi lặp mãi, **không phải lỗi game** (game nhận cần, không tạm dừng; từ đúng chỗ đó đẩy cần ra được 10–11/16 hướng, đi theo đường chỉ dẫn tới ô sửa trong 18 và 63 khung). Quy tắc "đứng 120 giây thì bỏ ô" thêm lần đầu đếm cả lúc đi săn nên làm bot bỏ sửa nhà sai lúc; 18 lượt chạy với nó (4 lượt chạy lại, 14 lượt Kho thấp S1/S12) đã cất ở `log_quy_tac_sai/`, **không dùng**, và chạy lại bằng quy tắc đúng. Mọi số dưới đây là sau khi chạy lại.
4. **Đêm thắng trùm không được bot ghi** (`night_done` không phát). Phát hiện sau khi đo; `tong.py` thêm một đêm thắng khi sáng sau sang vùng mới (khớp số dòng `HẠ BOSS` ở mọi log). Ảnh hưởng nhiều nhất ở ca C11.
5. Cửa 3 tính trên Endgame + vùng 4 + C11; cửa 2 trên Endgame + vùng 4 (chốt trong `tong.py` trước khi xem số Endgame).
6. Cửa 4: P4b đo sáng hôm sau (sau khi dân sửa), còn lại đo ngay sau đêm thua.
7. Bản lưu nguồn dựng trên `1c2bdc0`; mọi lượt so sánh chạy trên merge `19c0120` (nhánh b45/kinh_te, `47bb92c`).
8. Máy: dùng tới 3 chỗ; tổng khoảng 9 giờ (dự kiến 4), phần lớn do chờ chỗ.
9. **Chưa đo**: cửa 5 (ngày 1–30 cho từng phương án); ca C11 với S1/S2/S12 (Lead dừng mở nhóm mới, 12 lượt đã xếp hàng nhưng không chạy).

## Kết quả từng đoạn (tỷ lệ thắng % trung bình lượt [min–max], chuỗi thua dài nhất)

| | Endgame 46–55 (14 lượt) | Vùng 4 31–40 (7) | C11 từ 34 (4) | C11 từ 40 (4) |
|---|---|---|---|---|
| P0 | 80 [30–100] c6 | 86 [40–100] c6 | 48 [8–100] c11 | 12 c6 |
| P1b | 81 [50–100] c3 | 93 [80–100] c1 | 61 [43–78] c4 | 51 c4 |
| P2nửa | 89 [70–100] c2 | 92 [80–100] c1 | 47 [22–67] c7 | 14 c6 |
| P3 | 83 [50–100] c4 | 80 [40–100] c6 | 67 [42–78] c6 | 28 c4 |
| P4b | 90 [60–100] c4 | 85 [47–100] c6 | 53 [25–78] c7 | 10 c6 |
| P5 | 76 [30–100] c6 | 76 [10–100] c9 | 28 [8–50] c11 | 24 c5 |

| Thăm dò | C37 từ 25 (4) | C37 từ 21 (4) | Vùng 3, C31 ngày 21–28 (4) |
|---|---|---|---|
| P0 | 78 c3 | 53 c7 | 76 c2 |
| P1b | 84 c5 | 70 c5 | 84 c3 |
| P2nửa | 85 c4 | 55 c7 | 88 c1 |
| P3 | 82 c3 | 59 c7 | 86 c2 |
| P4b | 57 c6 | 63 c7 | – |
| P5 | 54 c6 | 78 c4 | – |

Ca đánh trùm từ sáng ngày trùm (C11 từ 40, C37 từ 25): thua trùm không làm hỏng làng nên luật ít tác động được.

### Số lượt dừng vì 6 lần thua (thăm dò)

| | end | v4 | v3 | c11 | c11b | c37 | c37b | Tổng |
|---|---|---|---|---|---|---|---|---|
| P0 | 0/14 | 0/7 | 0/4 | 1/4 | 2/4 | 0/4 | 2/4 | 5/41 |
| P1b | 0/14 | 0/7 | 0/4 | 0/4 | 0/4 | 0/4 | 0/4 | **0/41** |
| P2nửa | 0/14 | 0/7 | 0/4 | 1/4 | 1/4 | 0/4 | 1/4 | 3/41 |
| P3 | 0/14 | 0/7 | 0/4 | 1/4 | 0/4 | 0/4 | 1/4 | 2/41 |
| P4b | 0/14 | 1/7 | – | 2/4 | 2/4 | 1/4 | 1/4 | 7/37 |
| P5 | 0/14 | 1/7 | – | 3/4 | 0/4 | 1/4 | 0/4 | 5/37 |
| P0+S1 | 0/14 | 0/7 | – | – | – | 0/4 | 1/4 | 1/29 |
| P0+S2 | 0/14 | 0/7 | – | – | – | – | – | 0/21 |
| P0+S12 | 0/14 | 0/7 | – | – | – | 0/4 | 0/4 | 0/29 |

### Hồi phục và giá (Endgame)

Đợt = đêm thua làm hỏng làng mà hôm trước không thua. "≤3" chỉ tính đợt còn ≥3 ngày phía sau; số đợt ít, đọc như xu hướng.

| | Số đợt | Tụt lực | Giá sửa (ngày thu nhập) | Hết nhà hỏng ≤3 ngày / chưa hết | Lực ≥90% ≤3 ngày / chưa | Ngày còn nhà hỏng | Thu g/đ | Tiêu g/đ | Tồn g/đ |
|---|---|---|---|---|---|---|---|---|---|
| P0 | 12 | 40% | 2,48 | 33% / 10 | 33% / 7 | 20% | 171/120 | 172/136 | 104/150 |
| P1b | 17 | 42% | 0,92 | 54% / 9 | 81% / 4 | 22% | 178/129 | 174/140 | 118/159 |
| P2nửa | 12 | 25% | 1,21 | 60% / 9 | 100% / 3 | 14% | 184/135 | 183/147 | 100/149 |
| P3 | 14 | 42% | 0,89 | 66% / 7 | 66% / 5 | 15% | 183/132 | 183/145 | 104/154 |
| P4b | 8 | 2% | 1,89 | 42% / 3 | 100% / 0 | 14% | 178/128 | 179/138 | 101/152 |
| P5 | 13 | 43% | 2,30 | 0% / 13 | 28% / 6 | 25% | 169/120 | 172/137 | 100/140 |

Lực chiến trung bình Endgame: 9.646 (P5) tới 10.658 (P2nửa); P0 10.005.

## Luật hay thói quen bot (việc 4)

S1 = sửa bàn chế tạo trước; S2 = lên Kho cấp 3 trước; đều chạy trên luật P0.

| Thắng % / chuỗi max | S0 | S1 | S2 | S12 |
|---|---|---|---|---|
| Endgame (14) | 80 / 6 | 77 / 6 | 81 / 6 | 82 / 6 |
| Vùng 4 (7) | 86 / 6 | 93 / 4 | 96 / 1 | 92 / 4 |
| C37 từ 25 (4) | 78 / 3 | 82 / 4 | – | 89 / 3 |
| C37 từ 21 (4) | 53 / 7 | 64 / 7 | – | 88 / 1 |

- Endgame (FACT): thói quen S1/S2/S12 không làm đổi đáng kể (p 0,4–0,7). ESTIMATE: phần lớn đêm thua ở đây không do hai thói quen này.
- Ca kẹt kiểu C và vùng 4 (FACT: số tốt hơn, không đạt p<0,01): S2 và S12 không lượt nào bị dừng, S1 một lượt (C37). ESTIMATE: một phần đáng kể vòng xoáy của kiểu C là do cách bot xây (không nâng Kho, để bàn thấp).
- FACT (P0, Endgame + vùng 4): đêm làng lành thua 14/172 (8%), đêm còn nhà hỏng thua 24/32 (75%). Đây là tương quan.

## Việc giữ vật liệu đã góp (P5)

FACT: không thấy lợi ở Endgame (76% so với 80%), vùng 4, C11 từ 34, C37 từ 25; tốt hơn ở C37 từ 21 (78 so với 53, thăm dò). ESTIMATE: luật này chỉ tác động khi một nhà đang hỏng, đã góp dở, rồi thua tiếp, mà bot thường dồn đủ một nhà rất nhanh; chênh lệch cả hai chiều phần lớn là nhiễu. Người chơi thật góp dở nhiều hơn có thể được lợi hơn; chưa đo.

## Hai ca kẹt

| | C seed 11 | C seed 37 |
|---|---|---|
| Kẹt ở | trùm 4, ngày 40 | trùm 3, ngày 25 |
| Kho | cấp 1 | cấp 0 (chưa xây, mang 30) |
| Gỗ / đá lúc dừng | 0 / 0 | 10 / 0 |
| Nhà còn hỏng lúc dừng | mỏ đá | lều dân, lán gỗ |
| Đầu đêm trùm (chạy lại) | hỏng bàn, Kho, lều dân, lán, mỏ, tháp | hỏng lều dân, lán gỗ |
| Lực / cấp | 6.916 / 22 (log đợt trước) | 2.132 / 16 |

- Chung (FACT): kiểu C, hết đá, thua trùm lặp lại; thua trùm không hỏng thêm và bot không nâng được sức đáng kể giữa các lần.
- ESTIMATE: cùng cơ chế "thiếu sức trước trùm, không còn vật liệu để bù". Thứ tự xây của kiểu C (lều, lán, mỏ trước, không có Kho) làm nặng thêm. Ở C11 còn thêm việc vào ngày trùm với làng đang hỏng.

## Kho thấp có kẹt cứng không (việc 5)

Ép từ bản lưu ngày 46: làng hỏng hết, Kho hạ cấp 1. Kho đang hỏng nên thực tế chỉ mang được **30**.

- Giá sửa toàn làng: 212–368 gỗ, 161–295 đá. Thu ngày đầu (S0): 38–51 gỗ, 15–39 đá.
- Sửa bàn chế tạo chỉ 28 gỗ, ít hơn một chuyến. Phần góp được cộng dồn qua nhiều chuyến. **Không có kẹt cứng về số học** (FACT theo luật).
- Nhưng có thể không gượng dậy trong 10 ngày (FACT, bot): S0 thắng 50% số đêm, có lượt thua cả 10. **[Lead, sau khi chạy lại]** S1 63%, S12 63%, lượt tệ nhất vẫn thua 8/10. Mỗi ô 7 lượt, dao động rất lớn.
- Kiểu B thu ít (trung bình 52–62 gỗ, 22–30 đá/ngày) vì đi săn quái. ESTIMATE: người chơi đổi sang lối lấy vật liệu hoặc dùng nút quảng cáo "Sửa hết" sẽ thoát; bot không làm cả hai.

## Đầu game (cửa 5, chưa đo)
- FACT: P0 ngày 1–30 (8 lượt) thua 16/242 đêm = 6,6%.
- ESTIMATE: các luật chỉ tác động sau khi thua, nên tỷ lệ thắng ngày 1–30 khó đổi quá khoảng 6–7 điểm; vẫn có thể vượt ngưỡng 5 nên chưa kết luận được.
- Giá sửa toàn làng theo bản lưu (gỗ/đá):

| Ngày | P0 | P1b | P3 |
|---|---|---|---|
| 16 | 110/70 | 44/28 | 110/70 |
| 31 | 261/185 | 105/74 | 150/110 |
| 46 | 325/250 | 131/101 | 150/110 |

## Chiến dịch P0 ngày 1–45 (8 lượt, `1c2bdc0`)
Số đêm thua: A31 1, A37 2, B31 3, B37 7, C31 11 (chuỗi 4), C37 kẹt ngày 25 (7 đêm thua, chuỗi 6), D31 1, D37 2.

## Patch và test cũ
Không có phương án được khuyến nghị. `p1b_repair010.patch` là bản thử của phương án gần đạt nhất (`repair` 0,25 → 0,10), **không áp vào `w`**; `git apply --check` trên `w` được.

**Test cũ trên bản có patch P1b:** 17 bộ, hỏng 2 câu. `test_rua` "sửa bằng một phần tư giá" là câu khẳng định giá cũ, phải đổi nếu duyệt P1b. `test_b32` "xbow bậc 7, nảy 4" là lỗi của bản test cũ, đã sửa ở `6892036`.

Luật các phương án khác nằm trong `tribe.gd` của nhánh b45/kinh_te (`pa`); `test_b45` 1800/0 (P0 trùng từng số với luật gốc).

## File (đưa vào `docs/do_can_bang/b45/`)
- `runs.csv` (từng lượt), `tong_hop.txt`; `log.tar.gz` gồm `log/`, `log_treo/`, `log_quy_tac_sai/`, `ck/`
- `chay.py`, `chuoi.sh`, `tong.py`, `phan_tich.py`, `ly_thuyet.py`
- `ca_C11/`, `ca_C37/`
- `do_b45.patch` (luật thử và bot đo, so với `19c0120`; gồm cả dòng chẩn đoán của Lead)

Chạy lại trên cây khác: `python3 chay.py end c11 v4 --cay <cây> --ra <thư mục kết quả>`.

## Test cũ với patch P1b (bản sao cây `cay_p1b/`)
Chạy 17 bộ (rua, b4, b1, b2, b32, b43_*):
- **Phải đổi nếu áp P1b:** `tests/test_rua.gd:60` (đang đòi sửa chòi cấp 2 tốn 5 gỗ 8 đá; với 0,10 là 2 gỗ 3 đá, và chữ "một phần tư giá").
- `test_b32` hỏng 1 (xbow bậc 7 nảy đá) **cả khi không có patch** (trên `g_ui`), không do phương án. Lead nên kiểm trên `w`.
- 15 bộ còn lại: thoát mã 0, không có dòng HONG.
