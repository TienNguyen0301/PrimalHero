# B4.3.1 — Agent B: Farming và Core Gameplay

> **Ghi chú của Lead (không phải nội dung agent viết):** Q6 (chạm ô kỹ năng, vũ khí) chủ dự án đã chốt **giữ**, không cần hỏi lại. Đề xuất "2–3 điểm hẹn mỗi ngày" không được chọn; Master dùng một điểm đáng tìm mỗi lối. Bản thống nhất: [B43_MASTER_DESIGN_PROPOSAL.md](../B43_MASTER_DESIGN_PROPOSAL.md).

## 1. Baseline SHA

`65bcf4a60535d7fd66f05ba711243eef577dba67` (đọc từ bản chụp chỉ đọc; không chạy game, bot hay bộ đo).

## 2. Phạm vi

- Chế độ Lưng Rùa: vòng sáng, ngày, hoàng hôn, đêm; farming; mật độ; hoạt động ban ngày; nhiệm vụ ngày; khác biệt vùng; điều khiển, camera, auto combat; thời lượng.
- Số "đo được" lấy từ log bot có sẵn trong `docs/do_can_bang/b4/chuoi/sau_b4/` (34 file), đọc dòng `-- Ngày N xuống đất`, `đêm N bắt đầu t=`, `đêm N ... sau Xs`, `mất N món`, `KT {json}`. **Bot không phải người**, không đọc thoại, không mở màn lâu như người.
- Không xét độ cân bằng vũ khí (B3/B5), không thiết kế chi tiết thú cưỡi, trang bị, endgame (chỉ nêu chỗ nối với farm).

## 3. Hiện trạng thực tế

### 3.0. Nhiệm vụ → mục trả lời

| Nhiệm vụ | Mục |
|---|---|
| 1. Vòng lặp | 3.1 |
| 2. Thời lượng cấu hình | 3.2 |
| 3. Di chuyển, đánh, thu thập, quay về, thủ | 3.3 |
| 4. Cấu hình và thực tế | 3.4 |
| 5. Số quyết định thật | 3.5 |
| 6. Mật độ | 3.6 |
| 7. Hoạt động ban ngày | 3.7, 7.2 |
| 8. Lựa chọn, đánh đổi | 7.1 |
| 9. Nhiệm vụ ngày, khám phá | 3.8, 7.3 |
| 10. Khác biệt vùng | 3.9, 7.4 |
| 11. Nhịp mobile một tay | 3.10, 7.5 |
| 12. Điều khiển, camera, auto combat | 3.10 |
| Thời lượng đề xuất | 7.6 |

### 3.1. Vòng lặp theo code (FACT)

| Pha | Người chơi làm gì | Game tự làm |
|---|---|---|
| Sáng (`P.MORNING`, không giới hạn giờ) | Đứng vào ô đất để góp gỗ đá, mở các màn, đi ra đuôi để xuống; một số ngày chọn lối | Đóng nhiệm vụ ngày cũ, sang ngày, tung sự kiện, trao quà, **tự mở thú cưỡi**, đồ cự thú, skin; hồi đầy máu; lưu (`turtle_world.gd:478-504`) |
| Ngày (`P.DAY`, 60–110 s cộng phần của cự thú) | Kéo để chạy; đứng gần cây, đá là tự chặt; đi tới lồng, rương, quầy | Đánh, kỹ năng, nhặt tự động; quái kéo tới theo tốp; con đầu đàn giữa ngày; dân tự gom (`:535-538`, `:797-844`) |
| Hoàng hôn (15 s, cự thú chỉnh được) | Chạy về đuôi | Cự thú đi nhanh gấp 10 (0,25 → 2,5); trễ thì chim cõng, mất 30% đồ chuyến đó (`:567-581`) |
| Đêm (tối đa 48 s; đêm trùm không giới hạn) | Di chuyển | Quái leo 3 cổng theo đợt; chòi, rào, đồ cự thú, hero tự đánh; hero gục thì 6 s sau dậy với 50% máu (`:609-642`) |

Ngoài ra: trong pha ngày người chơi có thể lên lưng cất đồ rồi xuống lại, rừng giữ nguyên; có thể gõ chuông để vào đêm sớm (`ring_bell`, `:600-607`). Game chỉ ghi đĩa buổi sáng (và các mốc trùm), thoát giữa ngày là làm lại từ sáng.

### 3.2. Thời lượng theo cấu hình (FACT)

