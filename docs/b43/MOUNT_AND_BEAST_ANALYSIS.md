# MOUNT & BEAST ANALYSIS: Thú cưỡi, cự thú, bộ lạc (Agent D)

> **Ghi chú của Lead (không phải nội dung agent viết):** Đề xuất săn cả 20 con được thu lại còn 14 con; D-02 đổi thành "chỉ tự cưỡi khi không chậm hơn". Xem Master mục 4.4. Bản thống nhất: [B43_MASTER_DESIGN_PROPOSAL.md](../B43_MASTER_DESIGN_PROPOSAL.md).

## 1. Baseline SHA
`65bcf4a60535d7fd66f05ba711243eef577dba67` (bản chụp chỉ đọc). Không chạy Godot, bot hay test. Mọi số đo bot là số có sẵn trong `docs/do_can_bang/`.

## 2. Phạm vi
- Thú cưỡi (ban ngày), cự thú (chở làng), trang bị cự thú, chuồng thú, dân làng, công trình liên quan, đề xuất săn và thuần hoá, Hươu Thần và Endgame.
- Chỉ xét chế độ Lưng Rùa. Không phân tích vũ khí, trang bị hero, map (trừ chỗ chạm tới thú).
- Nhãn: **FACT**, **ESTIMATE**, **HYPOTHESIS**, **PROPOSAL**.

## 3. Hiện trạng thực tế

### 3.0 Nhiệm vụ → mục trả lời
| Nhiệm vụ | Mục |
|---|---|
| 1 Kiểm kê | 3.1, 3.2 |
| 2 Cách nhận, mở, nâng, dùng | 3.3 |
| 3 Thú cưỡi khác cự thú | 3.4 |
| 4 Nhận thú có quá dễ | 3.5, 5 |
| 5 Dấu vết, thuần hoá | 7.2 |
| 6 Độ hiếm, môi trường, săn có mục tiêu | 7.3 |
| 7 Vai trò từng nhóm | 7.1 |
| 8 Hỗ trợ di chuyển, khai thác, chiến đấu, khám phá | 3.6, 7.4 |
| 9 Chiều sâu cự thú, di cư, xây dựng | 7.5 |
| 10 Dân làng, công trình, trang bị cự thú | 3.7, 7.6 |
| 11 Động lực dùng nhiều thú, thú bị vượt | 3.8, 7.7 |
| 12 Hươu Thần, Endgame | 7.8 |
| 13 Asset tái dùng | 10, 11 |
| 14 Tiến trình 45 ngày | 7.9 |

### 3.1 21 thú cưỡi (FACT: `game/data/mounts.json`, số ở cấp thú 1)
"Chuồng N" là `pen`; "cờ" là `flag`. "Ngày sớm nhất" là **ESTIMATE** theo cờ cốt truyện, giả định không thua đêm trùm và đủ gỗ đá cho chuồng. Với thú mở bằng cờ cứu người hoặc trùm, đó là ngày đạt cờ; thẻ báo hiện sáng hôm sau.
Cú húc = `dmg + per × cấp hero` (`progress.gd:566`).

| Bậc | id · Tên | Điều kiện | Nhanh | Húc (gốc+mỗi cấp) | Giáp | Tầm húc | Lợi thế (`perk.k`) | Ngày sớm nhất |
|---|---|---|---|---|---|---|---|---|
| 1 | boar · Lợn Gai | chuồng 1 | 1.22 | 26+6 | 0 | 1.3 | không có | 6 |
| 1 | goat · Dê Núi | chuồng 2 | 1.20 | 20+5 | 0 | 1.3 | firm: không bị chậm | 6 |
| 1 | leafbird · Đà Điểu Lá | chuồng 2 | 1.28 | 15+4 | 0 | 1.3 | không có | 6 |
| 2 | lizard · Thằn Lằn Gió | chuồng 3 | 1.42 | 15+4 | 0 | 1.3 | không có | 6 |
| 2 | hyena · Linh Cẩu Xương | won, chuồng 3 | 1.26 | 26+6 | 0 | 1.3 | first: húc đầu ×2 | 6 |
| 2 | skullbird · Chim Mỏ Sọ | won, chuồng 4 | 1.24 | 30+7 | 5 | 1.4 | peck: đứng/đi chậm thì mổ | 6 |
| 3 | icebear · Gấu Băng | meo | 1.22 | 40+9 | 12 | 1.5 | ice: làm chậm quái | 9 |
| 3 | axolotl · Kỳ Nhông Pha Lê | meo, chuồng 3 | 1.32 | 32+8 | 0 | 1.3 | heal 0,6%/giây | 9 |
| 4 | rhino · Tê Giác Con | won2 | 1.18 | 52+10 | 25 | 1.6 | không có | 13–14 |
| 4 | antelope · Linh Dương Sấm | won2, chuồng 3 | 1.34 | 38+9 | 0 | 1.4 | spark: giật lan 2 con | 13–14 |
| 4 | zebra · Ngựa Vằn Sét | won2, chuồng 4 | 1.30 | 44+10 | 0 | 1.4 | rush: chạy xa nhanh thêm | 13–14 |
| 5 | emberfox · Cáo Than | veo | 1.38 | 46+10 | 0 | 1.4 | trail: vệt lửa | 19–20 |
| 5 | phoenix · Phượng Đất | veo, chuồng 4 | 1.46 | 54+12 | 0 | 1.4 | burn: đốt | 19–20 |
| 6 | lavabuffalo · Trâu Nham Thạch | won3 | 1.22 | 86+14 | 15 | 1.7 | line: húc thành vệt | 25–26 |
| 6 | ankylo · Giáp Long Lửa | won3, chuồng 4 | 1.20 | 68+12 | 35 | 1.6 | tail: quật đuôi | 25–26 |
| 7 | nghe · Nghê Ngọc | gam | 1.32 | 80+13 | 25 | 1.5 | ward: đỡ 1 đòn/10 giây | 33–34 |
| 7 | jaguar · Báo Đốm Ngọc | gam, chuồng 4 | 1.42 | 95+15 | 10 | 1.5 | leap: phóng tới quái | 33–34 |
| 7 | peacock · Công Cổ | gam, chuồng 5 | 1.40 | 74+12 | 10 | 1.4 | gem: ngọc tự bay | 33–34 |
| 8 | mammoth · Ma Mút Con | won4 | 1.30 | 110+18 | 30 | 1.8 | stomp: giậm đẩy lùi | 40–41 |
| 8 | deer · Hươu Thần Con | won4, chuồng 4 | 1.48 | 96+16 | 15 | 1.5 | heal 1%/giây | 40–41 |
| 8 | tricera · Ba Sừng Con | won4, chuồng 5 | 1.32 | 120+20 | 40 | 1.8 | line | 40–41 |

