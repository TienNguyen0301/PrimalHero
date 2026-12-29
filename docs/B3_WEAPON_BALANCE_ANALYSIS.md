# B3.1 — Phân tích cân bằng 6 vũ khí (chế độ Lưng Rùa)

Ngày 29/12/2026. Baseline: commit `c52068b` (B4.2). Đợt này **chỉ đo và đề xuất**: không đổi chỉ số, công thức, dữ liệu hay logic gameplay.

Số thô: [`do_can_bang/b3/`](do_can_bang/b3/). Bảng đầy đủ mọi bậc và mọi ngày: [`do_can_bang/b3/bang.md`](do_can_bang/b3/bang.md).

## 1. Tóm tắt

1. **Người chơi bình thường trở lên không thua vì chọn vũ khí nào.** Nhóm bình thường, tối ưu, ưu tiên một món, đổi món liên tục thắng 100% đêm đo với cả 6 loại. Khác biệt chỉ lộ ở người ít nâng cấp và khi tắt chòi đài, đồ cự thú.
2. **Ở hai nhóm đó, Ống thổi và Boomerang yếu rõ.** Ngày 26–45: Ống thổi thắng 8/24, Boomerang 14/24, Ná và Lao 20/24, Nỏ 18/24, Cung 17/24. Thời gian hạ trùm so với Ná: Ống thổi ×1,58, Boomerang ×1,33, Cung ×1,17, Nỏ ×0,98, Lao ×0,89.
3. **Lợi thế dọn đám của Boomerang và Ống thổi không ra tới trận thật.** Sân đo không buff: gấp 5–6 lần Ná (bậc 1–5). Có bàn chế tạo cấp 5 chỉ còn 2,4 và 1,4 lần, vì Ná được nảy. Trong đêm thì cả hai thua Ná.
4. **Tiến hoá có lúc làm yếu đi.** Hiệu ứng mỗi bậc *thay thế* bậc trước. Bậc 6 → 7 mất nổ rộng ở cả 6 loại, Ná và Cung bậc 4 → 5 mất giật lan.
5. **Sát thương độc, cháy không nhận buff** (bàn chế tạo, đồ, nâng cấp, hợp hero). Ống thổi có khoảng một nửa sát thương là độc nên bị tụt lại khi làng mạnh lên.
6. **Tương tác bất thường ở bậc 8:** mỗi lần nảy cũng được đếm là một phát, nên hồn thú "cứ 6 phát" lao ra dày gấp 5 lần. Ná có bàn cấp 5: 20.695 DPS lên nhóm 20, gấp đôi Lao; không bàn chỉ 1.941.
7. **Lực chiến lệch xa số đo:** từ 0,43 đến 1,62 lần trên một mục tiêu; đánh đám đông lệch tới gần 12 lần.
8. **Nỏ không lấn át khi đầu tư ngang nhau.** Nỏ chỉ lấn át nhờ được tặng cấp khi nhận (648 Vỏ Sò, 14 Lõi), thấy rõ ở người hay đổi vũ khí.
9. Không thấy lỗi mức P0 (mất dữ liệu, crash, lợi dụng được).

## 2. Phương pháp đo và giới hạn

### 2.1. Sân đo (điều kiện ngang nhau)

`game/tests/do_vu_khi.gd`, chạy bằng `tools/do_vu_khi.py san`. 3.024 lượt, mỗi lượt 20 giây (kỹ năng: 9 giây).

- Cùng bậc, cùng cấp (bậc *b* = cấp `(b−1)×10+5`), seed 1–3, không nâng cấp, không đồ.
- Bỏ thưởng hợp hero để 6 loại ngang nhau. Bỏ vật cản.
- Tình huống: 1 bia, 1 bia giáp 60, bia chạy vòng, hàng 6, nhóm 5, nhóm 20, vây 50, trùm (giáp 60).
- Biến thể: bàn chế tạo cấp 3 và 5 (bậc 3, 5, 8); kỹ năng cấp 1 và 5 (bậc 1, 3, 5, 8).
- Mang ba món một lúc (bậc 5, tốc độ đánh gốc và tối đa): `tools/do_vu_khi.py ba`, 72 lượt.

### 2.2. Đêm đo (tiến trình thật)

