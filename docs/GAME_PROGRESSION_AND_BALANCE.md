# Lộ trình tiến trình và cân bằng chiến đấu, 45 ngày

Ngày lập: 28/12/2026. Trạng thái: kế hoạch B1–B6 **được duyệt có điều kiện**. Bộ đo (B6) và B1 **được duyệt có điều kiện** (mục 11). B2 **đã làm xong, chờ nghiệm thu** (mục 12). B3–B5 chưa làm. Mục 1–10 là khảo sát và thiết kế trước khi sửa. Chưa phát hành B1, B2 ở đâu.

Dấu ★ là phần tôi tự thêm, không có trong kịch bản gốc hay yêu cầu.

## 1. Tóm tắt hiện trạng

- **Build đúng lộ trình thì quá mạnh.** Cả 5 trùm chết sau 13–22 giây, hero mất không quá 8% máu. Đứng yên không né vẫn thắng cả 5.
- **Độ khó không dễ đều mà lệch.** Đêm 12 khó hơn đêm trùm 13: bot thường và build yếu đều thua. Vùng 5 lại dễ hơn cuối vùng 4.
- **Lộ trình cạn sớm.** Đủ 6 loại vũ khí từ ngày 4–5, hết món đồ cự thú mới từ ngày 14, trong khi 4 thứ mạnh nhất chỉ dùng được 5 ngày cuối.

### 1.1 Cách đo
- Chạy trên bản chép ở ổ SSD, bản lưu riêng, không đụng dự án hay bản lưu thật. Mỗi mốc **1 seed**, nên coi là mức, không phải số chính xác tuyệt đối.
- *Build chuẩn*: cấp vũ khí theo tài liệu Vũ khí 8 bậc, trang bị kém 4 cấp, công trình hết trần. *Yếu*: kém 10 cấp vũ khí, 3 cấp hero, công trình cấp thấp hơn. *Mạnh nhất*: hết trần mọi thứ.
- *Bot thường* và *bot tối ưu* tự chơi thật từ ngày 1. Hai bot này **không tiêu điểm kỹ năng**, nên yếu hơn người chơi thật một chút.

### 1.2 Đêm trùm: thời gian từ lúc trùm lên lưng tới lúc chết, máu hero mất

| Đêm trùm | Yếu | Chuẩn | Chuẩn, đứng yên | Mạnh nhất | Chuẩn, bỏ làng | Chỉ làng, hero không đánh |
|---|---|---|---|---|---|---|
| 5 | 26 giây, 18% | 13 giây, 0% | 14 giây, 18% | 6 giây, 0% | 16 giây | 76 giây, lều còn 42% |
| 13 | 33 giây, 12% | 14 giây, 3% | 15 giây, 10% | 7 giây, 0% | 17 giây | 133 giây, lều còn 6% |
| 25 | 45 giây, 28% | 22 giây, 7% | 23 giây, 6% | 18 giây, 3% | 26 giây | 377 giây, lều còn 67% |
| 40 | 42 giây, 29% | 17 giây, 5% | 24 giây, 18% | 16 giây, 11% | 18 giây | **Thua** ở giây 229 |
| 45 | 27 giây, 32% | 15 giây, 8% | 15 giây, 8% | 13 giây, 9% | 14 giây | 258 giây, lều còn 76% |

Mọi ô đều thắng, trừ ô "Chỉ làng" ngày 40. Đọc hai cột cuối: ở đêm trùm, sát thương gần như hoàn toàn đến từ hero.

### 1.3 Đêm thường cuối vùng và đầu vùng: kết quả, lều thấp nhất

| Đêm | Yếu | Chuẩn | Chuẩn, đứng yên | Mạnh nhất | Chuẩn, bỏ làng | Chỉ làng |
|---|---|---|---|---|---|---|
| 6 | – | Giữ, 100% | – | – | – | – |
| 12 | **Thua** | Giữ, 45% | Giữ, 57% | Giữ, 98% | **Thua** | **Thua** |
| 14 | – | Giữ, 100% | Giữ, 100% | – | – | – |
| 24 | – | Giữ, 86% | Giữ, 86% | – | **Thua** | Giữ, 2% |
| 26 | – | Giữ, 100% | Giữ, 80% | – | – | – |
| 39 | – | Giữ, 94% | Giữ, 83% | – | **Thua** | **Thua** |
| 41 | – | Giữ, 100% | – | – | – | – |

Ở đêm thường, làng có vai trò thật: bỏ làng là thua. Đây là điểm tốt cần giữ. Ô "–" là chưa đo.

### 1.4 Bot tự chơi

| | Bot thường, lối an toàn | Bot tối ưu, lối dữ |
|---|---|---|
| Vùng 1 | Thắng hết, không gục. Đêm trùm 5 kéo dài 25 giây | Thắng hết, không gục. Đêm trùm: 28 giây |
| Vùng 2 | Thua đêm 12. Đêm trùm 13: 37 giây | Thắng hết, đêm 12 lều còn 161/500. Đêm trùm: 36 giây |
| Vùng 3 | Thắng các đêm 14–23, hết giờ chạy trước trùm | Thắng hết. Đêm trùm 25: 45 giây |
| Vùng 4 | Giữ hết đêm 26–34, tôi dừng ở đó | Giữ hết đêm 26–36, rồi hết giờ chạy |
| Vùng 5 | Thắng hết. Đêm trùm 45: 46 giây | Thắng hết. Đêm trùm 45: 46 giây |

Thời gian ở bảng này là cả đêm, dài hơn thời gian hạ trùm khoảng 7 giây. Vùng 3–5 bắt đầu bằng bản lưu dựng sẵn, không nối tiếp từ vùng 2. Riêng bot "tham", không tiêu một Vỏ Sò nào, vẫn giữ được đêm 1–4 với lều đầy máu.

## 2. Nguyên nhân mất cân bằng

Xếp theo mức độ.

| # | Vấn đề | Loại | Mức | Bằng chứng | Chỗ trong code | Đề xuất |
|---|---|---|---|---|---|---|
| 1 | Hai nhóm cộng sát thương nhân nhau, cộng thêm cấp và Tượng Tim | Công thức | Nặng | Hệ số từ ×2,5 (ngày 5) lên ×79 (ngày 45). Riêng hai nhóm tối đa ×7,9 | `progress.gd:99`, `tribe.gd:337` | Gộp một nhóm |
| 2 | Quái ban ngày không mạnh lên | Công thức | Nặng | Ngày 45 một phát Ná gây khoảng 1.990 lên lợn rừng 100 máu; lợn húc mất 0,6% máu hero | `enemy.gd:53` | Nhân theo vùng |
| 3 | Đòn trùm lên hero không theo kịp máu và giáp | Cân bằng | Nặng | Một đòn mất 9% máu ở ngày 5, còn 2,3% ở ngày 45. Đứng yên vẫn thắng cả 5 | `enemies.json`, `boss.gd:72` | Tách đòn lên hero, tăng về khoảng 18% |
| 4 | Trùm chết trước khi kịp dùng cơ chế | Cân bằng | Nặng | Chết sau 13–22 giây, trong khi từ đợt lính thứ hai trở đi mới ra ở giây 34 | `nights.json` (`hard.boss`) | Giáp cứng, thêm máu |
| 5 | Vũ khí ra không theo lộ trình | Mở khoá | Nặng | Đủ 6 loại ngày 4–5, 8 nguồn đều không xét ngày | `progress.gd:255` | Mốc cố định |
| 6 | Đêm 12 là bậc gồ | Cân bằng | Nặng | Bot thường và build yếu thua, trong khi trùm đêm 13 lại qua dễ | `nights.json` (`cave[6]`, `hard.hp`) | Bớt quái, giảm mức tăng |
| 7 | Vùng 5 dễ hơn cuối vùng 4 | Cân bằng | Vừa | Hệ số máu quái giảm từ ×17 (ngày 40) xuống ×14,2 (ngày 41) trong khi hero mạnh thêm 1,8 lần từ ngày 40 tới 45 | `nights.json` (`hard.land`) | Tăng vùng 5 |
| 8 | Khoảng cách giữa build yếu và mạnh nhất quá rộng | Cân bằng | Vừa | Trùm ngày 13: 33 giây so với 7 giây, gần 5 lần | Hệ quả của #1 | #1 và trần theo vùng |
| 9 | Trang bị quá rẻ và quá nhiều nguồn miễn phí | Kinh tế | Vừa | Cả 4 ô hết bậc 1 vào ngày 5; chuồng thú lấp đầy một bậc trong 4 ngày | `gear.json`, `buildings.json` (`pen.gift`) | Mục 5.2 |
| 10 | Công trình không còn nấc chờ từ ngày 6 | Mở khoá | Vừa | Trần 3 rồi 5 ngay | `tribe.gd:48` | Trần 3, 4, 5 |
| 11 | Hai nguồn sát thương theo % máu cộng dồn | Công thức | Vừa | Rồng 45% cộng chân gai cấp 5 44% lên quái không giáp | `beast_power.gd`, `turtle_arms.gd:67` | Trần 35% |
| 12 | Gục ban đêm không có giá | Thiết kế | Nhẹ | Dậy sau 6 giây, không giới hạn số lần | `turtle_world.gd:613` | 6, 9, 12 giây |

**Nguồn nào làm nhân vật mạnh:** ở đêm trùm, hero chiếm khoảng 80–93% sát thương lên một mục tiêu (tính theo công thức). Thú cưỡi không ảnh hưởng (chỉ dùng ban ngày). Cự thú và công trình quyết định ở đêm thường, không phải đêm trùm. Vậy gốc vấn đề là **sát thương vũ khí của hero**, không phải làng hay thú.

## 3. Danh mục và vòng đời vật phẩm

Số chi tiết nằm trong cấu hình, ở đây chỉ ghi thứ cần để ra quyết định. "Sáng 6" nghĩa là sáng ngày 6, tức ngay sau đêm trùm ngày 5.

### 3.1 Hệ thống thật sự có trong code

| Hệ thống | Có gì | Nguồn dữ liệu / code |
|---|---|---|
| Nhân vật | 5 thợ săn (Róc, Bụp, Mèo, Vèo, Gầm), 9 loại nâng cấp khi lên cấp, 8 máu mỗi cấp | `progression.json`, `progress.gd:60-81` |
| Vũ khí | 6 loại × 8 bậc × 10 cấp; mang 3 món (1 chính, 2 phụ, món phụ đánh chậm gấp đôi) | `weapons.json` (`fam`), sinh từ `tools/vu_khi.py` |
| Ghép vũ khí | **Không còn.** Đã thay bằng Tiến hoá ngày 28/12/2026. 6 công thức `mixes` còn trong file nhưng không code nào đọc | `weapons.json` (`mixes`, `mix_cost`, `rua`, `order`) |
| Kỹ năng | 6 kỹ năng, mỗi loại vũ khí một cái, chỉ kỹ năng của ô chính chạy; 5 cấp | `skills.json`, `skill_fx.gd` |
| Trang bị | 4 ô × 8 bậc × 10 cấp. **Không có hiệu ứng bộ** | `gear.json`, sinh từ `tools/trang_bi.py` |
| Thú cưỡi | 21 con, 8 bậc. Chỉ dùng ban ngày: chạy nhanh, húc, thêm giáp | `mounts.json` |
| Cự thú | 6 con chở làng, mỗi con một nét riêng, chỉ tác dụng ban đêm. Khác hẳn thú cưỡi | `beasts.json`, `beast_power.gd` |
| Đồ cự thú | 8 món, 4 ô, 5 cấp | `tgear.json`, `turtle_arms.gd` |
| Công trình | 14 cái, 5 cấp | `buildings.json`, `tribe.gd` |
| Sự kiện | Lái buôn, Bão tro, Đêm trăng đỏ, Làng hoang, từ ngày 18, cách 3–5 ngày | `turtle.json` (`events`) |
| Tài nguyên | Vỏ Sò, Ngọc, gỗ, đá, Lõi Thú, điểm kỹ năng | `shop.json`, `loot.json` |
| Địch | 10 quái thường, 5 đầu đàn, 5 trùm đêm | `enemies.json`, `nights.json`, sinh từ `tools/vung_moi.py` |

### 3.2 Vũ khí

| Loại (ID) | Sát thương / nhịp / tầm nổ | Nội tại | Có được hiện nay | Đề xuất có được | Vai trò đề xuất |
|---|---|---|---|---|---|
| Ná (`sling`) | 20 / 0,8 / – | Phát thứ 5 choáng | Đầu game | Ngày 1 | Một mục tiêu, khống chế ngắn |
| Lao (`spear`) | 30 / 1,6 / 2,0 | +30% với đầu đàn, trùm | Bàn chế tạo cấp 1, ngày 1–2 | Ngày 2 (giữ) | Khắc trùm |
| Cung (`bow`) | 18 / 0,85 / – | Xuyên thêm 1 con | Ngày 2–3 | Sáng 6 (hạ Vua Sừng Đá) | Hàng quái dài |
| Boomerang (`rang`) | 17 / 1,6 / 1,6 | Trúng hai lượt | Ngày 3–4 | Ngày 9 (cứu Mèo) | Đám đông áp sát |
| Ống thổi (`blow`) | 15 / 1,8 / 1,7 | Độc, chết thì lây | Ngày 3–4 | Sáng 14 (hạ Thạch Vương) | Độc bỏ qua giáp |
| Nỏ (`xbow`) | 36 / 1,5 / 1,2 | Hất văng | Ngày 2–3 | Sáng 26 (hạ Gùm) | Giữ cổng, đẩy lùi |

- **Cấp:** +2,5% mỗi cấp, lên bậc thêm 10%; cấp 80 mạnh 9,9 lần cấp 1. Giá 8–34 Vỏ Sò mỗi cấp; tiến hoá tốn Lõi Thú 2–10.
- **Cổng bậc 2–8** mở theo sáng ngày 6, 10, 14, 20, 26, 34, 41. Cổng này hợp lý, giữ nguyên.
- **8 nguồn ra vũ khí mới, không nguồn nào xét ngày hay vùng:** bàn chế tạo lên cấp, lợn đầu đàn mỗi ngày, đầu đàn khác, rương, trùm, lò rèn, cửa hàng 80 Vỏ Sò, lái buôn 55 Vỏ Sò. Tất cả đi qua `Progress.loot_weapon()` (`progress.gd:255`).

### 3.3 Trang bị

| Ô | Chỉ số từ cấp 1 đến 80 | Vai trò |
|---|---|---|
| Mũ | Chí mạng 5→27%, sát thương 0→23% | Tấn công |
| Giáp | Máu 20→140, giáp 6→52 | Sống sót |
| Giày | Chạy 5→27%, tầm hút | Né, thu thập |
| Bùa | Tốc đánh 6→33%, sát thương 0→20% | Tấn công |