| Vùng (ngày) | Pha ngày (`sec`) | Cự thú thường đang chở | Hoàng hôn | Đêm |
|---|---|---|---|---|
| 1 (1–5) | ngày 1: 60; ngày 2–5: 100 | Cụ Rùa | 15 | ≤48 (`nights.dawn`); đêm 5 là trùm |
| 2 (6–13) | 100 | Ma Mút | 15 | ≤48; đêm 13 trùm |
| 3 (14–25) | 105 | Tê Tê | 15 | ≤48; đêm 25 trùm |
| 4 (26–40) | 110 | Ba Sừng (+20 s ngày, −3 s hoàng hôn) | 12 | ≤48; đêm 40 trùm |
| 5 (41–45) | 110 | Rồng | 15 | ≤48; ba đêm cuối liên tiếp |

Cột cự thú giả định người chơi dùng con mới nhất (đổi được buổi sáng); phần cộng lấy từ `beasts.json` (`day`, `dusk`), áp ở `beast.gd:43-44`. Quảng cáo lúc hoàng hôn cộng thêm 20 s, mỗi ngày tối đa một lần (`turtle_world.gd:584-586`).

### 3.3. Di chuyển, đánh, thu thập, quay về, phòng thủ

| Việc | Số | Loại | Cách tính / dẫn chứng |
|---|---|---|---|
| Tốc độ chạy | 4,0 × 1,25 = 5,0 m/s; cưỡi thú ×1,18–1,48 | FACT | `progression.move_speed`, `turtle.pace.run`, `mounts.json`, `progress.gd:66` |
| Cỡ vùng săn | đồ rải trong khoảng ±27 m; tường x −31..47, z −31..31 | FACT | `zones.gd:69-75`, `:_walls` |
| Quay về từ góc xa nhất | khoảng 60–65 m, 12–13 s đi bộ, 9–11 s cưỡi thú | ESTIMATE | khoảng cách tới đuôi cự thú ở x≈36; không tính vòng cản |
| Chặt một chỗ | 2–4 nhát × 0,4 s ≈ 0,6–1,4 s | FACT + ESTIMATE | `_work`, `_chop`, `pace.chop`, số nhát theo `amount` (`add_node`) |
| Chặt hết một bản đồ (~33 chỗ) | khoảng 25 s; phần còn lại của ngày là đi giữa các chỗ | ESTIMATE | 24 chỗ nhỏ × 0,6 s + 9 chỗ lớn × 1,1 s |
| Hạ một quái đầu game | 1,6–4 s | ESTIMATE | Ná 20 sát thương/0,8 s = 25 dps; quái 40–100 máu; bỏ qua giáp, kỹ năng |
| Hạ quái ban ngày cuối game | gần như tức thì | HYPOTHESIS | quái ngày lấy máu gốc, không nhân theo ngày (`enemy.gd:53`, chỉ `night_enemy.gd:20` gọi `foe_k`). Cần đo dps thật |
| Gom tự động | hút đồ trong 2,8 m; đồ mất sau 10 s | FACT | `progress.gd:69`, `pickup.gd` (`LIFE`) |
| Đêm | xem 3.4 | FACT (bot) | |

### 3.4. Cấu hình và thực tế (đo bằng bot, KHÔNG phải người)

Đơn vị giây trong game, trung vị (thấp nhất – cao nhất), `sau_b4`:

| Vùng | Từ lúc xuống đất tới lúc vào đêm | Đêm | Đêm này tới đêm sau | Lần về trễ / số ngày | Lần gục khi săn |
|---|---|---|---|---|---|
| 1 | 74 (22–121) | 22 (16–29) | 116 (76–149) | 10/35 | 0 |
| 2 | 77 (59–121) | 32 (22–45) | 116 (83–165) | 16/56 | 0 |
| 3 | 107 (63–127) | 38 (31–44) | 145 (95–169) | 3/84 | 21 |
| 4 | 106 (88–147) | 40 (33–46) | 146 (122–188) | 3/105 | 37 |
| 5 | 76 (68–147) | 38 (32–53) | 111 (101–171) | 2/31 | 0 |

Nhận xét:
- **FACT (bot):** một vòng khoảng 2–2,5 phút, không phải 4 phút như kịch bản ghi (`docs/KICH_BAN_LANG_TREN_LUNG_RUA.md:9`, `:68`).
- **FACT (bot):** bot bị gục khi đang săn ở vùng 4 tới 37 lần trên 105 ngày. Chưa biết người chơi có né được không.
- **ESTIMATE:** cộng 45 vòng theo trung vị ≈ 6.000 s ≈ 100 phút chơi thuần kiểu bot, chưa gồm đánh lại trùm và thời gian đọc màn.
- **HYPOTHESIS:** người chơi thật mất khoảng 2,5–3,5 giờ cho lượt đầu. Cần một người chơi thử có bấm giờ.
- **Chưa có số đo:** thời gian buổi sáng của người, thời gian mở màn, số phiên, tỉ lệ bỏ giữa ngày.
- Log có 121 dòng `THUA` ở vùng 4 so với 92 đêm thắng, phần lớn là đánh lại trùm; đã ghi ở `GAME_PROGRESSION_AND_BALANCE.md` mục 13.13. Thuộc B5.

