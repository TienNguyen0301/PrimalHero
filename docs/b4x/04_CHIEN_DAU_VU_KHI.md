# Agent 4 — Chiến đấu, vũ khí, kỹ năng (B4X, 31/12/2026)

Nhãn: **FACT** đọc trong mã/dữ liệu bản 1.5 (đường dẫn tính từ `game/`) · **ƯỚC TÍNH** tính tay/script · **GIẢ THUYẾT** cần người chơi thử · **ĐỀ XUẤT**. Không chạy Godot.

## 0. Kết luận

1. Ban ngày quái **không khoẻ lên** theo ngày (chỉ quái đêm, `tribe.gd` `foe_k`). Từ khoảng ngày 10, thằn lằn chết 1 phát. Đây là gốc của "quá nhanh, không đọng lại".
2. Thẻ lên cấp là 9 con số (`data/progression.json`), tổng 35 lượt; hero cấp 31 đã lấy 30 lượt. Cuối chiến dịch ai cũng giống nhau. Không thẻ nào đổi cách chơi.
3. 6 vũ khí khác nhau thật ở bậc 1, nhưng **thang hiệu ứng bậc dùng chung** (hất, chậm, giật lan, cháy, đất nóng, ngọc, hồn thú) nên càng lên bậc càng giống nhau.
4. Sửa rẻ nhất và đáng nhất: thẻ "nét" đổi hành vi theo vị trí đứng; 3 mốc hành vi riêng mỗi vũ khí; mỗi trùm một cách lợi dụng địa hình.
5. Không thêm nút, không thêm vũ khí, không thêm trang bị.

## 1. Đánh giá chiến đấu hiện tại

### 1.1. Thời gian hạ (ƯỚC TÍNH)

Bản lưu "chuẩn" theo công thức `tests/do_dem.gd` `_build`, Ná ô chính, hero Rốc, một mục tiêu. Không tính nảy, món phụ, chòi, thú, chí mạng, thời gian đạn bay. "s" là từ phát đầu tới phát kết liễu.

| Ngày (bậc Ná) | Một phát / nhịp | Thằn lằn đá ngày | Lợn rừng ngày | Tê giác ngày | Đêm: thằn lằn đá | Sỏi khổng lồ / máu thằn lằn đá |
|---|---|---|---|---|---|---|
| 1 (1) | 23 / 0,50 s | 3 phát, 1,0 s | 5 phát, 2,0 s | 15 phát, 7 s | 3 phát | 1,8× |
| 5 (1) | 47 / 0,43 s | 2 phát, 0,4 s | 3 phát, 0,9 s | 8 phát, 3 s | 2 phát | 2,6× |
| 10 (2) | 81 / 0,38 s | **1 phát** | 2 phát, 0,4 s | 5 phát, 1,5 s | 3 phát, 0,8 s | 5× |
| 20 (4) | 174 / 0,37 s | **1 phát** | 1 phát | 2 phát, 0,4 s | 2 phát, 0,4 s | 11× |
| 35 (6) | 347 / 0,33 s | **1 phát** | 1 phát | 1 phát | 3 phát, 0,7 s | 28× |

- FACT: tài liệu dự án đã đo cùng hiện tượng (`GAME_PROGRESSION_AND_BALANCE.md:504`): 2,6 phát ở ngày 1, còn 0,1–0,4 ở ngày 40–45; mục tiêu đã ghi là 2–3,5 phát.
- FACT: nhịp đánh gốc bị chia thêm `pace.rate` 1,6 (`progress.gd:119`), nên Ná bắn 2 viên/giây ngay ngày 1.

### 1.2. Kỹ năng chiếm bao nhiêu sát thương

- ƯỚC TÍNH, một mục tiêu (sát thương một lần tung chia hồi chiêu): 8–15% tổng (ngày 1: 8 so với 47/giây; ngày 35: 208 so với 1.267).
- Theo cụm thì gần như 100%: Sỏi 110 sát thương, bán kính 3,2, lớn hơn máu thằn lằn con (40) và đá (60). Tự tung khi `near.size() >= 2` trong 6,5 m (`combat_controller.gd:104`). Khớp quan sát của Lead: 3 con chết dưới 1 giây.
- Vấn đề không phải kỹ năng mạnh, mà là **tung trước khi người chơi kịp nhìn**, và vào đàn không đáng tung.