- **Nguồn:** rương, đầu đàn, 2% mỗi con quái, chuồng thú mỗi sáng, rương gỗ 30 Vỏ Sò, rương pha lê 30 Ngọc, lái buôn, sự kiện, quà ngày 7.
- Chuồng thú cấp 5 cho 3 món, mỗi món +3 cấp. Mỗi sáng được ít nhất 9 cấp miễn phí, trong khi cả một bậc của 4 ô chỉ cần 36 cấp. **Riêng chuồng thú lấp đầy một bậc trong 4 ngày.**

### 3.4 Thú cưỡi, cự thú, đồ cự thú

| Nhóm | Mở khi | Nhận xét |
|---|---|---|
| Thú bậc 1–2 (6 con) | Chuồng thú cấp 1–4, từ ngày 6 | Ổn |
| Thú bậc 3–7 (12 con) | Sáng 10, 14, 20, 26, 34 theo cổng, một số cần chuồng cấp 3–5 | Ổn |
| Thú bậc 8 (3 con) | Sáng 41 | Chỉ dùng được 5 ngày |
| Cụ Rùa → Ma Mút → Tê Tê → Ba Sừng → Rồng | Đầu game, sáng 6, 14, 26, 41 | Ổn, gắn cốt truyện |
| Hươu Thần | Sau khi hạ trùm cuối | Không có đêm nào để dùng trong 45 ngày. Giữ làm phần thưởng kết, để Endgame dùng |
| 8 món đồ cự thú | Ngày 3, 4, 5, 6, 7, 8, 10, 14 | Hết món mới từ ngày 14, còn 31 ngày trống |

### 3.5 Công trình

| Công trình | Mở | Tác dụng ở cấp 5 | Nhận xét |
|---|---|---|---|
| Bàn chế tạo | Ngày 1 | +120% sát thương vũ khí | Nguồn cộng dồn lớn nhất |
| Kho, Chòi, Hàng rào | Ngày 2 | Bao 240 / 68 sát thương mỗi giây / 2.600 máu | Ổn |
| Lều dân, Chuồng thú, Lán gỗ, Mỏ đá | Sáng 6 | +340 máu hero / 3 món mỗi sáng / dân gom 7 mỗi chuyến | Chuồng thú cho quá nhiều |
| Bếp lửa, Đài pha lê | Sáng 14 | Hồi 7 máu / 320 × 5 con mỗi 1,8 giây | Ổn |
| Lò rèn, Lò gạch | Sáng 26 | +100% vũ khí / +160% máu rào, lều | Lò rèn chồng lên Bàn chế tạo |
| Tháp đồng, Tượng Tim | Sáng 41 | 460 × 6 con mỗi 2,4 giây / +36% mọi công trình | Chỉ dùng 5 ngày |

Trần cấp là 3 ở vùng 1, rồi 5 từ vùng 2 (`tribe.gd:48`), nên từ ngày 6 không còn nấc nào phải chờ.

### 3.6 Vật phẩm có vấn đề

| Vấn đề | Món | Bằng chứng |
|---|---|---|
| Nhận quá sớm | Cả 6 loại vũ khí có đủ từ sáng ngày 4–5 | Bot thường sáng 4, bot tối ưu sáng 5 |
| Nhận quá sớm | Trang bị chạm trần bậc 1 từ ngày 3–5 | Bot tối ưu có cả 4 ô cấp 10 vào sáng ngày 5 |
| Nhận quá muộn | Tháp đồng, Tượng Tim, bậc 8, thú bậc 8 | Đều mở sáng 41, dùng tối đa 5 đêm |
| Không dùng được trong chiến dịch | Hươu Thần | Mở sau trùm cuối |
| Có dữ liệu, không bao giờ hiện | Nâng cấp "Nổ rộng" (`area`) | Đòi `fire_bomb`, chế độ này không có món đó |
| Có dữ liệu, không ai đọc | `mixes`, `mix_cost`, `order` trong `weapons.json` | Không có đường gọi trong `game/scripts` |
| Tài nguyên không có công dụng | Xương (`bone`) | Ví có ngăn, không có chỗ tiêu |
| Phần thưởng rỗng | Lên cấp từ cấp 34 | 32 lượt nâng dùng được là hết. `main.gd:60` bỏ qua êm, không kẹt game nhưng cũng không cho gì |
| Thừa | Điểm kỹ năng | Nâng tối đa cả 6 kỹ năng tốn 24, cả game phát khoảng 45 |
| Công thức không thể hoàn thành | Không có | Ghép không còn chạy nên không có công thức treo |

## 4. Bảng Progression 45 ngày (đề xuất)

Giữ nguyên 5 vùng, 45 ngày, cốt truyện, bãi săn và người được cứu. Cột "Mở mới" chỉ ghi thứ thay đổi trong ngày đó. Dấu ★ là chỗ tôi đổi so với hiện tại. Ngày không có món mới là ngày để nâng cấp và thử thứ vừa nhận.

**Trần theo vùng ★** (chỉ chặn nâng thêm, không hạ thứ đã có trong bản lưu cũ):

| Vùng | Ngày | Bậc vũ khí, trang bị | Cấp công trình | Cấp kỹ năng | Cấp đồ cự thú |
|---|---|---|---|---|---|
| 1 Rừng Sỏi | 1–5 | 1 | 3 | 2 | 2 |
| 2 Hang Pha Lê | 6–13 | 2, từ ngày 10 là 3 | 4 | 3 | 3 |
| 3 Đồng Tro | 14–25 | 4, từ ngày 20 là 5 | 5 | 4 | 4 |
| 4 Tim Núi Lửa | 26–40 | 6, từ ngày 34 là 7 | 5 | 5 | 5 |
| 5 Đất Xanh | 41–45 | 8 | 5 | 5 | 5 |

| Ngày | Bãi săn, việc chính | Thử thách đêm | Mở mới | Mục tiêu người chơi |
|---|---|---|---|---|
| 1 | Bìa rừng: hạ 3 quái, 10 gỗ | 6 thằn lằn, 1 cổng | Ná; Bàn chế tạo | Học đi, đánh, gom |
| 2 | Mỏ đá cũ: 10 đá, 15 gỗ | 12 con, thêm lợn | Lao; Kho, Chòi, Rào | Dựng phòng thủ đầu tiên |
| 3 | Lối ven suối, ngã rẽ đầu tiên | 15 con, 2 cổng | Máy bắn đá | Chọn lối an toàn hay lối dữ |
| 4 | Trảng Tê Giác: cứu Bụp | 20 con, 3 cổng, có khỉ ném | Bụp (hợp Lao); Vòng chân gai | Hạ đầu đàn đầu tiên |
| 5 | Vực Đá Tim | **Trùm Vua Sừng Đá** | Mai gai | Bàn và Chòi cấp 3 |
| 6 | Cửa hang | 13 con, bọ có giáp | Cung ★; bậc 2; Ma Mút; Lều dân, Chuồng thú, Lán gỗ, Mỏ đá; Mũ sừng húc | Tiến hoá món đầu tiên |
| 7 | Hang dơi | 19 con, dơi bay qua rào | Mai khiên đá | Cung chống dơi |
| 8 | Đường hầm lợn rừng | 28 con | – | Nâng Rào, Chuồng thú |
| 9 | Tổ bọ chúa: cứu Mèo | 32 con | Mèo; Boomerang ★ (hợp Mèo) | Hạ Bọ chúa |
| 10 | Hồ pha lê | 40 con | Bậc 3; thú bậc 3 | Đổi đội hình: Boomerang quét đám đông |
| 11 | Rừng tinh thể | 46 con | – | Đưa công trình lên cấp 4 |
| 12 | Khe tối | 52 con, đêm khó nhất vùng | – | Giữ lều trên 40% |
| 13 | Ngai Thạch Vương | **Trùm Thạch Vương** | Ngã rẽ: giữ hay bỏ ổ con | Lao và Ná bậc 3 |
| 14 | Mép Đồng Tro (tro rơi) | 26 con, thằn lằn than nhanh | Ống thổi ★; bậc 4; Tê Tê; Bếp lửa, Đài pha lê; Giày đá nặng ★; thú bậc 4 | Độc trị bọ bazan giáp dày |
| 15 | Rừng cháy | 26 con | Trần công trình lên 5 | Dựng Đài pha lê |
| 16 | Đồi than hồng | 27 con | – | Nâng món phụ |
| 17 | Khe bazan | 30 con, bọ giáp 70 | – | Thử Ống thổi, Lao |
| 18 | Bãi xương cháy | 43 con | Sự kiện bắt đầu | Quen sự kiện |
| 19 | Hang ổ đầu đàn: cứu Vèo | 40 con | Vèo (hợp Cung) | Hạ Thằn lằn than đầu đàn |
| 20 | Suối đã cạn | 40 con | Bậc 5; Nỏ xương lớn ★; thú bậc 5 | Đổi hero sang Vèo với Cung |
| 21 | Sườn đồi khói | 50 con | – | Đài pha lê cấp 3 trở lên |
| 22 | Vết nứt đầu tiên | 55 con | – | Trang bị bậc 5 |
| 23 | Rừng cột đá | 51 con | – | Dồn Lõi Thú |
| 24 | Trước cửa nhà Gùm | 55 con, đêm khó nhất vùng | – | Giữ lều trên 40% |
| 25 | Sân nhà Gùm | **Trùm Gùm** | Ngã rẽ: giữ hay đuổi Gùm | Hai món bậc 5 |
| 26 | Chân núi lửa (dung nham) | 40 con | Nỏ ★; bậc 6; Ba Sừng; Lò rèn, Lò gạch; Vương miện băng ★; đồng minh canh đêm; thú bậc 6 | Nỏ hất quái khỏi cổng |
| 27 | Đường dung nham | 40 con | – | Dựng Lò rèn |
| 28 | Cầu đá đen | 39 con | – | Dựng Lò gạch |
| 29 | Giếng khói | 46 con | – | Đồ cự thú cấp 5 |
| 30 | Vách lửa | 46 con | – | Trang bị bậc 6 |
| 31 | Lòng chảo | 51 con | – | Kỹ năng thứ hai cấp 5 |
| 32 | Tiếng gọi dưới đất | 51 con | – | Chuẩn bị cứu Gầm |
| 33 | Lồng trên miệng núi: cứu Gầm | 55 con | Gầm (hợp Nỏ) | Hạ Bọ bazan khổng lồ |
| 34 | Rừng đá thuỷ tinh | 58 con | Bậc 7; Tháp đồng ★ (sớm hơn 7 ngày); thú bậc 7 | Đội hình Gầm với Nỏ |
| 35 | Dòng lửa đôi | 62 con | – | Tháp đồng cấp 2 |
| 36 | Hang tro nóng | 62 con | – | Trang bị bậc 7 |
| 37 | Bậc thang núi lửa | 62 con | – | Món phụ bậc 7 |
| 38 | Mạch dung nham | 62 con | – | Tháp đồng cấp 3–4 |
| 39 | Cổng lửa | 66 con, đêm khó nhất vùng | – | Giữ lều trên 40% |
| 40 | Tim Núi Lửa | **Trùm Hoả Gầm** | – | Cả đội hình bậc 7 |
| 41 | Đất Xanh | 39 con, đêm nghỉ có chủ ý | Bậc 8; Rồng; Tượng Tim; thú bậc 8 | Tiến hoá món cuối cùng |
| 42 | Suối trong | 42 con | – | Tượng Tim cấp 2 |
| 43 | Đồi gió | 58 con, đêm 1 trong 3 đêm vây | – | Vượt mức của ngày 39 ★ |
| 44 | Rìa rừng cháy | 66 con, đêm 2 | – | Giữ lều khoẻ cho đêm cuối |
| 45 | Cây cổ thụ | **Trùm Hoả Gầm Tàn Lửa**, đêm 3 | Hươu Thần sau trận | Kết thúc chiến dịch |

### 4.1 Lộ trình từng hệ thống

**A. Vũ khí**
- Nhóm đầu: Ná, Lao. Nhóm giữa: Cung, Boomerang, Ống thổi. Nhóm cuối: Nỏ.
- Mỗi loại đến trước hoặc cùng lúc với người hợp nó, nên lúc cứu được người là có lý do đổi đội hình.
- Lợn đầu đàn, rương, cửa hàng, lái buôn: khi loại kế chưa tới mốc thì ra Lõi Thú. Người may mắn không vượt lộ trình, người xui vẫn nhận đủ ở mốc cố định.
- 6 công thức ghép: không sắp xếp lại vì tính năng đã bị thay. Xem quyết định số 1 ở mục 10.

**B. Kỹ năng**
- Kỹ năng đến cùng vũ khí của nó. Giá mỗi cấp đổi từ 1 điểm thành 1, 2, 3, 4 điểm ★. Tối đa một kỹ năng tốn 10 điểm, cả game khoảng 45 điểm nên đủ cho 4 trong 6 kỹ năng: người chơi phải chọn.

**C. Trang bị**
- Cổng bậc giữ nguyên. Giảm phần cho không từ chuồng thú và tăng giá mỗi cấp để một bậc mất 3–5 ngày thay vì 1–2 ngày.
- Chưa làm hiệu ứng bộ. Đó là tính năng mới, ghi vào backlog.

**D. Thú cưỡi, cự thú, đồ cự thú**
- Thú cưỡi giữ nguyên. Sức mạnh của chúng chỉ ở ban ngày và không cộng vào đêm.
- Ba món đồ cự thú cuối rải ra ngày 14, 20, 26 để vùng 3 và 4 có thứ mới.

**E. Công trình và kinh tế**
- Trần công trình lên dần 3, 4, 5. Tháp đồng mở sớm hơn, sáng 34 sau khi cứu Gầm. Tượng Tim giữ ở ngày 41 vì nó nhân mọi thứ khác.

## 5. Thay đổi chỉ số: hiện tại và đề xuất

Các số đề xuất là **điểm xuất phát để đo lại ở B6**, chưa phải số chốt. Thời gian hạ trùm sau khi sửa là **ước lượng**: lấy số đo hiện tại nhân với tỉ lệ thay đổi của máu trùm và sát thương, chưa chạy thử.

### 5.1 Sửa công thức (B1)

Đã triển khai ngày 28/12/2026. Số đo thật ở mục 11.