- **FACT**: 4 con không có `perk`: boar, leafbird, lizard, rhino.
- **FACT**: chuồng mở sau `won` (`buildings.json`, `pen.open`), nên trước ngày 6 không có thú. Giá chuồng cộng dồn gỗ/đá mỗi loại: cấp 1→5 = 25 / 75 / 175 / 350 / 625 (`cost` 25 × `mult` [1,2,4,7,11]).
- **FACT**: trần công trình vùng 1/2/3+ là 3/4/5 (`tribe.gd:48`), nên chuồng 5 chỉ có từ vùng 3.
- Ngày cờ: `tribe.gd:11` (`SAVED`), `tribe.gd:52-55`, `tribe.gd:185-187`; `LENS` `tribe.gd:9`.

### 3.2 6 cự thú (FACT: `beast.gd:5`, `beasts.json`, `beast_power.gd`)
| Cự thú | Điều kiện | Ngày dùng được (ESTIMATE) | Ô đất | Đêm | Ngày (ban ngày) |
|---|---|---|---|---|---|
| Cụ Rùa | có sẵn | 1 | 8 / 10 | không có nét riêng | đổi kiểu mai mua được |
| Ma Mút Đá | won | 6 | theo `plots` | rùng mình khi ≥2 quái leo (11 giây), mất 22% máu; leo lâu ×1,4; tầm chòi ×1,25 | lên bằng vòi |
| Tê Tê Pha Lê | won2 | 14 | 10 | tường băng ở cổng đông nhất (9 giây), 10% máu + đóng băng | đuôi dài |
| Ba Sừng Lửa | won3 | 26 | 13 | sườn nóng: quái đang leo mất 9% mỗi 0,5 giây + bỏng | ngày +20 giây, hoàng hôn −3 giây |
| Rồng Sấm | won4 | 41 | 14 | sét 3 quái đang leo (4 giây), 45% | lên bằng cổ |
| Hươu Thần | won5 | 46 (sau chiến dịch) | 14 | rễ vá rào, lều 1,8% mỗi 2 giây; rào mọc lại 1 lần | không có |

- **FACT**: mọi nguồn "% máu" trần 35% trong 10 giây (`beast_power.gd:9-10`), nên con số 45% của Rồng bị cắt còn 35%.
- **FACT**: trang bị cự thú đeo được trên mọi con (`turtle_arms.gd:23`, `beasts.json` khoá `wear`), còn nét riêng cộng thêm. Nhà không có ô trên lưng mới vẫn giữ công dụng (`beast.gd:24-29`).
- **FACT**: chỉ đổi cự thú buổi sáng trước khi xuống đất (`turtle_screen.gd:65-67`).

### 3.3 Nhận, mở khoá, nâng cấp, sử dụng
| Việc | Hiện trạng | Dẫn chứng |
|---|---|---|
| Mở | Tính trực tiếp từ cấp chuồng và cờ cốt truyện. Không có rương, shop, rơi, mảnh, mồi | `tribe.gd:389-392` |
| Nhận | Tự vào bộ sưu tập, có thẻ báo | `progress.gd:577-587`, `turtle_world.gd:498`, `:1028` |
| Tự cưỡi | Con bậc cao hơn con đang cưỡi được cưỡi ngay | `progress.gd:582` |
| Đổi, cho nghỉ | Màn Nhân vật, tab Thú, lúc nào cũng được, miễn phí | `kit_screen.gd:105-109` |
| Nâng cấp | Tối đa 5; giá 45 × cấp đang có Vỏ Sò, tức 450 Vỏ Sò một con; mỗi cấp +2% tốc, +20% húc và giáp | `shop.json:22`, `progress.gd:498-509`, `mounts.json` (`max`, `dmg_per`, `speed_per`) |
| Dùng | Chỉ ban ngày dưới đất; cần chuồng không hỏng. Lên lưng là xuống thú | `tribe.gd:393`, `turtle_world.gd:537`, `:548` |
| Húc | Tự động khi chạy > 2,4 m/s; mỗi quái 0,6–0,7 giây một lần | `turtle_world.gd:784-793` |
| Trang trí | 2 kiểu yên mua bằng Ngọc, áp cho mọi thú | `shop.json` (`looks.sad_*`), `mounts.gd:5-7` |

