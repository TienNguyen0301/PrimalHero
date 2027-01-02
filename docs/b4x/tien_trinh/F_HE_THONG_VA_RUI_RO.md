# F. Hệ thống đang có, kinh tế, bản lưu, quá tải, rủi ro (02/01/2027)

Nguồn: đọc mã `/home/tiennh/lam_viec/ph_b4x/bay/game` (nhánh `b4x/tron_bo`, HEAD 8d29095, đang có file sửa dở của người khác nên số dòng có thể lệch). Không chạy game.
Đường dẫn dưới đây tính từ `game/scripts` và `game/data`. Nhãn: **[S]** sự thật đọc từ mã/tài liệu, **[Ư]** ước tính, **[ĐX]** đề xuất.
"Ngày" = ngày thật trên lịch mới (`rua.cal = 2`), giả định hạ trùm đúng hạn: trùm ngày 7, 15, 27, 40, 45; vùng mới bắt đầu ngày 8, 16, 28, 41.

## 0. Năm điều phải biết trước khi thiết kế thêm
1. **[S] Cả chương 1 (ngày 1–7) thanh đáy chỉ có tab Nhân vật, không có hai cột nút.** 7 ngày đều `lite` (story.json) nên `HudGate.tab` chỉ cho `hero` (b4x/hud_gate.gd:9,15); cột nút ẩn khi `young()` (turtle/turtle_hud.gd:207). Hệ quả: Cửa hàng, Cự thú, Nhiệm vụ, Sự kiện 7 đêm, Quà ngày **lộ ra cùng lúc ở ngày 8**; quà ngày của 7 ngày trước mất, còn sự kiện 7 đêm đã đầy nên nhận một loạt kèm rương pha lê.
2. **[S] Hệ "mục tiêu trong ngày" đã làm xong nhưng tắt hết:** `poi.json on = {trail, vein, alpha, chest: false}` (cả repo chính cũng vậy). Gồm dấu chân bắt 14 thú, mạch lớn, rương cuối đường, đầu đàn lớn (turtle/hunt_poi.gd, 299 dòng; progress.gd:`route_pay`, `tame`; tribe.gd:530 `econ`). Đây là nền sẵn cho "săn tinh anh" và "tuyến rẽ nhánh". Bật lại là **đổi kinh tế và combat** (đầu đàn có `hp 2.0`), cần chủ dự án duyệt.
3. **[S] Điểm kỹ năng thừa:** +1 mỗi đêm giữ được (turtle_world.gd:957), chỗ tiêu tối đa 6 kỹ năng × 4 lần = 24. `bone` trong ví không có chỗ tiêu ở chế độ rùa.
4. **[S] Khoảng ngày 29–40 gần như không có hệ mới** (mục 2), trong khi ngày 8 dồn 9–10 thứ.
5. **[S] Cổng bot 12/12 vẫn CHƯA ĐẠT** (B45_BAO_CAO_CUOI). Mọi phần thưởng cộng sức mạnh hay vật liệu đều không kiểm chứng được. Phần thưởng hoạt động phụ nên là không cộng sức.

## 1. Danh mục hệ thống
Mức khai thác [Ư, theo tần suất luật cho phép]: **T** tốt, **I** ít, **K** gần như không thấy.

