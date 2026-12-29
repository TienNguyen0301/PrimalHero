# B4.3.1 — Economy, Progression & Endgame (Agent E)

> **Ghi chú của Lead (không phải nội dung agent viết):** P2 và E-4 (bật lại câu hướng dẫn) **trái quyết định ngày 25/12/2026** là không hiện dải chữ, nên bị loại. Nhãn bot: `lo` là ngày nào cũng về trễ, `nhat` là về sớm; không phải "farm ít" và "tối ưu". Bản thống nhất: [B43_MASTER_DESIGN_PROPOSAL.md](../B43_MASTER_DESIGN_PROPOSAL.md).

## 1. Baseline SHA

`65bcf4a60535d7fd66f05ba711243eef577dba67` (bản chụp chỉ đọc). Không chạy Godot, bot, bộ đo. Số mới trong báo cáo là do script Python đọc JSON và log `docs/do_can_bang/b4/chuoi/sau_b4/`.

## 2. Phạm vi

- Chế độ Lưng Rùa: nguồn nhận, nơi tiêu, tiến trình 45 ngày, mở khoá, onboarding, mục tiêu, Endgame, thương mại hoá, exploit.
- Đầu vào: Agent A, B, C, D (chưa duyệt; phần tôi dựa vào đã tự kiểm, chỗ lệch ghi ở mục 5.4).
- Chỉ cấu trúc kinh tế. Không đề xuất số cân bằng cuối; mọi số đề xuất là khởi điểm cho B5.
- **Bot không phải người.** Log đo trước B4.1, B4.2, B3.2.

## 3. Hiện trạng thực tế

### 3.0. Nhiệm vụ → mục trả lời

| Nhiệm vụ | Mục |
|---|---|
| 1 Nguồn × tiền tệ, nơi tiêu | 3.1, 3.2 |
| 2 Tiến trình 45 ngày | 3.3 |
| 3 Ba nhóm người chơi | 3.4 |
| 4 Tốc độ mạnh lên, mở khoá, trần | 3.5 |
| 5 Dư, thiếu, mất giá trị | 5.1 |
| 6 Lịch mở hệ thống, gộp A–D | 7.1, 7.2 |
| 7 Onboarding | 3.6, 7.3 |
| 8 Mục tiêu ngắn, trung, dài | 7.4 |
| 9 Chơi lại, quay lại | 3.7, 7.5 |
| 10 Endgame | 3.8, 7.6 |
| 11 Endgame trong roadmap | 7.7 |
| 12, 13 Thương mại hoá, không paywall | 3.9, 7.8 |
| 14 Exploit B4.1, B4.2 | 5.2 |

### 3.1. Nguồn × tiền tệ (FACT)

Gỗ, đá (G/Đ), Vỏ Sò (VS), Ngọc (Ng), Lõi Thú (Lõi), điểm kỹ năng (SP), XP, cấp trang bị (TB).

| Nguồn (tần suất) | G/Đ | VS | Ng | Lõi | SP | XP | TB |
|---|---|---|---|---|---|---|---|
| Mỏ trong rừng (mỗi ngày) | nhiều | | | | | | |
| Quái ngày | ít | có | | | | có | 2%/con |
| Đầu đàn (tối đa 1 mỗi chuyến), quái canh | có | có | | khi hết loại mở | | có | 1 lần rơi |
| Rương bản đồ (lối dữ, ngày tự do) | 12+12 | 20 | | như trên | | | 1 |
| Đêm thắng (`night_pay`) | | 15 + 3×ngày | mốc ngày | | +1 | quái đêm | |
| Trùm (5 lần) | | nhiều | 20 | 1 | +1 | có | +3 |
| Mục tiêu ngày (2) | | 8 mỗi cái | | | | | |
| Nhiệm vụ ngày (3) | | 8+6+8 | 2 | | | | |
| Bảy đêm giữ làng | 60+60 | 55 | 8 | | | | rương pha lê |
| Quà "ngày" (theo ngày trong game) | 15+15 | 25/15/15/20 | 3 mỗi 4 quà | | | | |
| Sự kiện (≈5–6 cả game) | rơi gấp rưỡi (bão) | trăng đỏ gấp đôi, làng hoang 40 | 3 / 5 | qua rương | | | có |
| Dân gom, quái con | có | | | | | | |
| Chuồng thú (mỗi sáng) | | cấp dư | | | | | 1–2 lần rơi |
| Mở cổng bậc (7 lần) | | | | 38 | | | |
| Lên cấp bàn 2–5 | | | | 4 | | | |
| Lên cấp hero hết lựa chọn | | 20 | | | | | |
| Cửa hàng ngày | mua bằng VS | gói 120 (mua bằng Ng) | | mua VS | mua VS | | mua |
| Lái buôn | 60+60 | | | mua VS | mua VS | | mua |
| Rương gỗ (30 VS; 1 quảng cáo/ngày), pha lê (30 Ng) | | cấp dư | | | | | có |
| Lò rèn (30 G + 20 Đ, tăng tới ×3) | tiêu | cấp dư | | mỗi lần thứ 3 | | | có |
| Gói tiền thật (mua thử) | | 300 (tân thủ) | 50–650 | | | | +9 |

Dẫn: `game/data/shop.json`, `turtle.json` (`tables`, `events`, `chest`), `buildings.json` (`forge`, `pen`); `progress.gd:288-331, 621-703`; `turtle_world.gd:501, 691-709, 862-885, 1038-1062`.

### 3.2. Nơi tiêu (FACT giá; ESTIMATE tổng = cộng theo dữ liệu)