### 1.3. Sáu vũ khí khác nhau thật ở đâu

| | Đòn | Nội tại (`weapons.json` `fam`) | Người chơi làm gì khác đi |
|---|---|---|---|
| Ná | một con, 0,8 s | phát thứ 5 choáng | không |
| Cung | một con, 0,85 s | xuyên thêm 1 (×0,6) | gần như không: ít khi cố xếp hàng |
| Nỏ | nổ 1,2 m, 1,5 s | hất xa hơn | không: hất không gây gì |
| Lao | nổ 2,0 m, 1,6 s | +30% đầu đàn, trùm | không |
| Boomerang | nổ 1,6 m, bay về | lượt về trúng lại | **có**: lượt về bám theo hero (`projectile.gd` `_back`), nhưng người chơi không nhận ra |
| Ống thổi | nổ độc 1,7 m | chết thì lây | ít |

FACT: cả 6 cùng tầm 6 m (`progression.target_range`; trường `range` của vũ khí không được đọc). Cả 6 hiện khác nhau ở **kết quả**, gần như không khác ở **cách chạy**. FACT (B3 mục 5): nhóm người chơi bình thường thắng 100% đêm đo với cả 6.

### 1.4. Bậc nào đổi hành vi

| Bậc | Thêm | Đổi hành vi người chơi? |
|---|---|---|
| 1→2 | hất nhẹ 1,2 | không |
| 3 | chậm | không (chỉ thấy quái đổi màu) |
| 4 | giật lan 3 | đổi hình ảnh và cách dọn đàn, không đổi cách chạy |
| 5 | cháy (thay giật lan) | không; đám đông **yếu đi** (B3 F1) |
| 6 | nổ rộng + đất nóng | có một chút (dụ quái qua đất nóng) |
| 7 | ngọc tự tìm quái | không |
| 8 | hồn thú mỗi 6 phát | không, nhưng là khoảnh khắc đẹp |

Không bậc nào đòi người chơi đứng khác đi. FACT: mỗi bậc chỉ có đúng phần của nó (`data_db.gd` `fam_at`). Lỗi F9 (nảy tăng bộ đếm hồn thú) đã được chặn bằng `_goc` trong bản 1.5.

### 1.5. Thẻ, trang bị, trùm

- **Thẻ:** 9 loại đều là %. `area` chỉ nới bán kính (Ná, Cung bậc thấp bán kính 0 nên vô dụng). Cấp 1→31 cần khoảng 65.000 kinh nghiệm (ƯỚC TÍNH theo `50·L^1,35`).
- **Trang bị:** `gear.json` `rua` có **đúng một dòng món cho mỗi ô** (mũ, giáp, giày, bùa). Không có gì để chọn; "mặc tốt nhất" luôn đúng. Trang bị là thanh tiến độ, không phải build.
- **Trùm:** 5 trùm vùng dùng chung `boss.gd`: quét (quạt), húc (vệt), đập vòng, gai. Khác nhau ở thứ tự chuỗi, máu (2.900 → 33.000), thời gian báo đòn, màu gai. Vùng an toàn bên trong vòng đập (`stomp.inner`) là cơ chế hay nhất hiện có nhưng không được làm nổi.
- **Trùm giữa:** `alpha/elite` là quái to; bọ chúa, đầu đàn than gọi con (`enemy.gd` `_on_damaged`), đó là nét riêng duy nhất.
- **Ảnh chụp** (`danh/95_05`): 7 quái chồng một cụm, số sát thương và biển thông báo che nhau; (`boss/43_trum_2`): trùm chớp hồng che nửa sân.

### 1.6. Đang tốt, giữ nguyên

Báo đòn quạt/vệt/tròn/vòng; văng xác khi chết; khựng và bẹp khi trúng; né mới ra đòn khi trong khung hình (`world.sees`); 6 kỹ năng (mỗi cái đúng hình vũ khí); nội tại 6 loại; chậm hình khi hạ trùm; húc bằng thú.

## 2. Sáu vũ khí: vai trò gắn với đường chạy

Nguyên tắc: một câu "đứng thế này thì được thưởng", nhìn là biết. Giữ nguyên nội tại và hiệu ứng nguyên tố theo bậc (tên và art đã gắn). **Thêm 3 mốc hành vi ở bậc 2, 4, 7, cộng dồn, không thay nhau.** Chọn 2/4/7 vì bậc 2 tới ngay sau trùm ngày 5 (nằm trong slice), bậc 4 ngày 13, bậc 7 ngày 33.