| Hệ thống | Mở (ngày) và điều kiện | Tần suất | Mức | Chỗ trong mã |
|---|---|---|---|---|
| Săn ngày, đem đồ về, mất 30% khi trễ | 1 | mỗi ngày | T | tribe.gd `day_def`, `lose` |
| Đêm giữ lều, đêm trùm, chuẩn bị đánh lại | 1 / 7 | mỗi đêm | T | tribe.gd `night_def`, `set_prep` |
| Chuyện từng ngày (bước việc: cứu, gom, dụ, hộ tống, chạy, phá ổ, canh...) | 1–45 | mỗi ngày | T | story*.json, b4x/story.gd |
| Công trình (14): Chòi 1, Bàn 2, Rào 3 | theo chuyện | vài lần/vùng | T | b4x/story.gd:82, buildings.json |
| Kho | **8** (chương 1 không bày; sức mang 30) | | I ở ch.1 | story.json `build` |
| Lều dân, Chuồng / Lán gỗ, Mỏ đá | 8 / 8 | | T | buildings.json `open` |
| Bếp lửa, Đài pha lê / Lò rèn, Lò gạch / Tháp đồng / Tượng Tim | 16 / 28 / ~35 / 41 | | T; Tượng Tim I (5 ngày) | buildings.json |
| Vũ khí 6 loại: Ná, Lao / Cung / Boomerang / Ống thổi / Nỏ | 1, 2 / 7–8 / ~11 / 16 / 28 | | T | weapons.json `fam_rule.unlock`, progress.gd `unlock_weapons` |
| Tiến hoá 8 bậc, cổng theo trùm và người cứu (7 cổng) | 8, ~11, 16, ~21, 28, ~35, 41 | mỗi 5–7 ngày | T | progress.gd `tier_open`, `evolve` |
| Kỹ năng chủ động theo vũ khí + điểm kỹ năng | theo vũ khí | +1 điểm/đêm | I (điểm thừa) | progress.gd:359 |
| Thẻ nét (8 thẻ, mang 3) | 1, mỗi lần lên cấp chẵn | hết thẻ quanh cấp 16 [Ư] | T đầu, K sau | b4x/trait_screen.gd:9, traits.gd:4 |
| Nâng cấp khi lên cấp (10 loại) | 1 | cấp lẻ | T | progression.json |
| Trang bị 4 ô × 8 bậc | 1 | rơi 2% + rương, cửa hàng | T | gear.json, progress.gd `loot_gear` |
| Đồ cự thú (8 món, 4 ô, 5 cấp) | tab hiện **8**; máy bắn đá, vòng gai, mai gai dồn ngày 8; mũ sừng 8; khiên 9; giày 16; nỏ 22; vương miện 28 | vài lần | I | tgear.json, progress.gd `tg_open` |
| Cự thú 6 con, mỗi trùm mở một, xếp lại làng miễn phí sáng đầu | 8, 16, 28, 41 | 1 lần/vùng | I (xếp nhà K) | beasts.json, beast.gd, lay_screen.gd |
| Thú cưỡi 21 con + 15 kiểu lợi thế riêng, cấp chung | 8 (cần Chuồng) | mỗi ngày (cưỡi) | I: tự cưỡi con nhanh nhất, ít lý do đổi | mounts.json, mount_perk.gd |
| Dân làng 4 người, đặt vào công trình đúng nghề | Bụp 4; đặt được khi làng có nhà | 1 lần | I/K | tribe.gd `assign`, villager_screen.gd |
| Dân đi khai thác | 8 (lều + lán/mỏ) | tự động | T | tribe.gd `crew` |
| Đổi người đi săn (hợp vũ khí +15%) | 13 | hỏi 1 lần | K | tribe.gd `hunter`, hunter_screen.gd |
| Chọn đường an toàn/nguy hiểm | 3 theo unlocks nhưng **chương 1 tắt**; vùng 2–4 ngày giữa; ngày 41–42; sau 45 | nhiều ngày | T từ 9 | tribe.gd:82, route_screen.gd |
| Sự kiện bất ngờ (lái buôn, bão tro, trăng đỏ, làng hoang) | `bal >= 18` → **~20**, chỉ ngày có chọn đường, cách 3–5 ngày | ~5 lần cả chiến dịch [Ư] | I | tribe.gd:170, trader_screen.gd |
| Quái con / Gùm ở lại hay đuổi; kết "muôn loài" | ~14 / 28 | 1 lần mỗi cái | I | tribe.gd:262, nest_screen.gd |
| Đồng minh canh đêm | 28 (chương trước chỉ bạn do chuyện) | mỗi đêm | T | tribe.gd:263, ally.gd |
| Nguy hiểm vùng nóng (than, nham) | 16 | | T | hazard.gd |
| Lợn đầu đàn chen giữa ngày | 2 | mỗi ngày | I (không ai coi là mục tiêu) | turtle_world.gd:1113 |
| Nhiệm vụ ngày (3 việc + thưởng đủ, tự cộng khi sang ngày) | chạy ngầm từ 1, thấy từ **8** | mỗi ngày | I (tự cộng, không cần mở) | tasks.gd |
| Sự kiện Bảy đêm giữ làng | đếm từ 1, thấy từ 8 | vòng 7 đêm | I | tasks.gd `night_take` |
| Quà ngày (chu kỳ 4) | 8 | mỗi ngày game | T | progress.gd:747 |
| Cửa hàng: 5 món/ngày, 2 rương, đổi Ngọc | 8 | mỗi ngày | I (Rương, đổi Ngọc K với bot) | progress.gd:708,771; shop_screen.gd |
| Trang trí: 3 skin, mai/yên/lều | 8, bằng Ngọc | | K | shop.json `looks` |
| Skin theo thành tích (rừng, lửa, băng, vua) | 8, 12... | tự báo | I | skins.json, progress.gd `new_skins` |
| Gói nạp, Ưu đãi | `sell=false`, đang ẩn/mua thử | | K | offer_screen.gd |
| Quảng cáo: sửa hết, đỡ mất đồ, chờ đêm (rương, x2 đã tắt) | khi thua/chờ | | I | shop.json `ads` |
| Lò rèn đổi gỗ đá lấy đồ | Bàn đạt trần / Lò rèn 28 | | I | progress.gd:355 |
| Bản đồ hành trình 45 ngày, nhật ký ngày | 8 (tab) | xem lại | I | journey_screen.gd, b4x/journey_map_screen.gd |
| Gợi ý sáng (bàn hỏng, Kho chật) | từ 4 | tối đa 2 lần | T | tribe.gd `goi` |
| Hồ sơ, ảnh đại diện, lực chiến, cài đặt | 8 / 1 | | I | profile_screen.gd |
| Sau ngày 45: vùng tự do xoay 7 cảnh, đêm tăng dần | 46+ | mỗi ngày | I (lặp) | tribe.gd `_free` |
| Màn "hết bản thử" sau đêm 7 (`stop: 7`) | 7, bấm xem tiếp mới đi | 1 | | b4x.json, turtle_main.gd:56 |
| Chế độ cũ (chuỗi nhiệm vụ q_*, làng cũ, thú pet) | không có trong chế độ rùa | | K | quests.json, areas.json |