| Tiền | Nơi tiêu | Tổng để tiêu hết | Hữu hạn? |
|---|---|---|---|
| Gỗ | 14 công trình cấp 5; tiến hoá trang bị; đồ cự thú; Lò rèn; sửa | 9.750 + 1.140 + 100 | Lò rèn vô hạn |
| Đá | như trên | 10.000 + 1.140 + 1.090 | Lò rèn vô hạn |
| Vỏ Sò | vũ khí 2.064/món; trang bị 5.024; đồ cự thú 4.930; thú 450/con (9.450 cả 21); rương gỗ; cửa hàng | 3 vũ khí: ≈16.600; 6 vũ khí + 21 thú: ≈31.800 (cận trên, chưa trừ cấp được tặng) | Rương gỗ vô hạn |
| Lõi | tiến hoá vũ khí 38/món | 6 món 228, trừ cấp tặng ≈207 (Agent C §5.1) | Hữu hạn |
| SP | 6 kỹ năng × 4 cấp | 24 | Hữu hạn |
| Ngọc | 6 ngoại hình 400 + 3 skin 260; rương pha lê; đổi VS 10→120 | 660 | Rương vô hạn |
| XP | 35 lượt chọn nâng cấp | cấp ≈36 | Sau đó 20 VS/cấp |

### 3.3. Tiến trình 45 ngày

FACT theo code, giả định không kẹt trùm, cứu đúng ngày.

| Ngày | Mở mới | Kinh tế (bot `thuong`, VS/ngày, ESTIMATE từ log) | Ghi chú |
|---|---|---|---|
| 1–5 | chạy, đánh, bàn, Lao, chòi, rào, kho; ngày 3 chọn đường + đồ cự thú; ngày 4 đặt dân | ≈75 | gỗ đá thiếu |
| 6 | **dồn:** cự thú mới, vùng mới, Cung, 2 ô Lều dân + Chuồng, Lán gỗ + Mỏ đá, tiến hoá, lưng rộng, quà 75/60 | ≈200 | điểm nghẽn chú ý |
| 7–13 | đồ cự thú thứ 4–5; Boomerang (cứu Mèo, ngày 9); đổi hero (ngày 11) | ≈200 | |
| 14–25 | **dồn ở 14:** Tê Tê, Ống thổi, Bếp, Đài, Giày đá, than rơi. Ngày 18 sự kiện; 19 cứu Vèo; 20 Nỏ xương | ≈340 | cổng bậc 5 (19), 6 (25) |
| 26–40 | **dồn ở 26:** Ba Sừng, Nỏ, Lò rèn, Lò gạch, đồng minh, Vương miện, lửa. 33 cứu Gầm, Tháp đồng | ≈500–550 | dài 15 ngày, giữa đoạn 27–32 và 34–39 ít thứ mới |
| 41–45 | Rồng, Tượng Tim, bậc 8 | ≈420–450 | không chọn đường, không sự kiện |

- Cổng bậc: ngày 5, 9, 13, 19, 25, 33, 40 (`weapons.json` → `fam_rule.gate`).
- **Sự kiện (chốt số, ESTIMATE tính chính xác):** ngày đủ điều kiện 18, 20–24, 27–32, 34–39 (18 ngày; `tribe.gd:66-69`, `:115-121`, `unlocks.json` `event.day=18`), sự kiện đầu ở ngày 18, giãn đều 3/4/5. Kỳ vọng **5,7**; 5 lần 36%, 6 lần 60%, 7 lần 4%. Chốt: **5–6 sự kiện**, không phải 4–5 (Agent A §3.3); "5–7" của Agent B §3.6 đúng biên. Kẹt trùm không làm tăng (ngày trùm không chọn đường).

### 3.4. Ba nhóm người chơi

**Cảnh báo về nhãn bot (FACT `bot_rua.gd:4, 129-133`):** `thuong` = thấy mũi tên đỏ thì về; `nhat` = về sớm khi còn 40 giây (có tiêu SP, chọn hero Mèo); `lo` = **ngày nào cũng trễ**. Vì vậy `nhat` **không phải người tối ưu** (kiếm ít hơn `thuong`), còn `lo` là "bất cẩn, mất 30% mỗi chuyến" chứ không phải "ít farm". Không bot nào mua rương hay dùng cửa hàng.

| Chỉ số (ESTIMATE từ log) | `thuong` (3 chuỗi) | `nhat` (2) | `lo` (2, một dừng ngày 40) |
|---|---|---|---|
| VS kiếm cả chiến dịch | 15.150–16.180 | 12.560–13.060 | 14.580; (11.190 tới ngày 39) |
| VS dư cuối | 1.328–1.825 | 373–626 | 1.881–2.191 |
| Đá dư cuối | 682–990 | 17–35 | 3–12 |
| Gỗ dư cuối | 8–49 | 10–77 | 1–75 |
| Tổng cấp trang bị cuối (trần 320) | 220–300 | 200–220 | 120–190 |
| Tổng cấp công trình | 38 | 34–35 | 31–33 |
| Cấp hero | 25–27 | 22–23 | 22–24 |
| Ngọc dư cuối | ≈317–326 | ≈316–322 | ≈280–329 |

Đánh giá theo người thật (HYPOTHESIS, cần người chơi thử):

| Nhóm | Có qua được không | Rủi ro cảm nhận |
|---|---|---|
| Ít farm, thư giãn | Bot `lo` phần lớn qua; một chuỗi thua 121 lần ở vùng 4 | Kẹt trùm vùng 4 và không được chỉ cách gỡ |
| Bình thường | Qua, dư đá và VS từ vùng 4 | Cuối game "có tiền mà không biết làm gì" |
| Tối ưu (mua rương, xây đủ, không lấy Đá Tim để cày) | Vượt xa: xem 5.2 E3, E9 | Trang bị chạm trần cổng ngay khi mở; hết mục tiêu |

### 3.5. Tốc độ mạnh lên và thời gian đạt trần (log, 7 chuỗi)

| Mốc | Ngày |
|---|---|
| Đủ 4 ô trang bị (bậc 1) | 4–6 |
| Đủ 6 loại vũ khí | 26 (cả 7) |
| Vũ khí đầu tiên cấp 80 | 41–42 (6 chuỗi tới ngày 41) |
| Cả 4 ô ≥ cấp 61 | ngày 40, chỉ 1/7 |
| Cả 4 ô cấp 80 | chưa chuỗi nào |
| Bàn cấp 5 | 24–32 |
| Chuồng cấp 2 / cấp 3 | 9–20 / 24–46; không chuỗi nào tới 4 |
| Mọi công trình cấp 5 | chưa chuỗi nào |