Tổng nâng cả 21 con: 9.450 Vỏ Sò (**ESTIMATE**: 21 × 450).

### 3.4 Thú cưỡi khác cự thú
| | Thú cưỡi | Cự thú |
|---|---|---|
| Vai trò | hero cưỡi đi săn | chở cả làng |
| Tác dụng | ban ngày: tốc, giáp, húc, lợi thế | đêm: nét riêng; ngày: chỉ Ba Sừng đổi độ dài ngày |
| Số lượng | 21 | 6 (kể Cụ Rùa) |
| Mở | chuồng + cờ | hạ trùm vùng |
| Nâng cấp | 5 cấp | không; chỉ trang bị cự thú (8 món, 5 cấp) |
| Chọn | bất cứ lúc nào | buổi sáng |

Hai hệ không tương tác (**FACT**: `beast*.gd` không đọc `mounts`, `mount_perk.gd` không đọc `beast`). Tên Ma Mút, Ba Sừng, Hươu Thần trùng giữa "con non" và cự thú, nhưng không có liên hệ gameplay.

### 3.5 Người chơi phải làm gì để có từng con
**FACT**: chỉ có hai việc: (a) góp gỗ, đá vào chuồng; (b) đi hết cốt truyện (hạ trùm, cứu người). Không con nào đòi gặp, tìm, đánh hay chăm con thú. Hai người chơi đi cùng cốt truyện nhận cùng danh sách cùng ngày. Chữ "thuần hoá" chưa có trong code; `docs/ALPHA_1_REQUIREMENTS.md` dòng 34 ghi "chưa có".

Kết luận nghi vấn "quá đơn giản": **xác nhận** về thiếu cảm giác chinh phục. **Bác bỏ một phần** ở chỗ "có đủ quá sớm": các con cần chuồng 4–5 (8/21) đòi 350–625 gỗ và đá mỗi loại, và bot gần như không tới:
- **FACT (log)**: trong `docs/do_can_bang/b4/chuoi/sau_b4/`, chuồng cao nhất là cấp 3 ở mọi chuỗi (khoá `KT.lang.pen`). Bot không bao giờ có 8 con đó.
- **HYPOTHESIS**: người chơi thật có thể cũng ít nâng chuồng. Bot xây theo thứ tự `buildings.order` (`bot_rua.gd:66`), chuồng đứng thứ 8, nên không suy ra người được. Cần người chơi thử.

### 3.6 Hỗ trợ hiện có
| Loại | Có gì | Thiếu gì |
|---|---|---|
| Di chuyển | ×1,18 đến ×1,48 (hero nền 4,0 × 1,25 = 5,0 m/s, nên 5,9–7,4 m/s; `progress.gd:66`) | không vượt địa hình (`player.gd:163` ép y = 0) |
| Khai thác | không có | toàn bộ |
| Chiến đấu | húc; spark/line/trail/burn/peck/tail/stomp/gem/leap; giáp; heal; ward | không dùng ban đêm |
| Khám phá | không có | toàn bộ |

- **FACT**: `docs/Y_TUONG_THU_CUOI.md` mục 6 ghi bot thấy thú bậc cao chủ yếu giúp chạy nhanh; cú húc ít trúng vì vũ khí tầm xa hạ quái trước.
- **ESTIMATE**: cấp hero 31, Lợn Gai húc 26 + 6×31 = 212, đã hơn máu lợn rừng 100 và bọ pha lê 150 (`enemies.json`, chưa nhân hệ số vùng nếu có). Từ giữa game chênh lệch `dmg` giữa các con ít có ý nghĩa với quái nhỏ ban ngày.

### 3.7 Dân làng, công trình, trang bị cự thú
| Đối tượng | Hiện trạng | Dẫn chứng |
|---|---|---|
| 4 dân (Bụp, Mèo, Vèo, Gầm) | mỗi người một công trình; đúng nghề: chòi +50%, chuồng +1 món/sáng, kho +20, rào +50% | `buildings.json` (`villagers`, `help`), `tribe.gd:318-339` |
| Dân gom | 1–5 người theo Lều dân, gỗ 3–7 / đá 3–7 mỗi chuyến | `tribe.gd:374-379`, `worker.gd` |
| Chuồng thú | mở thú cưỡi + "thú tha về" 1–2 trang bị mỗi sáng | `tribe.gd:354`, `turtle_world.gd:501` |
| Đồ cự thú | 8 món, 4 ô, mở theo ngày/cờ, trần cấp 2/3/4/5/5 | `tgear.json`, `progress.gd` `tg_open` |
| Quái/người về phe | Ổ quái con (vùng 2), Gùm (sau trùm 3) | `tribe.gd:202-214`, `nest_screen.gd`, `ally.gd` |

### 3.8 Thú bị vượt hoàn toàn
So `speed`, `dmg`, `armor`, `reach` (≥) và `cd` (≤), có ít nhất một chỉ số hơn hẳn (**ESTIMATE**: tính từ `mounts.json`; lợi thế xét riêng).

| Con | Bị con khác vượt chỉ số | Lợi thế có cứu được không |
|---|---|---|
| deer, tricera | không con nào | đỉnh |
| boar | hyena (≥ mọi số, thêm "first") và 14 con | **không**, không lợi thế |
| leafbird | lizard và 11 con | **không** |
| rhino | tricera | **không** |
| lizard | phoenix, jaguar, deer | **không** |
| goat | gần như mọi con | **không**: lợi thế chết (dưới) |
| axolotl | deer (cùng heal, mạnh hơn) và 7 con | **không** ở cuối game |
| lavabuffalo | tricera (cùng line; vệt dài hơn 4,6 so 3,4) | gần như không |
| các con còn lại | có (chủ yếu jaguar, phoenix, tricera, mammoth) | còn, nhờ lợi thế riêng |