| Chỗ | Hiện tại | Đề xuất | Lý do |
|---|---|---|---|
| Sát thương vũ khí | cấp × (1 + nâng cấp + đồ) × (1 + bàn + lò rèn + dân) × hợp hero | cấp × (1 + nâng cấp + đồ + bàn + lò rèn + dân) × hợp hero | Hai nhóm cộng thêm đang nhân nhau: tối đa ×7,9. Gộp thành một nhóm còn ×5,0. Không món nào bị giảm số in trên thẻ |
| Tượng Tim | Nhân lên cả bàn chế tạo, lò rèn | Chỉ nhân công trình phòng thủ, lều, rào | Nó đang nhân lần ba vào sát thương hero |
| Sát thương theo % máu quái | Nét riêng cự thú và Vòng chân gai cộng dồn, không giới hạn | Tổng các nguồn % máu lên một con quái tối đa 35% máu trong 10 giây đầu | Rồng (45%) cộng chân gai cấp 5 (44%) gần như hạ quái ngay lúc vừa đặt chân lên lưng |

Hệ số sát thương của build chuẩn (Ná với Róc):

| Ngày | 5 | 13 | 25 | 40 | 45 |
|---|---|---|---|---|---|
| Hiện tại | ×2,5 | ×7,1 | ×14,8 | ×43,8 | ×79,4 |
| Sau khi gộp nhóm | ×2,3 | ×6,0 | ×11,8 | ×30,7 | ×51,1 |
| Giảm | 5% | 15% | 20% | 30% | 36% |

Sức mạnh vẫn tăng khoảng 22 lần từ ngày 5 đến 45, nên người chơi vẫn thấy mình mạnh lên rõ.

Đã kiểm và **không cần sửa**: cháy, độc và mây khói áp lại chỉ làm mới thời gian, không chồng (`status_set.gd`, `cloud.gd`). Không thấy vòng lặp vô hạn nào: độc lây chỉ xảy ra khi có con chết nên tự hết.

### 5.2 Nguồn nhận (B2)

| Chỗ | Hiện tại | Đề xuất |
|---|---|---|
| `loot_weapon()` | Cho loại kế tiếp chưa có, bất kể ngày | Chỉ cho loại đã tới mốc ở mục 3.2, còn lại ra 1 Lõi Thú |
| Bàn chế tạo cấp 2 trở lên | Mỗi cấp một vũ khí | Mỗi cấp 1 Lõi Thú |
| Chuồng thú, quà mỗi sáng (số món, số cấp) | 1×1, 1×2, 2×2, 2×3, 3×3 | 1×1, 1×1, 1×2, 2×1, 2×2 |
| Giá nâng trang bị theo bậc | 4, 5, 6, 10, 12, 16, 17, 17 | 4, 5, 8, 15, 18, 24, 26, 26 (giữ bậc 1–2 vì vùng 1–2 không dư Vỏ Sò) |

### 5.3 Vũ khí và kỹ năng (B3)

Đo từng loại ở ô chính, Ná ở ô phụ, không có làng, 1 seed:

| Vũ khí chính | Đêm 24 | Hạ trùm ngày 40 | Số hiện tại → đề xuất |
|---|---|---|---|
| Lao | Giữ, lều 56% | 20 giây | Sát thương 30 → 28 |
| Cung | Giữ, lều 8% | 26 giây | 18 → 19 |
| Nỏ | Thua sau 32 giây | 23 giây | Giữ nguyên |
| Boomerang | Thua sau 40 giây | 31 giây | 17 → 20 |
| Ống thổi | Thua sau 26 giây | Thua, lều sập ở giây 27 | 15 → 17, tầm nổ 1,7 → 1,9 |
| Ná (kèm Lao và Cung) | Thua sau 32 giây | 18 giây | Giữ nguyên. Có thêm 15% vì hợp Róc và hơn một món phụ nên không so ngang được |

Lao đang mạnh nhất ở cả hai bài. Chênh lệch chưa đủ để kết luận bằng 1 seed, nên các số trên chỉ là hướng chỉnh, chốt sau khi đo 3 seed ở B6.

| Kỹ năng | Hiện tại | Đề xuất |
|---|---|---|
| Giá lên cấp 2, 3, 4, 5 | 1, 1, 1, 1 điểm | 1, 2, 3, 4 điểm (kỹ năng đã nâng trong bản lưu cũ giữ nguyên) |
| Trần cấp theo vùng | Không có | 2, 3, 4, 5, 5 |

### 5.4 Công trình, đồ cự thú (B4)

| Chỗ | Hiện tại | Đề xuất |
|---|---|---|
| Trần cấp công trình vùng 1 / 2 / 3 trở đi | 3 / 5 / 5 | 3 / 4 / 5 |
| Tháp đồng mở | Sáng 41 | Sáng 34 |
| Giày đá nặng, Nỏ xương lớn, Vương miện băng | Ngày 8, 10, 14 | Ngày 14, 20, 26 |
| Nâng cấp "Nổ rộng" | Không bao giờ hiện | Bỏ điều kiện `fire_bomb`, để nó tăng tầm nổ mọi vũ khí nổ |
| Lên cấp khi hết lựa chọn | Không cho gì | Cho 20 Vỏ Sò ★ |

### 5.5 Quái và trùm (B5)

| Chỗ | Hiện tại | Đề xuất | Lý do |
|---|---|---|---|
| Máu quái ban ngày, vùng 1→5 | ×1 mọi ngày | ×1 / 2,2 / 3,5 / 7 / 12 | Từ vùng 3 một phát chết một con hoặc hơn. Mục tiêu 2–3 phát |
| Đòn quái ban ngày, vùng 1→5 | ×1 mọi ngày | ×1 / 2,5 / 3,5 / 5 / 6 | Một đòn đang mất 0,6–1,6% máu, mục tiêu 4–6% |
| Máu quái đêm, mức tăng mỗi ngày tới ngày 13 | +28% | +22% | San bậc gồ ở đêm 12 |
| Máu quái đêm theo vùng 3 / 4 / 5 | ×0,85 / 1,4 / 1,0 | ×1,2 / 1,65 / 1,7 | Vùng 5 đang yếu hơn cuối vùng 4 |
| Đòn quái đêm từ vùng 2 | như hiện tại | ×1,6 | Một đòn đang mất 3–4% máu, mục tiêu 5–6% |
| Máu trùm, hệ số vùng 1→5 | 1 / 1 / 1,8 / 3,2 / 3,7 | 1,4 / 1,6 / 2,35 / 5,3 / 7,0 | Đủ thời gian cho hai đợt lính và giai đoạn 2 |
| Đòn trùm lên hero | 22 / 32 / 36 / 42 / 44 | 45 / 160 / 215 / 280 / 360 | Một đòn mất 2–9% máu, mục tiêu khoảng 18%. Đòn có báo trước 1–1,5 giây nên né được |
| Đòn trùm lên lều, rào | 48–110 | Giữ nguyên | Trùm sống lâu hơn thì tự gây nhiều hơn |
| Hero gục ban đêm | Dậy sau 6 giây, không giới hạn | 6, 9, 12 giây cho lần 1, 2, 3 trở đi | Gục phải có giá, nhưng không loại người chơi khỏi trận |

## 6. Power Budget theo vùng

Mỗi trục một bảng, không gộp thành một số. "Hiện tại" tính từ công thức trong code với build chuẩn, sáng ngày trùm. "Tối thiểu" là mức vẫn qua được nếu né tốt; "tối đa" là mức người tối ưu hết sức được phép có.

**Sát thương duy trì** của hero, 3 vũ khí, một mục tiêu, trước giáp (mỗi giây)

| Vùng, ngày trùm | Hiện tại, chuẩn / mạnh nhất | Tối thiểu | Kỳ vọng | Tối đa |
|---|---|---|---|---|
| 1, ngày 5 | 210 / 346 | 120 | 200 | 300 |
| 2, ngày 13 | 730 / 1.244 | 370 | 620 | 960 |
| 3, ngày 25 | 1.765 / 2.533 | 850 | 1.410 | 1.920 |
| 4, ngày 40 | 5.929 / 7.366 | 2.500 | 4.160 | 4.980 |
| 5, ngày 45 | 10.445 / 13.254 | 4.200 | 6.950 | 8.430 |

**Sát thương dồn** (kỹ năng Sỏi khổng lồ, một lần trúng). Trục này không cộng dồn với công trình nên giữ nguyên.

| Vùng | Hiện tại, chuẩn / mạnh nhất | Tối thiểu | Kỳ vọng | Tối đa |
|---|---|---|---|---|
| 1 | 155 / 425 | 130 | 155 | 200 (trần kỹ năng cấp 2) |
| 2 | 385 / 834 | 300 | 385 | 620 |
| 3 | 964 / 1.603 | 600 | 960 | 1.400 |
| 4 | 2.614 / 3.049 | 1.500 | 2.600 | 3.050 |
| 5 | 3.604 / 4.195 | 2.200 | 3.600 | 4.200 |

**Sống sót** của hero (máu nhân với giáp, tức lượng sát thương thô phải nhận mới gục)

| Vùng | Hiện tại, chuẩn | Tối thiểu | Kỳ vọng | Tối đa | Số đòn trùm để gục: hiện tại → sau |
|---|---|---|---|---|---|
| 1 | 246 | 180 | 245 | 300 | 11 → 5 |
| 2 | 860 | 550 | 860 | 1.050 | 27 → 5 |
| 3 | 1.140 | 800 | 1.140 | 1.400 | 32 → 5 |
| 4 | 1.470 | 1.050 | 1.470 | 1.750 | 35 → 5 |
| 5 | 1.920 | 1.400 | 1.920 | 2.100 | 44 → 5 |

**Khống chế** (thời gian một con quái bị choáng, đóng băng, hất, tính trên thời gian nó sống)

| Vùng | Nguồn đang có | Mức tối đa đề xuất |
|---|---|---|
| 1 | Ná choáng phát thứ 5 | 20% |
| 2 | Thêm bậc 3 làm chậm, Giày đá | 25% |
| 3 | Thêm Tê Tê đóng băng | 35% |
| 4 | Thêm Nỏ hất, Vương miện băng | 40% |
| 5 | Như trên | 40%, trùm miễn đóng băng |

Trục này chưa đo được vì chưa có công cụ ghi thời gian khống chế. Đề xuất thêm bộ đếm ở B6.

**Phòng thủ làng** không có hero (một mục tiêu, mỗi giây; chưa tính lan)

| Vùng | Hiện tại, chuẩn | Tối thiểu | Kỳ vọng | Tối đa | Phần của làng trong tổng sát thương, hiện tại → sau |
|---|---|---|---|---|---|
| 1 | 57 | 30 | 55 | 70 | 21% → 22% |
| 2 | 142 | 90 | 135 | 155 | 16% → 18% |
| 3 | 320 | 200 | 320 | 340 | 15% → 18% |
| 4 | 578 | 400 | 650 (có Tháp đồng) | 800 | 9% → 14% |
| 5 | 785 | 550 | 900 | 1.050 | 7% → 11% |

**Thu thập** (Vỏ Sò mỗi ngày, bot thật)

| Vùng | Hiện tại | Tối thiểu | Kỳ vọng | Tối đa |
|---|---|---|---|---|
| 1 | 65–75 | 60 | 75 | 100 |
| 2 | 135–255 | 150 | 200 | 260 |
| 3 | 220–440 | 230 | 320 | 440 |
| 4 | 280–720 | 330 | 480 | 650 |
| 5 | 280–750 | 400 | 550 | 750 |

## 7. Cân bằng địch, trùm và kinh tế

### 7.1 Đêm thường
Vấn đề không nằm ở số máu mà ở nhịp: đợt cuối ra ở giây 7–29, quái chết ngay khi vừa leo lên, đêm hết sau 22–40 giây.

| Vùng | Bản sắc áp lực đề xuất (dùng quái đang có) |
|---|---|
| 1 | Học cổng: một, hai, rồi ba hướng. Giữ nguyên |
| 2 | Dơi bay qua rào đánh thẳng lều, bọ giáp chặn cổng. Người chơi phải chọn đứng gần lều hay ra cổng |
| 3 | Thằn lằn than chạy nhanh, đánh lệch hai cổng cùng lúc; bọ bazan giáp 70 đi sau |
| 4 | Khỉ ném đá từ xa vào chòi, bọ bazan đỡ đòn phía trước |
| 5 | Trộn cả bốn kiểu, đêm 41 là đêm nghỉ, 43–45 dồn lên |

Thay đổi chung ★:
- Chia đêm thành ba nhịp: mở màn (0–15 giây), dồn (15–30), chốt (35–42) có một con đầu đàn. Tổng số con giữ nguyên, chỉ xếp lại thời điểm.
- Đêm 12 giảm từ 52 xuống 46 con, vì đây là đêm bot thường bị thua.

Chỉ số áp lực (tổng máu quái cả đêm chia hệ số sát thương hero, càng cao càng khó):

| Đêm | 3 | 6 | 12 | 14 | 24 | 26 | 39 | 41 | 44 |
|---|---|---|---|---|---|---|---|---|---|
| Hiện tại | 610 | 950 | 4.190 | 2.150 | 3.920 | 4.510 | 4.630 | **860** | **2.320** |
| Đề xuất (chưa tính việc bớt 6 con ở đêm 12) | 630 | 970 | 4.180 | 3.020 | 6.100 | 6.040 | 7.070 | 1.960 | 5.550 |

Hiện tại độ khó gần như đi ngang từ ngày 12 tới 39 rồi **tụt một nửa** ở vùng cuối. Bản đề xuất tăng dần, chỉ nghỉ ở ngày đầu mỗi vùng.

### 7.2 Trùm

| Trùm | Máu hiện tại → đề xuất | Build chuẩn: đo được → ước lượng | Bot tự chơi: đo được → ước lượng | Cơ chế thêm ★ |
|---|---|---|---|---|
| Vua Sừng Đá | 2.900 → 4.060 | 13 giây → khoảng 25 | 18 → khoảng 35 | Húc trúng rào hoặc chòi thì tự choáng 2,5 giây |
| Thạch Vương | 8.200 → 13.100 | 14 → khoảng 35 | 30 → khoảng 70 | Khoác vỏ pha lê, phải đập vỡ mới gây đủ sát thương |
| Gùm | 27.900 → 36.400 | 22 → khoảng 45 | 38 → khoảng 80 | Lặn xuống, trồi lên ở cổng khác |
| Hoả Gầm | 86.400 → 143.100 | 17 → khoảng 50 | chưa đo tới | Để lại vệt lửa trên sàn, đứng yên là cháy |
| Hoả Gầm Tàn Lửa | 122.100 → 231.000 | 15 → khoảng 55 | 39 → khoảng 125 (bản lưu này chưa có Lò rèn) | Vệt lửa, thêm một lần gọi bầy ở nửa máu |