Kết luận: **món mới** hết sớm (ngày 26), **cấp** thì chưa hết trong 45 ngày. Đồng ý Agent C §5.1. Lực chiến tăng ≈ 600 (ngày 6) → 4.000 (ngày 26) → 10.000–13.700 (ngày 45).

### 3.6. Onboarding đang có (FACT)

- **Câu hướng dẫn của coach không bao giờ hiện.** `TurtleCoach.say()` chỉ đặt `_hold`, không gọi lớp cha (`turtle_coach.gd:3-8`); mọi chuỗi trong `_line()` và cảnh báo né trong `_dodge` đều câm. Còn lại: bàn tay kéo mẫu (bước 0), hai mũi tên, vạch số mét.
- Dạy bằng: thoại theo ngày (`turtle.json` → `talk`, ví dụ `m1`–`m5`, `c1`, `c6`, `d1`, `e1_4`), dòng `hint` rải rác (bao đầy, lưu buổi sáng, sắp hoàng hôn), thẻ nhặt đồ khi mở thú, đồ, skin.
- Không tìm thấy lời giới thiệu cho: tiến hoá, kỹ năng và SP, đổi cự thú, Lò rèn, nhiệm vụ ngày, Bảy đêm, sự kiện (có `text` trên thẻ chọn đường).
- Cột phải hiện "Ưu đãi", "Nạp ngọc" ngay từ sáng ngày 1, sau khi người chơi đã chạy được (`turtle_hud.gd:41-52`).

### 3.7. Quay lại game (FACT)

Không tìm thấy đồng hồ thật nào trong `game/scripts` (không có `get_unix_time`, `get_date`). "Quà mỗi ngày", nhiệm vụ ngày, hàng đổi, giới hạn quảng cáo đều tính theo **ngày trong game** (`progress.gd:621, 658`; `tasks.gd:5`; `tribe.gd` `ad_ok`). Một ngày trong game ≈ 2–2,5 phút (Agent B §3.4). Hệ quả: chơi liền bao lâu cũng nhận đủ; **không có lý do quay lại ngày mai**, ngoài cốt truyện còn dở.

### 3.8. Sau ngày 45 code đang có gì (FACT)

| Phần | Hiện trạng | Dẫn |
|---|---|---|
| Vào | `stage()==6` sau trùm cuối; gặp Hươu Thần; một thoại `g9` | `tribe.gd`, `turtle_world.gd:516-517` |
| Bản đồ săn | `free_def`: 5 bố cục vùng 1, 4 màu xanh, lật ngày chẵn, seed theo ngày; việc = 1 trong 3 + mở rương | `tribe.gd:157-178` |
| Đồ mọc sẵn | ≈135–165 gỗ+đá mỗi ngày lối an toàn (ESTIMATE: 76–101 × 1,15 + 24 mỏ nhỏ), **khoảng một nửa** vùng 5 (273–329, Agent A §3.2) | `turtle.json`, `zones.gd:69-75` |
| Chọn đường, sự kiện | có lại mỗi ngày | `tribe.gd:66-69` |
| Đêm | `nights.after`, to thêm trong 10 ngày (tới ×1,45) rồi đứng yên; không trùm | `tribe.gd:220-222` |
| Thưởng đêm | VS = 15 + 3×ngày, **tăng mãi**; Ngọc +10 mỗi 5 ngày | `progress.gd:700-703` |
| Còn để làm | xây nốt (bot `thuong` seed 7 còn thiếu ≈7.300 gỗ, 8.200 đá); 3 vũ khí phụ; cấp thú; trang bị tới 80; ngoại hình 660 Ngọc | ESTIMATE |
| Không có | mục tiêu mới, màn tổng kết, bản đồ cho ngày 46+ (Bản đồ dừng ở 45), trùm, bộ sưu tập, chơi lại | `journey_screen.gd` |

Chỗ cạn: nội dung mới hết ngay ngày 46; đêm hết tăng ≈ ngày 55; ngoại hình hết ≈ ngày 90–100 (ESTIMATE ≈6–7 Ngọc/ngày: mốc 2, nhiệm vụ 2, Bảy đêm 1,1, quà 0,75); xây kín cần thêm cỡ 70–100 ngày (ESTIMATE, độ tin thấp). `talk` và kịch bản (`docs/KICH_BAN_LANG_TREN_LUNG_RUA.md:60-65`) hứa Hành trình mới, Đêm vô tận, Mùa: **chưa có code nào**.

### 3.9. Thương mại hoá hiện có (FACT)

| Thứ | Hiện trạng |
|---|---|
| Quảng cáo thưởng | giả lập 3 giây (`services.gd:11`); 5 chỗ: `chest`, `double`, `lost`, `mend`, `wait`; mỗi chỗ 1 lần **mỗi ngày trong game** |
| Gói tiền thật | mua thử, luôn thành công, không trừ tiền (`services.gd:20`): tân thủ 49k (80 Ngọc, 300 VS, +9 cấp TB), gỡ quảng cáo 79k, Ngọc 25k/129k/249k |
| Trang trí | 3 skin + 6 ngoại hình bằng Ngọc; 5 skin mở theo tiến trình |
| Bán sức mạnh | **Có, tuỳ chọn:** tân thủ tặng +9 cấp; Ngọc → rương pha lê (+15–27 cấp) và → Vỏ Sò (10 → 120) |
| Paywall | không có; chiến dịch không cần mua (bot qua mà không mua) |

Trần "mỗi ngày trong game" cho phép tối đa 5 quảng cáo mỗi 2–2,5 phút, lỏng hơn ý "1 lần mỗi ngày" trong `docs/KE_HOACH_TONG_QUAN.md:48` nếu hiểu là ngày thật.

## 4. Dẫn chứng source