## 2. Bản đồ dồn mở khoá
| Ngày | Thứ mới người chơi thấy | Số hệ | Nhận xét |
|---|---|---|---|
| 1 | săn, đêm, Chòi, Ná | 3 | gọn |
| 2 | Bàn, Lao, thẻ nét, tab Nhân vật | 3 | ổn |
| 3 | Rào | 1 | ổn |
| 4 | Bụp, đặt dân | 1 | |
| 5–6 | chỉ chuyện | 0 | |
| 7 | trùm 1, cung | 2 | |
| **8** | Cự thú mới, Cửa hàng, tab Cự thú (3–4 đồ), tab Bản đồ, Làng, Nhiệm vụ, Sự kiện, Quà ngày, Lều, Chuồng, Lán, Mỏ, Kho, thú cưỡi, tiến hoá | **~12** | dồn cục nặng |
| 9–10 | chọn đường, khiên mai | 1–2 | |
| 11 | cứu Mèo, Boomerang, bậc 3 | 2 | |
| 13 | đổi người đi săn | 1 | |
| 14–15 | ổ quái, trùm 2 | 2 | |
| 16 | Bếp, Đài, Ống thổi, Tê Giác, cự thú mới, giày, nguy hiểm, bậc 4 | ~7 | dồn cục |
| 17–19 | không | 0 | trống |
| 20–22 | sự kiện bất ngờ, cứu Vèo, nỏ lớn, bậc 5 | 3 | |
| 23–26 | không | 0 | **trống 4 ngày** |
| 27–28 | trùm 3, Gùm, Lò rèn, Lò gạch, Nỏ, đồng minh, vương miện, cự thú mới | ~7 | dồn cục |
| 29–34 | không (chỉ bản đồ, chuyện mới) | 0 | **trống 6 ngày** |
| 35 | cứu Gầm, Tháp đồng, bậc 7 | 2 | |
| 36–40 | không | 0 | **trống 5 ngày** |
| 41 | cự thú mới, Tượng Tim, bậc 8, thú mới | 4 | |
| 42–45 | ba đêm vây, kết | 0 | cao trào, không thêm gì |

[ĐX] Chỗ đặt nội dung mới: ngày 9–10 (sau khi tản bớt ngày 8), 17–19, 23–26, 29–34, 36–39. Không đặt vào 8, 16, 28, 41–45. Nên tản ngày 8: sáng 8 cự thú + Lều/Chuồng; sáng 9 Cửa hàng + Quà; sáng 10 Nhiệm vụ + Sự kiện (đây là đổi `HudGate`, ngoài phạm vi ngày 1–7).