`game/tests/do_vu_khi_dem.gd`, chạy bằng `tools/do_vu_khi.py dem`. 990 đêm: ngày 1, 2, 6, 9, 14, 20, 26, 34, 40, 45 và thêm ba đêm trùm 5, 13, 25; seed 1–3; chỉ mang đúng một vũ khí đang đo, chỉ khi đã mở hợp lệ.

| Nhóm | Cách dựng |
|---|---|
| Bình thường (`chuan`) | bản lưu mẫu của `do_dem._build` |
| Ít farm, ít nâng (`yeu`) | thấp hơn 10 cấp vũ khí, ít cấp hero, nhà thấp một cấp, kỹ năng cấp 1 |
| Tối ưu (`max`) | cấp trần của bậc đang mở, nâng cấp chọn lọc |
| Ưu tiên một món (`don`) | dồn tiền của ba món vào một |
| Đổi món liên tục (`chia`) | chia tiền đó cho mọi món đã mở |
| `khong_lang` | như bình thường, tắt chòi đài và đồ cự thú |

### 2.3. Đo thử phương án

`do_can_bang/b3/script/thu_phuong_an.py` sửa tạm `weapons.json` và `projectile.gd` **trong bản chép ngoài repo**, đo trước/sau, rồi trả lại. Số ở `thu_san.jsonl` (sân, 1 seed) và `thu_dem.jsonl` (276 đêm: ngày 9–40, nhóm yếu và nhóm tắt phòng thủ, 3 seed). Dùng cho cột "tác động" ở mục 10.

### 2.4. Giới hạn

- Bản lưu mẫu là **dựng bằng công thức**, không phải kinh tế của người chơi thật. Tiền kiếm được thật chưa mô phỏng.
- Bot **không biết đổi vũ khí theo tình huống**. "Đổi món" và "ưu tiên một món" chỉ mô phỏng cách chia đầu tư, không mô phỏng thao tác.
- Đêm đo dùng hero mặc định Rốc, nên **Ná được +15%** khi ở ô chính. Tỉ lệ so với Ná trong đêm đo đang bất lợi cho 5 loại kia khoảng mức đó.
- Đêm đo chỉ mang một món. Bộ ba món mới đo ở sân.
- Bia sân đo bất tử nên **không đo được nội tại lây độc khi quái chết** của Ống thổi (đêm đo có).
- "Bia chạy" cho số gần bằng bia đứng (đạn bám mục tiêu), nên không phản ánh quái di chuyển theo bầy.
- **Đêm đo không lặp lại y hệt dù cùng seed.** Chạy lại 120 đêm (Cung, Boomerang, Ống thổi; hai nhóm yếu), chỉ 66 đêm cho cùng kết quả thắng/thua và máu lều. Tổng số thắng lệch: Cung 28 → 31, Boomerang 18 → 16 (trên 42), Ống thổi 10 → 9 (trên 36). Vì vậy chênh dưới khoảng 3–4 trận trên 42 không được coi là khác biệt. Sân đo thì gần như lặp lại y hệt.
- Cột "bình thường… thắng 100%" nghĩa là các nhóm đó **không phân biệt được** 6 vũ khí, không phải 6 vũ khí bằng nhau.

## 3. Thông số hiện tại

Nguồn: `game/data/weapons.json` (`fam`, `fam_rule`), công thức ở `progress.gd:103-108`.

| | Ná | Lao | Cung | Boomerang | Ống thổi | Nỏ |
|---|---|---|---|---|---|---|
| Mở khoá | đầu game | ngày 2 (bàn chế tạo) | hạ trùm vùng 1 | cứu Mèo | hạ Thạch Vương | hạ Gùm |
| Ngày sớm nhất | 1 | 2 | 6 | 9 | 14 | 26 |
| Sát thương gốc | 20 | 30 | 18 | 17 | 15 | 36 |
| Hồi (giây) | 0,8 | 1,6 | 0,85 | 1,6 | 1,8 | 1,5 |
| Sát thương/giây gốc | 25 | 18,8 | 21,2 | 10,6 | 8,3 | 24 |
| Tầm thực tế | 6 m | 6 m | 6 m | 6 m | 6 m | 6 m |
| Bán kính nổ | 0 | 2,0 | 0 | 1,6 | 1,7 | 1,2 |
| Nội tại | phát thứ 5 choáng 0,7s (không lên trùm) | +30% lên đầu đàn, trùm | xuyên thêm 1 con (×0,6) | lượt về trúng lại (×1,2, không chí mạng) | độc lây khi quái chết (2,6 m) | hất văng xa hơn |
| Số con trúng mỗi phát | 1 | cả vùng | 2 | cả vùng + đường về | cả vùng | mục tiêu + vùng (×0,6) |
| Nảy nhờ bàn chế tạo | có | không | có | không | không | có |
| Hero hợp (+15%) | Rốc | Búp | Vèo | Mèo | **không có** | Gấm |
| Kỹ năng | Sỏi khổng lồ | Rừng lao | Mưa tên | Vòng xoáy | Ba hơi độc | Loạt tên xuyên |
| Bậc lúc nhận nếu lấy sớm nhất | 1 | 1 | 1 | 2 (cấp 11) | 3 (cấp 21) | 5 (cấp 41) |
| Giá nâng | **giống hệt nhau**: tới cấp 40 = 576 Vỏ Sò + 9 Lõi; cấp 80 = 2.064 + 38 | | | | | |