Cơ chế chung ★ **"Giáp cứng"**: trong lúc tung chuỗi đòn trùm chỉ nhận 60% sát thương, tới lúc nghỉ giữa chuỗi (1,5–2 giây, đã có sẵn trong code) thì nhận đủ. Thời gian ước lượng ở trên đã tính việc này. Không thêm nút nào: người chơi chỉ cần di chuyển để né, đúng nguyên tắc chơi một tay.

Vì sao không chỉ tăng máu: hiện trùm chết trước khi đợt lính thứ hai kịp ra (giây 34), nên phần lớn chuỗi đòn và lính gọi thêm đã làm xong nhưng ít ai thấy.

### 7.3 Ban ngày
- Quái ban ngày hiện không có hàm nhân nào (`enemy.gd:53` lấy thẳng máu gốc), còn quái đêm thì có. Đây là thiếu sót công thức, không phải ý đồ thiết kế.
- Đề xuất nhân máu, đòn theo vùng như mục 5.5. Đầu đàn ngày 19 và 33 nhân thêm 1,5.

### 7.4 Kinh tế
Nhu cầu Vỏ Sò để đưa 3 vũ khí và 4 ô trang bị hết một bậc, chưa tính đồ cự thú và thú cưỡi:

| Bậc | Số ngày của bậc | Hiện tại cần mỗi ngày | Đề xuất cần mỗi ngày |
|---|---|---|---|
| 1 | 5 | 94 | 94 |
| 2 | 4 | 146 | 148 |
| 3 | 4 | 190 | 213 |
| 4 | 6 | 194 | 228 |
| 5 | 6 | 239 | 280 |
| 6 | 8 | 227 | 267 |
| 7 | 7 | 272 | 323 |
| 8 | 5 | 306 | 371 |

- Ở vùng 1–2, Vỏ Sò vừa đủ nhưng **gỗ đá mới là thứ thiếu**: bot thường tới ngày 12 bàn chế tạo vẫn cấp 3. Vì vậy không tăng giá công trình.
- Từ vùng 3 Vỏ Sò dư, tới vùng 4 thì thu gấp khoảng hai lần nhu cầu. Vì vậy người chơi lên hết bậc ngay ngày cổng mở, sau đó không còn mục tiêu.
- Lõi Thú: 3 vũ khí tới bậc 8 cần 114, cổng bậc phát sẵn 38. Phần còn lại đến từ đầu đàn, rương, và nay thêm phần thay cho vũ khí mới. Không cần chỉnh.
- Không đổi giá gói nạp hay Ngọc trong đợt này.

## 8. Kế hoạch B1–B6

Khối lượng: nhỏ là 1–3 file, vừa là 4–7 file, lớn là trên 7 file hoặc cần nhiều vòng đo. Số trong các file sinh tự động phải sửa ở script trong `tools/`, không sửa tay json.

| | B1. Công thức | B2. Nguồn nhận | B3. Vũ khí, kỹ năng |
|---|---|---|---|
| File | `progress.gd` (`weapon_mult`), `tribe.gd` (`weapon_bonus`, `heart_k`), `beast_power.gd`, `turtle_arms.gd` | `progress.gd` (`loot_weapon`), `turtle_world.gd:681, 994`, `kit_screen.gd:147`, `trader_screen.gd`, `shop_screen.gd`, `tools/vu_khi.py` | `tools/vu_khi.py`, `skills.json`, `progress.gd` (giá, trần kỹ năng), màn kỹ năng |
| Thay đổi | Mục 5.1 | Mục 3.2, 5.2 | Mục 5.3 |
| Phụ thuộc | Không | Không | B1 |
| Rủi ro | Người đang chơi thấy lực chiến tụt | Câu chữ "còn mấy lần nữa ra vũ khí" sai nếu quên sửa | Vũ khí người chơi đang dùng bị đổi vai trò |
| Nghiệm thu | Hệ số tối đa ≤ 5,1 (không kể cấp); không quái nào mất quá 35% máu trong 10 giây vì nguồn % | Không có vũ khí nào xuất hiện trước mốc với 20 seed; bản lưu cũ giữ đủ món | Cùng cấp, chênh lệch thời gian giữ đêm giữa 6 loại ≤ 20% |
| Test | `rules`, `rua` phần vũ khí, thêm 3 test mới | `test_rua.gd:145-147` phải viết lại, test bản lưu | Bộ đo đêm với từng vũ khí |
| Khối lượng | Vừa | Vừa | Vừa |
| Model | Sonnet làm, Opus rà lại công thức | Sonnet | Sonnet |

| | B4. Trang bị, thú, cự thú, công trình | B5. Quái, trùm, thưởng | B6. Mô phỏng, regression |
|---|---|---|---|
| File | `tools/trang_bi.py`, `tgear.json`, `buildings.json`, `tribe.gd` (`max_lv`), `progression.json` | `nights.json`, `enemies.json`, `tools/vung_moi.py`, `turtle.json`, `night_boss.gd`, `boss.gd`, `enemy.gd`, `turtle_world.gd` (`_night`) | `game/tests/do_dem.gd` (mới), `bot_rua.gd`, `test_rua.gd`, `tools/ph_test.sh` |
| Thay đổi | Mục 5.2, 5.4 | Mục 5.5, 7.1, 7.2 | Đưa bộ đo đêm vào dự án; sửa bot vùng 2; bộ đếm khống chế |
| Phụ thuộc | B1 | B1, B3, B4 | Chạy lại sau từng nhóm |
| Rủi ro | Công trình bản lưu cũ đang cao hơn trần mới | Quá khó cho người mới; cơ chế trùm lỗi khi hero gục | Chạy lâu, bot không giống người thật |
| Nghiệm thu | Không bản lưu nào bị hạ cấp; một bậc trang bị mất 3–5 ngày | Bảng ở mục 9 | Regression đạt hết; số đo ghi lại vào tài liệu này |
| Test | `rua` phần công trình, trang bị, tràn chữ | Bộ đo đêm, `ruaplay` 5 vùng, 3 seed | Toàn bộ |
| Khối lượng | Vừa | Lớn | Vừa |
| Model | Sonnet | Opus cho cơ chế trùm, Sonnet cho số liệu | Sonnet |

**Thứ tự đề nghị:** B6 phần bộ đo trước (để có thước), rồi B1 → B2 → B4 → B3 → B5 → B6 đầy đủ. Mỗi nhóm đo xong mới sang nhóm sau.

**Thứ tự cập nhật 29/12/2026 (chủ dự án chốt):** B3.2 (nền tảng combat, **PAUSED / DEFERRED**, mục 17) → review nhanh → **B4.3.1** (Multi-Agent phân tích, thiết kế) → duyệt → **B4.3.2** (Multi-Agent triển khai gameplay) → B4.4 (hoàn thiện trải nghiệm) → B4.5 (cân bằng sơ bộ, kiểm hoàn thành chiến dịch) → **ALPHA 1** (leader chơi từ ngày 1 như người chơi chính thức) → FEEDBACK → B4.6 (chỉnh theo góp ý được duyệt) → B5 (cân bằng chuyên sâu) → B6 (Final QA). Endgame **giữ lại**: B4.3.1 phân tích để xác định vị trí trong roadmap và phạm vi Alpha. Tài liệu: [phạm vi B4.3](B43_ITEMIZATION_DESIGN_PLAN.md), [quy trình Multi-Agent](MULTI_AGENT_WORKFLOW.md), [yêu cầu ALPHA 1](ALPHA_1_REQUIREMENTS.md). **B4.3.1-R1 (29/12/2026):** thiết kế phương án **B+** thay bản B, chờ duyệt: [Master Design](B43_MASTER_DESIGN_PROPOSAL.md). B4.3.2 theo bản mới có 9 mốc `.0`–`.8`. Thứ tự các pha không đổi. B4.3.2 xong `.0` và `.1` (mục 18), `.2` trở đi chưa bắt đầu. **MD-27** (chiến thuật theo loại đêm) hoãn tới **B4.5**: xét cơ chế khắc chế thật giữa quái, vũ khí, cự thú, công trình; không đạt nữa thì sang B4.6 sau góp ý Alpha.

**Backlog, ngoài phạm vi đợt này:** hiệu ứng bộ trang bị; công dụng cho Xương; dọn `mixes`, `mix_cost`, `order`; nơi dùng Hươu Thần (thuộc Endgame).

## 9. Tiêu chí nghiệm thu

Ngưỡng đặt từ baseline ở mục 1. Mỗi mốc chạy ít nhất 3 seed.

| Tiêu chí | Hiện tại đo được | Ngưỡng đạt |
|---|---|---|
| Nhận đồ ngoài lộ trình | Đủ 6 vũ khí ngày 4–5 | 0 món trước mốc, trên 20 seed |
| Vật phẩm bắt buộc nhờ may mắn | Không có món nào bắt buộc | Cả 6 vũ khí có mốc chắc chắn |
| Hiệu ứng áp trùng | Hai nguồn % máu cộng tới 89% (Rồng 45% và chân gai cấp 5 44%) | Tổng ≤ 35% máu trong 10 giây đầu |
| Thời gian hạ trùm, build chuẩn | 13 / 14 / 22 / 17 / 15 giây | 20–30 / 28–40 / 38–52 / 42–58 / 46–64 giây; bot tự chơi không quá 90 giây, riêng trùm cuối 120 giây |
| Build mạnh nhất so với chuẩn | Hạ trùm nhanh hơn khoảng 2 lần ở vùng 1–2, 1,1–1,2 lần sau đó | Hạ trùm nhanh hơn không quá 1,6 lần |
| AFK qua đêm trùm | Qua cả 5 trùm | Thua từ trùm thứ 2 trở đi, ít nhất 2 trên 3 seed |
| Máu hero mất ở đêm trùm khi có né | 0–8% | 30–70% |
| Lều thấp nhất đêm thường cuối vùng | 45% / 86% / 94% (ngày 12, 24, 39) | 40–75% |
| Người chơi thường hoàn thành | Bot thường thua đêm 12 | Bot thường qua mọi đêm thường ≥ 90%, qua trùm trong tối đa 2 lần thử |
| Người mới (build yếu) | Qua cả 5 trùm, thua đêm 12 | Không bị kẹt: thua đêm nào cũng đi tiếp hoặc thử lại được |
| Số phát hạ một quái ban ngày | 2,6 ở ngày 1, còn 0,1–0,4 ở ngày 40–45 | 2–3,5 phát ở mọi vùng |
| Áp lực giữa các vùng | Đêm 44 bằng một nửa đêm 39 | Đêm cuối vùng sau ≥ 75% đêm cuối vùng trước |
| Bản lưu cũ | – | Nạp 5 bản lưu mẫu (ngày 5, 13, 25, 40, 45): không mất món, không hạ cấp, không lỗi |
| Regression | 1645 kiểm tra toàn bộ trước B1, 1681 sau B1 (mục 11.7). Con số 258/258 ghi trước đây không dựng lại được | Đạt hết, tính cả test viết lại |

## 10. Rủi ro và quyết định cần duyệt

### 10.1 Quyết định cần bạn chọn

| # | Câu hỏi | Tôi đề nghị |
|---|---|---|
| 1 | Yêu cầu có nhắc "sắp xếp lại 6 công thức ghép". Ghép đã được thay bằng Tiến hoá ngày 28/12. Giữ Tiến hoá hay đưa Ghép trở lại? | Giữ Tiến hoá. Đưa Ghép trở lại là làm lại một hệ thống vừa bỏ |
| 2 | Gộp hai nhóm cộng thêm sát thương. Người đang chơi sẽ thấy sát thương giảm 5% ở đầu game, 36% ở cuối game | Đồng ý. Đây là gốc của việc quá mạnh. Cách khác là chỉ tăng máu quái, nhưng chênh lệch giữa người tối ưu và người thường vẫn rộng ra |
| 3 | Vũ khí mới rải ra ngày 1, 2, 6, 9, 14, 26 thay vì có đủ ngày 4–5 | Đồng ý. Nếu thấy Nỏ ngày 26 quá muộn thì đổi chỗ với Ống thổi |
| 4 | Trùm có "Giáp cứng" và một cơ chế riêng mỗi con | Đồng ý. Nếu muốn nhẹ hơn thì chỉ làm Giáp cứng chung |
| 5 | Gục ban đêm chờ 6, 9, 12 giây | Đồng ý |
| 6 | Tháp đồng mở sớm từ ngày 41 về ngày 34 | Đồng ý |
| 7 | Mức khó mục tiêu: người chơi thường qua trùm trong tối đa 2 lần thử | Đồng ý. Muốn dễ hơn thì đặt là lần đầu |

### 10.2 Rủi ro
- **Bản lưu cũ:** không đổi cấu trúc lưu. Trần mới chỉ chặn nâng thêm. Người đã có đủ 6 vũ khí từ sớm vẫn giữ.
- **Người mới gặp game khó hơn:** đêm 1–4 gần như không đổi. Đêm 12 dễ hơn hiện tại.
- **Cảm giác tụt sức:** số sát thương mỗi phát trên màn trang bị giảm. Số lực chiến **không** đổi, vì nó không đi qua công thức vừa sửa. Nên có một dòng thông báo khi cập nhật ★.
- **Bot không phải người:** bot né kém nhưng tính toán đều tay. Cần bạn tự chơi các ngày 5, 12, 13, 25, 40 sau B5.

### 10.3 Chưa kiểm chứng được
- Số đề xuất của B2–B5 chưa chạy thử.
- Bot chưa đi hết 45 ngày bằng một bản lưu liền mạch. Vùng 3–5 dùng bản lưu dựng sẵn, nên kinh tế các vùng này chỉ là mức tham khảo.
- Bot tự chơi mới đo vùng 1–2.
- Chưa đo: thời gian khống chế (chưa có bộ đếm), tác dụng riêng của từng cự thú, thú cưỡi lúc ban ngày.

### 10.4 Quyết định đã nhận (28/12/2026)

| # | Quyết định |
|---|---|
| 1 | Giữ Tiến hoá, không đưa Ghép trở lại |
| 2 | Duyệt gộp hai nhóm cộng sát thương; mức giảm phải đo lại (mục 11.2) |
| 3 | Tạm duyệt mốc vũ khí ngày 1, 2, 6, 9, 14, 26; ngày 26–45 phải còn mục tiêu từ tiến hoá, kỹ năng, trang bị, thú, cự thú |
| 4 | Duyệt hướng Giáp cứng và cơ chế riêng; giáp phải nhận ra được, có lúc phản công rõ, không kéo trận máy móc |
| 5 | **Chưa chốt** gục 6, 9, 12 giây; thử tác động lên trải nghiệm và giữ làng trước |
| 6 | Tạm duyệt Tháp đồng ngày 34, kiểm lại ở B4 |
| 7 | "Qua trùm trong tối đa 2 lần thử" là hướng playtest, bot chưa chứng minh được |