## 3. Kinh tế
### 3.1 Nguồn và chỗ tiêu
Thu Vỏ Sò/ngày [S, bot B4, GAME_PROGRESSION 13.3]: vùng 1 **69–107**, vùng 2 **163–197**, vùng 3 **281–326**, vùng 4 **353–556**, vùng 5 **358–470**.

| Loại | Nguồn | Chỗ tiêu | Tình trạng |
|---|---|---|---|
| Vỏ Sò | quái, rương +20, giữ đêm `15+3×ngày` (trần 45 chỉ khi `econ` bật, nay tắt; progress.gd:795), nhiệm vụ 8×3, quà, sự kiện, 7 đêm, đổi Ngọc | nâng vũ khí/trang bị/đồ cự thú/thú, tiến hoá, cửa hàng, rương gỗ (1/ngày), lái buôn | thiếu vùng 1–2, **dư từ vùng 4** (1.328–1.825 ở ngày 45) |
| Gỗ | mỏ, dân gom, quà vùng, 7 đêm, quái con | công trình, sửa, tiến hoá trang bị, đồ cự thú | **thiếu suốt chiến dịch** |
| Đá | như gỗ | như gỗ, đồ cự thú nhiều đá | thiếu đầu, **dư lớn cuối** với người chơi thường |
| Ngọc | mốc ngày (~140), trùm (100), nhiệm vụ đủ (tới 90), quà, 7 đêm, sự kiện; tổng ~400/45 ngày [Ư] | trang trí (~680), rương pha lê 30, gear3 10, đổi Vỏ 10→120 | đổi được ra sức mạnh |
| Lõi Thú | cổng bậc (đủ 1 vũ khí), Bàn lên cấp, trùm, rương/đầu đàn, lò rèn 1/3 | tiến hoá vũ khí (38/món, 228 cả 6) | **nút cổ chai sức mạnh** |
| Điểm kỹ năng | đêm, lái buôn, cửa hàng | kỹ năng (tối đa 24) | thừa |
| `bone` | bảng rơi chế độ cũ | không có | chết |

Endgame [S]: thu ~172 gỗ, ~123 đá/ngày; sửa cả làng tốn 1,6–3,3 ngày thu (ENDGAME_VONG_XOAY). Thiếu vật liệu kéo theo chuỗi thua.

### 3.2 Loại thưởng cho hoạt động phụ
- **An toàn:** skin, mai/yên/lều, màu vệt vũ khí, ảnh đại diện, danh hiệu, trang nhật ký, kỷ lục, tượng/đồ bày trong làng không có chỉ số. Dùng `s.own` sẵn có.
- **Có trần thì được:** Vỏ Sò, Ngọc lần đầu.
- **Phá kinh tế, cấm:** gỗ, đá (xoá nút thiếu chính), Lõi Thú, cấp trang bị, XP, nâng cấp, giảm giá, chỉ số cộng thẳng, mọi thứ lặp vô hạn.

### 3.3 Trần đề nghị [ĐX]
| Vùng | Vỏ Sò/ngày game từ mọi hoạt động phụ (~15% thu ngày) | Ngọc lần đầu, cả vùng |
|---|---|---|
| 2 | 25 | 5 |
| 3 | 45 | 5 |
| 4 | 60 | 5 |
| 5 và sau | 60 | 5 |

- Ngọc tối đa 20 cả chiến dịch (~5% nguồn), không Ngọc từ chơi lại. Gỗ, đá, XP, Lõi: **0**.
- Chơi lại: thưởng 0 tiền, chỉ kỷ lục và đồ trang trí.
- Ngoại lệ duy nhất có thể xin duyệt: 1 Lõi **một lần** cho mỗi di tích lớn, tối đa 4 cả chiến dịch.
- Trong hoạt động phụ phải **tắt**: bảng rơi quái (Vỏ, đồ 2%, tim, XP), `Tasks.add`, `rua.nights`, điểm kỹ năng, `gifts()`, đầu đàn chen ngang, đếm dấu chân. Nếu không tắt thì trần vô nghĩa.

## 4. Bản lưu
### 4.1 Luật ghi hiện tại [S]
- `Progress.save()` giữa ngày chỉ ghi lại **mốc sáng** (`_snap`/`_wait`, progress.gd:47); chỉ `commit()` (dòng 57) chụp trạng thái mới. commit ở: sáng ngày mới, thắng/thua trùm, đổi cự thú hoặc chỗ nhà.
- Ghi thêm giữa ngày là mở lại được bản đồ săn mới (GAME_PROGRESSION 14: +25 gỗ mỗi vòng).
- `claim_once` gọi `save()` nên **không** chốt `claimed` xuống đĩa ngay ở chế độ rùa. `settle` (dòng 505) vá riêng giao dịch Ngọc vào mốc sáng.
- `validate` giữ khoá lạ trong `rua`, nên bản game cũ mở rồi ghi không xoá khoá mới. Khoá ví lạ thì **bị xoá** (chỉ 6 loại).

