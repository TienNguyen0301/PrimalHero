# B4.3.1 — Vũ khí, trang bị và itemization (Agent C)

> **Ghi chú của Lead (không phải nội dung agent viết):** `VERSION 4` cho save **không** được chọn (báo cáo F mục 7.3: hạ phiên bản sẽ ghi đè mất save). Biến thể vũ khí dời sau góp ý Alpha. Bản thống nhất: [B43_MASTER_DESIGN_PROPOSAL.md](../B43_MASTER_DESIGN_PROPOSAL.md).

## 1. Baseline SHA

`65bcf4a60535d7fd66f05ba711243eef577dba67` (bản chụp chỉ đọc). Số dòng tính trên bản chụp này.

## 2. Phạm vi

- Đã đọc: dữ liệu vũ khí, trang bị, đồ cự thú, thú, kỹ năng, skin, cửa hàng; `progress.gd`, `tribe.gd`, `turtle_world.gd`, `shop_screen.gd`, `trader_screen.gd`, `tasks.gd`, `save_store.gd`; tài liệu B2–B4.2; log bot B4.
- Không chạy Godot, bot, bộ đo. Không mở ảnh hay model (bản chụp không có), nên chưa đánh giá chất lượng hình.
- Số tiến trình lấy từ 7 chuỗi bot `docs/do_can_bang/b4/chuoi/sau_b4/`. Bot **không mua rương, không vào cửa hàng**. Log này đo trước B4.1, B4.2, B3.2; các bản đó không đổi nguồn nhận (chỉ thêm trần hoàn). Bot không phải người.

## 3. Hiện trạng thực tế

| Nhiệm vụ | Mục trả lời |
|---|---|
| 1 kiểm kê | 3.1 |
| 2 cấp, bậc, kỹ năng, nội tại | 3.2 |
| 3 mọi nguồn nhận | 3.3 |
| 4 thời điểm sớm nhất, đủ bộ, đạt trần | 3.4 |
| 5 quá tuyến tính, quá dễ? | 5.1 |
| 6 món trùng, đồ dư | 3.5, 5.2 |
| 7 ba hướng | 7.1, 8 |
| 8 độ hiếm, bậc, cấp | 3.6 |
| 9 săn có mục tiêu | 7.2 |
| 10 chế tạo, mảnh, đổi trùng, pity | 7.3 |
| 11 asset cho biến thể | 10 |
| 12 build | 7.4 |
| 13 tương thích save | 13.1 |
| 14 chi phí | 9 |

### 3.1. Kiểm kê (FACT)

| Nhóm | Số lượng | Dữ liệu | Ghi chú |
|---|---|---|---|
| Vũ khí | 6 loại (`sling, spear, bow, xbow, rang, blow`) × 8 hình bậc = 48 | `game/data/weapons.json` → `fam`, `fam_order` | Một người chơi có tối đa 6 món, không có biến thể |
| Trang bị hero | 4 ô (`hat, body, boots, neck`) × 8 hình = 32 | `game/data/gear.json` → `rua` | Mỗi ô đúng một dòng món |
| Đồ cự thú | 8 món, 4 ô (mai, đầu, chân, lưng), mỗi ô 2 | `game/data/tgear.json` | Cấp 1–5 |
| Thú cưỡi | 21 con, `tier` 1–8, cấp 1–5 | `game/data/mounts.json` | 1 con đang cưỡi |
| Kỹ năng | 6, mỗi loại vũ khí một; cấp 1–5 | `game/data/skills.json`, `weapons.json` → `fam.*.skill` | |
| Skin, ngoại hình | 8 skin (1 gốc, 4 mở theo tiến trình, 3 mua Ngọc), 6 ngoại hình mua Ngọc | `skins.json`, `shop.json` → `looks` | Không có chỉ số |

Dữ liệu cũ còn nằm lại, không phải nội dung chế độ Lưng Rùa hiện tại: `weapons.json` → `items`, `rua` (8 món + 6 món ghép, dùng để chuyển bản lưu cũ); `gear.json` → `items`, `old`.

### 3.2. Cấp, bậc, kỹ năng, nội tại (FACT)

- Vũ khí và trang bị lưu **tổng cấp 1–80**; bậc = `(cấp-1)/10+1` (`progress.gd:89`), cấp trong bậc 1–10 (`:90`).
- Vũ khí: mỗi cấp +2,5%, lên bậc ×1,1 so với cấp 10 bậc trước (`progress.gd:91-92`, `fam_rule`).
- Trang bị: chỉ số nội suy từ đầu tới cuối dải theo tổng cấp (`progress.gd:425-427`).
- Cổng bậc theo cờ trùm: `won, meo, won2, veo, won3, gam, won4` (`fam_rule.gate`, `progress.gd:93-98`) → khoảng ngày 5, 9, 13, 19, 25, 33, 40 nếu không kẹt.
- Hero hợp loại ở ô chính: ×1,15 (`progress.gd:102`, `:106`). `blow` không có hero hợp (`hero: ""`). Hai ô phụ đánh chậm gấp đôi (`side_cd 2.0`, `progress.gd:107`).