### 3.5. Farming: số quyết định thật trong một ngày

| Quyết định | Tần suất | Có đánh đổi thật? |
|---|---|---|
| Lối an toàn hay nguy hiểm | 27/45 ngày (vùng 1: chỉ ngày 3; vùng 2: 5 ngày; vùng 3: 9; vùng 4: 12; vùng 5: 0) | Một phần: hơn quái, đồ, rương |
| Góp gỗ đá vào ô nào | mỗi sáng khi đủ đồ | Có, nhưng mũi tên vàng đã gợi sẵn một ô theo thứ tự cố định (`turtle_guide.gd`, `pick`) |
| Tiêu Vỏ Sò, Lõi Thú (màn đồ) | mỗi sáng | Có (ngoài farm) |
| Đi chỗ nào trước dưới đất | liên tục | Rất nhẹ: cây, đá giống nhau, không có thứ đáng giá hơn hẳn |
| Lúc nào quay về | 1–3 lần/ngày | Có khi bao đầy hoặc chuông reo; yếu dần khi Kho cao (bao 30 → 240) |
| Ổ quái con, Gùm | mỗi thứ một lần cả game | Có |
| Lái buôn mua gì | khoảng 1–2 lần cả game | Có |
| Chọn người đi săn | tuỳ chọn, giữ từ hôm trước | Nhẹ |

**Kết luận (một phần xác nhận nghi vấn "chỉ chạy quanh nhặt"):** ở dưới đất, một ngày thường chỉ có khoảng **một** quyết định thật (về lúc nào), cộng việc chọn lối buổi sáng ở 27 ngày. Bác bỏ một phần: vòng lặp vẫn có sức ép thật (bao, chuông, mất 30%, quái tốp) và kinh tế xây dựng cần farm (xem 3.6).

Ngoài farm của hero, dân làng tự khai thác (`_hire`, `worker.gd`) và chuồng thú tha đồ về mỗi sáng, càng về sau càng giảm lý do tự nhặt.

### 3.6. Mật độ (FACT trừ chỗ ghi khác)

| Thứ | Một ngày | Ghi chú |
|---|---|---|
| Chỗ khai thác | 6–10 chỗ kịch bản + 24 chỗ nhỏ (mỗi chỗ 2 món) | `turtle.more`; ~1 chỗ / 90 m² (ESTIMATE) |
| Tổng gỗ đá mọc sẵn | vùng 1: 92–149 (lối dữ 204); 2: 210–253; 3: 234–282; 4: 262–314; 5: 273–329 (lối an toàn) | ESTIMATE từ `nodes × mult` |
| Sức chứa bao | 30; Kho 50/80/120/170/240 | `buildings.json` |
| Cụm quái đặt sẵn | 2–4 cụm, 5–11 con | xuất hiện một lần (`once`) |
| Quái kéo tới | thử mỗi 9 s khi quanh hero < 6 con, tốp 2–4 | `_packs`, `turtle.pace` |
| Đầu đàn | tối đa 1 con Lợn đầu đàn, từ ngày 2, lúc qua 45% ngày, không có khi còn lồng | `:841-844`, `turtle.alpha`; **cùng một loài suốt 45 ngày** |
| Điểm đặc biệt (lồng, rương, ổ, quầy, di tích) | thường 0–1 | xem 3.7 |
| Sự kiện | không có trước ngày 18; sau đó khoảng 5–7 lần tới ngày 45 | ESTIMATE: mô phỏng `gap` 3–5 trên 18 ngày đủ điều kiện |
| Mục tiêu ngày | 2 (đa số là "hạ N quái" + "gom N món"), thưởng 8 Vỏ Sò mỗi cái | ngày 6–45: khoảng 34/40 ngày chỉ có đúng cặp này |

Tổng giá xây hết mọi công trình khoảng 9.750 gỗ và 10.000 đá (ESTIMATE: tổng `cost` × (1+2+4+7+11); chưa trừ công trình ít hơn 5 cấp, nên là cận trên). Nguồn mọc sẵn cả chiến dịch cùng cỡ đó. Nghĩa là **gỗ đá vẫn là động lực farm thật**, không cần thêm tài nguyên mới.

### 3.7. Hoạt động ban ngày: đã có và thiếu