Ghi chú: trường `range` trong `weapons.json` không được dùng; mọi vũ khí lấy `progression.target_range = 6` (`combat_controller.gd:33`).

**Hiệu ứng theo bậc** (mỗi bậc chỉ có đúng phần của nó, `data_db.gd:57`):

| Bậc | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|---|
| Thêm | – | hất nhẹ | chậm | giật lan 3 (×0,6) | cháy | nổ rộng +0,7 và đất nóng | viên ngọc (35%) | hồn thú mỗi 6 phát (×2,5) |

Riêng Ống thổi: độc ở mọi bậc; bậc 3 thêm chậm, bậc 5–6 thêm cháy.

## 4. DPS lý thuyết và thực tế

"Công thức" là `hero_dps` mà màn hình lực chiến dùng (`progress.gd:527`). Sân đo, không buff.

| Bậc | Vũ khí | Công thức | Đo 1 bia | Đo trùm giáp 60 | Đo nhóm 20 |
|---|---|---|---|---|---|
| 1 | Ná | 45 | 43 | 27 | 43 |
| 1 | Lao | 58 | 34 | 27 | 436 |
| 1 | Cung | 38 | 38 | 23 | 60 |
| 1 | Boomerang | 30 | 42 | 26 | 268 |
| 1 | Ống thổi | 24 | 31 | 24 | 215 |
| 1 | Nỏ | 61 | 43 | 27 | 169 |
| 5 | Ná | 149 | 162 | 105 | 159 |
| 5 | Lao | 190 | 129 | 107 | 1.651 |
| 5 | Cung | 126 | 140 | 95 | 230 |
| 5 | Boomerang | 99 | 154 | 103 | 1.034 |
| 5 | Ống thổi | 79 | 116 | 97 | 802 |
| 5 | Nỏ | 203 | 160 | 107 | 655 |
| 8 | Ná | 364 | 475 | 300 | 1.941 |
| 8 | Lao | 464 | 366 | 278 | 4.772 |
| 8 | Cung | 308 | 422 | 264 | 1.911 |
| 8 | Boomerang | 241 | 391 | 244 | 2.839 |
| 8 | Ống thổi | 193 | 273 | 225 | 2.202 |
| 8 | Nỏ | 496 | 457 | 286 | 2.797 |

- Trên một mục tiêu không buff, 6 loại khá sát nhau (bậc 5: 116–162). Khác biệt lớn nằm ở đám đông.
- Công thức bỏ qua giáp, độc/cháy, lượt về, nảy, giật lan, viên ngọc, hồn thú và số con thật trong vùng nổ.

**Kỹ năng** (sát thương một lần tung, cấp 5, bậc 5, 1 bia / nhóm 20):

| | Sỏi khổng lồ | Rừng lao | Mưa tên | Vòng xoáy | Ba hơi độc | Loạt tên |
|---|---|---|---|---|---|---|
| 1 bia | 983 | 3.104 | 1.504 | 0 * | 1.504 | 2.084 |
| Nhóm 20 | 21.887 | 19.720 | 30.080 | 18.897 | 6.252 | 18.512 |
| Đo / công thức (1 bia) | 0,50 | 1,02 | 1,04 | – | 6,28 | 1,03 |

\* Vòng xoáy bay bán kính 2,1 m quanh mình, bia đặt cách 3,75 m nên không chạm; lên trùm (thân to) đo được 1.491.

## 5. Đánh boss, dọn quái, bảo vệ làng