| Loại | Nội tại | Kỹ năng | Hero hợp |
|---|---|---|---|
| Ná | phát thứ 5 choáng 0,7 s | Sỏi khổng lồ | Róc |
| Lao | +30% lên đầu đàn, trùm | Rừng lao | Bụp |
| Cung | xuyên thêm 1 con (×0,6) | Mưa tên | Vèo |
| Nỏ | hất văng xa hơn | Loạt tên xuyên | Gầm |
| Boomerang | lượt về trúng lại (×1,2) | Vòng xoáy | Mèo |
| Ống thổi | độc lây khi quái chết | Ba hơi độc | không có |

Hiệu ứng theo bậc **giống nhau ở cả 6 loại** (FACT, `fam.*.tiers`): bậc 2 hất văng, 3 băng, 4 giật lan, 5 cháy, 6 nổ rộng + đất nóng, 7 viên ngọc tự tìm, 8 hồn thú. Nên khác biệt giữa các loại chỉ còn nhịp, tầm nổ, nội tại và kỹ năng.

Trang bị (FACT, `gear.json` → `rua.*.stats`, bậc 1→8):

| Ô | Chỉ số | Nội tại |
|---|---|---|
| Mũ | chí mạng 5→27%, sát thương 0→23% | không |
| Giáp | máu 20→140, giáp 6→52 | không |
| Giày | chạy 5→27%, hút đồ 0,4→2,7 | không |
| Bùa (neck) | tốc đánh 6→33%, sát thương 0→20% | không |

### 3.3. Mọi nguồn nhận (FACT trừ khi ghi khác)

Ba cửa cấp đồ trong code:
- `grant_weapon` (`progress.gd:188`) chặn loại chưa tới mốc.
- `loot_weapon` (`:288-291`): loại đã mở mà chưa có; không có thì **1 Lõi Thú**.
- `loot_gear` / `give_gear` (`:321-327`, `:304-306`): ô do `gear_pick` chọn (ô chưa có, rồi ô thấp cấp nhất; `:293-298`).

Số cấp một lần rơi trang bị (`progress.gd:322`): với ngày d, P(+3) = min(20%, 2d−2 %); P(≥+2) = min(60%, 10+7d %). ESTIMATE kỳ vọng: ngày 5 ≈ 1,53 cấp; ngày ≥11 ≈ 1,8 cấp.

| Nguồn | Điều kiện, tần suất | Vũ khí / Lõi | Trang bị | Khác | Dẫn chứng |
|---|---|---|---|---|---|
| Vào game | ngày 1 | Ná | – | – | `save_store.gd:12-14` |
| Trao theo mốc | sáng hoặc lúc cứu người | Lao (xây bàn từ ngày 2, muộn nhất ngày 6), Cung (`won`), Boomerang (`meo`), Ống thổi (`won2`), Nỏ (`won3`) | – | 100% | `progress.gd:219-223`; `turtle_world.gd:495`, `:553` |
| Xây bàn | lần xây | Lao (đã mở) | – | – | `tribe.gd:307` |
| Lên cấp bàn 2–5 | 4 lần | 1 Lõi | – | – | `turtle_world.gd:1029` |
| Mở cổng bậc | 7 lần | 2,3,4,5,6,8,10 = 38 Lõi | – | – | `progress.gd:280-284` |
| Lợn đầu đàn | ngày ≥2, mỗi chuyến tối đa 1 | `loot_weapon` | 1 lần rơi | gỗ, đá, Vỏ Sò | `turtle_world.gd:841-843`, `:1042` |
| Đầu đàn (tê giác, bọ chúa, raptor, bazan) | theo nhiệm vụ | `loot_weapon` | 1 lần rơi, ≥+2 | | `:1043` |
| Trùm (`e == boss`) | đêm trùm | `loot_weapon` | 1 lần rơi, +3 | | `:1045` |
| Thắng đêm trùm | 1 lần mỗi vùng | `loot_weapon` | – | 20 Ngọc | `:707-708` |
| Quái thường | 2% mỗi con (`gear.json` → `kill_p`) | – | 1 lần rơi | | `:1046` |
| Rương trên bản đồ | lối dữ, ngày tự do | `loot_weapon` | 1 lần rơi | 20 Vỏ Sò | `:877-885`; `tribe.gd:79` |
| Rương cổ (làng hoang) | sự kiện | – | 1 lần rơi, ≥+2 | 40 Vỏ Sò, 5 Ngọc | `:882-884` |
| Đêm trăng đỏ | sự kiện, thắng | – | 1 lần rơi, ≥+2 | thưởng đôi | `:704-706` |
| Chuồng thú | mỗi sáng: [1,≥1] [1,≥1] [1,≥2] [2,≥1] [2,≥2]; dân giúp thêm | – | 0–2+ lần rơi | | `:501`; `tribe.gd:354`; `buildings.json` pen |
| Lò rèn (bàn cấp 5) | 30 gỗ + 20 đá, +10% mỗi lần, tối đa ×3 | mỗi lần thứ 3 | 2 lần còn lại, ≥+2 | | `progress.gd:330-332`; `tribe.gd:261` |
| Lái buôn | sự kiện (cách 3–5 ngày, 1 trong 4 loại) | 55 Vỏ Sò | 60 Vỏ Sò, **+9 cấp** | 1 điểm kỹ năng 80 | `trader_screen.gd:9-19`; `turtle.json` → `events` |
| Hàng ngày | 5 ô, cố định theo ngày | 80 Vỏ Sò (50% ô 4) | +3 (ngày <4) hoặc +5 cấp giá 70%; có thể +9 cấp 10 Ngọc | 1 điểm kỹ năng 120 | `progress.gd:621-653` |
| Rương gỗ mua | 30 Vỏ Sò, **không giới hạn** | – | 1 món +3/+5/+9 (70/25/5%) | | `progress.gd:664-677`; `shop.json` → `chests.wood` |
| Rương gỗ quảng cáo | 1 lần/ngày | – | như trên | | `shop_screen.gd:62` |
| Rương pha lê | 30 Ngọc, không giới hạn | – | 3 món +5/+9 (70/30%) | | `shop.json` → `chests.crystal` |
| Bảy đêm giữ làng | mỗi 7 đêm thắng | – | ô 7: rương pha lê miễn phí | Ngọc, Vỏ Sò, gỗ đá | `tasks.gd:50-57` |
| Gói mua tiền thật (bản mua thử) | 1 lần | – | `starter`: +9 cấp | 80 Ngọc, 300 Vỏ Sò | `progress.gd:689-698` |
| Quà ngày, nhiệm vụ, thưởng đêm | hằng ngày | – | – | chỉ Vỏ Sò, Ngọc, gỗ, đá | `shop.json` → `gift`, `tasks`; `progress.gd:700-703` |