| Loại | Đã có trong code | Thiếu |
|---|---|---|
| Khai thác | Cây, đá tự chặt, nhát cuối đổ/vỡ; dân gom | Không có mỏ hiếm, không có chỗ đáng đánh đổi để đi xa |
| Săn quái thường | Cụm đặt sẵn + tốp kéo tới; rơi XP, Vỏ Sò, gỗ đá; 2% rơi trang bị (`gear.kill_p`) | Quái ngày không mạnh theo ngày |
| Quái hiếm | Không tìm thấy trong chế độ Lưng Rùa | Toàn bộ |
| Alpha (đầu đàn) | Lợn đầu đàn, rơi 7 gỗ 5 đá và một món trang bị (`:1042`); Tê giác/bọ chúa/đầu đàn raptor/vua bazan là quái canh lồng | Đầu đàn theo vùng; lý do chủ động tìm |
| Hang động, di tích | "Hang" chỉ là chủ đề màu và đèn của vùng 2; di tích = sự kiện Làng hoang (rương cổ) | Không có hang hay di tích để đi vào |
| Giải cứu | 4 lần (Bụp, Mèo, Vèo, Gầm) | Sau 4 người thì hết |
| Tìm, thuần hoá thú | **Không có.** 21 thú tự mở theo cấp chuồng và trùm đã hạ (`tribe.gd:389-392`, `progress.gd:577-583`) | Toàn bộ |
| Kho báu, vật phẩm hiếm | Rương chỉ có ở lối dữ (vùng 2–4 và ngày 3; `tribe.gd:73,78-79`) và chế độ sau chiến dịch; Đá Tim ngày trùm | Lối an toàn vùng 2–4 và cả vùng 5 không có rương |
| Thương nhân, sự kiện | Lái buôn, Bão tro, Trăng đỏ, Làng hoang | Không có sự kiện ở 17 ngày đầu; vùng 5 không bao giờ có (vì không chọn đường: `tribe.gd:68,116`) |

### 3.8. Nhiệm vụ ngày và khám phá (FACT)

- Ba việc mỗi ngày: hạ quái, nhặt gỗ đá, và xoay vòng xây / nâng đồ / hạ liền 5 con (`tasks.gd:9-16`). Thưởng 8 + 6 + 8 Vỏ Sò, đủ ba thêm 2 Ngọc. Quên nhận thì tự cộng khi sang ngày (`tasks.gd:36`).
- "Bảy đêm giữ làng": thưởng theo số đêm giữ được.
- Cả hai đều hoàn thành khi chơi bình thường, **không tạo lý do đi chỗ khác**. Không tìm thấy nhiệm vụ nào về khám phá, thu thập loài, hay địa điểm.

### 3.9. Khác biệt giữa các vùng (FACT)

| | V1 Rừng Sỏi | V2 Hang | V3 Đồng Tro | V4 Núi Lửa | V5 Đất Xanh |
|---|---|---|---|---|---|
| Màu, ánh sáng | 5 chủ đề | tối, đèn quanh hero | tro | dung nham | xanh |
| Quái | thằn lằn, lợn, khỉ | bọ, dơi | raptor lửa, bọ bazan | như V3, mạnh hơn | theo dữ liệu vùng 5 |
| Mối nguy môi trường | không | không | than rơi | dung nham | không |
| Việc ban ngày | hạ/gom/cứu/Đá Tim | như V1 | như V1 | như V1 | chỉ hạ/gom |
| Số bố cục lối an toàn khác nhau / số ngày | 5/5 | 8/8 | 9/12 | 9/15 | 5/5 |

- **Độ lặp map (xác nhận một phần):** từ vùng 2, hình học mỗi ngày là một trong **5 bố cục gốc**, lật bắc–nam hoặc không: tối đa 10 bản khác nhau cho 40 ngày (`tribe.gd:70-96`). Hạt giống đổi theo ngày nên 24 chỗ khai thác nhỏ và bụi cỏ khác, còn đường đi, cụm quái, mỏ lớn lặp lại.
- **Khác biệt gameplay giữa vùng gần như chỉ là** quái, màu, máu quái và than/dung nham. Không vùng nào đổi cách farm.

### 3.10. Điều khiển, camera, auto combat, nhịp mobile (FACT)