## 11. Kết quả bộ đo và B1 (28/12/2026)

### 11.1 Đã sửa

| Chỗ | Công thức cũ | Công thức mới |
|---|---|---|
| Sát thương vũ khí (`progress.gd`) | cấp × (1 + nâng cấp + đồ) × (1 + bàn + lò rèn + dân) × hợp hero | cấp × (1 + nâng cấp + đồ + bàn + lò rèn + dân) × hợp hero |
| Bàn chế tạo, lò rèn (`tribe.gd`) | (bàn + lò rèn) × Tượng Tim | Không nhân Tượng Tim. Chòi, đài, lều, rào, máu từ lều dân, dân gom, kho vẫn nhân như cũ |
| Sát thương % máu (`beast_power.gd`, `turtle_arms.gd`) | Nét cự thú và Vòng chân gai cộng không giới hạn | Cộng lại tối đa 35% máu tối đa trong một khung 10 giây, tính từ lần đầu trúng nguồn %; hết khung thì tính lại |

- Thẻ Tượng Tim đổi chữ thành "Phòng thủ, lều và dân mạnh thêm …%" (`buildings.json`, `tools/vung_moi.py`), vì câu cũ "mọi công trình" không còn đúng.
- Rồng giật 45% nay bị trần còn 35%. Ba Sừng bỏng liên tục dừng ở 35% trong khung 10 giây.
- Bộ đo: `game/tests/do_dem.gd`, `tools/do_can_bang.py`, 16 bản lưu mẫu trong `game/tests/luu_mau` (dựng bằng code cũ), số thô trong `game/tests/ket_qua_do`. Test mới: `game/tests/test_b1.gd`. Sửa lỗi bot vùng 2 trong `bot_rua.gd`.

Chạy lại (chép `game/` và `tools/` sang ổ SSD trước):

```bash
tools/do_can_bang.py do <tên>                        # 5 đêm trùm, 50 lượt, khoảng 3 phút
DAYS=12,24,39 tools/do_can_bang.py do <tên>_thuong   # đêm thường cuối vùng, 30 lượt
tools/do_can_bang.py so <trước> <sau>
tools/ph_test.sh b1
```

Cách đo: trước và sau dùng cùng bản lưu, cùng seed 1, 2, 3 (cùng seed cho đúng cùng kết quả). Số là trung vị, trong ngoặc là thấp nhất–cao nhất. *Thường* là build chuẩn, *tối ưu* là hết trần, *AFK* là build chuẩn đứng yên (vũ khí, kỹ năng vẫn tự chạy). Riêng "chỉ làng" (hero không đánh) chạy 1 seed. Bộ đo mới đo tới đúng lúc trùm chết, số nền lệch bảng 1.2 từ 1–5 giây; chỉ so trước và sau trong mục này.

### 11.2 Hệ số sát thương và DPS (vũ khí chính; DPS 3 món, một mục tiêu, trước giáp)

| Ngày | 5 | 13 | 25 | 40 | 45 |
|---|---|---|---|---|---|
| Hệ số, thường | 2,44 → 2,33 | 7,09 → 6,04 | 14,79 → 11,84 | 43,73 → 30,71 | 79,39 → 42,85 |
| Giảm | 4% | 15% | 20% | 30% | **46%** |
| DPS, thường | 211 → 202 | 730 → 622 | 1.765 → 1.413 | 5.929 → 4.163 | 11.028 → 5.952 |
| Hệ số, tối ưu | 3,34 → 2,93 | 9,60 → 7,43 | 18,44 → 13,95 | 51,01 → 34,49 | 87,56 → 46,93 |
| DPS, tối ưu | 346 → 304 | 1.244 → 963 | 2.533 → 1.917 | 7.366 → 4.981 | 12.935 → 6.934 |

**Ngày 45 giảm 46%, không phải 36% như mục 5.1.** Chỉ gộp nhóm thì đúng là ×51,1 (−36%). Phần còn lại là do bỏ Tượng Tim khỏi bàn chế tạo và lò rèn, bảng dự đoán đã không tính khoản này. Nhóm cộng khi hết trần mọi thứ là ×4,13 (ngưỡng ≤ 5,1). Kỹ năng không đổi. Sức mạnh build thường từ ngày 5 tới 45 nay tăng 18 lần (trước 33 lần).

### 11.3 Năm đêm trùm

Thời gian hạ trùm (giây). Thắng 3/3 ở mọi ô, cả trước lẫn sau.

| Trùm, ngày | Thường | Tối ưu | AFK | Máu hero mất, thường / AFK (sau) | Ngưỡng B5 |
|---|---|---|---|---|---|
| Vua Sừng Đá, 5 | 15 → 15 | 9 → 10 | 15 → 15 | 0% / 18% | 20–30 |
| Thạch Vương, 13 | 15 → 16 | 10 → 11 | 14 → 16 | 3% / 13% | 28–40 |
| Gùm, 25 | 27 → 31 | 20 → 25 | 26 → 32 | 3% / 9% | 38–52 |
| Hoả Gầm, 40 | 18 → 24 | 16 → 23 | 27 → 31 | 12% / 23% | 42–58 |
| Tàn Lửa, 45 | 16 → 26 | 14 → 25 | 15 → 26 | 9% / 12% | 46–64 |

- Trùm vẫn chết nhanh hơn ngưỡng ở cả 5 đêm.
- Tối ưu nhanh hơn thường 1,04–1,5 lần, đã nằm trong ngưỡng 1,6.
- **AFK vẫn thắng cả 5 trùm.** Máu mất tính theo tổng sát thương nhận chia máu tối đa.

**Sức hỗ trợ của làng** (hero không đánh): kết quả và thời gian không đổi trước và sau (ngày 5: thắng, 76 giây; 25: thắng, 383 giây; 45: thắng, 261 giây; 13 và 40: thua). Chỉ số chòi, đài, lều không đổi.

### 11.4 Đêm thường cuối vùng (đo thêm, lều thấp nhất %)

| Đêm | Thường | AFK | Tối ưu |
|---|---|---|---|
| 12 | 66 (48–66) → 63 (11–63) | 47 (37–52) → 33 (24–52) | 86 → 91 |
| 24 | 89 → 70 (59–78) | 92 → 86 | 92 → 90 |
| 39 | 100 → 94 (77–98) | 64 (43–77) → 70 (41–76) | 98 → 90 |

Thắng 3/3 ở mọi ô. Chỉ làng thì thua cả ba đêm, trước và sau.

### 11.5 Bot tự chơi vùng 1–2 (kinh tế thật, nối tiếp từ ngày 1)

| Lượt | Đêm 12 trước → sau | Đêm trùm 13, cả đêm (giây) |
|---|---|---|
| Thường, seed 7 | Thua → Thua | 45 → 50 |
| Thường, seed 11 | Giữ → Giữ | 30 → 37 |
| Thường, seed 23 | Thua → Giữ | 35 → 39 |
| Tối ưu, seed 7 | Giữ → Thua | 35 → 46 |

- Đêm 12 bấp bênh cả trước và sau. Bốn lượt mỗi bên là quá ít để nói B1 làm nó khó hơn bao nhiêu; bảng 11.4 cho thấy lều thấp nhất có xấu đi.
- Cả 4 lượt qua trùm 5 và 13 ngay lần đầu.

### 11.6 Bản lưu cũ
Cấu trúc lưu không đổi. 16 bản lưu dựng bằng code cũ nạp lại giữ đủ vũ khí, trang bị, đồ cự thú, kỹ năng, cấp, công trình. Đây là bản lưu dựng sẵn, chưa thử bản lưu thật của người chơi.

### 11.7 Regression
| | Trước B1 | Sau B1 |
|---|---|---|
| `rules`, `world`, mọi phần `rua` | 1644 đạt, 1 hỏng | 1645 đạt |
| `b1` (mới) | – | 36 đạt |

Lần hỏng trước B1 là bài đo thời gian tìm đường (122 ms khi máy đang chạy 3 tiến trình), lần sau đạt. Không sửa test cũ nào.

### 11.8 Còn tồn tại
1. Trùm chết trước khi kịp dùng cơ chế (build thường: 15–31 giây).
2. Đứng yên vẫn thắng mọi đêm trùm.
3. Đêm 12 còn bấp bênh.
4. Ngày 45 giảm mạnh hơn dự tính. Muốn đúng −36% thì trả Tượng Tim về cho bàn chế tạo, lò rèn; tôi đề nghị giữ và bù ở máu trùm.
5. Trần 35% tính theo khung 10 giây, nên hai khung liền nhau có thể lấy tới 70% quanh ranh giới. Đá rơi (10% máu, `hazard.gd`) không nằm trong trần vì ngoài phạm vi B1.
6. Chưa đo riêng tác dụng của trần % lên từng cự thú.

### 11.9 Đề xuất chỉnh B2–B5
- **B2:** giữ nguyên, số đo B1 không ảnh hưởng.
- **B3:** đo lại 6 loại vũ khí sau B1 trước khi đổi số ở mục 5.3. Kỹ năng không giảm nên nay chiếm phần lớn hơn so với vũ khí, cần để ý khi đổi giá và trần cấp.
- **B4:** giữ nguyên. Khi mở Tháp đồng ngày 34, đo lại "chỉ làng" ở đêm 39.
- **B5, đêm 12:** nên làm sớm (máu quái +28% còn +22% mỗi ngày, 52 con còn 46) và không phát hành B1 một mình.
- **B5, máu trùm:** ước lượng từ số đo mới, giả định Giáp cứng kéo trận thêm khoảng 25% (chưa đo):

Máu Gùm 32.000 và Tàn Lửa 205.000 **chưa được duyệt**: chỉ là giả thuyết để đo lại ở B5.

| Trùm | Hiện tại | Mục 7.2 đề xuất | Đề xuất mới |
|---|---|---|---|
| Vua Sừng Đá | 2.900 | 4.060 | 4.060 |
| Thạch Vương | 8.200 | 13.100 | 14.000 |
| Gùm | 27.900 | 36.400 | 32.000 |
| Hoả Gầm | 86.400 | 143.100 | 143.000 |
| Tàn Lửa | 122.100 | 231.000 | 205.000 |

- **B5, đòn trùm:** AFK mới mất 9–23% máu nên vẫn cần tăng đòn như mục 5.5.

## 12. B2: nguồn nhận và mở khoá (28/12/2026)

### 12.1 Đã sửa
| Chỗ | Nội dung |
|---|---|
| `weapons.json` → `fam_rule.unlock` (sinh từ `tools/vu_khi.py`) | Mốc mở 6 loại và câu báo điều kiện |
| `progress.gd` | `grant_weapon()` chặn loại chưa tới mốc (mọi nguồn đều đi qua đây); thêm `weapon_open`, `unlock_weapons`, `next_weapon` |
| `turtle_world.gd` | Trao vũ khí tới mốc lúc sáng và lúc cứu được người; bàn chế tạo cấp 2 trở lên ra 1 Lõi Thú |
| `kit_screen.gd`, `evolve_screen.gd`, `trader_screen.gd`, `shop_screen.gd` | Báo điều kiện còn thiếu, mục tiêu kế tiếp, và nói trước "Vũ khí" đang cho gì |
| `gear.json` (từ `tools/trang_bi.py`) | Giá nâng theo bậc: 4, 5, 8, 15, 18, 24, 26, 26 |
| `buildings.json` | Quà chuồng thú 1×1, 1×1, 1×2, 2×1, 2×2 và chữ trên thẻ; chữ thẻ bàn cấp 1 |

### 12.2 Nguồn nhận trước và sau

| Nguồn | Trước B2 | Sau B2 |
|---|---|---|
| Vào game | Ná | Ná |
| Bàn chế tạo cấp 1 | Lao ngay ngày 1 | Lao từ sáng ngày 2 |
| Không xây bàn | Lao qua rơi đồ | Lao từ ngày 2 qua rơi đồ, muộn nhất sáng 6 tự trao ★ |
| Bàn chế tạo cấp 2–5 | Mỗi cấp một vũ khí | Mỗi cấp 1 Lõi Thú |
| Lợn đầu đàn mỗi ngày, đầu đàn khác, rương ngoài rừng | Loại kế chưa có, bất kể ngày | Loại đã tới mốc mà chưa có; không có thì 1 Lõi Thú |
| Hạ trùm | Loại kế chưa có | Loại vừa mở; không có thì 1 Lõi Thú |
| Lò rèn (mỗi lần thứ ba) | Loại kế chưa có | Như rương |
| Cửa hàng 80 Vỏ Sò, lái buôn 55 Vỏ Sò | Loại kế chưa có | Như rương; thẻ ghi rõ "1 Lõi Thú" khi chưa tới mốc |
| Tới mốc | – | Game tự trao (sáng ngày đó, hoặc ngay khi cứu được người) |

| Loại | Điều kiện nhận thêm | Mốc theo lịch chuẩn |
|---|---|---|
| Ná | Có từ đầu | Ngày 1 |
| Lao | Xây bàn chế tạo, từ ngày 2 | Ngày 2 |
| Cung | Hạ Vua Sừng Đá | Sáng 6 |
| Boomerang | Cứu Mèo (hạ Bọ chúa cũng tính) | Ngày 9 |
| Ống thổi | Hạ Thạch Vương | Sáng 14 |
| Nỏ | Hạ Gùm | Sáng 26 |

Mốc gắn với cờ cốt truyện, trừ Lao. Trùm bị lỡ thì vũ khí tới muộn theo.

Năm loại điều kiện tách riêng:

| Việc | Điều kiện | B2 có đổi không |
|---|---|---|
| Nhận thêm vũ khí | Tới mốc | Mới |
| Giữ, dùng vũ khí đã có | Đang sở hữu; không xét mốc | Không |
| Chế tạo | Không có công thức vũ khí ở chế độ Lưng Rùa; đồ cự thú theo mốc sẵn có | Không |
| Mang | Đang sở hữu | Không |
| Nâng cấp | Sở hữu, đủ Vỏ Sò, tối đa 10 cấp mỗi bậc | Giá trang bị bậc 3–8 |
| Tiến hoá | Cấp 10, đã mở cổng bậc, đủ Vỏ Sò và Lõi Thú | Không |