- **FACT**: lợi thế "firm" của Dê Núi **không có tác dụng** trong chế độ Lưng Rùa. Hero chỉ bị chậm qua `health.status.slow()` (`player.gd:161`), nhưng mọi đòn đánh vào hero truyền nguyên tố rỗng (`boss.gd:72-104`, `enemy.gd:254,266`, `projectile.gd:95`, `turtle_world.gd:689`), bẫy tro/lava cũng vậy (`hazard.gd`), và mọi `status.apply` chỉ nhắm quái. Chữ trên thẻ "Không bị làm chậm" đang hứa điều không xảy ra.

## 4. Dẫn chứng source
| Nhận định | Vị trí |
|---|---|
| Mở thú chỉ theo chuồng và cờ | `game/scripts/turtle/tribe.gd:389-392` |
| Cưỡi khi chuồng hoạt động | `tribe.gd:393` |
| Cờ `walk` được đọc nhưng không nơi nào ghi (nhánh chết) | `tribe.gd:393`; tìm `"walk"` cùng `flags` trong `game/scripts` chỉ ra dòng này |
| Tự đổi sang bậc cao hơn | `game/scripts/progression/progress.gd:582` |
| Mặc tốt nhất chọn theo bậc rồi cấp | `progress.gd:572-576` |
| Chỉ số thú | `progress.gd:560-568` |
| Tốc độ, giáp khi cưỡi | `progress.gd:66-67` |
| Lợi thế | `game/scripts/turtle/mount_perk.gd:33-103` |
| Cự thú mở, gặp | `game/scripts/turtle/beast.gd:5-19` |
| Nét riêng cự thú | `game/scripts/turtle/beast_power.gd:25-72` |
| Giải cứu: lồng + quái canh + đi theo | `turtle_world.gd:238-240`, `:889-899` |
| Điểm đặc biệt chạm là kích hoạt | `turtle_world.gd:862-885` |
| Quái đầu đàn giữa ngày | `turtle_world.gd:840-843` |
| Sau chiến dịch vẫn chơi tiếp | `tribe.gd:157-178` (`stage()==6`), `:222` |
| Lưu thú: chỉ cấp, id lạ bị xoá | `game/scripts/save/save_store.gd:152-154` |

## 5. Vấn đề phát hiện
| # | Mức | Vấn đề | Nhãn |
|---|---|---|---|
| V1 | Nặng | 21 thú đều tự đến; không săn, không thuần hoá; không đáp ứng câu "thuần hoá thú đúng cơ chế" của Alpha | FACT |
| V2 | Nặng | Tự đổi sang con bậc cao hơn làm **chậm đi**: ngày 14 nhận Tê Giác (1,18) thay Thằn Lằn (1,42) hoặc Kỳ Nhông (1,32); ngày 26 Trâu (1,22) thay Cáo/Phượng (1,38–1,46). Thứ tự khoá rhino đứng trước antelope cùng bậc nên chọn Tê Giác. Con mới ở cấp 1, công nâng con cũ mất tác dụng | FACT (`progress.gd:580-582`), ESTIMATE kịch bản |
| V3 | Vừa | Lợi thế Dê Núi không tác dụng | FACT |
| V4 | Vừa | 4 con không lợi thế, bị vượt hoàn toàn; bậc đồng nghĩa mạnh hơn nên sưu tầm không có lý do | FACT |
| V5 | Vừa | Vai trò thú chỉ là "nhanh + húc"; không khai thác, không khám phá; húc ít trúng | FACT + số bot |
| V6 | Vừa | 8/21 con đòi chuồng 4–5, bot không bao giờ tới; 3 con bậc 8 chỉ dùng tối đa 5 ngày (ngày 41–45) | FACT |
| V7 | Vừa | Thẻ thú ghi "Hạ Bọ chúa / Thằn lằn than đầu đàn / Bọ bazan" nhưng cờ thật là cứu người (`meo`, `veo`, `gam`). Hạ trùm vùng khi chưa cứu vẫn đặt cờ (`tribe.gd:187`) | FACT |
| V8 | Vừa | Cụ Rùa không có nét đêm nào; từ Ma Mút trở đi quay về Cụ Rùa chỉ còn lý do thẩm mỹ hoặc ô đất | FACT |
| V9 | Vừa | Cự thú không ảnh hưởng di cư/ban ngày (trừ Ba Sừng), không nhiệm vụ riêng | FACT |
| V10 | Nhẹ | Hươu Thần chỉ xuất hiện sau ngày 45 | FACT |
| V11 | Nhẹ | Không thấy thú đang có trong làng; chuồng chỉ bày lợn rừng và khỉ làm cảnh (`buildings.json`, `pen.add`) | FACT |
| V12 | Nhẹ | Thú vào ban đêm không có vai trò, là chủ ý ("Sức mạnh chỉ ở ban ngày"); đề xuất dưới giữ nguyên chủ ý này | FACT |

## 6. Nguyên nhân
1. Thú dựng theo mô hình vũ khí 8 bậc ("màu khung và mốc mở dùng chung", `Y_TUONG_THU_CUOI.md` mục 1), nên mở bằng cổng cốt truyện và coi bậc là sức mạnh.
2. `mount_open()` là hàm suy ra từ tiến trình, không lưu "đã bắt được", nên không có chỗ cho quá trình săn.
3. Vai trò thiết kế dựa trên chiến đấu, trong khi chiến đấu ban ngày đã do vũ khí lo.
4. Luật tự cưỡi giả định bậc cao luôn tốt hơn; dữ liệu tốc độ không đơn điệu theo bậc.