| Mục | Hiện trạng | Đánh giá |
|---|---|---|
| Di chuyển | cần ảo, chạm đâu kéo đó | hợp một tay |
| Đánh | hoàn toàn tự động; kỹ năng tự tung khi ≥2 quái, có elite/trùm hoặc máu <40% (`combat_controller.gd:100-106`) | đúng quyết định đã chốt |
| Chạm kỹ năng, vũ khí | **có**: chạm vòng kỹ năng hoặc ô vũ khí là dùng ngay (`turtle_hud.gd:64-83`, `combat_controller.gd:20`) | không bắt buộc, nhưng là nút trong trận; cần chủ dự án xác nhận giữ hay bỏ (Q6) |
| Camera dưới đất | fov 34 theo bề ngang, cách 18,6 m, cúi 59° (`world.gd:50`, `turtle_world.gd:_far,_tilt`) | ESTIMATE: thấy ngang ~11 m trên vùng rộng 54 m: điểm thú vị phải có mũi tên hoặc icon mép màn |
| Tầm đánh | 6 m | gần bằng nửa màn ngang, ổn |
| Dẫn đường | mũi tên vàng (việc nên làm), ngọc (đường về, đỏ khi gấp); icon trên mỏ trong 18 m | tốt, nhưng người chơi dễ chỉ đi theo mũi tên |
| Thoát giữa chừng | mất tối đa một vòng 2–2,5 phút | chấp nhận được |

## 4. Dẫn chứng source

| # | Nhận định | Vị trí |
|---|---|---|
| S1 | Bốn pha, đồng hồ | `game/scripts/turtle/day_cycle.gd:12`; `turtle_world.gd:538`, `:567-574`, `:619` |
| S2 | Trễ mất 30% | `turtle_world.gd:576-581`; `tribe.gd:361`; `turtle.late_loss` |
| S3 | Chỉ lối dữ có rương (vùng 2–4) | `tribe.gd:73`, `:78-79` |
| S4 | Ngày nào được chọn đường; vùng 5 không | `tribe.gd:66-69` |
| S5 | Sự kiện chỉ rơi ngày có chọn đường | `tribe.gd:115-121`; `unlocks.json` `event` day 18 |
| S6 | Ghép map từ bố cục gốc | `tribe.gd:70-96`; `zones.gd:37-75` |
| S7 | Đầu đàn | `turtle_world.gd:841-844`; `turtle.alpha` |
| S8 | Thú cưỡi tự mở | `tribe.gd:389-392`; `progress.gd:577-583`; `turtle_world.gd:498` |
| S9 | Quái ngày không tăng máu | `ai/enemy.gd:53`; `turtle/night_enemy.gd:20` |
| S10 | Nhiệm vụ ngày | `turtle/tasks.gd:9-16`, `:36`; `shop.json` `tasks` |
| S11 | Chạm để dùng kỹ năng/vũ khí | `turtle_hud.gd:64-83` |
| S12 | Sau chiến dịch đã có chế độ tự do | `tribe.gd:150-156`, `:157-178`, `_night_def` (stage 6 → `nights.after`) |
| S13 | Gõ chuông kết thúc ngày sớm | `turtle_world.gd:600-607` |

## 5. Vấn đề phát hiện

| # | Vấn đề | Mức |
|---|---|---|
| V1 | Dưới đất gần như không có lựa chọn: không có đích đáng giá loại trừ nhau | Cao |
| V2 | Ngày 6–45: khoảng 34/40 ngày cùng một cặp mục tiêu "hạ N, gom N" | Cao |
| V3 | 5 bố cục gốc lặp cho 40 ngày | Cao (chủ dự án từng chê "mỗi ngày một nơi khác") |
| V4 | Vùng 5: không chọn đường, không rương, không sự kiện, không người cứu; đúng đoạn cao trào lại nghèo nhất | Cao |
| V5 | Không có săn tìm, thuần hoá thú; thú tự đến | Cao (nối Agent thiết kế thú) |
| V6 | Đầu đàn chỉ có một loài, rơi đồ nhỏ | Vừa |
| V7 | Sự kiện thưa và muộn (không có trước ngày 18) | Vừa |
| V8 | Nhiệm vụ ngày tự hoàn thành | Vừa |
| V9 | Quái ngày không mạnh theo vùng | Vừa (B5; cần đo) |
| V10 | Phần thưởng khi gom thêm giảm dần: Kho lớn, dân gom, sau khi xây xong thì gỗ đá chỉ còn chỗ ở lò rèn | Vừa |
| V11 | Kịch bản ghi vòng 4 phút, thực tế bot khoảng 2–2,5 phút | Thông tin; dùng số mới |

## 6. Nguyên nhân

- Mục tiêu ngày chỉ có hai kiểu dữ liệu chính (`kill`, `gather`); không có kiểu "đến nơi, chọn".
- Sự kiện, rương gắn cứng vào `needs_route()`, nên mất theo khi không chọn đường.
- Từ vùng 2, `cave_def` tái dùng bố cục vùng 1 để khỏi soạn map mới.
- Mọi phần thưởng lớn (thú, vũ khí, đồ cự thú) phát theo mốc ngày/trùm ở buổi sáng, không gắn với việc làm dưới đất.

## 7. Phương án cải tiến (PROPOSAL, chưa duyệt)