| # | Nhận định | Vị trí |
|---|---|---|
| S1 | Chế độ rùa chỉ ghi ảnh chụp đã `commit` | `game/scripts/progression/progress.gd:44-55` |
| S2 | Chỉ ngoại hình Ngọc và gói mua được chép sang ảnh chụp | `progress.gd:480` (`settle`), `buy_look`, `buy_pack` `:689` |
| S3 | `open_chest` không `settle` | `progress.gd:664-678` |
| S4 | Thua trùm thì `commit()` cả XP, VS vừa nhặt | `game/scripts/turtle/turtle_world.gd:691-713` |
| S5 | Chuẩn bị thêm: về sáng cùng ngày, dựng bản đồ mới, có đầu đàn | `turtle_world.gd:723-726`, `tribe.gd` `prep_def`, `turtle_world.gd:829-843` |
| S6 | Đêm trùm chỉ có khi đã mang Đá Tim về (vùng 1–4) | `tribe.gd:183-184` |
| S7 | Thất bại ba đêm vây: tính lại từ đêm 1, không phá làng | `tribe.gd:47`, `turtle_world.gd:711` |
| S8 | Thưởng đêm theo ngày, không trần | `progress.gd:700-703`, `shop.json` `earn` |
| S9 | Coach câm | `turtle_coach.gd:3-8` |
| S10 | Sự kiện chỉ ngày chọn đường | `tribe.gd:115-121` |
| S11 | Sau chiến dịch | `tribe.gd:157-178, 220-222` |
| S12 | Cột "Ưu đãi, Nạp ngọc, Quà ngày" | `turtle_hud.gd:41-52` |
| S13 | Quảng cáo | `turtle_main.gd:42-46`, `night_screen.gd:21-27`, `shop_screen.gd:62` |
| S14 | Vỏ Sò/Lõi/SP mua được cả khi không còn chỗ dùng | `trader_screen.gd:9-19`, `progress.gd` `deals`/`buy_deal` |

## 5. Vấn đề phát hiện

### 5.1. Dư, thiếu, mất giá trị

| Tài nguyên | Tình trạng | Nguyên nhân thật | Nhãn |
|---|---|---|---|
| Gỗ | thiếu suốt chiến dịch | nhà cửa, tiến hoá trang bị, Lò rèn cùng ăn | FACT (log; tài liệu §13.3) |
| Đá | thiếu đầu game, dư lớn từ vùng 4 (`thuong`) | Lò rèn cần gỗ:đá 3:2 nên gỗ cạn trước | ESTIMATE |
| Vỏ Sò | dư 1.300–2.200 cuối game | **bị khoá, không phải thừa tuyệt đối:** bot còn nhiều chỗ tiêu (trang bị, 3 vũ khí phụ, thú) nhưng kẹt gỗ đá và chỉ nâng 3 vũ khí đang cầm | ESTIMATE (3.2 so 3.4) |
| Lõi | khan, đúng vai trò cổng | | FACT |
| SP | dư ≈20 ở ngày 45 (≈45 đêm thắng, cần 24) | mỗi đêm +1, không trần | ESTIMATE; đúng như Agent C §3.4 |
| Ngọc | bot để ≈320, chỉ đủ nửa bộ ngoại hình | chỉ có ngoại hình và rương | FACT |
| XP | chưa dư trong 45 ngày (cấp 22–27/36) | | ESTIMATE |

Phần thưởng mất giá trị: điểm kỹ năng ở cửa hàng (120 VS) và lái buôn (80 VS) vẫn bán khi đã tối đa; Lõi mua bằng VS khi mọi vũ khí cấp 80; đồ rơi khi 4 ô đầy chỉ còn VS lẻ; Vỏ Sò sau khi hết chỗ tiêu; gỗ đá sau khi xây xong chỉ còn Lò rèn (ra đồ đổi lại thành VS/Lõi): vòng kín không đích.

### 5.2. Exploit và vấn đề đã ghi ở B4.1, B4.2

| ID | Vấn đề | Còn đúng ở baseline? | Đề xuất cấu trúc (PROPOSAL) |
|---|---|---|---|
| E1 | Rương Ngọc đổi kết quả bằng thoát game | **Còn, và rộng hơn:** rương gỗ 30 VS, rương quảng cáo, rương pha lê miễn phí của Bảy đêm cũng quay lại được; với Ngọc mua tiền thật là quay lại rương trả tiền (S1–S3) | RNG cục bộ theo `(seed lưu, loại rương, số đã mở)`, lưu bộ đếm trong ảnh chụp: tải lại ra đúng món. Không cần commit giữa ngày. Đồng ý Agent A §7.5 |
| E2 | XP, VS cộng dồn khi đánh lại trùm | **Còn** (S4). Lượng nhỏ (doc §14.3: ≈7 VS, 30 XP mỗi lần vùng 1) | Ở đêm trùm: ảnh chụp XP/ví lúc vào đêm, thua thì trả về; hoặc chấp nhận. Đề xuất chấp nhận trước Alpha, B5 xét |
| E3 | Lõi cày được qua Chuẩn bị thêm | **Còn** (S5): mỗi lượt một đầu đàn chắc chắn ra vũ khí hoặc 1 Lõi | Đầu đàn chỉ cho Lõi **một lần mỗi ngày trong game** (cờ theo ngày); vẫn rơi trang bị, gỗ đá |
| E4 | Hồi phục sau nhiều lần thua trùm | **Đã có đường gỡ** (`prepare`, không giới hạn, không tăng khó). Còn thiếu: không chỉ nên nâng gì; dân và chuồng tắt khi chuẩn bị | Sau 2 lần thua: mũi tên/huy hiệu vào món rẻ nâng được, công trình đỡ nhất. Không nerf tự động, không bán đường tắt |
| E5 | Gỗ đá thiếu, VS dư từ vùng 4 | **Còn** (log) | Thêm chỗ tiêu VS gắn mục tiêu (cấp thú theo vai, đổi biến thể), một quầy đổi VS→gỗ có trần ngày (hàng đổi đã có 40 gỗ/18 VS, một lần/ngày: nâng số lượng theo vùng). Số để B5 |
| E6 | Trái Tim (hiểu là Tượng Tim) ít giá trị | **Còn** (tài liệu §13.7: 1.500/1.500, dùng 5 ngày, đêm 45 có hay không đều thắng) | Coi là **công trình Endgame**: giữ giá, công dụng thật ở đêm thử thách; không tăng sức chiến dịch |
| E7 | Hoàn dư rương miễn phí không trần | **Còn theo thiết kế** (`cap=-1`), tối đa ≈ 117 VS/quảng cáo/ngày; không thành vòng lời vì không trả gì | Giữ. Chỉ cần E1 để khỏi quay lại |
| E8 | Hươu Thần không có đêm nào trong chiến dịch | **Đúng** (cần `won5`); **có** đêm sau 45 (Agent D §7.8 đúng, câu trong lời giao "chưa có đêm nào" chỉ đúng cho 45 ngày) | Giữ làm phần thưởng kết; vai chính là làng Endgame |
| E9 (mới) | Không mang Đá Tim về thì ngày trùm lặp vô hạn, đêm vẫn trả 15 + 3×ngày tăng mãi, SP, mốc Ngọc, Bảy đêm | S6, S8; FACT theo code, chưa chạy thử | Từ ngày quá hạn: thưởng đêm đóng băng theo ngày tiến độ (`script_day`) thay vì `day` |
| E10 (mới) | Vùng 5: cố ý thua đêm vây thứ 3 rồi lặp, mỗi vòng 2 đêm có thưởng, không bị phạt | S7, S8; FACT theo code | Cùng cách E9 |
| E11 (mới) | Vỏ Sò/Ngọc mua món vô dụng (SP, Lõi đã tối đa) | S14 | Ẩn hoặc đổi món khi không còn chỗ dùng |