| Vũ khí (kỹ năng giữ) | Vai, cách chạy được thưởng | Mạnh / yếu | Bậc 2 | Bậc 4 | Bậc 7 | Thú / thẻ hợp |
|---|---|---|---|---|---|---|
| **Ná** (Sỏi khổng lồ) | Thả diều: **đang chạy thì bắn nhanh +25%** | nhịp nhanh, khống chế / yếu trước giáp | viên choáng to hơn, nhìn thấy rõ | viên thứ 5 nảy sang 2 con và choáng cả ba | chạy đủ 3 s: phát kế là 3 viên xoè | Thằn Lằn Gió / Đà chạy, Choáng lan |
| **Lao** (Rừng lao) | Dừng–ném–chạy: **đứng 0,6 s thì cây kế nặng gấp đôi** | trùm, đám dày / hở khi đứng | lao nặng ghim chân 1 s | lao nặng phá giáp 4 s | lao nặng cắm lại 3 s thành chông, quái chạy qua bị đau | Tê Giác / Đứng vững, Đục giáp |
| **Cung** (Mưa tên) | Xếp hàng: chạy để quái nối đuôi | xuyên hàng / yếu khi bị vây | xuyên 2 con | **mỗi con xuyên qua, tên đau thêm 25%** | xuyên từ 3 con: mưa tên nhỏ ở con cuối | Thằn Lằn Gió / Đà chạy, Đánh lưng |
| **Nỏ** (Loạt tên xuyên) | Ép tường: **hất quái đập vào đá, cây, rào thì choáng và +50%** | phá đội hình / bãi trống | đập tường thì nứt giáp | quái bị hất đâm con khác, cả hai choáng | đập tường nổ sóng 2 m | Ba Sừng, Trâu Nham / Húc tường |
| **Boomerang** (Vòng xoáy) | Đi ngang: **lượt về đi theo hero, lái đường về qua đàn** | đám vừa / trùm đơn | vẽ vệt đường về, đau ×1,4 thay ×1,2 | lượt về kéo quái lại gần đường bay | bắt được 3 con lượt về thì ném lại ngay | Linh Dương / Đà chạy, Kết liễu |
| **Ống thổi** (Ba hơi độc) | Châm rồi rút: **con dính độc đuổi theo thì ngấm mạnh dần** | đàn đông, hero yếu / hạ chậm từng con | khói đọng nơi trúng 2 s | độc đủ 3 tầng thì quái chậm và yếu đòn | chết vì độc nổ mây độc | Cáo Than, Kỳ Nhông / Lửa lan, Né sát |

- Móc mã: cờ mới trong `weapons.json` `fam` (ví dụ `"mile": {"2": ...}`), đọc ở `projectile.gd` `_land_fam`; "đang chạy/đứng yên" đọc `player.velocity` trong `combat_controller.gd` `_begin`; đập tường trong `enemy.gd` `_physics_process` (đang `_push` mà `get_slide_collision_count() > 0`, mẫu kiểm tường đã có ở `_attacking`).
- **Ô phụ:** giữ nguyên luật (không kỹ năng, hồi ×2, không chạy mốc hành vi). Món phụ chỉ cho nội tại: Ống thổi phụ để lây độc, Nỏ phụ để đẩy. Một luật, dễ hiểu.
- **Trang bị:** không gắn luật mới. Đường chạy quyết định bởi vũ khí và thẻ.
- Hero +15% giữ nguyên. Ống thổi chưa có hero (FACT): hoãn.

## 3. Hệ build

### 3.1. Năm phong cách, không thêm tiền tệ

| Phong cách | Câu hỏi nó giải | Vũ khí chính | Thú | Thẻ lõi (mục 3.2) |
|---|---|---|---|---|
| Diện | đàn đông | Lao, Boomerang | Ma Mút, Phượng | 1, 2, 3, 4 |
| Xuyên giáp | bọ giáp, trùm | Cung, Lao | Linh Cẩu, Tê Giác | 5, 6, 7 |
| Khống chế | quái húc, ném | Ná, Nỏ | Gấu Băng | 8, 9, 10 |
| Tốc độ | né và thả diều | Ná, Boomerang | Thằn Lằn Gió, Báo | 11, 12, 13 |
| Phòng thủ | giữ lều, người chơi mới | Ống thổi, Nỏ | Giáp Long, Nghê | 14, 15, 16 |