### 7.1. Đánh đổi trong thời gian có hạn: "điểm hẹn trong rừng"

Mỗi ngày đặt 2–3 **điểm hẹn** ở các phía khác nhau, đủ xa để một ngày chỉ kịp 2. Mỗi điểm một icon mép màn kèm số mét; đi tới là tự làm, không thêm nút.

| Điểm | Cái được | Cái giá | Tái dùng |
|---|---|---|---|
| Hang đầu đàn | Lõi Thú, trang bị | quái khoẻ, có thể gục | elite hiện có, `_loot` |
| Mạch quý (đá/cây lớn phát sáng) | nhiều gỗ đá một chỗ | đứng lâu, quái kéo tới dày | `Harvest`, `env_obsidian`, `env_stone_deposit` |
| Rương cổ | Vỏ Sò, Ngọc | xa, có quái canh | `_ruin`, `_special` |
| Dấu chân thú | tiến độ thuần hoá | phải đi 2–3 dấu | model `mount_*` |
| Người lạc | dân gom thêm trong ngày hoặc quà | phải dắt về trước chuông | `_bup_follow` |

Quy tắc: biết trước ngay buổi sáng (thẻ chọn đường ghi điểm có gì); bỏ qua không bị phạt; không dùng quảng cáo hay tiền thật để thêm lượt.

### 7.2. Theo từng hoạt động

| Hoạt động | Đề xuất |
|---|---|
| Khai thác | 1 mạch quý mỗi ngày; không thêm đồ trang trí (đúng quyết định đã chốt) |
| Quái hiếm | biến thể màu sáng của quái vùng (tint, scale 1,3), tỉ lệ có trần và bảo hiểm sau N ngày |
| Đầu đàn | mỗi vùng một loài: lợn / bọ chúa / raptor đầu đàn / vua bazan / đầu đàn tàn lửa; rơi thứ riêng |
| Hang, di tích | chưa làm không gian trong nhà; làm "cửa hang/di tích" trên map có quái canh và rương |
| Cứu người | sau 4 người chính, thỉnh thoảng cứu dân thường |
| Thuần hoá | theo dõi dấu chân → đứng cạnh giữ thanh đầy (một tay) → thú theo về; chi tiết do phần thú quyết |
| Kho báu | mọi ngày có đúng một thứ đáng tìm (rương, mạch, đầu đàn hoặc dấu chân), kể cả lối an toàn và vùng 5 |
| Thương nhân, sự kiện | tách khỏi `needs_route`; mở từ khoảng ngày 6–8; vùng 5 cũng có |

### 7.3. Nhiệm vụ ngày và động lực khám phá

- Đổi việc thứ ba thành việc **gắn địa điểm**: "hạ đầu đàn", "mở rương", "tới mạch quý", "tìm dấu chân". Không tăng số việc.
- Sổ sưu tầm theo vùng (quái hiếm, đầu đàn, thú, di tích đã thấy) trong cột nút thu gọn; thưởng khi đủ trang. Đây cũng là chỗ nối endgame.

### 7.4. Khác biệt vùng: mỗi vùng một luật farm, không nút mới

| Vùng | Luật |
|---|---|
| 1 | Học: bao, chuông, một điểm hẹn |
| 2 | Tối: pha lê soi điểm hẹn; đập pha lê nổ làm choáng quái quanh |
| 3 | Bão tro theo đợt; thân cây cháy đổ thành gỗ nhiều nhưng đè quái và người |
| 4 | Dung nham đóng/mở lối theo nhịp (`env_steam_vent`): đi vòng hay chờ |
| 5 | Đất hồi: mạch và quái hiếm nhiều; ba ngày vây thì ban ngày chuẩn bị (nguyên liệu gia cố) |

Map: thêm khoảng 6–10 bố cục mới chỉ bằng dữ liệu `turtle.json`, gán riêng theo vùng; mỗi vùng ít nhất 2 bố cục không dùng ở vùng khác.

### 7.5. Nhịp một tay

- Một vòng 2–2,5 phút, trong đó dưới đất 80–110 s: giữ nguyên.
- Không thêm màn giữa: điểm hẹn hiện trên thẻ chọn đường đã có; ngày không chọn đường thì hiện bằng icon mép.
- Cuối ngày đã xong việc: đã có chuông; cân nhắc gợi ý "về luôn" khi bản đồ cạn.

### 7.6. Thời lượng