Rương gỗ vòng lời (B4.1 §14.4): **đã hết** nhờ trần hoàn B4.2 (`progress.gd:310, 664-678`). Rương gỗ vẫn rẻ hơn tự nâng từ bậc 4 (≈7,9 VS/cấp so 15–26, Agent C §5.2): đúng số, nhưng không phải vòng lời.

### 5.3. Vấn đề tiến trình

| # | Vấn đề | Mức |
|---|---|---|
| P1 | Ngày 6, 14, 26 dồn 5–7 thứ mới; đoạn 27–39 nhạt | Cao |
| P2 | Hướng dẫn chữ không hiện; ALPHA 1 đòi "tutorial và onboarding đầy đủ" (`docs/ALPHA_1_REQUIREMENTS.md`) | Cao |
| P3 | Không có lý do quay lại theo ngày thật | Vừa (sau Alpha) |
| P4 | Sau ngày 45 không có đích, đồ mọc giảm một nửa | Cao nếu leader chơi quá 45 |
| P5 | Cửa hàng tiền thật lộ ngay ngày 1 và có bán sức mạnh | Vừa (trước khi bán thật) |

### 5.4. Kiểm lại báo cáo A–D

| Điểm | Kết luận |
|---|---|
| A: 4–5 sự kiện | Sai nhẹ: 5–6 (3.3) |
| B: 5–7 | Đúng biên; kỳ vọng 5,7 |
| B/D: "thường / tối ưu / farm ít" từ log | Nhãn dễ hiểu lầm (3.4) |
| C: Ngọc "chỉ ngoại hình 660 và rương" | Đúng (400 + 260); thêm đổi Ngọc → VS |
| C §5.2: trần trang bị chỉ còn cổng trùm + gỗ đá | Đúng hướng; rương cũng không vượt cổng tiến hoá, nên gỗ đá là trần thật |
| D: Endgame chững sau 10 ngày | Đúng (`min(..,10)`) |

## 6. Nguyên nhân

1. Mọi nguồn dùng chung `loot_weapon`/`loot_gear`, không nguồn nào có phần riêng; nhận thêm nguồn chỉ làm nhanh hơn, không đổi quyết định.
2. Phần thưởng chính phát theo ngày/trùm vào buổi sáng, không gắn việc làm trong rừng.
3. Trần tăng theo vùng nhưng vài tiền tệ (SP, VS đêm, Ngọc mốc) phát tuyến tính theo ngày, không gắn chỗ tiêu.
4. Đơn vị "ngày" vừa là tiến trình vừa là giới hạn phần thưởng; ngày dài 2 phút nên giới hạn gần như vô nghĩa.
5. Lưu bằng ảnh chụp buổi sáng cộng RNG toàn cục.
6. Endgame được làm như "không để game dừng", chưa thiết kế đích.

## 7. Phương án cải tiến (toàn bộ PROPOSAL, chưa duyệt)

### 7.1. Ngân sách khi gộp A, B, C, D

Cộng nguyên bốn đề xuất thì: lối dữ gánh 4 thứ (rương cũ, đích B, dấu chân D, mảnh C) làm lối an toàn vô nghĩa; thêm loại sự kiện "dấu chân" làm mỗi loại chỉ còn ≈1 lần; mạch quý + rương cả hai lối + bầy canh đẩy tăng gỗ đá, VS, TB, Lõi cùng lúc.

**Luật đề xuất: một "điểm đáng tìm" mỗi lối mỗi ngày, một ô chung, loại luân phiên.** Điểm nhấn của A là hình của nó; "điểm hẹn" của B là khung; dấu chân D và đồ săn C là nội dung, không phải vị trí thêm.