### 3.2. 18 thẻ nét (ĐỀ XUẤT; "≈" là số thử đầu, phải đo)

| # | Tên | Làm gì | Móc mã | Giá |
|---|---|---|---|---|
| 1 | Đá nảy | đòn chính nảy thêm 1 con | `world.gd` `throw_weapon` (`bounce`), `projectile.gd` `_again`; thêm cho loại "bomb" | S |
| 2 | Nổ xác | hạ con nào, con đó nổ ≈30% máu nó ra quanh | `turtle_world.gd` `on_enemy_died`, `reaction_hit` | S |
| 3 | Lửa lan | quái đang cháy chết thì lây cháy | `world.gd` `_spread` (đang làm cho độc) | S |
| 4 | Hút bầy | kỹ năng gom quái vào tâm trước khi nổ | `skill_fx.gd` `_ready`, gọi `push` hệ số âm | S |
| 5 | Đục giáp | trúng 3 lần một con thì giáp còn nửa | `projectile.gd` `_strike`, `health.armor` | S |
| 6 | Đánh lưng | đánh từ phía sau +50% | `_strike` so `enemy._yaw` với hướng đạn | S |
| 7 | Húc tường | quái bị hất vào vật cản: choáng 1 s, +30% | `enemy.gd` `_physics_process` | M |
| 8 | Phá đòn | đòn nổ trúng lúc quái đang gồng thì huỷ đòn | `enemy.gd` `_on_damaged`, `state == WINDUP` (không áp trùm) | S |
| 9 | Băng vỡ | quái đang chậm trúng 3 lần thì đóng băng | `status_set.gd` `apply` | S |
| 10 | Choáng lan | con đang choáng chết thì choáng con bên | `on_enemy_died`, `_stun` | S |
| 11 | Đà chạy | chạy liền 2 s: phát kế to, đau ×2 | đếm ở `combat_controller.gd` (mẫu `mount_perk.gd` "rush") | M |
| 12 | Né sát | thoát vùng đỏ sát giờ: hồi chiêu −3 s | `world/telegraph.gd`, `player.skill_left` | M |
| 13 | Vét đồ | mỗi món nhặt: hồi chiêu −0,3 s | `world/pickup.gd`, `skill_left` | S |
| 14 | Đứng vững | đứng yên 1 s được đỡ một đòn (hồi 8 s) | `health.ward` có sẵn | S |
| 15 | Da gai | bị trúng thì hất quái quanh mình | `health.damaged` của hero, `enemy.push` | S |
| 16 | Giữ lều | đứng gần lều ban đêm: đánh +30% | `combat_controller` + `tw.tent` | S |
| 17 | Kết liễu | quái thường dưới 25% máu: đòn kế hạ luôn | `_strike` | S |
| 18 | Thú đồng lòng | cú húc của thú tung luôn nội tại vũ khí chính | `mount_perk.gd` `ram` | M |

**Loại khỏi bộ thẻ** `area`, `magnet` (đưa vào chỉ số trang bị, giày đã có `magnet`). 7 thẻ số còn lại giữ làm thẻ phụ.

### 3.3. Luật chọn

- Mỗi lượt 3 thẻ: **ít nhất 1 thẻ nét** (tối đa 2) khi còn thẻ nét chưa có; lần lên cấp đầu tiên cả 3 là nét (Đá nảy, Đứng vững, Đà chạy). Sửa ở `progress.gd` `upgrade_choices`.
- Chỉ đề xuất nét dùng được với vũ khí đang cầm.
- **Đang mang tối đa 4 nét** (ô mở: cấp 2, ngày 3, sau trùm ngày 5, vùng 3). Nét đã học giữ vĩnh viễn; **đổi miễn phí** trong màn Nhân vật khi đang ở trên lưng ban ngày, không đổi giữa trận. Không thêm nút ngoài màn hình chính.
- Đổi vũ khí không mất gì: build đi theo nét đang mang.
- Giúp người chơi: mỗi lần lên cấp có thứ để tò mò và thử ngay ở đàn kế tiếp.

## 4. Nhịp trận