Thú cưỡi, đồ cự thú đã có điều kiện từ trước, B2 không đổi.

### 12.3 Bản lưu cũ
| Trường hợp | Kết quả |
|---|---|
| Có vũ khí trước mốc mới (14 món trong 16 bản mẫu) | Giữ nguyên cấp, ô mang; vẫn nâng, tiến hoá |
| Đã qua mốc mà chưa có | Được trao ngay khi mở game |
| Đủ cả 6 loại | Không đổi |
| Trang bị đã nâng | Giữ cấp; chỉ các lần nâng sau đắt hơn |
| Chuồng thú cấp 2–5 | Quà mỗi sáng ít hơn (cấp 3 từ 2 Hiếm còn 1 Hiếm) |

Không xoá món nào, không đặt lại tiến trình, cấu trúc lưu không đổi. 16 bản mẫu là bản dựng sẵn, **chưa phải bằng chứng cho mọi bản lưu thật**.

### 12.4 Kiểm chứng
- **`b2` (mới, 59 test):** trước, đúng, sau mốc từng loại; 20 hạt giống gọi loot, lò rèn, cửa hàng, rương ở ngày 1 đều không ra vũ khí sớm; nâng, tiến hoá, mang món chưa có đều bị từ chối; đi đủ 45 ngày nhận đủ 6 loại (có và không có bàn chế tạo); bản lưu cũ; đổi vùng qua game thật; giao diện báo đúng điều kiện.
- **Regression:** `rules`, `world`, `b1` (36), `b2` và mọi phần `rua`: **1742 đạt, 0 hỏng**. Sửa 3 chỗ trong `test_rua.gd` vốn giả định vũ khí ra ngay, lò rèn luôn ra vũ khí và chuồng cấp 3 cho 2 món; `bot_rua.gd` đổi 2 cảnh chụp sang gán vũ khí trực tiếp.
- **Đêm trùm ngày 5** (đêm trùm duy nhất mất một vũ khí), 3 hạt giống, đều thắng 3/3:

| Bộ vũ khí | Thường: hạ trùm (giây) | Thường, đứng yên: máu mất | Tối ưu: hạ trùm (giây) |
|---|---|---|---|
| Ná + Lao + Cung (trước) | 15 | 18% | 10 |
| Ná + Lao (sau) | 17 | 18% | 12 |
| Chỉ Ná, không xây bàn (xấu nhất) | 28 | 45% | 16 |

- **Bot tự chơi vùng 1–2** (thường seed 7, 11, 23; tối ưu seed 7), so với B1: cả hai bản đều giữ mọi đêm vùng 1, qua trùm 5 và 13 ngay lần đầu, thua đêm 12 đúng 2/4 lượt.

| | B1 | B2 |
|---|---|---|
| Đêm trùm 5 (giây) | 25–29 | 26–33 |
| Đêm trùm 13 (giây) | 37–50 | 30–55 |
| Vỏ Sò còn dư hết vùng 1 | 81–112 | 124–273 |
| Lõi Thú còn lại hết vùng 2 | 3–4 | 3–10 |

- **Giá trang bị:** nâng kín một món tốn 1.256 Vỏ Sò thay vì 866 (+45%).

**Chưa kiểm chứng:** bot chỉ chơi tới ngày 13. Ảnh hưởng của giá trang bị và quà chuồng thú ở ngày 14–45 chưa đo bằng chơi thật (bộ đo đặt sẵn cấp trang bị). Chưa có người chơi thử.

### 12.5 Nghẽn tiến trình còn lại
Không thấy điểm nghẽn mới do B2. Còn:
1. Đêm 12 bấp bênh, có từ trước B2.
2. Vùng 1 dư Vỏ Sò hơn: ít vũ khí để nâng, trang bị chạm trần bậc 1.
3. Vùng 2 chỉ có tối đa 4 loại cho tới khi hạ Thạch Vương; đủ cho 3 ô.

### 12.6 Ghi nhận cho giai đoạn sau
- **B3:** đo lại cả 6 vũ khí trước khi đổi chỉ số; kiểm trần sát thương theo % máu và các nguồn kích hoạt; đánh giá lối chơi, điểm mạnh, điểm yếu từng loại.
- **B4:** đánh giá lại giá trị Tượng Tim; sửa công thức lực chiến cho đúng sức thật sau B1 (không chỉ đổi số hiển thị); chỗ tiêu Vỏ Sò ở vùng 1; đo kinh tế ngày 14–45 với giá trang bị mới trước khi đổi thêm; dời 3 món cự thú sang ngày 14, 20, 26; Tháp đồng ngày 34 rồi đo lại đêm 39.
- **B5:** ưu tiên đêm 12; kiểm lại đêm 24, 39; đo lại toàn bộ trùm sau khi xong B2, B4, B3; chặn đứng yên thắng trùm bằng cơ chế và hành vi, không chỉ tăng máu; máu Gùm 32.000, Tàn Lửa 205.000 chưa duyệt.

## 13. B4: trang bị, công trình, cự thú (28/12/2026)

Phạm vi: trang bị hero, đồ cự thú, công trình, chuồng thú, Tượng Tim, lực chiến, điều kiện mở và nâng, kinh tế liên quan. Không đổi chỉ số vũ khí, kỹ năng, quái, trùm. Không đổi giá nào.

### 13.1 Đã sửa

| File | Thay đổi |
|---|---|
| `tribe.gd` | Trần cấp công trình theo vùng 3 / 4 / 5 (trước 3 / 5 / 5). Tháp đồng vẫn hoạt động với bản lưu đã qua trùm 4 (`won4`) |
| `tgear.json` | Trần cấp đồ cự thú theo vùng 2 / 3 / 4 / 5 / 5. Giày đá nặng, Nỏ xương lớn, Vương miện băng mở ngày 14, 20, 26 |
| `progress.gd` | Mốc ngày của đồ cự thú tính theo ngày tiến độ (kẹt trùm không mở sớm). "Nổ rộng" hiện ra được. Hết lựa chọn lên cấp thì cho Vỏ Sò ★. Lực chiến mới, thêm sức phòng thủ làng |
| `main.gd`, `shop.json`, `progression.json` | Gọi phần thưởng khi hết lựa chọn (20 Vỏ Sò ★); mô tả "Nổ rộng" |
| `buildings.json`, `vung_moi.py` | Tháp đồng mở khi cứu Gầm (ngày 33–34, trước đây hạ Hoả Gầm) |
| `beasts.json`, `bo_tri_cu_thu.py` | Thêm ô Tháp đồng trên Ba Sừng (13 ô) |
| `turtle_world.gd`, `beast.gd` | Cụ Rùa không có ô Tháp đồng, như trước |
| `village_screen.gd` | Dòng "Phòng thủ làng: … sát thương/giây · … máu" ★; cấp vượt trần vẫn hiện đủ sao |
| `turtle_screen.gd` | Đồ cự thú chạm trần vùng ghi "Vùng sau nâng tiếp" |
| `tests/`, `tools/ph_test.sh` | `test_b4` (50 test), `do_dem` thêm `nha=`, `bot_rua` ghi sổ kinh tế và `thu=1` |

★ = thêm ngoài tài liệu.

### 13.2 Bảng trước và sau

| Chỗ | Sau B2 | Sau B4 |
|---|---|---|
| Trần công trình vùng 1 / 2 / 3+ | 3 / 5 / 5 | 3 / 4 / 5 |
| Trần đồ cự thú vùng 1→5 | 5 ở mọi vùng | 2 / 3 / 4 / 5 / 5 |
| Giày đá / Nỏ xương / Vương miện | Ngày 8 / 10 / 14 | Ngày 14 / 20 / 26 |
| Tháp đồng | Sau trùm 4 (ngày 41) | Sau khi cứu Gầm (ngày 34) |
| "Nổ rộng" | Không bao giờ hiện | Hiện, mọi vũ khí nổ +10% tầm |
| Lên cấp hết lựa chọn | Mất | +20 Vỏ Sò mỗi cấp |
| Lực chiến (chuẩn, ngày 5 / 12 / 24 / 39 / 45) | 514 / 1.032 / 1.491 / 2.175 / 2.778 | 637 / 1.913 / 4.056 / 11.333 / 17.415 |

### 13.3 Kinh tế sau B2 (baseline) và sau B4

Bot chơi nối tiếp từ ngày 1 đến 45, 7 chuỗi mỗi bản (thường 3, tối ưu 2, farm ít 2), cùng seed. Từ vùng 3 bot cưỡi cự thú mới nhất. Bot không mua rương, không vào cửa hàng, không xây Lò rèn, Lò gạch, Tháp đồng, Tượng Tim. Đây không phải người chơi thật.

Vỏ Sò kiếm mỗi ngày (bản B4): vùng 1 69–107, vùng 2 163–197, vùng 3 281–326, vùng 4 353–556, vùng 5 358–470. Gần như trùng bản B2.

Số dư cuối (thường / tối ưu / farm ít), bản B4:

| Ngày | Vỏ Sò | Gỗ | Đá |
|---|---|---|---|
| 5 | 3–60 / 45–48 / 76–190 | 0–18 / 3–10 / 0–12 | 7–9 / 10 / 1–17 |
| 13 | 0–77 / 28–44 / 0–105 | 7–15 / 2–37 / 7 | 4–71 / 2–4 / 4–17 |
| 25 | 3–160 / 256–323 / 306–767 | 0–48 / 34–90 / 27–34 | 4–26 / 1–8 / 4–19 |
| 39 | 688–1.369 / 108–682 / 1.148–1.620 | 18–57 / 12–16 / 2–9 | 511–820 / 0–14 / 3–28 |
| 45 | 1.328–1.825 / 373–626 / 1.594 | 8–49 / 10–77 / 51 | 682–990 / 17–35 / 18 |

Lượt farm ít seed 7 của bản B4 kẹt ở đêm 40 (mục 13.13), nên nhóm này ở ngày 45 chỉ còn 1 lượt.

Tỷ lệ tiêu cả chiến dịch (B4):

| | Vỏ Sò: vũ khí / trang bị / đồ cự thú / thú | Gỗ: công trình / trang bị / đồ cự thú | Đá: công trình / trang bị / đồ cự thú |
|---|---|---|---|
| Thường | 45 / 24 / 16 / 15 | 75 / 22 / 2 | 55 / 22 / 24 |
| Tối ưu | 46 / 19 / 15 / 21 | 79 / 19 / 2 | 52 / 19 / 29 |
| Farm ít | 52 / 12 / 13 / 24 | 78 / 17 / 5 | 54 / 18 / 28 |

Vỏ Sò bot đo trực tiếp; gỗ và đá tính từ cấp đạt cuối chiến dịch nhân giá (không gồm tiền sửa nhà).

Ngày đầu tiên cả 4 ô trang bị đạt hết một bậc (số lượt đạt / số lượt):

| Bậc | Thường B2 → B4 | Tối ưu B2 → B4 | Farm ít B2 → B4 |
|---|---|---|---|
| 3 | 15–23 → 13–22 | 25–28 → 24–25 | 22–26 → 25–26 |
| 4 | 28–37 → 20–29 | 34–36 → 36–37 | 31–36 → 30 (1/2) |
| 5 | 34–42 → 29–39 | 39–42 → 41–43 | 41 (1/2) → — |
| 6 | — → 34–44 (2/3) | — | — |

Gỗ là thứ thiếu suốt chiến dịch. Vỏ Sò dư từ vùng 4, đá dư lớn ở người chơi thường.

Chi phí đầy đủ: 13 công trình lên cấp 5 cần 9.750 gỗ, 10.000 đá; trang bị 4 ô tới bậc 8 cần 1.140 gỗ, 1.140 đá, 5.024 Vỏ Sò; 8 đồ cự thú cấp 5 cần 100 gỗ, 1.090 đá, 4.930 Vỏ Sò. Bot kiếm khoảng 2.200–3.300 gỗ và đá mỗi chiến dịch (tính theo cấp đạt được), nên không ai xây kín, và không cần xây kín để qua.

**Kiểm chứng giá trang bị và quà chuồng thú của B2.** Chạy thêm 7 chuỗi trên code B4 nhưng trả riêng hai thay đổi này về mức trước B2, cùng seed:

- Giá nâng kín một món: 866 → 1.256 Vỏ Sò (+45%, đúng theo dữ liệu), cộng 285 gỗ và 285 đá tiến hoá (không đổi). Cả 4 ô tăng 1.560 Vỏ Sò.
- Quà chuồng thú mỗi sáng (số món × số cấp) ở chuồng cấp 3: 2×2 → 1×2.
- Vỏ Sò bot thường chi cho trang bị cả chiến dịch: 1.608 (giá cũ) → 3.277 (giá mới); bot tối ưu 1.606 → 2.214.

| Bậc đủ 4 ô, ngày đầu đạt | Thường cũ → mới | Tối ưu cũ → mới | Farm ít cũ → mới |
|---|---|---|---|
| 2 | 11–16 → 11–15 | 11–13 → 15–17 | 14–19 → 18–24 |
| 3 | 14–22 → 13–22 | 22–23 → 24–25 | 26 → 25–26 |
| 4 | 27–31 → 20–29 | 29–37 → 36–37 | 30–38 → 30 (1/2) |
| 5 | 36–46 → 29–39 | 39–41 → 41–43 | 32 (1/2) → — |

Không thấy chậm đi nhất quán: bot thường còn nhanh hơn với giá mới, bot tối ưu và farm ít chậm khoảng 4–6 ngày ở bậc 2. Chênh giữa hai seed tới 9 ngày, nên mẫu này không đủ để kết luận tác động nhỏ. Thứ chặn trang bị là gỗ đá tiến hoá và cổng trùm, không phải Vỏ Sò. Giữ giá và quà chuồng thú của B2; đo lại sau B3.

### 13.4 Trang bị hero

| Ô | Chỉ số bậc 1 → 8 | Vai trò |
|---|---|---|
| Mũ | chí mạng 5→27%, sát thương 0→23% | sát thương |
| Giáp | máu 20→140, giáp 6→52 | sinh tồn |
| Giày | tốc chạy 5→27%, tầm hút đồ 0,4→2,7 | cơ động, gom đồ |
| Vòng cổ | tốc đánh 6→33%, sát thương 0→20% | nhịp đánh |

Nguồn: rương, đầu đàn, 2% mỗi con quái, chuồng thú mỗi sáng, rương gỗ 30 Vỏ Sò, rương pha lê 30 Ngọc, lái buôn, sự kiện, quà ngày 7. Bậc mở theo trùm và người được cứu. Vai trò bốn ô đã khác nhau nên không đổi. Mỗi ô chỉ có một dòng món, nên khác biệt giữa các lối chơi chỉ nằm ở thứ tự nâng; thêm món thay thế là tính năng mới, để backlog. Bot qua chiến dịch với trang bị bậc 5–7, không cần tối đa.