### 4.2 Đặt khoá [ĐX]
`rua.side = {"v":1, "seen":{id: ngày báo}, "claim":{"id:bậc": true}, "best":{id: số}, "day":{"d":ngày,"vo":đã nhận}, "mastery":{loại: đếm}}`
- Thêm `"side": {}` vào `OPT` (save_store.gd:234); sửa kiểu từng khoá con trong `_opt_keys`. **Không** thêm vào `MUST`, `LATE`, `_whole` (kẻo bản lành bị coi là hỏng). `schema_version` giữ 3.
- Đồ trang trí vào `s.own`. Không thêm loại tiền.
- Thiếu khoá = rỗng = chưa làm gì. Chỉ tạo khi người chơi dùng lần đầu.

### 4.3 Ghi và chống lợi dụng
- Hoạt động, cờ nhận và phần thưởng nằm cùng trong `s`, cùng xuống đĩa ở commit sáng kế. Thoát giữa ngày: mất cả hai, không nhân đôi được. Không thêm điểm ghi.
- Ngẫu nhiên gieo từ `(ngày, id)` như `deals()`, để tắt mở không quay lại được kết quả.
- Lượt chơi lại không tốn gì và không cho gì thì không cần chống.
- Bật/tắt: `data/side.json on{}` và luôn hỏi `B4x.on("side")` trước. Tắt: ẩn lối vào, **giữ nguyên khoá**. Bật lại: cờ `claim` còn nên không trao lại.

### 4.4 Bản lưu đang dở
- **Không có `rua.cal = 2`:** không đọc, không ghi `rua.side`, không hiện nút; y bản 1.5. Cần test so bản lưu trước/sau một ngày.
- **Lịch mới giữa chừng:** điều kiện mở tính từ cờ đã có (`won*`, người đã cứu, cấp nhà). Không trao bù, bộ đếm bắt đầu từ 0, không tính ngược hạ quái cũ. Nhiều thứ đủ điều kiện thì báo **mỗi sáng một thẻ**.
- Đang chuẩn bị đánh trùm (`prepping()`), ba đêm vây (`siege()`): khoá lối vào hoạt động phụ.
- Hoạt động phụ thua: không gọi `wreck()`, `lose()`, không đổi `prep`.

## 5. Quá tải
### 5.1 Hiện tại [S đếm từ mã; số dấu đỏ là tối đa]
| | Ngày 8 | Ngày 15 | Ngày 27 | Ngày 40 |
|---|---|---|---|---|
| Tab đáy | 5 | 5 | 5 | 5 |
| Nút cột (Nhiệm vụ, Sự kiện, Quà) | 3 | 3 | 3 | 3 |
| Nút chiến đấu (kỹ năng + ô vũ khí) | 4 | 4 | 4 | 4 |
| Loại tiền/vật liệu | 5 | 5 | 5 | 5 |
| Nơi có dấu đỏ | 6 (nhân vật, cự thú, cửa hàng, nhiệm vụ, sự kiện, quà) | 6 | 6 | 6 |
| Ô công trình | 7 | 8 | 10 | 13 |

Đã có khoảng 25 màn nạp sẵn (services/late.gd:5).

### 5.2 Nếu thêm cả 8 nhóm, mỗi nhóm một nút và một dấu đỏ [Ư]
Cột nút 11, dấu đỏ tới 14, thêm 1–3 loại tiền. Mỗi nút cột cao 138 px: 8 nút mới dài ~1.100 px, che nửa màn.

### 5.3 Ngưỡng [ĐX]
- **Một** lối vào chung cho mọi hoạt động phụ, đặt trong tab Bản đồ (mốc trên đường đi). Không thêm nút cột, không thêm tab.
- **0** loại tiền mới. Tối đa **+1** dấu đỏ. Tổng dấu đỏ cùng lúc ≤3 (gộp Nhiệm vụ/Sự kiện/Quà thành một).
- Tối đa 1 hệ mới mỗi 3 ngày, 1 thẻ mở khoá mỗi sáng. Lần đầu học bằng chơi.
- Tối đa 3 nhóm trong đợt thử, 2 màn mới.
- Không bao giờ bắt buộc; không chặn chuyện, đêm, trùm.