### 4.1. Bốn thay đổi (không làm chậm thao tác)

| Đổi | Chi tiết | Giá |
|---|---|---|
| Máu quái ngày theo vùng | hệ số để thằn lằn đá luôn 2–3 phát (mục tiêu đã ghi của dự án). Đây là trả lại máu đã mất so với sức hero, **không phải tăng số quái**; phần thưởng giữ nguyên | M (đo) |
| Kỹ năng tự tung kén hơn | ≥3 con, hoặc elite/trùm, hoặc máu <40%; và quái đã ở trong tầm ≥0,6 s. Chạm nút vẫn tung ngay (`_auto_skill`) | S |
| Cú hạ đã tay, không quay chậm | con cuối của một tốp: văng xa hơn, tiếng riêng, đồ bay ra quạt (`on_died`, `_fling`). Đã có `combo` để tăng cao độ tiếng | S |
| Đàn có khoảng thở | tốp mới xuất hiện có động tác nhảy ra 0,5 s trước khi đuổi; biển báo giữa màn không đè lên trận (ảnh 95_05) | S |

### 4.2. Trận đầu đời, từng giây (ĐỀ XUẤT)

Quái đầu đời: máu 60 (3 viên Ná), gồng 0,9 s. Không chữ, chỉ tay và mũi tên.

| Giây | Chuyện xảy ra | Người chơi học |
|---|---|---|
| 0–2 | xuống rùa, mũi tên chỉ tới; bụi cỏ rung | đi đâu |
| 2–4 | **một** con chui ra, ngẩng đầu kêu (dấu chấm than có sẵn) | nhìn rõ con quái |
| 4–6 | hero tự bắn, 3 viên, mỗi viên con quái giật lùi; con quái gồng nhưng chết trước khi ra đòn | tự đánh, đòn có lực |
| 6–8 | xác văng, gỗ và Vỏ Sò bay về | phần thưởng |
| 9–14 | hai con từ hai phía; con đầu gồng, hiện quạt đỏ; bàn tay kéo sang bên | né bằng cách chạy |
| 14–16 | hạ cả hai; nút kỹ năng đầy lần đầu (đặt `skill_left` để đầy lúc này) | có chiêu |
| 17–22 | ba con nhảy ra cùng lúc, tụm lại; 0,6 s sau Sỏi khổng lồ tự tung (hoặc chạm sớm) | chiêu là cú dọn đàn, và nhìn thấy đàn trước đã |
| 23–27 | lên cấp: 3 thẻ nét, mỗi thẻ một hình minh hoạ | mình chọn lối chơi |
| 28–36 | một tốp 3 con để dùng ngay nét vừa chọn | thẻ đổi thật |
| 37–45 | lợn rừng đầu tiên cạnh một tảng đá; vệt đỏ; né, lợn đâm đá, sao quay đầu 2 s | địa hình là vũ khí |

Nhiệm vụ đầu đổi từ "Hạ 3 thằn lằn con" thành chuỗi kết thúc ở con lợn đâm đá, để không xong ở giây 8.

### 4.3. Vai trò quái (15 loại thường, tinh anh, đầu đàn có sẵn)

| Vai | Con | Người chơi phải làm | Sửa |
|---|---|---|---|
| Xông | thằn lằn con/đá, than con | né quạt | có sẵn |
| Húc | lợn, lợn đầu đàn, tê giác, thằn lằn than | tránh ngang, dụ vào đá | choáng 2 s khi đâm tường (`_attacking`, biến `wall`): S |
| Ném | khỉ | áp sát, không đứng yên | có sẵn |
| Chắn trước | bọ pha lê | vòng ra sau | đánh trước mặt ×0,35, tia đá bật ra: S |
| Khối giáp | bọ bazan | dùng nổ, lửa, đục giáp | chết nứt vỏ: S |
| Bay | dơi | bắn khi nó sà | có sẵn |
| Gọi bầy | bọ chúa, đầu đàn than, bazan khổng lồ | hạ mẹ trước, hoặc choáng lúc gọi | báo trước 1 s khi gọi: S |
| Nổ xác (mới, chỉ dữ liệu) | thằn lằn than con vùng 3 | lùi ra khi nó chết | vòng báo 0,8 s: S |