## 7. Phương án cải tiến (PROPOSAL, chưa duyệt, mọi con số là khởi điểm)

### 7.1 Bốn vai, mỗi con một vai
Vai là một trường dữ liệu `role` trong `mounts.json`, hiện bằng một icon trên ô thú.

| Vai | Con | Việc ban ngày |
|---|---|---|
| **Thồ** (khai thác) | boar, goat, rhino, lavabuffalo, ankylo, tricera | chặt/đập nhanh hơn hoặc mỗi mỏ thêm món; mang thêm trong kho |
| **Chạy** (đường xa) | leafbird, lizard, zebra, phoenix, deer | tốc độ; giảm đồ mất khi về trễ |
| **Săn** (chiến đấu) | hyena, skullbird, antelope, emberfox, jaguar, peacock | giữ lợi thế hiện có |
| **Hộ thân/Dò** (khám phá) | icebear, axolotl, nghe, mammoth | hồi máu/đỡ đòn; mũi tên chỉ tới rương, dấu chân, mỏ to |

- Giữ nguyên mọi `perk` đang chạy. Chỉ thêm một nét vai cho con đang trống hoặc chết: boar (thồ), leafbird/lizard (chạy), rhino (thồ), goat (đổi "firm" thành "không trúng vệt tro/lava" hoặc thồ đá).
- Trần cho nét khai thác phải nhỏ vì ảnh hưởng kinh tế gỗ đang thiếu (`GAME_PROGRESSION_AND_BALANCE.md` mục 13.3). Giá trị để B4.5/B5.

### 7.2 Dấu chân → giải cứu/dụ → dắt về (một tay, không nút mới)
Áp cho mọi con trừ boar (boar vẫn cho ngay khi xây chuồng, làm tutorial).

| Bước | Người chơi làm | Tái dùng |
|---|---|---|
| 1 Điều kiện hiện tại đạt (chuồng + cờ) | thay vì nhận thú: thẻ "Có dấu vết của X" | `new_mounts` |
| 2 Sáng hôm sau, bản đồ có 3 vết chân | chạy ngang qua là nhặt, mũi tên chỉ vết kế | `_special`/`_specials`, `turtle_guide` |
| 3 Cuối vết: con thú | một trong ba kiểu thử thách, theo vai | dưới |
| 4 Thú đi theo, phải về lưng trước chuông | chạy | `_bup_follow` (`turtle_world.gd:889-899`), Đá Tim |
| 5 Vào chuồng | thẻ báo, thú hiện trong chuồng | `loot.emit`, `pen.add` |

Ba kiểu thử thách, đều tự động:
- **Cứu** (Săn, Thồ): thú trong lồng, có bầy canh; hạ hết thì lồng vỡ. Đúng cơ chế lồng cứu người đang có.
- **Dụ** (Chạy, Dò): đứng trong vòng tròn N giây, thú lại gần; bị đánh thì vòng tụt. Tự đánh vẫn chạy.
- **Đuổi** (con nhanh): thú chạy vòng theo lối đi, áp sát đủ lâu thì chịu. Tốn công nhất; làm sau.

Lý do dùng "cứu từ quái" làm kiểu chính: model thú **đã đóng sẵn yên** (`Y_TUONG_THU_CUOI.md` mục 2, mục 5), nên con "hoang" đeo yên trông lạ; con bị quái bắt giữ thì giải thích được. Cần xem bằng mắt trên model (**HYPOTHESIS**).

Không để kẹt hoặc lỡ vĩnh viễn: chuông reo mà chưa về thì thú ở lại, dấu chân hiện lại hôm sau; dắt về không mất đồ do trễ; không quay may rủi ở bước bắt.

### 7.3 Độ hiếm, môi trường, săn có mục tiêu
- Độ hiếm: dùng nguyên 8 bậc đang có; không thêm trục độ hiếm, không rơi ngẫu nhiên, không thú trùng.
- Môi trường sống: trường `land` theo cờ mở (dữ liệu đã hàm ý):

| Vùng | Ngày | Thú có dấu vết |
|---|---|---|
| Hang Pha Lê | 6–13 | goat, leafbird, lizard, hyena, skullbird, icebear, axolotl |
| Đồng Tro | 14–25 | rhino, antelope, zebra, emberfox, phoenix |
| Tim Núi Lửa | 26–40 | lavabuffalo, ankylo, nghe, jaguar, peacock |
| Đất Xanh | 41–45 | mammoth, deer, tricera |

- Hành trình một chiều, nên con chưa bắt **phải** còn hiện dấu ở vùng sau và ở Endgame.
- Nhịp: tối đa 1 dấu vết mỗi ngày, ngày trùm và ngày cứu người không có. **ESTIMATE**: ngày 6–45 còn khoảng 30 ngày hợp lệ cho 20 con, đủ nếu không dồn; vùng 2 (8 ngày, 7 con) chật nên tràn sang Đồng Tro.
- Săn có mục tiêu: ở tab Thú, chạm con chưa có → "Theo dấu". Sáng hôm đó dấu chân nằm ở lối dữ (nhiều đồ hơn, quái đông hơn), đánh dấu icon móng trên thẻ chọn đường. Không màn mới.