### 5.1. Sân đo, bậc 5 và 8, không buff (sát thương/giây)

| Vũ khí | Trùm b5 / b8 | Nhóm 5 b5 / b8 | Nhóm 20 b5 / b8 | Vây 50 b5 / b8 |
|---|---|---|---|---|
| Ná | 105 / 300 | 161 / 1.013 | 159 / 1.941 | 161 / 1.676 |
| Lao | 107 / 278 | 630 / 1.885 | 1.651 / 4.772 | 908 / 2.939 |
| Cung | 95 / 264 | 229 / 1.083 | 230 / 1.911 | 228 / 1.681 |
| Boomerang | 103 / 244 | 468 / 1.264 | 1.034 / 2.839 | 836 / 2.284 |
| Ống thổi | 97 / 225 | 458 / 1.154 | 802 / 2.202 | 685 / 1.858 |
| Nỏ | 107 / 286 | 455 / 1.550 | 655 / 2.797 | 456 / 2.144 |

### 5.2. Có bàn chế tạo cấp 5 (bậc 5)

| Vũ khí | Trùm | Nhóm 20 | Vây 50 |
|---|---|---|---|
| Ná | 105 → 211 | 159 → 866 | 161 → 867 |
| Lao | 107 → 216 | 1.651 → 3.355 | 908 → 1.849 |
| Cung | 95 → 187 | 230 → 1.191 | 228 → 1.212 |
| Boomerang | 103 → 206 | 1.034 → 2.095 | 836 → 1.682 |
| Ống thổi | 97 → **135** | 802 → **1.229** | 685 → **1.048** |
| Nỏ | 107 → 214 | 655 → 2.762 | 456 → 2.353 |

Ba loại "đá" (Ná, Cung, Nỏ) được nảy thêm tới 4 con (`world.gd:333`), nên đám đông tăng 4–5 lần; ba loại còn lại chỉ tăng 1,5–2 lần. Mô tả bàn chế tạo chỉ ghi "Vũ khí +X%".

**Bậc 8, bàn cấp 5** (nơi F9 lộ ra):

| Vũ khí | Trùm | Nhóm 20 không bàn | Nhóm 20 bàn 5 | Tăng | Phần do hồn thú |
|---|---|---|---|---|---|
| Ná | 659 | 1.941 | **20.695** | ×10,7 | 91% |
| Cung | 581 | 1.911 | **16.913** | ×8,9 | 85% |
| Nỏ | 629 | 2.797 | **20.224** | ×7,2 | 70% |
| Lao | 613 | 4.772 | 10.506 | ×2,2 | 25% |
| Boomerang | 537 | 2.839 | 6.245 | ×2,2 | 24% |
| Ống thổi | 354 | 2.202 | 3.856 | ×1,8 | 29% |

### 5.3. Thời gian hạ trùm trong đêm (giây, nhóm bình thường, trung vị 3 seed)

| Ngày | Ná | Lao | Cung | Boomerang | Ống thổi | Nỏ |
|---|---|---|---|---|---|---|
| 5 | 22 | 22 | – | – | – | – |
| 13 | 37 | 31 | 38 | 41 | – | – |
| 25 | 47 | 41 | 58 | 52 | 71 | – |
| 40 | 38 | 33 | 42 | 49 | 53 | 35 |
| 45 | 35 | 30 | 41 | 47 | 55 | 33 |

## 6. Hiệu quả theo tiến trình 45 ngày

Thắng/số đêm · lều thấp nhất trung bình. **Nhóm yếu + tắt phòng thủ làng** (nơi vũ khí quyết định):

| Ngày | Ná | Lao | Cung | Boomerang | Ống thổi | Nỏ |
|---|---|---|---|---|---|---|
| 1 | 6/6 · 100 | – | – | – | – | – |
| 2 | 6/6 · 100 | 6/6 · 100 | – | – | – | – |
| 6 | 6/6 · 96 | 6/6 · 96 | 6/6 · 98 | – | – | – |
| 9 | 3/6 · 32 | 2/6 · 22 | 3/6 · 40 | **0/6 · 2** | – | – |
| 14 | 6/6 · 94 | 6/6 · 88 | 6/6 · 86 | 4/6 · 46 | 4/6 · 47 | – |
| 20 | 5/6 · 61 | 6/6 · 54 | 5/6 · 58 | 3/6 · 21 | **1/6 · 10** | – |
| 26 | 5/6 · 39 | 6/6 · 58 | 5/6 · 31 | **1/6 · 2** | **0/6 · 3** | 5/6 · 37 |
| 34 | 3/6 · 33 | 3/6 · 31 | 3/6 · 34 | 1/6 · 8 | **0/6 · 1** | 2/6 · 18 |
| 40 | 6/6 · 52 | 5/6 · 46 | 3/6 · 34 | 6/6 · 50 | **2/6 · 22** | 5/6 · 40 |
| 45 | 6/6 · 93 | 6/6 · 96 | 6/6 · 86 | 6/6 · 94 | 6/6 · 84 | 6/6 · 92 |