## 6. Tám nhóm
Tái dùng: 5 = gần như không cần asset/mã mới.

| Nhóm | Kinh tế | Bản lưu | Hiệu năng | Tái dùng | Điều kiện bắt buộc |
|---|---|---|---|---|---|
| Di tích/dungeon ngắn | Cao nếu giữ bảng rơi | `claim`, `best` | Vừa–cao: cảnh mới, thêm nạp và bộ nhớ | 4 (ZoneBuilder, env đá/hang, bước `smash/reach/nests`) | tắt mọi rơi; không tốn ngày, không mang bao; không tăng số quái đồng thời hơn ngày săn; đo trên máy yếu |
| Săn tinh anh/huyền thoại | Cao nếu cho Lõi (goal A: 2 Lõi) | ít | Thấp | **5** (hunt_poi alpha/trail, 14 thú theo dấu) | chủ duyệt bật `poi` hoặc viết lối riêng không Lõi; `hp 2.0` có sẵn phải được duyệt vì "không tăng máu quái"; bật `trail` là đổi cách nhận thú của bản lưu lịch mới |
| Tinh thông/biến thể vũ khí | Không, nếu chỉ hình; có chỉ số thì phá cân bằng | `mastery` | Thấp; thêm vệt/shader thì đo | 4 (13 model vũ khí cũ trong weapons.json `rua`) | chỉ mở hình, vệt, danh hiệu; đếm từ 0; VFX theo skill dự án |
| Thử thách bộ lạc chơi lại | Không nếu thưởng kỷ lục | `best` | Bằng một đêm | **5** (nights.json, phong_thu, cảnh sẵn) | chạy trên bản tạm: không `wreck`, không `nights++`, không điểm kỹ năng, không nhiệm vụ; có test "vào ra bản lưu y nguyên" |
| Liên kết thú | Không nếu chỉ hình/động tác | đếm theo thú | Thấp | 4 (21 thú, perk, sit_pose) | không đổi `mount_lv`, `perk`, tốc độ; thưởng yên/động tác |
| Di vật, build | Cao nếu cộng số | `own` kiểu thẻ nét | Vừa nếu thêm phản ứng | 3 (khung traits) | trùng thẻ nét: nên **mở rộng thẻ nét**, đổi cách đánh, mang tối đa 3; cần đo bot nên **không làm đợt đầu** |
| Tuyến rẽ nhánh | Không nếu hai nhánh bằng đồ | cờ chuyện | Thấp | 4 (route, bước `fork`, bố cục A/B/C, `open5`) | tổng quái, gỗ đá bằng nhau (`_same_foes`); không giấu chuyện chính |
| Sự kiện bất ngờ | Vừa (trăng đỏ ×2 Vỏ, quái ×1,4) | đã có `event`, `ev_bag` | Thấp | **5** | mở sớm từ ~20 xuống ~9 là đổi độ khó và thu nhập ngày 9–19: phải đo; thêm sự kiện chỉ-hình, đồ trang trí thì không cần |

### Xếp theo rủi ro [ĐX]
1. Nên thử trước: **thử thách bộ lạc chơi lại** (lấp 29–40, không đụng kinh tế), **sự kiện bất ngờ không đổi số** (lấp 17–19, 23–26), **săn huyền thoại thưởng ngoại hình** (dùng hunt_poi, không Lõi, không tăng máu).
2. Sau: tinh thông hình, liên kết thú, rẽ nhánh.
3. Hoãn: di vật có chỉ số, dungeon có đồ rơi.

### Việc rẻ hơn hệ mới (tận dụng cái đang ẩn) [ĐX, cần duyệt]
Tản mở khoá ngày 8; cho người đi săn đổi được lộ ra hơn; dùng điểm kỹ năng thừa đổi đồ trang trí; cho xem lại nhật ký và đánh lại trùm không thưởng từ tab Bản đồ.

## 7. Chưa kiểm
Không chạy game: số ngày thật lệch nếu thua trùm; tổng Ngọc, số sự kiện, mốc hết thẻ nét là ước tính; chưa đo FPS/bộ nhớ; chưa xác minh sau khi người đang sửa `tribe.gd`, `turtle_world.gd` chốt.