### 7.4 Thú giúp đời sống ban ngày
- Khai thác: vai Thồ (7.1).
- Khám phá: vai Dò kéo dài tầm mũi tên chỉ rương và vết chân; không cần sương mù hay map mới.
- Di chuyển: giữ tốc độ; **không** đề xuất bay, leo vách (kịch bản gốc dòng 80 có nêu) vì cần làm lại địa hình và va chạm.
- Chiến đấu: giữ perk; không nâng dmg ở B4.3.

### 7.5 Chiều sâu cự thú
| Mức | Nội dung | Cỡ |
|---|---|---|
| a | Mỗi cự thú một nét **ban ngày** bên nét đêm: Cụ Rùa thêm chỗ chứa (`cap`), Ma Mút thêm đá, Tê Tê thêm tầm hút đồ, Ba Sừng giữ +20 giây, Rồng rút thời gian lên lưng, Hươu dân gom thêm. `beasts.json` đã đọc `day`, `dusk`, `climb`, `reach` | S–M |
| b | Một "mong muốn" mỗi cự thú (mang về N loại đồ của vùng) để mở nét ban ngày; dùng ô góp đồ sẵn có | M |
| c | Chọn cự thú theo đêm: thẻ buổi sáng cho biết kiểu đợt quái (leo nhiều, đông một cổng) để chọn Ma Mút hay Tê Tê | S |

Di cư: để Agent phụ trách map; phía cự thú chỉ đề nghị mỗi lần đổi vùng có một lần "đi trên lưng con mới" và thú cưỡi vùng mới bắt đầu để dấu.

### 7.6 Dân, công trình, đồ cự thú
- Mèo ("dỗ thú giỏi"): ở chuồng thì bầy canh yếu hơn hoặc vòng dụ nhanh hơn, giữ +1 món.
- Chuồng thú: cấp chuồng = số vai được mang dấu, không chặn cứng từng con ở cấp 4–5. Đề xuất hạ yêu cầu 4–5 của skullbird, zebra, phoenix, ankylo, jaguar, deer, peacock, tricera xuống ≤3, hoặc thay bằng điều kiện săn (cần duyệt vì đổi nhịp nhận thú).
- Thú rảnh đi theo dân gom (tối đa 2–3 con hiển thị) và tăng `haul` nhỏ: thú không cưỡi vẫn có ích và nhìn thấy được.
- Đồ cự thú: giữ 8 món. Khoảng trống ngày 7–14 và sau 26 đã ghi ở mục 13.5 tài liệu tiến trình; không đề xuất món mới.

### 7.7 Động lực sưu tầm và đổi thú
1. Vai khác nhau theo ngày: ngày cần gỗ cưỡi Thồ, ngày tro rơi cưỡi Hộ thân, ngày săn dấu cưỡi Dò.
2. Bỏ tự đổi thú khi con mới chậm hơn hoặc khác vai; chỉ báo huy hiệu "mới" (sửa V2).
3. Cấp thú chuyển theo **vai** hoặc hoàn Vỏ Sò khi đổi (chọn một; đơn giản nhất: con mới bắt được vào cấp bằng cấp thấp hơn của con đang cưỡi một bậc, cần duyệt).
4. Mốc bộ sưu tập (5/10/15/21 con): thưởng trang trí (yên), không thưởng sức mạnh.

### 7.8 Hươu Thần và Endgame
- **FACT**: sau trùm cuối game không dừng: `stage()==6` dùng bản đồ tự do 4 chủ đề xanh và đêm `after` tăng tối đa 10 ngày (`tribe.gd:158`, `:222`); Hươu Thần được gặp ngay sau đoạn kết (`turtle_main.gd:50-70`), nên **có** đêm để dùng, chỉ là ngoài 45 ngày.
- Alpha: không thêm gì cho Hươu. 45 ngày là trọn vẹn khi Hươu là phần thưởng kết.
- Sau Alpha: Endgame "Đất Xanh" gồm (1) dấu vết các con còn thiếu; (2) biến thể con đầu đàn hiếm theo ngày, thưởng trang trí; (3) cự thú thay phiên đón đêm theo chủ đề; (4) Hươu + Tượng Tim là làng cuối.
- **HYPOTHESIS**: vì độ khó `after` chững sau 10 ngày, Endgame hiện tại sẽ nhàm; cần người chơi thử.

### 7.9 Tiến trình thú trong 45 ngày (PROPOSAL; ngày là khoảng mong muốn)
| Ngày | Cưỡi | Cự thú | Việc mới liên quan thú |
|---|---|---|---|
| 1–5 | chưa có | Cụ Rùa | thấy vết chân lạ ở ngày 5 (gợi ý) |
| 6 | boar (cho ngay, dạy cưỡi) | Ma Mút | xây chuồng |
| 7–8 | goat hoặc leafbird | | bài săn dấu đầu tiên |
| 9–13 | icebear, lizard, hyena | | Mèo vào chuồng; vai thú |
| 14–19 | rhino, antelope, zebra | Tê Tê (14) | săn có mục tiêu ở lối dữ |
| 20–25 | emberfox, phoenix, phần còn lại vùng 2 | | |
| 26–32 | lavabuffalo, ankylo | Ba Sừng (26) | chọn cự thú theo đêm |
| 33–40 | nghe, jaguar, peacock | | |
| 41–45 | mammoth, deer, tricera | Rồng (41) | |
| 46+ | con còn thiếu | Hươu Thần | Endgame |