**Bốn nhóm còn lại** (bình thường, tối ưu, ưu tiên một món, đổi món): 12/12 ở mọi ô; lều trung bình thấp nhất 74% (Ống thổi, ngày 40).

Ngày 34 cả 6 loại đều khó với nhóm yếu: đó là đường cong độ khó, không phải riêng vũ khí.

## 7. Chi phí đầu tư và hiệu quả

Giá mỗi cấp giống nhau, khác biệt duy nhất là cấp được tặng khi nhận. Số còn phải trả (Vỏ Sò / Lõi Thú):

| Đích | Ná, Lao, Cung | Boomerang | Ống thổi | Nỏ |
|---|---|---|---|---|
| Cấp 45 (bậc 5) | 744 / 14 | 642 / 12 | 516 / 9 | 96 / 0 |
| Cấp 65 (bậc 7) | 1.486 / 28 | 1.384 / 26 | 1.258 / 23 | 838 / 14 |
| Cấp 75 (bậc 8) | 1.894 / 38 | 1.792 / 36 | 1.666 / 33 | 1.246 / 24 |

- **Cùng tiền, Boomerang và Ống thổi nhận ít hơn trong đêm** (mục 6), dù được tặng một phần cấp.
- **Nỏ rẻ nhất để lên bậc cao.** Nhóm đổi món, ngày 40: cùng ngân sách, Nỏ đạt cấp 62 còn các loại khác 45–51, hạ trùm 38 giây so với 53–76 giây.
- Nhóm ưu tiên một món và đổi món đều thắng 100%, nên không kiểu chơi nào bị phạt nặng.

## 8. Lỗi và điểm bất thường

| # | Mức | Vấn đề | Chỗ trong source | Bằng chứng |
|---|---|---|---|---|
| F1 | P1 | Tiến hoá làm mất hiệu ứng diện của bậc trước, DPS đám đông giảm dù chỉ số tăng | `data_db.gd:57` (`fam_at` chỉ trộn đúng một bậc), `weapons.json` `tiers` | Nhóm 20: Ná cấp 35→45: 287→159; Cung 304→230. Cấp 55→65: Ná 663→345, Lao 3.166→2.643, Cung 698→430, Boomerang 2.003→1.653, Ống thổi 1.998→1.284, Nỏ 1.550→1.089 |
| F2 | P1 | Độc, cháy chỉ nhân theo cấp vũ khí, không nhận bàn chế tạo, đồ, nâng cấp, hợp hero, chí mạng | `projectile.gd:230`, `skill_fx.gd:48`, `cloud.gd:41`, `status_set.gd:45` | Bậc 5, bàn cấp 5, trùm: Ống thổi chỉ +39%, năm loại kia khoảng +100% |
| F3 | P2 | `hero_dps`, `skill_dps` lệch xa thực tế, hiện thẳng lên lực chiến | `progress.gd:527-536` | Mục 4; Ba hơi độc thấp 6 lần (công thức tính 3×11, thực 3×(7+cấp−1)×11); Sỏi khổng lồ cao gấp đôi trên một mục tiêu |
| F4 | P2 | "Mặc tốt nhất" xếp hạng bằng công thức riêng, không tính hiệu ứng bậc, nội tại | `progress.gd:516-517` | Xếp Nỏ > Lao > Ná > Cung > Boomerang > Ống thổi; đúng tương đối với đêm đo, sai với đám đông đứng yên |
| F5 | P2 | Ba món chung một nhịp vung tay 0,16 s, hồi dài đánh trước nên món ở ô chính bị chen mất lượt khi tốc độ đánh cao | `combat_controller.gd:15, 80-83` | Tốc độ tối đa: Ná ô chính 44/66 phát, Cung 47/62, Ống thổi ô chính 28/29 |
| F6 | P2 | Bàn chế tạo cho Ná, Cung, Nỏ nảy thêm con nhưng mô tả không nói | `world.gd:333`, `buildings.json` `bench.desc` | Mục 5.2 |
| F9 | P1 | Lần nảy cũng tăng bộ đếm phát, nên hồn thú (mỗi 6 phát) và choáng của Ná (mỗi 5 phát) kích hoạt dày gấp tới 5 lần; sát thương hồn thú và viên ngọc không giảm ×0,65 theo lần nảy | `projectile.gd:148` (đếm), `:172-173`, `:176`, `:217-223` (nảy gọi lại `_land_fam`) | Ná bậc 8 bàn 5: ném 38 phát, đếm 188 phát; hồn thú 1.598 → 18.788 DPS |
| F7 | P3 | Trường `range` trong dữ liệu vũ khí không được dùng | `combat_controller.gd:33` | Đọc source |
| F8 | P3 | Nội tại Cung luôn xuyên đúng 1 con, khoá `passive.n` không được đọc | `projectile.gd:182-188` | Đọc source; chỉ đáng lưu ý nếu B3.2 muốn chỉnh bằng dữ liệu |