| Đề xuất | Cách nhận vào kinh tế | Chuyển chỗ từ đâu (không cộng) |
|---|---|---|
| A: trọng tâm đồ | đổi tỉ lệ 24 mỏ nhỏ | tổng ngày giữ nguyên |
| B: mạch quý | gom đồ vào một chỗ | **lấy từ 24 mỏ nhỏ**, tổng giữ nguyên |
| B: hang đầu đàn | là **đầu đàn giữa ngày hiện có** đặt có địa chỉ | thay, không thêm con thứ hai; loại theo vùng |
| B: rương cổ / rương lối an toàn | rương lối dữ giữ; lối an toàn nhận rương **không trang bị** (VS/gỗ đá) chỉ ở ngày không có đích khác | trừ phần tương đương khỏi mỏ |
| B: nhiệm vụ gắn địa điểm | thay việc thứ ba | thưởng giữ 8 VS |
| B: thêm nguồn Lõi ở hang | **không** (đồng ý Agent C §7.3) | |
| C: mảnh biến thể | **không tạo tiền mới trước Alpha**: hạ trùm vùng hoặc đầu đàn vùng lần đầu mở thẳng biến thể; nếu cần mảnh thì dùng ô `bone` | là phần thưởng thêm không có chỉ số sức mạnh |
| D: dấu chân | chiếm ô "đích" của ngày đó; tối đa 1; không là loại sự kiện mới | bầy canh = một cụm quái có sẵn, không thêm cụm; không rơi đồ chắc chắn |
| D: vai Thồ (+gỗ đá) | trần nhỏ; là nguồn duy nhất được phép tăng gỗ | B5 đo |
| Chuồng thú tha đồ (đã có) | cân nhắc giảm khi thêm săn chủ động (đồ rơi miễn phí làm săn mất giá) | quyết định E-2 |

Chỗ tiêu mới đi kèm (để VS, SP không dư): đổi biến thể/nội tại tốn VS một lần; điểm kỹ năng dư đổi "nét" hình của kỹ năng (không tăng sát thương).

Phân bổ một ngày mẫu: lối an toàn = 1 đích nhẹ (mạch quý hoặc hang đầu đàn); lối dữ = rương + 1 đích giá trị (dấu chân hoặc săn đồ). Không quá một dấu chân và không trùng ngày cứu người.

### 7.2. Lịch mở (gộp hệ mới, giãn ba điểm dồn)

| Ngày | Mở (đã có) | Đề xuất chuyển/thêm |
|---|---|---|
| 1–2 | chạy, đánh, gom, xây, đêm | chưa thêm gì; chưa hiện "Ưu đãi/Nạp" |
| 3–5 | đường, đồ cự thú, dân, trùm | đích đầu tiên = đầu đàn có địa chỉ (ngày 4–5) |
| 6 | cự thú, vùng, Cung, 2 ô, Lán, Mỏ, tiến hoá | chỉ giới thiệu cự thú + nhà; tiến hoá chỉ báo khi có món đầu tiên đủ cấp 10 |
| 7 | | thú đầu tiên (chuồng): dạy cưỡi |
| 8 | | dấu chân đầu tiên; sự kiện đầu (kéo từ 18 xuống, Agent B §7.2) |
| 9–13 | Boomerang, đổi hero | biến thể đầu (thưởng trùm 2), sổ sưu tầm hiện khi có mục đầu |
| 14–15 | Tê Tê, Ống thổi | Bếp, Đài báo ở 15; săn có mục tiêu ở 16 |
| 18–25 | sự kiện, cứu Vèo | vai thú; mạch quý |
| 26–28 | Ba Sừng, Nỏ, lửa | Lò rèn, Lò gạch báo 27; đồng minh 28 |
| 30, 36 | (trống) | 2 mốc giữa vùng 4: sự kiện cố định hoặc thú hiếm |
| 41–45 | Rồng, Tượng Tim | mở chọn đường 41–42 (Agent A §7.3); mở trang "Sau Đất Xanh" ở 43 |

Nguyên tắc (đã có trong kịch bản §2B): mỗi lần một thứ, dạy bằng chính ngày đó.

### 7.3. Onboarding

1. Quyết định rõ: coach câm là chủ ý ("không hiện chữ") hay lỗi. Đề xuất giữ ít chữ nhưng **bật lại tối đa 6 câu ngắn một lần** (chạy, đánh, góp gỗ, chuông, vùng đỏ, mũi tên đỏ) theo cờ `tip:` đã có.
2. Hệ mới dạy bằng: một câu thoại `talk` theo ngày + mũi tên + huy hiệu ở cột nút; không màn hướng dẫn.
3. Thêm lời cho: tiến hoá, SP, đổi cự thú, Lò rèn (mỗi thứ một câu khi lần đầu dùng được).
4. Ẩn "Ưu đãi", "Nạp ngọc" tới khi hạ trùm đầu.
5. Kiểm bằng một người chưa biết game (ALPHA §5.4).

### 7.4. Mục tiêu ba tầng

| Tầng | Đang có | Thiếu | Đề xuất |
|---|---|---|---|
| Ngắn (1 ngày, 2–3 phút) | 2 mục tiêu + 3 nhiệm vụ | đích để chọn | một điểm đáng tìm; việc thứ ba gắn địa điểm |
| Trung (1 vùng, 10–25 phút) | trùm, cự thú, cổng bậc | mục tiêu tự chọn | "Theo dấu" một thú, một biến thể của vùng |
| Dài (cả game, sau game) | Đất Xanh, xây | sưu tầm có đếm | Sổ bộ lạc: thú x/21, vũ khí x/6, biến thể, công trình x/14, cự thú x/6 |

### 7.5. Chơi lại và quay lại

- Trong phiên: đích luân phiên, seed theo bản lưu (Agent A §7.5, sau Alpha).
- Quay lại (sau Alpha): **một** thứ theo ngày thật, ví dụ "đêm thử thách hôm nay" hoặc quà đầu ngày; không chuỗi phạt mất, không thanh năng lượng.
- Chơi lại cả chiến dịch: Hành trình mới (chọn ngã rẽ còn lại, giữ sổ và trang trí). Cần đổi `new_game()` (hiện xoá gần hết).

### 7.6. Định hướng Endgame

Khung: **"Đất Xanh là nhà, hành trình thành chuyến đi săn."** Không bắt di cư tiếp (cốt truyện đã tới đích); ai muốn thì cự thú đi **chuyến du hành** về vùng cũ rồi về.