### 7.10 Ba mức phương án
| Mức | Gồm | Đánh giá |
|---|---|---|
| 1 Tối thiểu | sửa V2, V3, V7; thêm icon vai và nét cho 4 con trống | rẻ; chưa đạt yêu cầu "thuần hoá" của Alpha |
| 2 Vừa (**đề xuất**) | mức 1 + dấu chân/cứu/dụ/dắt về + chọn con để săn + thú đi cùng dân + nét ngày cự thú | đạt Alpha, không model mới bắt buộc |
| 3 Sâu | mảnh thú, phẩm chất ngẫu nhiên, nhiều ô chuồng nuôi, lai giống | không hợp một tay và quy mô hiện tại; đề nghị bỏ |

## 8. Ưu, nhược điểm
| Phương án | Ưu | Nhược |
|---|---|---|
| Dấu chân (7.2) | mỗi ngày có việc; dùng lại cứu người, điểm đặc biệt; không may rủi | thêm việc trong 100 giây ngày săn; trùng với cứu người, rương nếu dồn |
| Vai thú (7.1) | lý do đổi thú; ít code | dễ lệch kinh tế gỗ đá; thêm thứ để hiểu |
| Bỏ tự đổi (7.7) | hết bị chậm ngoài ý | người chơi có thể không biết có thú mới (dùng huy hiệu) |
| Nét ngày cự thú (7.5a) | lý do đổi cự thú, gắn di cư | đổi cự thú đang có hệ quả xếp nhà; thêm test |
| Thú đi cùng dân | thấy được, hợp "xây phải thấy" | thêm 2–3 model động trên lưng, rủi ro giật |

## 9. Chi phí triển khai
| Hạng mục | Cỡ | File, dữ liệu, UI, test |
|---|---|---|
| Sửa tự đổi thú | S | `progress.gd:577-587`; test thêm trong `test_rua`/`test_b4` |
| Sửa Dê Núi, chữ `need` | S | `mounts.json`, `mount_perk.gd` |
| Trường `role` + icon + nét cho con trống | M | `mounts.json` (21 dòng), `mount_perk.gd`, `turtle_world.gd` (`_work`, nhặt đồ), `kit_screen.gd` |
| Dấu chân, cứu, dụ, dắt về | L | file mới cạnh `turtle_world.gd`, `zones.gd` (chỗ đặt), `tribe.gd` (`mount_open` đọc thú đã bắt), `progress.gd`, `turtle_guide.gd`, `turtle_hud.gd`, `turtle_coach.gd` (hướng dẫn), `save_store.gd`; bộ test mới |
| Chọn con để săn | S–M | `kit_screen.gd`, `route_screen.gd` |
| Nét ngày cự thú | M | `beasts.json`, `beast.gd`, `turtle_screen.gd` (chữ) |
| Thú đi cùng dân | M | `worker.gd`, `turtle_world.gd`; đo `perf_rua` |
| Endgame săn thú | M | `tribe.gd` (`free_def`), dữ liệu; sau Alpha |

Không ước giờ công; số hạng mục S 3, M 4, L 1 (chưa kể Endgame).

## 10. Asset hiện có tái sử dụng được (đã đối chiếu `ASSETS.tsv`)
| Dùng cho | File trong `game/assets/` |
|---|---|
| 21 thú | `models/creatures/mount_<id>.glb` + albedo, glow (đủ 21; chỉ clip `idle`, `run` theo tài liệu) |
| Icon thú, cự thú, đồ | `ui/icons2/mt_<id>.png` (21), `beast_*.png` (6), `tg_*.png` (8) |
| Yên | `models/creatures/skins/mount_<id>_sad_red.jpg`, `_sad_royal.jpg` |
| Lồng cứu | `models/env/env_cage.glb` |
| Chuồng | `models/env/env_pet_pen.glb`, `pet_stone_monkey.glb` |
| Mồi, cảnh chỗ dụ | `env_bush_berries`, `env_hollow_log` (đang dùng trong `buildings.json`) |
| Bầy canh | `enemy_wild_boar`, `enemy_wild_monkey`, `enemy_rock_lizard`, `enemy_crystal_beetle`, `enemy_cave_bat`, `enemy_ember_raptor`, `enemy_basalt_beetle`, `elite_stone_rhino` (`.glb`) |
| Icon vai | `ui/icons2/paw.png`, `boot.png`, `chest.png` |
| Hiệu ứng, tiếng | `vfx/eteru/dust.webp`, `audio/sfx/pet_khi_keu*.ogg`, vòng `vfx.ring` |

**Model thú hoang tương ứng:** không có model hoang riêng cho 21 thú. Chỉ có họ hàng gần ở phía quái: lợn rừng, thằn lằn, tê giác (`enemy_wild_boar`, `enemy_rock_lizard`, `elite_stone_rhino`), trông khác thú cưỡi. Cách rẻ nhất là dùng chính `mount_<id>.glb` (có yên) trong lồng.

## 11. Asset mới thực sự cần
| Asset | Cần không |
|---|---|
| Hình vết chân (1 texture hoặc dựng bằng mã như đĩa lửa `hazard.gd`) | cần; không tìm thấy file vết chân trong `ASSETS.tsv` |
| 3–4 icon vai | có thể dùng `paw`, `boot`, `chest`; thiếu icon "thồ" thì dùng `wood` |
| Model thú hoang, clip bị đánh/nằm/đi bộ | **không cần**; chấp nhận `run` phát chậm khi đi theo |
| Vài tiếng thú | tuỳ chọn |