Tổ hợp mẫu, mỗi tổ một cách giải: **Tường và pháo** (2 bọ pha lê đứng trước 2 khỉ) → vòng sau; **Gọng kìm** (lợn + 3 thằn lằn) → dụ lợn húc qua đàn (cho đòn húc trúng quái khác: thêm vào `victims`, S); **Trên dưới** (dơi + bọ) → chọn đứng yên bắn dơi hay chạy; **Mẹ con** (bọ chúa + con) → ưu tiên mục tiêu. Quy tắc: một tốp tối đa 2 vai, vai mới ra một mình trước.

## 5. Trùm: mỗi con một cách lợi dụng địa hình, chơi bằng một ngón

Luật chung: **lộ sơ hở** 3 giây (đứng choáng, nhận sát thương ×1,6) khi người chơi làm đúng. Dùng `Health.guard` (đổi điều kiện `guard < 1.0` thành `!= 1.0`). Không dùng đúng vẫn thắng được, chỉ lâu hơn. Không thêm máu.

| Trùm | Cơ chế | Dùng lại | Mới |
|---|---|---|---|
| Vua Sừng Đá (đêm 5) | Hai cọc đá tổ tiên trên mai. Đứng trước cọc, chờ vệt đỏ, né: nó đâm cọc, mẻ sừng. Phase 2 cọc còn lại | đòn `charge`, `free_len` (nhận ra vệt bị cụt), model đá | cọc ở lớp va chạm 1, choáng: M |
| Thạch Vương (13) | Gai pha lê của chính nó đứng lại 6 s; dụ nó húc vào gai, gai vỡ, vỏ nó nứt | `spikes` + `charge`, `_spike` | gai có va chạm tạm: M |
| Gùm (25) | Than nó rơi để lại đất cháy; dụ nó chạy qua than nhiều lần thì giáp nóng nứt | `spikes` "ember", `Hazard` (đã đốt cả quái, `hazard.gd` `_hurt`) | đếm lần dẫm: M |
| Hoả Gầm (40) | Đập vòng: đứng **sát** nó (vùng trong). Đứng đúng 2 lần liên tiếp thì cự thú dậm chân hất nó ngã | `stomp.inner`, `TurtleArms._stomp` | bộ đếm, anim ngã: M |
| Tàn Lửa (45) | Dụ húc ra mép mai: nó tuột xuống bám mép (leo ngược), bị đánh tự do 3 s | `charge`, hoạt cảnh leo `night_boss.gd` | đi ngược hoạt cảnh: M |
| Tê giác (ngày 4) | dụ húc vào cây, đá | wall trong `_attacking` | choáng dài: S |
| Lợn đầu đàn | đâm xuyên đàn của chính nó | `charge`, `victims` | S |
| Bọ chúa | 3 ổ trứng quanh sân; đứng cạnh ổ để đạp vỡ thì nó không gọi được con | `def.summon` | ổ trứng: M, cần art |
| Đầu đàn than | tiếng gầm gọi bầy có 1 s gồng; trúng choáng/đòn nổ thì huỷ | `_brood`, thẻ Phá đòn | S |
| Bọ bazan khổng lồ | trước mặt chặn; sau khi húc hụt thì hở lưng 2 s | luật chắn trước + `RECOVER` | S |

Kiểm trước khi làm: FACT tia `free_len` chỉ quét lớp 1 (`world.gd:59`), rào đêm ở lớp 8, nên cọc phải đặt lớp 1; chưa kiểm đường đi của quái đêm quanh cọc.

## 6. Vertical Slice: ngày 1–7 (hết vùng 1, hai ngày đầu Hang Pha Lê)

| Loại | Lấy | Lý do |
|---|---|---|
| Vũ khí | **Ná, Lao** (ngày 1–5), **Cung** (từ ngày 6); mốc bậc 2 của cả ba | thấy ba kiểu chạy: chạy, dừng, xếp hàng |
| Quái | thằn lằn con/đá, lợn, khỉ, lợn đầu đàn, tê giác; ngày 6–7 thêm bọ pha lê (chắn trước), dơi | mỗi ngày một vai mới |
| Trùm | Vua Sừng Đá có cọc đá; tê giác đâm cây | chứng minh cơ chế |
| Thẻ | 10 thẻ: 1, 2, 5, 6, 8, 11, 12, 14, 15, 16 | đủ 5 phong cách, mỗi phong cách ít nhất 2 |
| Nhịp | 4 thay đổi mục 4.1, kịch bản mục 4.2 | |