Về công thức B1: `weapon_mult` đúng là một nhóm cộng duy nhất (nâng cấp + đồ + bàn + lò + dân), nhân thêm hệ số cấp và hợp hero ×1,15. Vũ khí **không có** sát thương theo % HP nên giới hạn % HP không liên quan. Tương tác bất thường duy nhất đo được là F9. Phản ứng dầu + lửa không xảy ra vì không vũ khí nào của chế độ này gây dầu.

## 9. Vai trò đề xuất cho từng vũ khí

| Vũ khí | Vai trò | Điểm mạnh | Điểm yếu | Hiện trạng |
|---|---|---|---|---|
| Ná | Đa dụng đầu game, bắn tỉa | nhịp nhanh, choáng, nảy mạnh khi có bàn | không có bàn thì gần như chỉ đánh từng con | Ổn tới bậc 7; bậc 8 quá tay vì F9 |
| Lao | Đập đám và đầu đàn | diện lớn nhất, +30% trùm | chậm, đánh quái lẻ thấp thứ nhì | Đang mạnh nhất, gần như không có điểm yếu |
| Cung | Bắn xuyên hàng | kỹ năng Mưa tên dọn đám tốt nhất khi lên cấp 5 | đòn thường dọn đám kém nhất | Vai "xuyên" mờ nhạt |
| Boomerang | Quét đám quanh mình | trúng hai lượt, diện rộng | đường về phụ thuộc chỗ mình đứng, bay chậm | Dưới mức trong đêm |
| Ống thổi | Bào mòn trùm, quái giáp cao; lây độc đám | độc xuyên giáp | độc không ăn buff, không hero hợp, nhịp chậm nhất | Vai trùm chưa thành vì F2 |
| Nỏ | Đẩy lùi, chặn cửa làng | hất xa, nổ, nảy | chậm | Ổn; lợi thế đến từ cấp tặng |

**Trả lời thẳng các câu hỏi của yêu cầu:**

| Câu hỏi | Trả lời |
|---|---|
| Loại nào mạnh, yếu bất thường? | Yếu: Ống thổi, sau đó Boomerang. Mạnh: Lao (nhẹ); Ná, Cung, Nỏ ở bậc 8 có bàn cấp cao (F9) |
| Loại nào vô dụng sau khi mở loại mới? | Không. Ngược lại, Boomerang và Ống thổi lúc mới mở yếu hơn Ná, Lao đang có |
| Loại nào dùng được từ đầu đến cuối? | Ná, Lao, Cung. Cả 6 loại đều thắng ngày 45 |
| Nỏ có làm loại cũ mất giá? | Không khi đầu tư ngang (ngang Ná, sau Lao). Có lợi thế với người ít đầu tư nhờ cấp tặng |
| Boomerang đủ lợi thế đông quái? | Ở sân: có, gấp 6 lần Ná khi không buff, còn 2,4 lần khi có bàn cấp 5. Trong đêm: không thấy |
| Ống thổi có vai riêng đánh boss? | Chưa. Không buff đã kém Ná 8–25% lên trùm; trong đêm hạ trùm chậm nhất |
| Ná, Lao còn giá trị cuối game? | Có, cả hai đứng đầu |
| Có tương tác gây sát thương bất thường? | Có, F9: nảy × hồn thú ở bậc 8 |
| Loại nào khác xa mô tả? | Ba hơi độc (mạnh hơn lực chiến tính), Ná/Cung/Nỏ có nảy không ghi, các bậc mất hiệu ứng cũ |
| Lực chiến phản ánh đúng? | Không (F3) |
| Chi phí tương xứng? | Không với Boomerang, Ống thổi (mục 7) |