Không phải đồ rơi:
- **Thú cưỡi:** tự có khi đủ cấp chuồng và/hoặc cờ trùm (`tribe.gd:389-392`, `progress.gd:577-586`). Không săn, không bắt, không may rủi. Cưỡi được cần có chuồng (chuồng mở sau `won`).
- **Đồ cự thú:** chế bằng Vỏ Sò + gỗ/đá sau mốc ngày/cờ (`progress.gd:590-597`).
- **Cự thú:** theo hạ trùm (tài liệu; không kiểm kê sâu).
- **Điểm kỹ năng:** +1 mỗi đêm thắng (`turtle_world.gd:694`), cộng mua ở lái buôn, cửa hàng.
- **Đồ rơi** được cấp ngay, hình bay về chỉ để nhìn (`turtle_world.gd:1059-1061`), nên không mất do "10 giây không nhặt".

### 3.4. Thời điểm sở hữu

Số bot (FACT từ dòng `KT` trong log; 7 chuỗi: thường 3, tối ưu 2, farm ít 2; một chuỗi farm ít dừng ở ngày 40):

| Mốc | Ngày |
|---|---|
| Lao | 2 (một chuỗi: 3) |
| Cung / Boomerang / Ống thổi / Nỏ | **6 / 10 / 14 / 26 ở cả 7 chuỗi** |
| Đủ 4 ô trang bị (bậc 1) | 4–6 |
| Đủ 4 ô bậc 3 | 13–26 |
| Đủ 4 ô bậc 5 | 29–43 (4/7 chuỗi) |
| Đủ 4 ô bậc 7 | 40 (1/7) |
| Vũ khí đầu tiên bậc 8 | 41 (6/6 chuỗi tới ngày 41) |
| Tổng cấp trang bị cuối (trần 320) | 120 (ngày 40) đến 300 |

Theo điều kiện trong dữ liệu (ESTIMATE, giả định không kẹt trùm, xây đủ chuồng):

| Mốc | Ngày | Cách tính |
|---|---|---|
| Đủ 6 loại vũ khí | 26 | mốc `unlock` |
| Thú đầu tiên | ~6 | chuồng mở sau `won` |
| 21/21 thú | ~41 | Ma Mút, Hươu, Ba Sừng cần `won4`; 2 con cần chuồng cấp 5 |
| 8/8 đồ cự thú đủ điều kiện chế | 26 | `head_crown.day` |
| 6 kỹ năng cấp 5 | ~27–30 | cần 24 điểm; mỗi đêm thắng 1 điểm; Nỏ đến ngày 26. Tới ngày 45 dư khoảng 20 điểm không có chỗ tiêu |

### 3.5. Món trùng và đồ dư (FACT)

| Trường hợp | Xử lý |
|---|---|
| Vũ khí trùng | Không tồn tại: thay bằng 1 Lõi Thú |
| Trang bị "trùng" | Thành cấp; chọn ô thấp nhất nên gần như không lãng phí trước khi chạm cấp 10 |
| Vượt cấp 10 của bậc | Đổi Vỏ Sò = `ceil(cấp dư × giá bậc × 0,5)`, trần theo số đã trả (`progress.gd:307-310`; `GAME_PROGRESSION_AND_BALANCE.md` mục 15) |
| Cả 4 ô chờ tiến hoá | Rơi thì ra Vỏ Sò; lò rèn thì ra vũ khí/Lõi |
| Thú, đồ cự thú | Không có trùng |
| Lên cấp hero hết lựa chọn | 20 Vỏ Sò |
| Tiền `bone` | Có ô trong ví và icon nhưng bảng rơi chế độ Lưng Rùa (`turtle.json` → `tables`) không cho; hiện không dùng |