| Hạng mục | Giá | Cân bằng đã đo | Bản lưu | Test bị chạm |
|---|---|---|---|---|
| Máu quái ngày theo vùng (ngày 6–7) | S mã + M đo | đổi thu hoạch ngày, phải chạy lại bot ngày 1–13 | không | `test_rua`, `do_dem` không đổi (đêm giữ) |
| Ngưỡng tự tung | S | đổi số đêm B3/B45: phải đo lại đêm 1, 5, 7 | không | `test_rua`, `test_world`, `test_b32` (dùng `skill_left`) |
| Trận đầu đời | M | chỉ ngày 1 | cờ đã xem, mặc định "đã xem" cho bản cũ | `bot_rua` |
| 10 thẻ + ô nét + màn đổi | L | tăng lực hero, ước +10–25% (GIẢ THUYẾT), đo đêm 5, 7 | thêm `traits`, `trait_on` mặc định rỗng; giữ `upgrades` cũ; `schema_version` 3; bản cũ được tặng số lượt chọn bằng số ô đã mở | `test_b4`, `test_rules` (`upgrade_choices`), thêm test migration |
| Mốc bậc 2 cho 3 vũ khí | M | đo sân Ná, Lao, Cung bậc 2 | không | `test_b32` |
| Vai quái (chắn, choáng tường, húc trúng quái) | M | bọ pha lê khó hơn với một mục tiêu | không | `test_rua` |
| Trùm cọc đá | M | trùm 5 ngắn hơn khi làm đúng | không | `test_rua`, `do_dem` đêm 5 |

Tổng ƯỚC TÍNH: khoảng 30–45 giờ agent, gồm đo. Thẻ nét mới có vật liệu/hiệu ứng thì phải thêm vào `warm.gd`. Art cần ChatGPT: 10 hình thẻ nét, hoạt cảnh choáng (dùng hiệu ứng sẵn được thì khỏi), cọc đá (nếu đá có sẵn không đủ đẹp).

**Bỏ hoặc hoãn**

- Bỏ: thẻ `area`, `magnet`; mở thêm vũ khí, món trang bị, dòng phụ trang bị.
- Hoãn: mốc bậc 4, 7; mốc của Nỏ, Boomerang, Ống thổi; thẻ 3, 4, 7, 9, 10, 13, 17, 18; trùm 13–45; ổ trứng bọ chúa; hero cho Ống thổi; MD-27.
- Để chỗ khác: tụt sức khi tiến hoá ở bậc 6–7 (B45 mục 3); mốc hành vi cộng dồn làm nó bớt đáng lo nhưng không chữa.

**Đo bằng người thật:** sau ngày 1 người chơi kể được tên hoặc dáng con quái nào không; có tự đổi chỗ đứng vì vũ khí/thẻ không; có chạm nút kỹ năng không; trận nào thấy lâu quá.

## 7. Xin đổi quyết định, rủi ro, điều chưa chắc

- Không trái mục 3 của đề bài. Hai chỗ đụng quyết định cũ: (a) "không thêm máu" — tôi xin được trả máu quái ngày về mức 2–3 phát, đúng mục tiêu dự án đã ghi; (b) thẻ số vĩnh viễn → thẻ nét có ô mang, đổi được.
- **Chưa chắc:** người chơi một ngón có chủ động đứng/dừng theo vũ khí không, hay thấy phiền (Lao phải đứng là rủi ro lớn nhất); TTK trên bỏ qua nảy và món phụ nên trận thật còn ngắn hơn; kỹ năng kén hơn có làm người mới gục ở đêm đầu không.

## Nguồn (chỉ thấy đoạn trích tìm kiếm, chưa đọc trang)

- [Enemy attacks and telegraphing — Game Developer](https://gamedeveloper.com/design/enemy-attacks-and-telegraphing): đòn phải thấy trước thì né mới công bằng.
- [Trinity Part 5: Setups — Game Developer](https://gamedeveloper.com/design/trinity-part-5---setups): mỗi tổ quái trộn vai đặt ra một câu hỏi.
- [The Secret Sauce of Vampire Survivors](https://jboger.substack.com/p/the-secret-sauce-of-vampire-survivors): tự đánh hạ ngưỡng vào; chiều sâu nằm ở chọn tổ hợp.