| | Số đo hiện có (bot) | Mục tiêu thiết kế (PROPOSAL) |
|---|---|---|
| Buổi sáng | không đo được riêng | 15–30 s |
| Dưới đất + hoàng hôn | 74–107 s | 80–115 s, không tăng `sec` |
| Đêm thường | 22–40 s | 30–45 s |
| Một ngày | 111–146 s | 2–3 phút |
| Một phiên | chưa đo | 10–20 phút (4–8 ngày) |
| Chiến dịch 45 ngày lượt đầu | ≈100 phút chơi thuần (ESTIMATE) | 2,5–3,5 giờ, gồm trùm đánh lại và đọc màn |
| Sau chiến dịch | chế độ tự do có trong code, chưa đo | phiên 10–15 phút |

Không kéo dài farm để đủ giờ; muốn thêm giờ chơi thì thêm lý do chơi lại (sưu tầm, endgame).

## 8. Ưu, nhược điểm

| Phương án | Ưu | Nhược |
|---|---|---|
| A. Tối thiểu: rương cho lối an toàn/vùng 5, sự kiện tách khỏi chọn đường, đầu đàn theo vùng, thêm bố cục | Rẻ, ít rủi ro | Chưa tạo đánh đổi thật |
| B. A + điểm hẹn + nhiệm vụ gắn địa điểm (đề xuất) | Mỗi ngày có 2–3 quyết định; dùng lại hệ thống | Cần chỉnh kinh tế, dẫn đường, test |
| C. B + luật riêng từng vùng + thuần hoá + quái hiếm + sổ sưu tầm | Sâu nhất, có chỗ cho endgame | Nhiều việc; rủi ro lùi Alpha |

## 9. Chi phí triển khai

| Hạng mục | Cỡ | File / dữ liệu / UI / test |
|---|---|---|
| Rương/thứ đáng tìm cho lối an toàn và vùng 5 | S | `tribe.gd` (`cave_def`), test luật ngày |
| Sự kiện tách khỏi `needs_route`, mở sớm | S | `tribe.gd`, `unlocks.json`, hiển thị sự kiện khi không chọn đường |
| Đầu đàn theo vùng | S | `turtle.json` (`alpha`), `_packs`, `tables`; chữ banner |
| Thêm 6–10 bố cục | M | `turtle.json`, script trong `tools/` nếu dữ liệu được sinh; kiểm đường đi, lối không kẹt |
| Điểm hẹn (3–4 loại đầu) | M | file mới cho điểm hẹn, `turtle_world.gd` (`_build_hunt`, `_specials`), `turtle_guide.gd`, `route_screen.gd`, dữ liệu; test sinh map |
| Nhiệm vụ gắn địa điểm | S | `tasks.gd`, `shop.json` |
| Luật riêng từng vùng | M–L | `hazard.gd` mở rộng, `zones.gd`, dữ liệu; đo hiệu năng web |
| Thuần hoá thú | L | hệ mới, lưu, UI, đổi nguồn nhận `new_mounts`, bù bản lưu cũ |
| Quái hiếm + sổ sưu tầm | M | dữ liệu, một màn trong cột nút, lưu |

## 10. Asset hiện có tái dùng được

| Mục đích | File trong `game/assets/` |
|---|---|
| Mốc, di tích, cửa hang | `models/env/env_crystal_arch.glb`, `env_monolith.glb`, `env_boss_gate.glb`, `env_gate_keystone.glb`, `env_ley_pillar.glb`, `env_welcome_sign.glb`, `env_checkpoint.glb` (kiểm trước khi dùng: chưa xem hình) |
| Mạch quý | `env_obsidian.glb`, `env_quartz.glb`, `env_stone_deposit.glb`, `env_wood_pile.glb`, `env_chop_quartz.glb` |
| Rương, lồng, quầy | `env_chest.glb`, `env_cage.glb`, `cur_stall.glb` |
| Mối nguy | `env_steam_vent.glb`, `env_burnt_trunk.glb`, `env_lava_wall.glb`; âm `audio/sfx/da_roi.ogg` |
| Đầu đàn | `models/creatures/elite_stone_rhino.glb`, các `enemy_*.glb` phóng to đổi màu |
| Dân lạc | `npc_villager_a.glb`, `npc_villager_b.glb` |
| Thú hoang | 21 `models/creatures/mount_*.glb` |
| Icon | `ui/icons2/ev_*.png`, `chest.png`, `quest.png`, `map.png`; `ui/art/map_1..5.png` |
| Âm | `canh_bao_bo.ogg`, `jingle_mo_khoa.ogg`, `chuong.ogg` |

## 11. Asset mới thực sự cần

- Bắt buộc cho phương án A và B: **không** (dùng tint/scale và model có sẵn).
- Nên có: 2–3 icon điểm hẹn (dấu chân, mạch quý, hang đầu đàn).
- Chỉ cho C: dấu chân trên đất, hiệu ứng thanh thuần hoá, biến thể màu cho quái hiếm (có thể làm bằng shader).

## 12. Tác động gameplay, kinh tế, tiến trình