### 3.6. Độ hiếm, bậc tiến hoá, cấp (FACT)

- **Không có độ hiếm** trong chế độ Lưng Rùa.
- Viền ô đồ = **bậc tiến hoá** (8 màu `fam_rule` / `fam_set`): `kit_screen.gd:76`, `:84`, `:89`; `ui_kit.gd:46-52`. Vũ khí, trang bị, thú, đồ cự thú dùng chung bảng màu (`turtle_screen.gd:67`).
- **Cấp** = số 1–10 trong bậc.
- Chữ "Hiếm" còn hiện nhưng mang nghĩa khác: chuồng thú "trang bị Hiếm" = lần rơi ít nhất +2 cấp (`buildings.json` pen, `tribe.gd:354`). Bảng mở rương tô khung common/rare/epic theo **số cấp của lần quay** (`shop_screen.gd`, `_open`).
- Với thú, `tier` là "quý hiếm" cố định của con, không nâng được; cấp 1–5 là trục riêng.

## 4. Dẫn chứng source

| Nhận định | Vị trí |
|---|---|
| Mốc mở loại vũ khí, mọi nguồn đi qua | `game/scripts/progression/progress.gd:188-223` |
| Không có vũ khí trùng, thay Lõi | `progress.gd:288-291` |
| Ô trang bị được chọn, không ngẫu nhiên thật | `progress.gd:293-298` |
| Xác suất +1/+2/+3 | `progress.gd:322` |
| Rương: ví, tỉ lệ, trần hoàn | `progress.gd:664-677` |
| Thú cưỡi cấp tự động | `game/scripts/turtle/tribe.gd:389-392`; `progress.gd:577-586` |
| Cứng danh sách chỉ số trang bị được đọc | `progress.gd:64-69`, `:84`, `:104`, `:107`, `:417-423` |
| Save: chỉ giữ khoá có trong `fresh()`, bỏ id lạ | `game/scripts/save/save_store.gd:92-103`, `:122-138` |
| Chế độ rùa chỉ ghi ảnh chụp buổi sáng | `progress.gd:44-55` |
| Hàng ngày dùng RNG có hạt giống theo ngày | `progress.gd:621-622` |

## 5. Vấn đề phát hiện

### 5.1. "Nhận quá dễ, quá tuyến tính": xác nhận một phần

| Giả thuyết | Kết luận | Số |
|---|---|---|
| Vũ khí nhận theo tiến trình | **Xác nhận** | Cung, Boomerang, Ống thổi, Nỏ cùng ngày ở 7/7 chuỗi; 100% |
| Sưu tầm hết sớm | **Xác nhận** | loại vũ khí hết ngày 26, ô trang bị hết ngày 4–6, thú hết ngày ~41, không còn món nào sau đó |
| Thú không có động lực săn | **Xác nhận** | 21 con đều tự đến; `best_mount` / `new_mounts` tự đổi sang bậc cao hơn (`progress.gd:572-586`) nên con bậc thấp bị bỏ |
| Trang bị miễn phí nhiều | **Xác nhận một phần** | bot không mua vẫn đạt 200–300/320 cấp ở ngày 45 (chuỗi farm ít: 120–190) |
| Đạt trần quá nhanh | **Bác bỏ với người không mua** | bot chưa chuỗi nào đủ bậc 8 trang bị; vũ khí xem dưới |
| Vũ khí đạt trần dễ | **Bác bỏ** | đủ 6 loại lên 80 (tính cả cấp tặng) cần khoảng 207 Lõi; bot có khoảng 96–120 ở ngày 45 (ESTIMATE: Lõi đã tiêu suy từ cấp cuối + Lõi còn) |

ESTIMATE bổ sung: Vỏ Sò để tối đa 6 vũ khí từ cấp được tặng ≈ 11.400 (2.064×3 + 1.962 + 1.836 + 1.416); trang bị thêm 5.024; thú (một con) 450, cả 21 con 9.450. Vỏ Sò kiếm cả chiến dịch ≈ 14.000 (từ số mỗi ngày ở mục 13.3 của tài liệu tiến trình). Nghĩa là **cấp** còn chỗ tiêu, **món mới** thì không.

### 5.2. Rương gỗ lấn át nâng cấp trang bị (ESTIMATE từ dữ liệu)

- Rương gỗ: kỳ vọng 0,7×3 + 0,25×5 + 0,05×9 = 3,8 cấp / 30 Vỏ Sò ≈ **7,9 Vỏ Sò/cấp**.
- Nâng trực tiếp theo bậc 1→8: 4, 5, 8, 15, 18, 24, 26, 26.
- Từ bậc 4 rương rẻ hơn 2–3 lần, mua không giới hạn, lại chọn đúng ô thấp nhất. Rương pha lê: 18,6 cấp / 30 Ngọc.
- Bot kết thúc ngày 45 còn 1.300–1.800 Vỏ Sò (người chơi thường) và 316–329 Ngọc. Đem hết vào rương ≈ 160–230 cấp từ Vỏ Sò + ~190 cấp từ Ngọc, đủ để chạm mọi trần cổng bậc.
- Hệ quả: với người biết mua rương, trần trang bị thực chất chỉ còn cổng trùm + gỗ đá tiến hoá. HYPOTHESIS: cần một chuỗi bot có mua rương để xác nhận (không làm lúc B3.2 PAUSED).