### 13.5 Đồ cự thú

Đổi từng món trong một ô, giữ nguyên ba ô kia, đêm chuẩn, hero đứng yên, 3 seed. Số là lều thấp nhất (%):

| Ô | Món | Ngày 26 (cấp 1) | Ngày 39 (cấp 5) |
|---|---|---|---|
| Mặc bộ mặc định | Nỏ, Giày đá, Vương miện, Mai khiên | 92–100 | 68–69 |
| Vũ khí lưng | Máy bắn đá thay Nỏ | 96–100 | 68–94 |
| Chân | Vòng chân gai thay Giày đá | 84–96 | 63–71 |
| Đầu | Mũ sừng húc thay Vương miện | 76–80 | 64–66 |
| Mai | Mai gai thay Mai khiên | 89–95 | 71–74 |
| Không mặc gì | | 46–57 | 23–35 |

Không món nào vượt trội tuyệt đối; riêng Vương miện hơn Mũ sừng húc lúc mới mở. Cả bộ đáng khoảng 35–50 điểm lều ở cuối game. Đồ cự thú không nhân vào sát thương hero.

Khoảng trống: sau Mai khiên (ngày 7) tới Giày đá (ngày 14) không có món mới, chỉ nâng cấp. Sau ngày 26 cũng vậy, mục tiêu là lên cấp 5.

**Nghẽn tìm thấy:** Nỏ xương lớn cần 80 gỗ. Sau B4, 3/7 lượt bot không chế được món này tới ngày 45 (trước B4 cả 7 lượt chế được, muộn nhất ngày 45). Gỗ trong ví buổi sáng ngày 20–40 trung vị chỉ 15–21, vì bot tiêu gỗ vào công trình ngay. Đề xuất (chưa làm): đổi 80 gỗ thành 30 gỗ và 50 đá, vì đá đang dư.

### 13.6 Công trình và phòng thủ

| Công trình | Vai trò | Mở | Tổng giá tới cấp 5 (gỗ / đá) |
|---|---|---|---|
| Bàn chế tạo | sát thương vũ khí, mở Lao | ngày 1 | 250 / 0 |
| Kho | mang được nhiều đồ | ngày 2 | 375 / 250 |
| Chòi | bắn đêm | ngày 2 | 250 / 375 |
| Rào | chặn quái | ngày 2 | 375 / 0 |
| Lều dân | thêm máu lều, máu hero | trùm 1 | 750 / 500 |
| Chuồng thú | trang bị mỗi sáng, thú cưỡi | trùm 1 | 625 / 625 |
| Lán gỗ, Mỏ đá | dân gom gỗ, đá | hang | 625 / 375, 500 / 625 |
| Bếp lửa, Đài pha lê | hồi máu, sét lan | trùm 2 | 1.000 / 750, 750 / 1.125 |
| Lò rèn, Lò gạch | vũ khí +15→100%; lều và rào dày hơn | trùm 3 | 750 / 1.125, 875 / 1.250 |
| Tháp đồng | lửa trúng nhiều con | cứu Gầm | 1.125 / 1.500 |
| Tượng Tim | phòng thủ, lều, dân mạnh thêm | trùm 4 | 1.500 / 1.500 |

Không công trình nào bắt buộc: build chuẩn và mạnh thắng đêm 39 không cần Tháp đồng, đêm 45 thắng cả khi không có Tượng Tim.

**Đêm 12, 24, 39** (lều thấp nhất %, hero né / đứng yên, 3 seed):

| Đêm, build | Sau B2 | Sau B4 |
|---|---|---|
| 12 chuẩn, xây đầy trần | 3/3 53–69 / 3/3 9–45 | 3/3 6–63 / **1/3** 3–9 |
| 12 mạnh, xây đầy trần | 74–91 / 56–61 | 21–92 / 10–50 (đều thắng) |
| 12 chuẩn, làng cấp 3 như bot | 2/3 2–38 / 1/3 2–4 | 2/3 2–27 / **0/3** 1–2 |
| 12 yếu | 0/3 | 0/3 |
| 24 chuẩn | 65–92 / 86 | 65–81 / 86–89 |
| 24 yếu | 1/3 / 3/3 | 2/3 / 3/3 |
| 39 chuẩn, không Tháp đồng | 71–90 / 35–79 | 73–100 / 41–71 |
| 39 chuẩn, Tháp đồng cấp 5 | — | 85–100 / 71–75 |
| 39 yếu, không Tháp đồng | 3/3 7–50 / 0/3 | 2/3 1–56 / 0/3 |
| 39 yếu, Tháp đồng cấp 2 | — | 3/3 60–61 / 0/3 |

- **Đêm 12 khó hơn** cho người xây tối đa, do trần cấp 4 ở vùng 2 (đo riêng: ép mọi nhà cấp 5 trên bản B4 thì được 58–82 / 34–40). Việc dời đồ cự thú không phải nguyên nhân. Với làng cấp 3 như bot, người đứng yên từ 1/3 xuống 0/3.
- **Đêm 24** không đổi đáng kể.
- **Đêm 39:** Tháp đồng nâng lều thấp nhất vừa phải, giúp build yếu có chơi; không bắt buộc. Build yếu đứng yên thua ở cả trước và sau.

### 13.7 Tượng Tim

- Giá: 60 gỗ, 60 đá ở cấp 1; tổng tới cấp 5 là 1.500 gỗ, 1.500 đá, đắt nhất làng. Chỉ có 5 ngày (41–45) để dùng.
- Đêm 45: có hay không đều thắng, lều 95–100%. Đêm 43: người né có lều thấp nhất từ 75–100 lên 100; người đứng yên thua cả hai.
- Chữ trên game đã khớp công thức: tăng chòi, rào, lều, dân và Tháp đồng; không tăng sát thương vũ khí.
- Giá trị thật hiện rất nhỏ. Không đổi trong B4. Muốn có giá trị riêng (ví dụ dựng lại lều một lần mỗi đêm) là cơ chế mới, cần duyệt.

### 13.8 Lực chiến

- **Hero** = (sát thương/giây của món đang mang + sát thương/giây kỹ năng) × 2 + sức chịu × 0,5. Hệ số 2 và 0,5 là ★.
  - Sát thương món: sát thương × hệ số thật / hồi chiêu × (1 + 0,35 × bán kính nổ) × hệ số chí mạng.
  - Kỹ năng: một lần tung / thời gian hồi.
  - Sức chịu: máu × (1 + giáp%) × (1 + tốc chạy%).
- **Phòng thủ làng** (tính riêng): sát thương/giây = chòi + đài + tháp + đồ cự thú đang mặc; máu = rào + lều.
- Chỉ để hiển thị (màn đồ, hồ sơ), không chặn gameplay. Công thức đánh không đổi.
- Chưa tính: thú cưỡi (chỉ dùng ban ngày), Vòng chân gai theo % máu, khống chế (đóng băng, hất), số mục tiêu trúng.

### 13.9 Vỏ Sò

Dư vì: vùng 4–5 thu 350–560 mỗi ngày trong khi bậc vũ khí, trang bị bị khoá theo trùm; tiến hoá trang bị cần gỗ đá; B2 lùi vũ khí nên đầu game ít món để nâng; bot không mua rương và không vào cửa hàng, nên số dư thật của người chơi thấp hơn. Sau B4 người chơi thường dư 1.328–1.825 ở ngày 45 (sau B2: 1.342–2.807). Nơi tiêu có sẵn: rương gỗ 30 Vỏ Sò không giới hạn, 21 thú cưỡi (45 × cấp), ưu đãi ngày. Không thêm tiền, không tăng giá. Đo lại sau B3.

### 13.10 Mục tiêu ngày 26–45

| Ngày | Mục tiêu |
|---|---|
| 26 | Cưỡi Ba Sừng, Nỏ, Vương miện băng, trang bị bậc 6, đồ cự thú cấp 5 |
| 27–32 | Lò rèn, Lò gạch; nâng đồ cự thú; đủ 4 ô bậc 5–6 |
| 33 | Cứu Gầm |
| 34 | Bậc 7, Tháp đồng |
| 35–39 | Tháp đồng cấp 3–5; trang bị bậc 7; giữ lều đêm 39 |
| 40 | Trùm Hoả Gầm |
| 41 | Rồng, Tượng Tim, bậc 8 |
| 42–45 | Nâng Tượng Tim, Tháp đồng; trang bị bậc 8; ba đêm vây |

### 13.11 Bản lưu cũ

Giữ món, cấp, công trình, cự thú, đồ đang mặc, tiến độ. Cấp vượt trần không bị hạ, vẫn sửa được. Đồ cự thú đã chế trước mốc mới vẫn dùng được. Tháp đồng đã xây vẫn hoạt động. 16 bản lưu mẫu đọc lại không đổi. Không đổi giá nên không cần bồi hoàn. Chưa thử bản lưu người chơi thật.

### 13.12 Kiểm chứng

- Regression `rules`, `b1`, `b2`, `b4`, `world` và mọi phần `rua`: **1793 test, 0 hỏng**.
- Sửa 2 kỳ vọng trong `test_rua.gd` theo thiết kế mới: trần công trình vùng 2 từ 5 xuống 4; Ba Sừng dựng 12 nhà thay vì 11.
- Lỗi thật do regression bắt được và đã sửa ở code: bản lưu có `won4` mà thiếu cờ `gam` mất Tháp đồng.

### 13.13 Giới hạn và điểm nghẽn còn lại

1. Đêm 12 khó hơn cho người xây tối đa (mục 13.6). **Đã chốt 28/12/2026: giữ trần vùng 2 ở cấp 4** (B4 nghiệm thu có điều kiện, B3, B5, B6, Endgame tạm dừng); đêm 12 để B5.
2. Vùng 4 (đêm 31–40) có lượt bot thua liên tiếp: chơi lại riêng vùng 4, farm ít kẹt đêm 40 ở bản cũ 2/5 lượt, bản B4 2/7 lượt; bot thường ở bản giá cũ thua 7–8 đêm trong 2/3 lượt. Nên đây là nghẽn có từ trước, không do B4. Thua đêm trùm thì đánh lại ngay, không có ban ngày để kiếm gỗ đá. Bot không nâng đồ giữa hai lần đánh. Chuyển B5.
3. Nỏ xương lớn khó chế vì gỗ (mục 13.5).
4. Đo cùng seed vẫn dao động lớn, nhất là chuỗi bot dài.
5. `tools/vung_moi.py` đã lệch dữ liệu: chạy lại sẽ đè chỉ số quái, đêm, chữ hero. Chỉ chạy khi so `git diff` trước.
6. Bot không xây Lò rèn, Lò gạch, Tháp đồng, Tượng Tim; bốn công trình này chỉ đo bằng bản lưu đặt sẵn.
7. Chưa có người chơi thử.

### 13.14 Đề xuất cho B3

- Đo lại 6 vũ khí với công thức B1 (thời gian hạ trùm, từng loại một) trước khi đổi chỉ số.
- Làm trần cấp kỹ năng theo vùng (2 / 3 / 4 / 5 / 5) và giá 1, 2, 3, 4 điểm ở mục 4.
- Kiểm trần sát thương theo % máu và các nguồn kích hoạt.
- Sau B3 đo lại Vỏ Sò và lực chiến.

## 14. B4.1: ổn định nền tảng sau review độc lập (29/12/2026)

Không đổi chỉ số: giá, HP, sát thương quái và trùm, công thức B1, mốc B2, trần B4, hệ số lực chiến đều giữ nguyên.

### 14.1 Lỗi đã sửa

Tái hiện trên code `de5998e` (trước) và `test_b41.gd` (sau). Script tái hiện: `docs/do_can_bang/b41/script/`.

| Lỗi | Trước | Sau |
|---|---|---|
| Thua đêm trùm chỉ đánh lại ngay | Một nút duy nhất, màn không đóng được, không có ban ngày để gom đồ | Hai nút: **Đánh lại ngay**, **Chuẩn bị thêm** |
| Thoát game sau khi thua trùm | Mở lại về sáng cũ, mất Đá Tim, đêm đó không còn trùm | Mở lại về sáng cùng ngày, trùm vẫn chờ |
| Đổi cự thú giữa ngày | Mỗi vòng bản đồ săn mới, +25 gỗ, +8 Vỏ Sò, ghi xuống đĩa | Chỉ đổi được buổi sáng trước khi xuống đất |
| Đổi chỗ nhà giữa ngày rồi thoát | Mỗi vòng bản đồ săn mới, +25 gỗ | Như trên; bị từ chối thì không mất 50 Vỏ Sò |
| (Review phát hiện) Hạ trùm xong, quái còn lại đánh sập lều trong 2,6 giây | Ghi là thua, hạ lại thì nhận thưởng trùm lần nữa (lỗi có từ trước, mốc ghi mới làm thưởng bền) | Tính là thắng (vùng 1–4) |
| (Review phát hiện) Ghi giữa ngày lúc đang chờ chọn nâng cấp | Mở lại mất lượt chọn | `rua.lv_wait` giữ số lượt |

### 14.2 Trạng thái `rua.prep`

`{"day", "s", "n" (số lần chuẩn bị), "lost" (số lần thua)}`. Chỉ có hiệu lực khi `day` bằng ngày hiện tại. Không tăng schema version; bản lưu không có trường này hoặc có giá trị lạ được coi là ngày thường.

| `s` | Khi nào ghi (đều gọi `Progress.commit()`) | Mở lại game thì |
|---|---|---|
| (không có) | Ngày thường; chỉ ghi vào buổi sáng | Về sáng đó |
| `wait` | Lên lưng với Đá Tim đã lấy, chưa vào đêm | Sáng cùng ngày, lượt chuẩn bị |
| `fight` | Vào đêm trùm | Như trên |
| `lost` | Thua trùm | Như trên |
| `prep` | Chọn Chuẩn bị thêm, hoặc mở lại từ các mốc trên; lên lưng sau mỗi chuyến săn | Sáng cùng ngày |
| `retry` | Vào đêm trùm khi đã thua ít nhất một lần | Như `fight` |
| `won` | Hạ trùm, chưa sang ngày | Diễn lại đoạn chuyển vùng rồi sang ngày; không đánh lại, không trao lại thưởng |