## 10. Đề xuất thay đổi (CHƯA áp dụng)

Cột tác động là **số đo thử** (mục 2.3) trừ khi ghi "chưa đo". Bậc sân đo: bậc *b* cấp 5.

| # | Mức | Hiện tại | Đề xuất | Lý do | Tác động đo được | Rủi ro |
|---|---|---|---|---|---|---|
| – | P0 | – | Không có | Không thấy mất dữ liệu, crash hay lợi dụng | – | – |
| D1 | P1 | Độc, cháy nhân theo `fam_k` | Nhân theo `weapon_mult` (nhận buff như đòn thường), sửa ở `_strike` | F2 | Ống thổi, đêm nhóm yếu: 9 → **25/36** trận; trùm ngày 25: 88 → 64 giây. Trùm sân bậc 5 bàn 5: 134 → 214 (Ná 211) | Cháy bậc 5–6 của năm loại kia cũng tăng nhẹ. Khói và kỹ năng dùng chỗ gán khác, cần quyết có sửa cùng không |
| D2 | P1 | Lần nảy tính là một phát | Chỉ phát ném gốc được đếm; viên ngọc giảm theo lần nảy | F9 | Bậc 8 bàn 5 nhóm 20: Ná 20.712 → 5.433, Cung 16.918 → 5.706, Nỏ 20.213 → 9.151. Một mục tiêu không đổi. Bậc 7: −9% đến −20% | Người chơi bậc 8 thấy yếu đi rõ. Ná, Cung xuống dưới Lao (10.506) khi dọn đám |
| D3 | P1 | Bậc 7 về lại bán kính gốc | Bậc 7 giữ bán kính nổ của bậc 6 (chỉ sửa dữ liệu) | F1 | Nhóm 20: Ná 348 → 788, Lao 2.643 → 3.633, Cung 433 → 827, Boomerang 1.686 → 2.335, Ống thổi 1.284 → 2.358, Nỏ 1.093 → 1.839. Cả 6 loại hơn bậc 6 (so cách nhau 10 cấp) | Ngay lúc vừa tiến hoá có thể vẫn hụt nhẹ vì mất đất nóng, cần test riêng. Lao vốn mạnh cũng được lợi. Nên làm cùng D2 |
| D4 | P1 | Ná, Cung bậc 5 mất giật lan | Bậc 5 giữ giật lan 2 con (chỉ sửa dữ liệu) | F1 | Nhóm 20: Ná 158 → 359 (bậc 4: 287), Cung 232 → 405 (bậc 4: 304). Một mục tiêu không đổi | Cộng với nảy của bàn chế tạo: chưa đo |
| D5 | P2 | Boomerang gốc 17 | 20 | Yếu trong đêm | 16 → 23/42 trận; Ná 31/42. Có tăng nhưng chưa đủ | Chữa phần ngọn: chưa rõ nguyên nhân (mục 11.1) |
| D6 | P2 | Lực chiến dùng `hero_dps`, `skill_dps` cũ | Tính đúng số phi tiêu của Ba hơi độc, mảnh sỏi, lượt về, độc và hiệu ứng bậc | F3 | Chưa đo. Không đổi sát thương thật | Số lực chiến của mọi người nhảy, cần đổi một lần |
| D7 | P2 | Hồi dài đánh trước | Món ô chính được ưu tiên khi cùng sẵn sàng | F5 | Chưa đo. Hiện Ná ô chính mất 33% số phát ở tốc độ tối đa | Món phụ chậm sẽ ra ít hơn |
| D8 | P2 | Bàn chế tạo ghi "Vũ khí +X%" | Ghi thêm "Ná, Cung, Nỏ nảy thêm N con" | F6 | Chỉ đổi chữ | Tràn chữ: phải qua test màn |
| D9 | P2 | Ống thổi không có hero hợp | Chọn một hero, hoặc giữ nguyên và ghi rõ là chủ ý | Loại duy nhất không bao giờ có +15% | Chưa đo | Trùng hero với vũ khí khác |
| D10 | P3 | Lao 30, Cung 18, Ống thổi 15 | **Giữ nguyên** | Đề xuất cũ (Lao 28, Cung 19, Ống thổi 17) đo trước B1. Chỉnh sát thương gốc không chữa đúng nguyên nhân | Cung 20: 31 → 31/42, không khác. Ống thổi 17: 9 → 13/36, kém xa D1. Lao 28: chưa đo thử | Lao có thể cần xem lại sau D1–D4 |
| D11 | P3 | `range`, `passive.n` không được đọc | Xoá hoặc nối vào code | F7, F8 | Không đổi trận đánh | – |