### 5.3. Vấn đề khác

| # | Vấn đề | Loại |
|---|---|---|
| V1 | Không có lựa chọn trang bị: mỗi ô một món, có là tự mặc (`progress.gd:408-410`) | FACT |
| V2 | Bậc vũ khí mang cùng hiệu ứng ở mọi loại, nên đổi loại ít đổi lối chơi | FACT (hiệu ứng), HYPOTHESIS (cảm nhận) |
| V3 | Lợn đầu đàn, trùm, rương đều cho "loại kế hoặc Lõi" và "ô thấp nhất": giết gì cũng ra cùng thứ, không có lý do đi săn mục tiêu cụ thể | FACT |
| V4 | Từ ngày 26 `loot_weapon` chỉ còn ra Lõi | FACT |
| V5 | Điểm kỹ năng dư từ khoảng ngày 30 | ESTIMATE |
| V6 | Ngọc chỉ có ngoại hình (tổng 660) và rương; không có mục tiêu sưu tầm dài | FACT |
| V7 | Kết quả ngẫu nhiên giữa ngày bị huỷ khi thoát game, vì save là ảnh buổi sáng. Thêm thuộc tính ngẫu nhiên sẽ bị "thoát để quay lại". Rương Ngọc đã có backlog này | FACT |

## 6. Nguyên nhân

1. Thiết kế 28/12/2026 cố ý bỏ may rủi: tiến hoá luôn thành công, mỗi loại một đường (`docs/Y_TUONG_VU_KHI_8_BAC.md`, mục đầu).
2. B2 gắn mốc vào cốt truyện để không phụ thuộc may rủi (`progress.gd:219`).
3. Khi gộp 12 món trang bị về 4 ô (`_to_slot`, `save_store.gd:79`), lựa chọn theo món mất đi.
4. Mọi nguồn dùng chung hai hàm `loot_weapon` / `loot_gear` không có tham số "nguồn", nên không nguồn nào có đồ riêng.
5. Chỉ có một trục phát triển (tổng cấp 1–80).

## 7. Phương án cải tiến (PROPOSAL, chưa được duyệt)

### 7.1. Ba hướng

**(a) Giữ hệ thống, cải tiến nguồn nhận**
- Mỗi nguồn có "đặc sản": truyền `source` vào `loot_gear` để trùm/đầu đàn vùng nào ưu tiên ô nào; ghi trên bản đồ, thẻ chọn đường.
- Giới hạn rương gỗ mua theo ngày (hoặc giá tăng dần). Đây là đổi kinh tế, cần duyệt.
- Thú cưỡi: một số con đổi từ "tự đến" sang nhiệm vụ săn dấu chân (chuỗi 3 bước, không may rủi).
- Không đổi sức mạnh, không thêm chỉ số.

**(a+) Biến thể săn được (đề xuất của agent)**
- Giữ 6 loại × 8 bậc, cấp, tiến hoá như cũ. Thêm **biến thể**: một "bộ vỏ + một nội tại đổi" gắn vào loại vũ khí; đổi qua lại tự do, **không có chỉ số mạnh hơn hẳn**, không lên cấp riêng.
- Ví dụ: 1–2 biến thể mỗi loại, mỗi biến thể thuộc một trùm hoặc vùng; gom mảnh đủ thì mở. Sát thương, bậc, cấp dùng chung với loại.
- Trang bị: thêm 1 "linh vật" (nội tại) mỗi ô, chọn 1 trong số đã mở, cùng cơ chế mảnh.

**(b) Độ hiếm + thuộc tính phụ**
- Vũ khí, trang bị có độ hiếm (ví dụ 3–4 mức), 0–2 dòng phụ ngẫu nhiên; trùng thì phân giải ra mảnh.
- Cần kho nhiều món (hiện save chỉ có một số cho mỗi loại/ô), màn so sánh, phân giải, khoá món, lại đè lên viền màu đang dùng cho bậc.

**(c) Itemization sâu:** (b) + biến thể, bộ 2/4 món, hiệu ứng riêng, thương mại hoá theo rương.

### 7.2. Săn có mục tiêu theo vùng, quái, sự kiện

| Mục tiêu | Nơi săn đề xuất | Cơ chế sẵn có để gắn |
|---|---|---|
| Biến thể Nỏ/Rìu pha lê, ô giáp | Bọ chúa, Thạch Vương (Hang Pha Lê) | `turtle_world.gd:1043`, `:1045` |
| Biến thể lửa | Raptor đầu đàn, Gùm, Hoả Gầm (vùng 3–4) | như trên |
| Ô giày, bùa | Lợn đầu đàn (mỗi ngày) | `:1042` |
| Mảnh hiếm | Lối dữ (đã có rương riêng) | `tribe.gd:79`; `route_screen.gd` đã hiện "Rương: Có" → thêm icon mảnh |
| Thú hiếm | Sự kiện "dấu chân" thêm vào `events.order` | `tribe.gd:115` |
| Đồ sự kiện | Làng hoang, trăng đỏ | `:882-884`, `:704-706` |
| Sau ngày 45 | Trùm chơi lại theo lượt, mỗi lượt một bộ mảnh | chưa có cơ chế đánh lại trùm; phải làm mới |