| Câu hỏi | Trả lời đề xuất |
|---|---|
| Làm gì sau 45 | hoàn thành Sổ bộ lạc: thú còn thiếu, biến thể, xây kín làng, Tượng Tim |
| Di cư tiếp? | tuỳ chọn: chọn đường thành "Đất Xanh / du hành vùng cũ" (dùng lại bố cục, quái, hazard vùng 2–4) |
| Vùng mới | chưa; "Mùa" để sau khi có người chơi |
| Thử thách | đêm thử thách theo luật (chỉ leo cổng đông, lửa, không rào…), trùm cũ đánh lại có biến tấu; thưởng trang trí, biến thể |
| Sưu tầm | đầu đàn hiếm, yên, mai, lều, skin đường thử thách |
| Hươu Thần | làng cuối: mạnh về giữ, hợp đêm thử thách; mỗi thử thách gợi ý cự thú khác để đủ 6 con có việc |
| Đồ đã mạnh, động lực? | không đua số: thử thách có điều kiện chọn build, sổ sưu tầm, trang trí; không thêm bậc 9, không nâng trần |
| Kinh tế | gỗ đá → công trình rồi Lò rèn; VS → trang trí bán bằng VS (món mới chỉ đổi màu); đóng băng thưởng đêm theo ngày 45 |

### 7.7. Vị trí trong roadmap và phạm vi trước Alpha

| Đợt | Nội dung Endgame |
|---|---|
| **B4.3.2 (trước Alpha), tối thiểu** | (1) thông báo "Đã tới Đất Xanh, đây là phần chơi tự do"; (2) Sổ bộ lạc một trang đếm cái còn thiếu (dùng lại màn Bản đồ); (3) đồ mọc và thưởng đêm ngày 46+ không tụt một nửa và không tăng mãi; (4) thử chạy 46–55 không lỗi; (5) nếu D-01 duyệt: dấu chân thú còn thiếu vẫn hiện |
| Sau Alpha (B4.6) | đêm thử thách, đầu đàn hiếm, du hành vùng cũ |
| Sau B5 | Hành trình mới, Đêm vô tận (bản không máy chủ), Mùa |

Lý do: ALPHA 1 chỉ bắt buộc 45 ngày; Endgame sâu dựa trên kinh tế chưa cân.

### 7.8. Thương mại hoá (không paywall, không ép)

| Loại | Đề xuất |
|---|---|
| Quảng cáo thưởng | giữ 5 chỗ, không tự bật; thêm trần theo **ngày thật** (ví dụ tổng N lượt) và giãn cách; `lost`/`mend`/`wait` là tiện lợi, không để thành bắt buộc khi cân B5 |
| Trang trí | nguồn thu chính: skin hero, mai/yên, lều, hiệu ứng vũ khí theo biến thể (chỉ nhìn). Dùng lại `skins`, `looks` |
| Gói một lần | gỡ quảng cáo; "gói ủng hộ" = trang trí + Ngọc |
| Sức mạnh đang bán | bỏ +9 cấp khỏi gói tân thủ (thay bằng skin); Ngọc không đổi ra VS và rương pha lê có trần ngày, hoặc Ngọc chỉ mua trang trí. Cần chủ dự án quyết |
| Nội dung trả tiền | chỉ cân nhắc "mùa" trang trí + thử thách; chiến dịch 45 ngày và mọi thú, vũ khí luôn miễn phí |
| Battle Pass | chưa; chưa có người chơi đều và không có đồng hồ thật |
| Kỹ thuật bắt buộc trước khi bán thật | E1; nối SDK ở `services.gd`; khôi phục giao dịch (không kiểm trong báo cáo này) |

**Cam kết thiết kế:** không cổng trả tiền, không may rủi để qua cốt truyện, không thanh năng lượng, không món độc quyền trả tiền có chỉ số.

## 8. Ưu, nhược điểm

| Phương án | Ưu | Nhược |
|---|---|---|
| Ngân sách "một đích/ngày" (7.1) | kinh tế đã đo còn dùng được; dạy dễ | ít thứ hơn mong đợi của từng đề xuất A–D |
| Cộng nguyên A–D | nhiều nội dung | lạm phát, lối dữ quá tải, phải đo lại toàn bộ |
| RNG theo bộ đếm (E1) | hết quay lại, không đổi luật lưu | đổi cấu trúc save nhỏ |
| Đóng băng thưởng theo ngày tiến độ | hết cày vô hạn | người cày thư giãn nhận ít hơn |
| Endgame tối thiểu | rẻ, leader không gặp ngõ cụt | chưa giữ chân lâu |

## 9. Chi phí triển khai

| Việc | Cỡ | File / dữ liệu / UI / test |
|---|---|---|
| E1 RNG rương | S–M | `progress.gd` (`open_chest`, `loot_gear`), `save_store.gd` (bộ đếm), test tải lại |
| E3 Lõi đầu đàn 1 lần/ngày | S | `turtle_world.gd` `_loot`, một cờ; test |
| E9/E10 thưởng theo `script_day` | S | `progress.gd` `night_pay`; test |
| E11 ẩn món vô dụng | S | `progress.gd` `deals`, `trader_screen.gd` |
| Ô "đích" chung + luân phiên | M–L | file mới cạnh `turtle_world.gd`, `zones.gd`, `turtle.json`, `route_screen.gd`, `turtle_guide.gd`; test sinh map 45 ngày |
| Lịch mở giãn | S–M | `unlocks.json`, `talk`, vài điều kiện trong `tribe.gd` |
| Onboarding 6 câu + lời mở hệ | S–M | `turtle_coach.gd`, `turtle.json`; test tràn chữ |
| Sổ bộ lạc + màn "Đã tới Đất Xanh" | M | `journey_screen.gd` hoặc trang mới, dữ liệu đếm; không đổi save |
| Endgame đồ mọc, đêm | S | `turtle.json` (`free`), `tribe.gd` |
| Đêm thử thách, du hành | M–L | `tribe.gd`, `nights.json`, UI; sau Alpha |
| Trần quảng cáo theo ngày thật | S | `turtle_main.gd` `ad`, `save_store.gd` |

## 10. Asset hiện có tái sử dụng được