**Đề nghị cho B3.2:** làm D1, D2, D3, D4, D8. D5 chờ tìm nguyên nhân. D6, D7, D9 cần bạn chọn. Không đề xuất đổi giá nâng cấp hay cấp tặng của Nỏ: số đo chưa cho thấy hại.

## 11. Chưa đủ dữ liệu để kết luận

1. **Vì sao Boomerang mạnh ở sân mà yếu trong đêm.** Giả thuyết chưa kiểm: quái đến theo hàng thưa, điểm rơi và đường bay về trượt mục tiêu đang chạy. Cần ghi số con trúng mỗi phát trong đêm.
2. Giá trị của choáng (Ná), hất văng (Nỏ), làm chậm (bậc 3): chỉ thấy gián tiếp qua thắng/thua.
3. Lây độc khi quái chết đóng góp bao nhiêu.
4. Đổi vũ khí theo tình huống và chơi ba món trong đêm.
5. Người chơi thật kiếm đủ tiền để đạt các mốc cấp đã giả định hay không.
6. Ảnh hưởng của hero khác Rốc trong đêm.
7. Vòng xoáy có lúc tự tung khi quái còn ngoài tầm chạm (tự tung ở 3,2 m, tầm chạm khoảng 3 m).

**Backlog ngoài phạm vi (ghi lại, chưa sửa):** đổi được kết quả rương Ngọc khi thoát giữa ngày; boss vùng 5 đã gục nhưng lều sập vẫn tính thua; nguy cơ lệch kinh tế gỗ, đá, Vỏ Sò; hiệu quả thật của tượng Trái Tim; phục hồi sau nhiều lần thua boss; ghi chú hoàn cấp dư của rương miễn phí chưa đúng; generator chưa nguyên tử khi mất điện.

## 12. Phương án B3.2 và regression

Thứ tự, mỗi bước một commit để dễ lùi:

1. **D2** (đếm phát) trước, vì nó đổi mặt bằng bậc 8.
2. **D3, D4** (dữ liệu bậc).
3. **D1** (độc, cháy theo buff).
4. **D8** (chữ), rồi D6, D7, D9 nếu được duyệt.
5. Đo lại toàn bộ bằng `tools/do_vu_khi.py`, so với số ở `do_can_bang/b3/`. **Chưa đo các phương án khi làm cùng lúc**, nên bước này bắt buộc.

Test mới cần có:

- Ném 6 phát có nảy: hồn thú ra đúng một lần; choáng đúng phát thứ 5.
- Với cả 6 loại: DPS nhóm 20 ngay sau tiến hoá không thấp hơn ngay trước (mọi mốc bậc).
- Độc, cháy tăng đúng theo bàn chế tạo, đồ, nâng cấp; không cộng dồn; không vượt mức một nguồn.
- Bản lưu cũ mở được, cấp và tiền không đổi.
- Lực chiến không giảm khi nâng cấp (nếu làm D6).

Chạy lại: 40 phần regression (`rules b1 b2 b4 b41 b42 world`, `rua 1–26`, 7 phần thú và cuối game), `tools/test_sinh.py`, đêm trùm 5/13/25/40/45 cho cả ba nhóm người chơi của B2.

Mốc chấp nhận đề nghị: nhóm bình thường vẫn thắng 100%; ở nhóm yếu, không loại nào kém Ná quá 6 trận trên 42 (gấp đôi độ nhiễu đã đo); không loại nào vượt Lao quá 1,5 lần khi dọn nhóm 20 cùng bậc, cùng bàn.