Hang động riêng: không tìm thấy hệ thống hang tách khỏi vùng "Hang Pha Lê"; làm hang săn đồ là map mới (L).

### 7.3. Chế tạo, mảnh, đổi trùng, pity

- **Mảnh xác định, không quay:** hạ đúng mục tiêu chắc chắn ra N mảnh; đủ M mảnh thì mở ở bàn chế tạo. Đây là pity 100%, không cần bảng xác suất.
- Nếu muốn có may rủi: thêm "rơi nguyên món" tỉ lệ thấp, song song với mảnh; bộ đếm pity lưu trong save.
- Mảnh dư sau khi đã mở hết: đổi Vỏ Sò/Lõi, hoặc tăng "thuần thục" chỉ có hiệu ứng nhìn.
- Có thể dùng lại ô ví `bone` làm mảnh chung (đã có khoá save, icon).
- Lõi Thú giữ nguyên làm nút chặn tiến hoá; không thêm Lõi mới từ rương để khỏi phá độ khan hiện tại.
- Chiến dịch không được cần biến thể nào: giữ luật "không may rủi để qua cốt truyện".
- Ngẫu nhiên (nếu có) phải theo hạt giống ngày như `deals()` hoặc ghi ngay khi nhận, tránh thoát-để-quay-lại.

### 7.4. Build khác nhau

Chỉ số **đã có đường đọc**:

| Chỉ số | Trang bị đọc được ngay? | Dẫn chứng |
|---|---|---|
| hp, armor, crit, dmg, rate, speed, magnet | Có | `progress.gd:64-69`, `:104`, `:107` |
| area (nổ rộng), hồi kỹ năng | Có ở nâng cấp hero, **chưa** đọc từ trang bị (thêm 1 biểu thức mỗi chỗ) | `progress.gd:85`, `:108` |
| Nội tại vũ khí: stun, big, pierce, push, back, spread | Có, theo `passive.k` | `weapons.json` → `fam.*.passive` |
| Hiệu ứng: burn, ice, freeze, poison, chain, knock, cloud, jade, spirit | Có | `weapons.json`, `statuses.json` |
| Phản ứng dầu + lửa | Có dữ liệu; loại vũ khí hiện tại không gắn dầu | `statuses.json` → `reactions` |
| Sát thương chí mạng | Hằng số 1,5 chung; phải thêm | `health.gd:29` |
| Sát thương độc/cháy riêng, hồi máu khi hạ, gai phản đòn, đồng hành | Chưa có ở trang bị; phải thêm (hồi máu có ở thú `perk heal`, gai có ở đồ cự thú) | `mounts.json`, `turtle_arms.gd:84` |

Build khả thi với ít code: **Độc** (Ống thổi + bùa tăng tầm lây/tốc đánh), **Săn trùm** (Lao + chí mạng), **Dọn bầy** (Boomerang/Nỏ + nổ rộng), **Kỹ năng** (hồi chiêu), **Cơ động gom đồ** (giày), **Trụ làng** (giáp, máu, gai). Tất cả vẫn tự đánh, không thêm nút.

Hiện đã có lựa chọn build ở: vũ khí chính + hai phụ, hero, thứ tự nâng cấp hero (`progression.json` → `upgrades`), đồ cự thú (2 món/ô), nội tại thú đang cưỡi.

## 8. Ưu, nhược điểm

| Tiêu chí | (a) Nguồn nhận | (a+) Biến thể + mảnh | (b) Độ hiếm + dòng phụ | (c) Sâu |
|---|---|---|---|---|
| Chiều sâu | Thấp–vừa | Vừa | Cao | Rất cao |
| Giữ chân, sau ngày 45 | Thấp | Vừa | Cao | Cao |
| Thương mại hoá | Như cũ | Ngoại hình, rương mảnh | Rương trang bị (dễ thành bán sức mạnh, trái chủ trương) | Rủi ro cao nhất |
| Chi phí | S | M | L | XL |
| Asset mới | 0 | ít nếu dùng model cũ | ít, nhưng nhiều UI | nhiều |
| UI một tay, ít chữ | Không đổi | Thêm một hàng chọn trong popup | Thêm kho, so sánh, phân giải | Nặng |
| Cân bằng | Nhẹ | Vừa, phải giữ ngang sức | Nặng, B5 phải đo lại | Rất nặng |
| Save cũ | An toàn | An toàn (khoá mới) | Phải chuyển đổi mô hình | Phải chuyển đổi |
| Rủi ro tới B1–B4 | Thấp | Thấp–vừa | Cao | Rất cao |

Đề xuất: **(a) trước Alpha, (a+) sau khi duyệt thiết kế biến thể; (b), (c) không làm trước khi có góp ý Alpha.**

## 9. Chi phí triển khai