- Gameplay: ground từ ~1 lên 2–4 quyết định/ngày.
- Kinh tế: rương thêm cho lối an toàn/vùng 5 và mạch quý làm tăng gỗ đá, Vỏ Sò, Ngọc. Phải giữ tổng kỳ vọng gần hiện tại (đổi chỗ phần mọc sẵn, không cộng thêm); Vỏ Sò từ vùng 3 đã dư (`GAME_PROGRESSION_AND_BALANCE.md` mục 7.4, số đề xuất cũ, cần đo lại ở B5).
- Tiến trình: chuyển một phần phần thưởng từ "tự đến buổi sáng" sang "đi lấy" phải có đường chắc chắn (bảo hiểm) để không chặn cốt truyện.
- Lưu: sổ sưu tầm, tiến độ thuần hoá cần khoá mới, có giá trị mặc định cho bản cũ.

## 13. Rủi ro kỹ thuật

- Điểm hẹn đặt trùng cây đá, vướng đường rùa, hốc kín (đã từng có lỗi kẹt); cần dùng lại `_open_spot` và kiểm `get_id_path`.
- `turtle_world.gd` hơn 1.100 dòng, nhiều agent sửa cùng lúc dễ xung đột; nên đưa điểm hẹn ra file riêng.
- Hiệu năng web: thêm model và ánh sáng ở vùng tối; lag từng do đồ rải và shader dịch giữa trận, cần làm nóng trước.
- Đổi hạt giống/bố cục làm lệch số nền của bộ đo cũ.
- Quái ngày tăng máu (nếu làm) đẩy tỉ lệ gục ban ngày vốn đã cao ở bot vùng 4.

## 14. Đề xuất ưu tiên

| Ưu tiên | Việc |
|---|---|
| **Trước Alpha** | Thứ đáng tìm cho lối an toàn và vùng 5; sự kiện mở sớm, không phụ thuộc chọn đường; đầu đàn theo vùng; thêm bố cục; điểm hẹn 3 loại (đầu đàn, mạch quý, rương); việc ngày gắn địa điểm |
| **Trước Alpha nếu còn sức** | Luật farm riêng cho vùng 2 và 4; dấu chân + thuần hoá bản tối giản (nếu phần thú được duyệt) |
| **Sau Alpha** | Quái hiếm + sổ sưu tầm; luật vùng 3 và 5; di tích nhiều tầng |
| **B5** | Máu quái ngày theo vùng; tỉ lệ gục; giá trị lối dữ; kinh tế; đánh lại trùm vùng 4 |
| **Bỏ** | Kéo dài `sec`; thêm tài nguyên mới; thêm nút bấm trong trận; hang trong nhà cần màn nạp |

Endgame liên quan farm: chế độ sau chiến dịch **đã có** (chọn đường, sự kiện, đêm đông dần có trần), chưa được chơi thử theo tài liệu tôi đọc. Alpha chỉ cần bảo đảm nó chạy và có mục tiêu sưu tầm tối thiểu.

## 15. Quyết định cần chủ dự án duyệt

| # | Vấn đề | Lựa chọn | Đề xuất |
|---|---|---|---|
| Q1 | Mức làm farming | A tối thiểu / B điểm hẹn / C đầy đủ | B trước Alpha, phần còn lại sau |
| Q2 | Điểm hẹn có loại trừ nhau không | (a) làm hết được nếu nhanh; (b) thời gian chỉ đủ 2/3 | (b) |
| Q3 | Vùng 5 có chọn đường, sự kiện, rương không | giữ cao trào thẳng / thêm | thêm thứ đáng tìm, ba đêm cuối giữ nguyên |
| Q4 | Bố cục map | giữ 5 + lật / soạn thêm 6–10 / sinh ngẫu nhiên hẳn | soạn thêm; chưa làm sinh ngẫu nhiên hẳn |
| Q5 | Thú cưỡi | giữ tự mở / chuyển sang đi tìm / kết hợp (mốc chắc chắn + thú hiếm phải săn) | kết hợp, giữ thú đã có của bản cũ |
| Q6 | Chạm ô kỹ năng, vũ khí để dùng ngay đang có trong HUD | giữ làm tuỳ chọn / bỏ cho đúng "chỉ kéo để chạy" | chủ dự án xác nhận; tôi nghiêng về giữ vì không bắt buộc (trái chữ quyết định "không thêm nút", nhưng là nút đã có sẵn) |
| Q7 | Thời lượng mục tiêu | 4 phút/ngày theo kịch bản / 2–3 phút theo thực tế | 2–3 phút, cập nhật kịch bản |
| Q8 | Máu quái ban ngày theo vùng | giữ / tăng | hoãn B5, đo trước |