## 12. Tác động gameplay, kinh tế, tiến trình
- Gameplay: ngày săn có thêm mục tiêu thay đổi; rủi ro quá tải khi cùng ngày có lồng người, rương, sự kiện, lợn đầu đàn. Giữ tối đa một dấu vết và né ngày cứu người, trùm.
- Kinh tế: vai Thồ tăng gỗ đá, đúng chỗ đang thiếu; phải đặt trần thấp và đo ở B4.5. Vỏ Sò: nhiều con đáng nâng hơn tạo thêm chỗ tiêu (đang dư từ vùng 4). Bầy canh rơi đồ (`turtle_world.gd:1042-1046`), nên tăng nhẹ nguồn trang bị, Vỏ Sò.
- Tiến trình: thú đến chậm hơn hiện tại 0–vài ngày; đêm không đổi vì thú không dùng ban đêm. Số đo đêm B1–B4 không bị ảnh hưởng trừ khi nét ngày cự thú đụng công trình.
- Tốc độ: giảm tự đổi sang con chậm làm người chơi nhanh hơn một chút so với hiện tại.

## 13. Rủi ro kỹ thuật
| Rủi ro | Chi tiết | Giảm thiểu |
|---|---|---|
| Bản lưu cũ mất thú | `mount_open` hiện suy ra từ cờ (`tribe.gd:389`); nếu đổi sang "đã bắt" mà không chuyển đổi thì mất hết | coi mọi id đã có trong `s.mounts` là đã bắt; bản lưu cũ có đủ cờ mà chưa vào `s.mounts` thì cấp luôn một lần |
| Lưu giữa ngày | chỉ lưu buổi sáng; thoát khi đang dắt thú là làm lại | ghi "đã bắt" lúc lên lưng; thú đang dắt không lưu |
| Cứu người trùng lúc | `_cage`/`bup` là biến đơn (`turtle_world.gd:238-239`, `:889`) | đối tượng riêng cho thú, không dùng chung biến |
| Đường đi, vật cản | thú đi theo đi thẳng, có thể xuyên đá | chấp nhận như Bụp (dịch chuyển khi xa > 14 m) |
| Hiệu năng | thêm model động | tối đa 1 thú hoang + 2 thú cạnh dân; đo `perf_rua` |
| `Late` (gói tải thứ hai) | cự thú chờ `Late.full` (`beast.gd:11`) | kiểm model thú cũng nằm gói nào trước khi đặt trong bản đồ (**HYPOTHESIS**) |

## 14. Đề xuất ưu tiên
| Ưu tiên | Hạng mục |
|---|---|
| Trước Alpha, sửa lỗi | V2 tự đổi thú làm chậm; V3 Dê Núi; V7 chữ điều kiện; nhánh chết `walk` |
| Trước Alpha | Dấu chân + kiểu Cứu + dắt về (chỉ một kiểu trước); chọn con để săn; icon vai + nét cho 4 con trống; hạ ngưỡng chuồng 4–5 |
| Trước Alpha nếu còn sức | kiểu Dụ; nét ngày cự thú; thú đi cùng dân |
| Sau Alpha | kiểu Đuổi; Endgame săn thú và đầu đàn hiếm; mong muốn cự thú |
| B5 | chỉ số vai, húc, giá nâng, nhịp dấu vết |
| Bỏ | bay/leo vách; phẩm chất ngẫu nhiên, thú trùng, lai giống; model mới cho thú hoang |

## 15. Quyết định cần chủ dự án duyệt
| ID | Vấn đề | Lựa chọn | Đề xuất |
|---|---|---|---|
| D-01 | Thú tự đến, chưa có thuần hoá | A giữ; B dấu chân → cứu/dụ → dắt về; C mảnh thú/may rủi | **B**, boar vẫn cho ngay |
| D-02 | Tự đổi sang con bậc cao làm chậm | A giữ; B không tự đổi, chỉ báo; C chỉ tự đổi khi mọi chỉ số ≥ | **B** |
| D-03 | Vai cho thú | A chỉ perk; B bốn vai, có vai khai thác; C bốn vai, không đụng khai thác | **B** với trần thấp |
| D-04 | Dê Núi có lợi thế chết | A thêm nguồn làm chậm; B đổi lợi thế (né vệt tro/lava hoặc thồ đá) | **B** |
| D-05 | 8 con đòi chuồng 4–5 | A giữ; B hạ còn ≤3, khó bằng săn; C giữ cho riêng bậc 7–8 | **B** |
| D-06 | Cấp thú mất khi đổi | A giữ; B con mới nhận cấp gần con đang cưỡi; C cấp theo vai; D hoàn Vỏ Sò | **C** nếu làm D-03, không thì A |
| D-07 | Cự thú chỉ khác ban đêm; Cụ Rùa trống | A giữ; B mỗi con thêm nét ngày; C thêm nhiệm vụ riêng | **B** |
| D-08 | Hươu Thần | A giữ làm phần thưởng kết; B cho dùng ở đêm 45; C mở sớm | **A** |
| D-09 | Endgame trong Alpha | A không; B chỉ săn con còn thiếu; C đầy đủ | **B** nếu D-01 = B (gần như miễn phí), còn lại sau Alpha |
| D-10 | Dùng model có yên cho thú chưa thuần | A chấp nhận, kể là bị quái bắt; B làm lại texture không yên (21 bản) | **A** |

**Trái quyết định đã chốt:** không có. Đề xuất giữ một tay, không nút trong trận, 8 bậc thú, không bán sức mạnh, không màn trung gian. Riêng D-02 đổi "luật tự thêm" ở `Y_TUONG_THU_CUOI.md` mục 4.