| Việc | Cỡ | File, dữ liệu, UI, test |
|---|---|---|
| Nguồn có đặc sản + ghi trên thẻ chọn đường | S | `progress.gd` (`loot_gear`, `gear_pick`), `turtle_world.gd` ~6 lời gọi, `route_screen.gd`; bảng nguồn trong `gear.json`; test nguồn |
| Giới hạn rương gỗ | S | `open_chest`, `_shop()`, `shop_screen.gd`, `shop.json`; cập nhật test b42 |
| Săn thú theo nhiệm vụ (5–8 con) | M | `mounts.json`, `tribe.gd` (`mount_open`), sự kiện mới, popup "Cách có"; chuyển bản lưu |
| Biến thể vũ khí + mảnh (6–12 món) | M | `weapons.json` + generator `tools/vu_khi.py`, `Data.weapon`, `projectile.gd` cho nội tại mới, `held.gd`, `kit_screen.gd`, `save_store.gd`; test save, sân đo từng món |
| Linh vật trang bị (4–8 nội tại) | M | `gear.json`, `gear_sum` + chỗ đọc mới, popup trang bị |
| Độ hiếm + dòng phụ | L | đổi mô hình `s.weapons`/`s.gear` thành kho; mọi chỗ gọi `up_of`, `level_item`, `tier`, `buy_deal`, `open_chest`, `_to_fam`, `_to_slot`; màn kho mới; chạy lại toàn bộ regression và cân bằng |
| Bộ 2/4 món | L | cần nhiều dòng món mỗi ô (chưa có) + nội tại bộ |

Cân bằng: (a) kiểm kinh tế nhỏ; (a+) mỗi biến thể một lượt sân đo so với bản gốc, gộp vào B5.

## 10. Asset hiện có tái sử dụng được (FACT theo `ASSETS.tsv`; chất lượng hình chưa xem)

Model vũ khí không nằm trong 48 hình bậc hiện tại, hầu hết có icon trong `ui/icons2/` và **đã khai tư thế cầm trong `game/scripts/actors/held.gd:6-8`**:

| Loại | Model (`models/weapons/*.glb`) ứng viên biến thể |
|---|---|
| Cung | `wp_bow_ice`, `wp_bow_thunder`, `wp_mix_bow` |
| Nỏ | `wp_crossbow`, `wp_crossbow_fire`, `wp_mix_xbow` |
| Lao | `wp_spear_fire`, `wp_mix_steam` |
| Ná | `wp_sling`, `wp_pebble` (+`_lv5`) |
| Boomerang | `wp_boomerang`, `wp_mix_rang` |
| Ống thổi | `wp_blowgun` |
| Loại chưa có (rìu, bi quấn) | `wp_axe_ice`, `wp_mix_axe`, `wp_bolas`, `wp_mix_bolas` (không thêm loại thứ 7; có thể làm vỏ Boomerang) |
| Khác | `wp_fire_bomb`, `wp_oil_flask`, `wp_bomb_*`, `wp_stone_*` (hình đạn/bom, hợp làm icon mảnh hoặc đạn) |

Lưu ý: một số model này còn dùng ở chế độ phụ (`weapons.json` → `items`); đây là art đời cũ, có thể lệch phong cách với 48 món mới (HYPOTHESIS, cần xem hình).

Khác:
- Icon kỹ năng chưa gắn với 6 kỹ năng hiện tại (dùng làm icon nội tại/linh vật): `sk_bombs, sk_bone, sk_briar, sk_claws, sk_meteor, sk_nails, sk_orbit, sk_quills, sk_rift, sk_shield, sk_spikes, sk_tornado` (`ui/icons2/`).
- Trang bị: đúng 32 glb `gr_{hat,armor,boots,charm}_1..8`, không có hình dư. Biến thể trang bị phải đổi màu (đã có cách làm tương tự ở `models/creatures/skins/mount_*_sad_*.jpg`).
- Thú: 21 glb `mount_*`, 42 ảnh yên đỏ/hoàng gia.
- Thẻ, khung: `ch_wood.png`, `ch_crystal.png`, `core.png`, `bone.png`, `ui/kit4` `slot_common/rare/epic.png`, `shaders/rarity.gdshader`.

## 11. Asset mới thực sự cần

| Hướng | Cần |
|---|---|
| (a) | Không. Nhiều nhất 1 icon "dấu chân" (có thể dùng `paw`) |
| (a+) | 1 icon mảnh (hoặc dùng `bone`), huy hiệu biến thể; model mới chỉ khi model cũ không đạt |
| (b) | Ký hiệu độ hiếm không đụng viền bậc, icon phân giải/khoá, ~10 icon dòng phụ |
| (c) | Thêm dòng model trang bị mỗi ô (tối thiểu 4–8 món/bộ) |

## 12. Tác động gameplay, kinh tế, tiến trình