Theo `ASSETS.tsv` và báo cáo A–D (tôi chỉ dựa vào tên, chưa xem hình):

- Sổ bộ lạc, Endgame: `ui/art/map_1..5.png`, `ui/icons2/mt_*.png`, `beast_*.png`, `tg_*.png`.
- Tổng kết: `ui/art/meet_deer.jpg` (được `chapter_screen.gd` nạp).
- Đích trên map: `env_chest`, `env_monolith` (làng hoang dựng bằng `_ruin` trong `turtle_world.gd`), `env_crystal_arch`, `env_obsidian`, `env_cage` (`models/env/*.glb`, Agent A §10, Agent B §10).
- Thử thách: `env_steam_vent`, `env_lava_wall`, quái và trùm sẵn có.
- Trang trí: `models/creatures/skins/*.jpg`.

## 11. Asset mới thực sự cần

Trước Alpha: không bắt buộc model; có thể cần 1 icon "sổ" và 1–2 icon đích. Sau Alpha: thêm skin/màu trang trí (nguồn thu), huy hiệu thử thách.

## 12. Tác động gameplay, kinh tế, tiến trình

- 7.1 giữ tổng đồ theo ngày nên số đo B1–B4 về đêm, trùm ít bị ảnh hưởng; quãng đường đổi nên B4.5 đo lại ngắn.
- E3, E9, E10 chỉ cắt nguồn cày, không chạm người chơi đúng nhịp.
- Kéo sự kiện sớm (ngày 8) làm kỳ vọng tăng từ ≈5,7 lên ≈7–8 lần (ESTIMATE theo số ngày chọn đường thêm), tăng nhẹ TB, VS, Ngọc.
- Mở chọn đường 41–42 tăng nhẹ đồ vùng 5.
- Biến thể không có chỉ số mạnh hơn: không đổi trần.

## 13. Rủi ro kỹ thuật

| Rủi ro | Giảm thiểu |
|---|---|
| Thêm khoá save (bộ đếm rương, cờ ngày, sổ) | mặc định trong `fresh()`, `validate()` bỏ khoá lạ (Agent C §13.1) |
| Bản lưu đã qua ngày 45 | sổ tính từ `s.weapons`, `s.mounts`, công trình, không cần lịch sử |
| Đóng băng thưởng theo `script_day` làm lệch test `rua` | cập nhật kỳ vọng |
| RNG cục bộ đổi số lần gọi RNG toàn cục | không đụng seed bản đồ |
| Chuyển mốc mở làm người đang chơi mất thứ đã mở | chỉ áp điều kiện cho việc **mở thêm**, giữ cờ cũ |
| Endgame du hành: `cave_def` gắn với `here()` | cần tham số vùng; chưa thử |

## 14. Đề xuất ưu tiên

| Khi | Việc |
|---|---|
| **Trước Alpha** | E9/E10, E3, E11; onboarding (P2); giãn ngày 6/14/26; ngân sách một đích/ngày (làm cùng phần A–D được duyệt); Endgame tối thiểu 7.7; ẩn Nạp đầu game |
| **Trước khi bán thật** | E1; quyết định sức mạnh bán; trần quảng cáo theo ngày thật |
| **Sau Alpha** | thử thách, du hành, đầu đàn hiếm, lý do quay lại theo ngày thật, Hành trình mới |
| **B5** | giá rương, chuồng tha đồ, gỗ/đá/VS, Lõi, thưởng đêm, E2 |
| **Bỏ (hiện tại)** | năng lượng, gacha sức mạnh, Battle Pass, bậc 9, tiền tệ mới |

## 15. Quyết định cần chủ dự án duyệt

| # | Vấn đề | Lựa chọn | Đề xuất |
|---|---|---|---|
| E-1 | Gộp đề xuất A–D | (a) cộng tất cả; (b) một đích mỗi lối mỗi ngày, chuyển chỗ đồ | (b) |
| E-2 | Chuồng thú tha đồ miễn phí khi có săn chủ động | giữ / giảm / đổi thành "tha manh mối" | giữ tới B5, đo trước |
| E-3 | Biến thể: mảnh hay mở thẳng | tiền mảnh mới / dùng `bone` / mở thẳng theo mốc săn | mở thẳng trước Alpha |
| E-4 | Coach không hiện chữ | giữ câm / bật vài câu một lần | bật vài câu |
| E-5 | Cày vô hạn khi không lấy Đá Tim hoặc cố thua đêm vây | cho phép / đóng băng thưởng theo ngày tiến độ | đóng băng |
| E-6 | Lõi qua Chuẩn bị thêm | giữ "đồ rơi" / 1 Lõi đầu đàn mỗi ngày | 1 mỗi ngày |
| E-7 | Kết quả rương đổi khi tải lại | chấp nhận / cố định theo bộ đếm | cố định, bắt buộc trước khi bán |
| E-8 | Endgame trong ALPHA 1 | không / tối thiểu 7.7 / đầy đủ | tối thiểu |
| E-9 | Sau 45 có di cư nữa không | ở yên / du hành tuỳ chọn / hành trình mới | ở yên + du hành (sau Alpha), hành trình mới sau B5 |
| E-10 | Bán sức mạnh (đang có: +9 cấp, Ngọc → VS, rương pha lê) | giữ / trần ngày / Ngọc chỉ trang trí | bỏ +9 cấp, Ngọc ưu tiên trang trí. **Lưu ý:** hiện trạng này căng với nguyên tắc "không bán sức mạnh để qua cốt truyện" dù chưa bắt buộc ai mua |
| E-11 | Đơn vị giới hạn quảng cáo, quà | ngày trong game / ngày thật / cả hai | cả hai cho quảng cáo |
| E-12 | Hiện "Ưu đãi/Nạp" từ ngày 1 | giữ / hiện sau trùm đầu | sau trùm đầu |

Trái quyết định đã chốt: không có đề xuất nào thêm nút trong trận, màn trung gian, ghép đồ, paywall. "Du hành vùng cũ" không đụng luật giữ công trình khi đổi cự thú.