Sang ngày mới thì xoá `rua.prep`. Chỉ áp cho đêm trùm vùng 1–4 (`Tribe.boss_due()`); ba đêm liền vùng 5 giữ nguyên. Riêng đêm **thắng** vùng 5 nay cũng ghi mốc `won` để không phải đánh lại.

Ghi đĩa hỏng: `commit()` trả `false`, game báo "Chưa ghi được bản lưu", bản lưu cũ còn nguyên.

### 14.3 Lượt chuẩn bị

- Giữ: mỏ gỗ và đá, XP, Vỏ Sò và đồ rơi từ quái, sói đầu đàn, xây, nâng cấp, đổi trang bị, chuông (gọi trùm ngay từ buổi sáng).
- Tắt: thưởng việc ngày, rương, Đá Tim, dân đi gom, thú tha đồ, quà sáng.
- Không làm mới: cửa hàng, quà ngày, quảng cáo, sự kiện, nhiệm vụ, mốc thưởng.
- Không giới hạn số lần, không tăng độ khó.

Mỗi lượt chuẩn bị vẫn có thể gặp sói đầu đàn, và quái canh lồng nếu chưa cứu người; cả hai chắc chắn rơi đồ kèm vũ khí hoặc Lõi Thú, nên Lõi cày được không giới hạn (đúng chính sách "giữ đồ rơi", ghi lại cho B5).

**Chuyển B5:** XP và Vỏ Sò tích luỹ qua các lần đánh lại (tái hiện vùng 1: mỗi lần thua khoảng +7 Vỏ Sò, +30 XP). Chính sách giữ nguyên; nay được ghi xuống đĩa khi thua.

Thoát game trước khi đánh (mốc `wait`) cũng được một lượt chuẩn bị mà không cần thua.

### 14.4 Hoàn Vỏ Sò cho cấp dư: chưa làm ở B4.1 (đã xử lý ở B4.2, mục 15)

Đã duyệt áp cách hoàn của rương cho cửa hàng và lò rèn, kèm điều kiện dừng nếu công thức hoàn hiện tại cho phép khai thác. Điều kiện đó đã xảy ra với **rương gỗ đang có** (không do B4.1): khi cả bốn món trang bị đang cấp 10 chờ tiến hoá, rương hoàn `ceil(số cấp × giá nâng của bậc đang mở × 0,5)`.

| Bậc đang mở | 2 | 3 | 4 | 5 | 6 | 7–8 |
|---|---|---|---|---|---|---|
| Vỏ Sò hoàn trung bình mỗi rương (giá 30) | 10,0 | 15,2 | 29,0 | 34,2 | 45,6 | 49,4 |

Đo bằng `ruong_go_vong_lap.gd`: 500 rương, bắt đầu 1.000 Vỏ Sò, kết thúc 3.514 (bậc 5), 9.376 (bậc 6), 10.726 (bậc 7). **Từ bậc 5 trở lên mua rương gỗ là lời vô hạn.** Người chơi vào trạng thái này khi không (hoặc chưa đủ Lõi Thú để) tiến hoá trang bị.

Cửa hàng và lò rèn vẫn mất cấp dư như cũ. Phân tích: hoàn ở cửa hàng không sinh lời (hoàn tối đa `(n−1) × c × 0,5`, giá `0,7 × n × c`); lò rèn trả bằng gỗ đá nên không tạo vòng Vỏ Sò, nhưng chỉ được hoàn phần dư của món nhận đồ (khi cả bốn món đầy thì lò đã cho vũ khí hoặc Lõi Thú).

### 14.5 Generator

`tools/sinh.py <tên>`: chạy trên bản chép tạm, in file đổi và diff; `--ghi` mới ghi; đổi ngoài danh sách cho phép thì từ chối toàn bộ.

| Generator | Nguồn chuẩn | Trạng thái |
|---|---|---|
| `vu_khi.py`, `trang_bi.py` | script (đang khớp JSON) | Ghi được |
| `vung_moi.py` | JSON | Khoá: lệch `enemies`, `nights`, `turtle` |
| `bo_tri_cu_thu.py` | JSON | Khoá: hình học khác |
| `v3/thu_so.py` | JSON | Khoá: chưa đủ đầu vào |

Ba script bị khoá không chạy thẳng được. Test: `python3 tools/test_sinh.py` (19/19).

### 14.6 Kiểm chứng

- `test_b41.gd`: 147 test, 0 hỏng.
- Không chạy lại mô phỏng 45 ngày.
- Regression `rules`, `b1`, `b2`, `b4`, `b41`, `world`, mọi phần `rua`: **39 phần, 1.945 test, 0 hỏng** (trước B4.1: 1.793, 0 hỏng). Log: `docs/do_can_bang/b41/regression/`.
- Đổi một kỳ vọng trong `test_rua.gd`: năm phần `thu_*` đổi cự thú về Cụ Rùa giữa ban ngày; nay kiểm là bị chặn, sang sáng rồi mới đổi (thêm 5 test).
- Một lượt review độc lập phần save và chuyển trạng thái: không lỗi nặng, 1 vừa và 2 nhẹ, đã sửa cả ba (mục 14.1; thêm: kéo chuông buổi sáng nạp trước quái đêm).

### 14.7 Backlog và giới hạn

1. **Ưu tiên cao, trước khi bán bằng tiền thật:** mở rương Ngọc giữa ngày rồi thoát game thì Ngọc được trừ lại từ bản sáng, mở lại ra kết quả khác. B4.1 không làm nặng hơn (chỉ thêm mốc ghi ở ngày trùm, tức là chốt kết quả nhiều hơn).
2. Vòng lời rương gỗ (14.4).
3. Ngày thường vẫn chỉ lưu buổi sáng: thoát giữa ngày mất phần chưa ghi (nhắc ở chuyến săn đầu, và dòng "Lưu khi sang sáng" mỗi lần cất đồ).
4. Vùng 5 vẫn còn kẽ "hạ trùm rồi lều sập thì tính thua" (giữ nguyên cơ chế thất bại vùng 5).
5. Chưa có người chơi thử, chưa đo trên điện thoại.

## 15. B4.2: sửa nhỏ sau review B4.1 (29/12/2026)

Không đổi giá, tỉ lệ rương, số cấp thưởng, sức mạnh trang bị, quái, trùm.

### 15.1 Quy tắc hoàn

Công thức giữ nguyên: `ceil(cấp dư × giá nâng của bậc × 0,5)`. Thêm trần theo **số đã trả**:

| Nguồn | Trả bằng | Trần hoàn |
|---|---|---|
| Rương gỗ mua | 30 Vỏ Sò | 30 cho cả lần mở |
| Rương Ngọc | 30 Ngọc | 360 Vỏ Sò (Ngọc quy theo tỉ giá đổi 10 → 120). Hiện hoàn cao nhất 351 nên chưa chạm trần |
| Đồ đổi mỗi ngày `gear1`, `gear2` | Vỏ Sò | Giá vừa trả |
| Đồ đổi mỗi ngày `gear3` | 10 Ngọc | 120 Vỏ Sò |
| Lái buôn, món trang bị | 60 Vỏ Sò | 60 |
| Lò rèn | Gỗ, đá | Giá gỗ đá rẻ nhất mua được bằng Vỏ Sò (gói lái buôn 35 Vỏ Sò lấy 60 gỗ + 60 đá): 14 ở giá gốc |
| Rương miễn phí, đồ rơi, thú tha, thưởng đêm | Không trả | Không trần, như cũ |

Lò rèn chỉ hoàn cấp dư của món **nhận được**; khi cả bốn món đầy thì vẫn ra vũ khí hoặc Lõi Thú như cũ, không hoàn thêm.

Gói mua bằng tiền thật (`buy_pack`) không đổi.

Trên màn: thẻ đồ đổi mỗi ngày ghi trước "Cấp 10, hoàn N Vỏ Sò", mua xong ghi "Hoàn N Vỏ Sò"; thẻ lái buôn ghi "Đã nhận, hoàn N Vỏ Sò"; lò rèn báo bằng dòng nổi ngoài làng (dòng nổi nằm dưới các màn đang mở, nên cửa hàng và lái buôn phải ghi ngay trên thẻ). Rương vốn đã liệt kê Vỏ Sò trong bảng mở rương, nay là số sau trần.

### 15.2 Vì sao không còn vòng lời

Mọi lần mua bằng Vỏ Sò hoàn không quá số vừa trả, nên Vỏ Sò không tăng sau một giao dịch. Giao dịch trả Ngọc hoàn không quá giá trị đổi của số Ngọc, và không có đường dùng Vỏ Sò mua Ngọc. Gỗ đá chỉ mua được giới hạn theo ngày, và phần hoàn của lò không quá giá mua rẻ nhất của chúng.

### 15.3 Trước và sau (`test_b42.gd`, chạy trên `8e23982` và trên B4.2)

| Kiểm | Trước | Sau |
|---|---|---|
| Rương gỗ, hoàn cao nhất một lần mở, bậc 3 / 4 / 5 / 6 / 7–8 | 36 / 68 / 81 / 108 / 117 | 30 |
| Bậc 8, bốn món đầy, 500 rương, bắt đầu 1.000 Vỏ Sò | 10.258 | không quá 1.000 |
| Đồ đổi mỗi ngày, mua sát cấp 10 | Mất cấp dư, không báo | Hoàn có trần; thẻ ghi "Cấp 10, hoàn N Vỏ Sò" |
| Lò rèn, món cấp 9 | Mất cấp dư | Hoàn, tối đa theo giá vật liệu |
| Lái buôn bậc 8, giá 60 | 1.000 → 1.057 | không quá 1.000 |
| Tổng | 32/59 hỏng | 59/59 |

Mục 14.4 ghi vòng lời bắt đầu từ bậc 5; đó là lúc trung bình có lời. Từng lần mở đã có thể lời từ bậc 3.

### 15.4 Sự kiện khi chuẩn bị thêm

`morning()` có gọi `Tribe.roll_event()` cả khi chuẩn bị, nhưng không đổi được gì: đã có sự kiện trong ngày thì hàm thoát ngay, còn ngày trùm thì `needs_route()` sai nên không bốc sự kiện mới. Không sửa code. Test: ba lần chuẩn bị và ba lần mở lại, sự kiện, quà, cửa hàng, nhiệm vụ giữ nguyên (đạt cả trên `8e23982`).

### 15.5 `tools/sinh.py` ghi nhiều file

Chép sẵn mọi bản mới, ghi sổ bản gốc (`tools/.sinh_dang_ghi`), rồi mới thay. Lỗi giữa chừng thì trả lại cả loạt. Bị tắt ngang (kill, mất điện) thì đĩa có thể nửa cũ nửa mới **cho tới** `python3 tools/sinh.py --khoi-phuc` hoặc lượt `--ghi` kế tiếp; xem thử chỉ báo, không tự ghi. Hai generator ghi được hiện mỗi cái chỉ một file. Test: 26/26 (bản cũ hỏng 5).

### 15.6 Kiểm chứng

- Regression `rules`, `b1`, `b2`, `b4`, `b41`, `b42`, `world`, mọi phần `rua`: **40 phần, 2.004 test, 0 hỏng** (trước B4.2: 1.945). Không đổi kỳ vọng test cũ.
- Không đổi định dạng bản lưu; 16 bản lưu mẫu vẫn nạp (trong `b41`).
- Log: `docs/do_can_bang/b42/`.

### 15.7 Còn lại

- Rương Ngọc mở lại được sau khi thoát giữa ngày (mục 14.7, câu 1): chưa sửa.
- Mua ở cửa hàng gần đủ cấp 10 vẫn là mua lỗ (được hoàn một phần); đổi giá là việc cân bằng.

## 16. B3.1: đo và phân tích 6 vũ khí (29/12/2026)

Chỉ đo và đề xuất, **không đổi gameplay**. Báo cáo: [B3_WEAPON_BALANCE_ANALYSIS.md](B3_WEAPON_BALANCE_ANALYSIS.md), số thô: `do_can_bang/b3/`.

- Đề xuất B3 ở mục 5.3 (Lao 28, Cung 19, Boomerang 20, Ống thổi 17) đo trước B1, 1 seed. Đo thử cho thấy tăng sát thương gốc của Cung, Ống thổi gần như không có tác dụng; Lao 28 chưa đo thử, để sau B3.2.
- Nguyên nhân chính nằm ở cơ chế: độc không nhận buff (Ống thổi), lần nảy được đếm là phát (hồn thú bậc 8), tiến hoá mất hiệu ứng diện của bậc trước.
- B3.2 chờ duyệt.

## 17. B3.2: chỉnh 6 vũ khí (29/12/2026) — PAUSED / DEFERRED

Đã vào code và qua regression (2.141 test, 0 hỏng): D1 cháy/độc theo buff đúng nguồn, D2 đếm phát ném gốc, D3 bậc 7 giữ bán kính bậc 6, D4 Ná và Cung bậc 5 giật lan 2 con, D8 mô tả bàn chế tạo. Phép đo tổng hợp bị dừng theo quyết định của chủ dự án: **chưa có số đêm sau B3.2**, chưa kết luận gì về độ khó. Chi tiết, số đã đo, tác dụng phụ: [B3_WEAPON_BALANCE_IMPLEMENTATION.md](B3_WEAPON_BALANCE_IMPLEMENTATION.md).

**Backlog B5 nhận từ B3.2:** đo tổng hợp sân và đêm; bậc thang mới ở cấp 50→51 (Ná, Cung) và 70→71 (Ống thổi, Lao); tác động của lửa tháp, chòi, cự thú yếu đi; D5, D6, D7, D9; mô tả bậc 5 và 7.

## 18. B4.3.2.0 và `.1`: bản lưu, lỗi, luật nền (29/12/2026)

Chi tiết và kết quả test: [B432_IMPLEMENTATION_REPORT.md](B432_IMPLEMENTATION_REPORT.md), số thô `do_can_bang/b432/`. Dừng sau `.1` chờ review; `.2` chưa được duyệt.

- Số thay đổi có ảnh hưởng cân bằng, đều là **hệ số thử nghiệm**: rương gỗ mua 1 mỗi ngày; gỗ 10 giá 5, đá 10 giá 6; cấp thú chung, giá `cost.mount` 45 → 135; Dê Núi thêm tối đa 10 món mỗi ngày; tắt quảng cáo `chest`, `double` và mọi gói mua.
- Đo đêm có tên: không đạt (đêm Dơi lệch 0, đêm Phá Rào lệch 5,7 điểm). MD-27 **hoãn tới B4.5**, lịch đêm giữ nguyên.
- **B5 cần xem:** thiếu gỗ hơn, dư Vỏ Sò hơn; chưa chạy batch với các số này.