- (a): giết gì, đi đâu bắt đầu có ý nghĩa; thời gian đủ bộ không đổi nhiều. Giới hạn rương làm người mua nhiều chậm lại; người không mua không đổi.
- (a+): kéo mục tiêu sưu tầm qua ngày 26–45 và sau 45 mà không tăng trần sức mạnh, nên ít đụng boss, đêm đã đo.
- (b)/(c): tăng phương sai sức mạnh giữa hai người chơi cùng ngày; mọi số đêm và trùm hiện có mất giá trị.
- Nơi tiêu: Vỏ Sò vùng 4–5 dư và điểm kỹ năng dư nên có chỗ tiêu mới (đổi nội tại, mở biến thể). Không thêm tiền tệ mới nếu dùng `bone`.

## 13. Rủi ro kỹ thuật

### 13.1. Tương thích save (FACT, trừ cột đề xuất)

- `s.weapons = {loại: tổng cấp}`, `s.gear = {ô: tổng cấp}` (`save_store.gd:14`).
- `validate()` chỉ chép khoá có trong `fresh()` (`:100-103`), xoá id vũ khí/trang bị lạ (`:122-138`), kẹp số. `VERSION = 3`.

| Thay đổi | Lưu ở đâu (PROPOSAL) | Bản cũ nạp ra | Ghi chú |
|---|---|---|---|
| Biến thể | khoá mới `variants` (đã mở), `variant_on` {loại: id}, `shards` {id: n} | rỗng → dùng hình gốc | Thêm vào `fresh()` và kiểm id trong `validate()`; không cần tăng VERSION |
| Độ hiếm, dòng phụ theo món hiện có | khoá mới `roll` {id: {r, affix}} | rỗng → mức thường, không dòng | Giữ nguyên `weapons`/`gear` là số |
| Nhiều bản của một món | `inv` = mảng món có mã riêng | phải sinh từ `weapons`/`gear` | Cần VERSION 4 và test chuyển đổi |
| **Không nên** đổi giá trị `weapons[k]` từ số sang dict | – | `int(...)` ở nhiều chỗ sẽ hỏng | |

Hạ cấp phiên bản (bản mới → bản cũ): khoá lạ bị bỏ lặng lẽ, mất biến thể.

### 13.2. Rủi ro khác

| Rủi ro | Giảm thiểu |
|---|---|
| Thoát giữa ngày để quay lại kết quả (rương Ngọc đang bị) | hạt giống theo ngày + số lần; hoặc ghi ngay |
| Nội tại mới đụng đếm phát, nảy (lỗi D2 từng có) | dùng lại `passive.k` sẵn; test sân |
| Đổi mốc thú làm người chơi cũ mất thú | thú đã có trong `s.mounts` phải giữ |
| Generator ghi đè dữ liệu (`vung_moi.py` đã lệch) | chỉ sửa qua generator đúng, so diff |
| Đổi gameplay khi B3.2 chưa đo đêm | chỉ thêm thứ ngang sức; đo ở B5 |

## 14. Đề xuất ưu tiên

| Ưu tiên | Việc |
|---|---|
| Trước Alpha | (a): nguồn có đặc sản và nói trước trên bản đồ; quyết định về rương gỗ; thống nhất chữ "Hiếm" (nghĩa hiện nay là số cấp) |
| Trước Alpha nếu kịp và được duyệt | (a+) bản nhỏ: 1 biến thể mỗi trùm vùng 1–4, mảnh chắc chắn |
| Sau Alpha | thêm biến thể, linh vật trang bị, săn thú theo dấu chân, mục tiêu sau ngày 45 |
| B5 | giá rương/nâng cấp, Lõi Thú, độ ngang sức biến thể, điểm kỹ năng dư |
| Bỏ (hiện tại) | fusion/merge (trái quyết định), gacha trả tiền cho sức mạnh, bộ trang bị 2/4 món, (c) |

## 15. Quyết định cần chủ dự án duyệt

| # | Vấn đề | Lựa chọn | Đề xuất |
|---|---|---|---|
| C1 | Độ sâu itemization | (a) / (a+) / (b) / (c) | (a) trước Alpha, (a+) kế tiếp |
| C2 | Viền màu đang là bậc tiến hoá, trong khi quyết định cũ gọi là "viền theo độ hiếm" | viền = bậc như nay / viền = độ hiếm, bậc hiện bằng số | Giữ viền = bậc |
| C3 | Rương gỗ không giới hạn, rẻ hơn tự nâng 2–3 lần từ bậc 4 | giữ / tối đa N lần mỗi ngày / giá tăng dần / giá theo bậc | Giới hạn theo ngày; N để B5 |
| C4 | Trùng và pity | mảnh chắc chắn / rơi may rủi + pity / không có | Mảnh chắc chắn |
| C5 | Thú cưỡi | tự đến như nay / một số con phải săn theo dấu chân / bắt có tỉ lệ | Săn theo nhiệm vụ cho con bậc ≥3 không nằm trên đường cốt truyện |
| C6 | Món đặc sản theo vùng/trùm | không / chỉ ưu tiên ô / biến thể riêng | Biến thể riêng, không mạnh hơn hẳn, không cần để qua |
| C7 | Dùng model vũ khí đời cũ làm biến thể | dùng lại sau khi xem hình / vẽ mới / không | Xem hình trước rồi chọn |
| C8 | Điểm kỹ năng và Vỏ Sò dư cuối game | để B5 / dùng cho đổi nội tại | Dùng cho đổi nội tại nếu làm (a+) |
