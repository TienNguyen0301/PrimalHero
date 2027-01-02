# B4X-03 — Khám phá và bản đồ (Agent 3, 31/12/2026)

Đường dẫn mã tính từ `~/lam_viec/ph_b432/goi_sach/game/`.

## 0. Kết luận trước

1. 45 ngày về cơ bản là **một ô đất vuông phẳng khoảng 60×60 m**. Đường chỉ là màu tô, không chắn gì. Khác nhau ở màu, quái, chỗ đặt mỏ.
2. Camera chỉ thấy **khoảng 19 m phía trên hero**, rộng 11–17 m. "Mốc cao nhìn từ xa" **không làm được** ở góc 59°: vật cách hơn 19 m nằm ngoài khung dù cao bao nhiêu.
3. Turtle đi ở mép đông, nên hành trình săn chủ yếu chạy **ngang** (đông sang tây) trên **màn dọc**, tức theo chiều hẹp nhất.
4. Đề xuất: 6 khuôn có hình học khác thật (tường, nước, cổng), dựng trên hệ phẳng sẵn có. **Không** làm chênh cao thật.
5. Slice: **vùng 2 Hang Pha Lê**, ngày 6–12 mới, ngày 13 giữ trùm cũ.

## 1. Hiện trạng bằng số

| Câu hỏi | Trả lời | Bằng chứng |
|---|---|---|
| Kích thước | Tường ở x = −31…47, z = ±31; phần săn khoảng 60×60 m, dải x > 27 là làn cự thú (x = 36) | FACT `scripts/turtle/turtle_zones.gd` `_walls()`, `turtle.json` `lane_x`; `turtle_world.gd` `inside()` |
| Hình đường khác nhau | **4 bộ đường**: A, B, C, F. Ngày 1, 2, 3, 5 cũ trùng khít A; ngày 4 và lối dữ trùng B. Về cấu trúc chỉ có **3**: nhiều làn (A, B), vòng cung (C), toả từ giữa (F) | FACT (so JSON) `layouts.json` `frames`, `turtle.json` `days`, `danger` |
| Hình học thực chơi | **1**: bãi trống. Vật chắn chỉ là trụ quanh cây, đá, bụi và 2 "rặng" mỏ chặt được | FACT `hunt_map.gd`, `turtle_zones.gd` `_strew`, `_more` |
| Phân bố 45 ngày (lối an toàn) | C 13, F 12, B 10, A 8, cũ 2; **8 cặp ngày liền cùng khung** | FACT đếm `layouts.json` `days` |
| Tổng chiều dài đường | A 188 m, B 234 m, C 151 m, F 159 m | FACT tính từ `frames` |
| Chênh cao / nước / hang | Không có chênh cao. "Suối" là dải vẽ, lội qua. "Hang" là đổi đèn, màu, model viền. Dung nham là viền và vòng sát thương | FACT `turtle_zones.gd` `_river`, `_cave`, `_fire`; `hazard.gd` |
| Vùng khác gì ngoài màu | Quái; model viền (vách đá / pha lê / bazan); đèn hang (vùng 2); đá rơi, nứt lửa (vùng 3–4). 18 theme trên cùng một nền | FACT `turtle.json` `themes`, `cave`, `lands` |
| Đi được bao nhiêu một ngày | Hết mỏ và bầy cần 157–217 giây đi bộ, ngày có 100–125 giây: khoảng **45–80%** | ƯỚC TÍNH từ FACT `b43/GAMEPLAY_DEPTH_BPLUS.md` mục 4 |
| Landmark | Không có. Chỉ lồng, rương, Đá Tim, vòm pha lê cửa hang (cỡ 1–2 lần hero) và chính cự thú | FACT `_build_hunt`, `_cave` |
| Camera | pitch 59°, cách 18,6 m (20,2 lúc hoàng hôn), FOV ngang 34° | FACT `turtle_world.gd` `_tilt`, `_far`; `world.gd` `_ready` |
| Vùng nhìn (9:16) | Cao 16,5 m so với đất; thấy ~19 m phía trên, ~8 m phía dưới (bị HUD che phần lớn); rộng 11,4 m ngang hero, 17,5 m ở mép trên; khoảng 10% bản đồ | ƯỚC TÍNH (tính hình học) |
| Quái tìm đường | **Không.** Đuổi thẳng khi thấy (`clear_line`); chỉ mũi tên dẫn đường dùng AStar ô 0,5 m | FACT `enemy.gd:111,177`, `guide.gd` |
| Node | Đỉnh không kể quái: vùng 1 466–472, vùng 2 643–649, vùng 3–5 708–728. Đã vượt 700 ở vùng 3–5 | FACT mốc `tests/test_b43_map.gd:7` (đo trên 1d8cb6c, trước tối ưu); B4324 ghi đỉnh sau đó 585 |

Ảnh `day/11`, `day/14–16`: cả màn là một màu đất, không có vật định hướng ngoài mũi tên. Các thư mục `vung2`, `hang`, `v3`–`v5` chưa có ảnh lúc viết (`vung` rỗng), nên đánh giá vùng 2–5 dựa trên mã.

### Kiểm kê model (`assets/models/env`, `creatures`)

| Dùng cho | Có sẵn (tiền tố `env_`) |
|---|---|
| Vách, chắn | rock_wall, lava_wall, basalt_spire, boulder_moss, fence, hollow_log, burnt_trunk |
| Cổng, khoá | boss_gate, gate_keystone, crystal_arch, cage, crystal_rock |
| Mốc, di tích | monolith, quartz, crystal_tree, obsidian, ley_pillar, heart_stone, welcome_sign, bell, chief_tent (lều đổ) |
| Lối đi, cầu tạm | stepping_stone, dirt_curve_tile, dirt_edge_tile (hai tile chưa dùng) |
| Chưa được dùng | steam_vent (không thấy tham chiếu trong scripts, data) |
| Cư dân | 7 quái thường, 1 tê giác tinh nhuệ, 4 trùm, 21 thú, 3 NPC, 5 hero |
| **Thiếu** | xương cự thú khổng lồ, ván cầu, tổ/trứng lớn, mặt nước sâu và mặt dung nham (shader), vách liền thân |

## 2. Nguyên lý, có nguồn

| Nguyên lý | Nguồn | Áp vào đây |
|---|---|---|
| Ba cỡ địa hình: lớn làm mốc, vừa che rồi lộ dần, nhỏ giữ nhịp; hình chóp cho lựa chọn leo qua hay vòng | NGUỒN (đã đọc trang, bản tóm lại thứ cấp của bài CEDEC 2017) https://gist.github.com/idbrii/e39fe96279aa1670319bfa521d907399 | Thiếu leo, nhưng "che rồi lộ" và "phá hay vòng" làm được |
| Mốc dễ nhận để định hướng; vật thưởng đặt trong tầm mắt kéo người chơi; bố cục mặt đất, ánh sáng, tương phản dẫn đường không cần chữ | NGUỒN (đã đọc) https://book.leveldesignbook.com/process/blockout/wayfinding.md | Vệt sáng, xương sống, dải pha lê trên đất thay mốc cao |
| Xen cao và thấp; căng kéo dài thì chai; nhà/làng là chỗ nghỉ sẵn; dạy, thử, biến tấu | NGUỒN (đã đọc) https://book.leveldesignbook.com/process/preproduction/pacing | Mỗi khuôn: 2 cụm giao tranh, 1 khoảng yên, 1 đỉnh |
| Ghép lai: khung và chỗ đặc biệt làm tay, máy chỉ chọn phòng khớp lối vào ra và rải quái | NGUỒN (đã đọc) https://deepnight.net/tutorial/the-level-design-of-dead-cells-a-hybrid-approach/ | `HuntMap` đã đi nửa đường; thêm "mảnh phòng" sau, chưa cần cho slice |
| Sinh theo **vòng** (đường A khoá, đường B lấy chìa rồi quay lại) thay cho cây nhánh cụt | NGUỒN (đã đọc) https://gamedeveloper.com/design/unexplored-s-secret-cyclic-dungeon-generation- | Khuôn K; tránh đi lại đường cũ |
| Năm thành phần hình ảnh đô thị (đường, biên, khu, nút, mốc) dùng được cho màn chơi | NGUỒN (chỉ thấy đoạn trích tìm kiếm) https://gamedeveloper.com/design/realism-and-legibility-in-open-world-level-design | Mỗi khuôn phải có biên và nút, nay chưa có |

## 3. Khuôn địa hình

### Luật chung (bắt buộc, do mã hiện tại)

- **Mặt đất phẳng.** Nước, vực, dung nham = dải vẽ thấp màu + khối chặn. Chênh cao thật (y khác 0) đụng đạn, telegraph, AStar, camera: XL, **bỏ**.
- **Khối chặn nước/vực dùng lớp va chạm mới** (chặn hero và quái, không chặn đạn). Nay mọi tường ở lớp 1 nên chặn cả tia ném (`zone_builder.gd:34`, `world.gd:59`).
- **Tường phía nam lối đi cao tối đa ~1,2 m**, vì camera nhìn từ nam; `mass()` không mờ được.
- **Vật cản lồi, lối rộng ≥4 m, không góc chữ U**, vì quái không tìm đường.
- Lối chính chạy **bắc–nam** trên màn, gấp khúc; cửa vào ở góc đông nam (phía đuôi rùa). Ngày thám hiểm thì rùa đỗ mép nam.
- Mốc: không dựa vào chiều cao. Dùng (a) **vệt dẫn trên đất** dài tới mốc, (b) mốc **to theo bề ngang** (8–12 m), (c) đầu ngày máy quay **lướt 1,5 giây** tới đích rồi về (tận dụng `_over` đang lướt cự thú trên lưng; không quay chậm).
- Tường là khối liền, hình khác hẳn mỏ khai thác được (xem mục 8).

Ký hiệu: `R` cửa về rùa, `=` đường chính, `-` đường phụ, `#` vách, `~` nước/dung nham, `?` bí mật, `!` nguy hiểm, `L` mốc.

### K — Vòng khoá (hang pha lê, di tích)
```
# # # # # # # # #
#  L(cửa pha lê) #
#  =====#####--- #
#  =    #?  #  - #
#  =    ### #  - #
#  =  !     # [C]#   C = cụm pha lê, đập vỡ thì cửa L mở
#  ==========  - #
#########  R ----#
```
Chính: tới cửa L, thấy khoá. Phụ: vòng đông đập cụm pha lê, quay lại bằng đường tắt. Bí mật: ngách giữa, vách nứt. Nguy hiểm: thạch nhũ rơi (`Hazard` đổi hình). **Đổi cách chơi:** phải chọn thứ tự, đích thấy trước nhưng chưa tới được. Cần: cổng mở (gỡ khối + `guide.open`, đã có `_unblock`): M.

### R — Hẻm rượt
```
# L(miệng hẻm sáng) #
##  ===        #####
####  =   ?hốc  ####
###   = !!!      ###
###  ====  #     ###
##  !!!  =      ####
###      =====  ####
#########     R ####
```
Một chiều đi lên, hiểm hoạ lan từ dưới (đàn dơi, đá lở, lửa). Phụ: hốc hai bên để trú và lấy đồ. Cuối hẻm có ngách tắt về rùa. **Đổi cách chơi:** không đứng gom; chọn "dừng 3 giây mở hốc hay chạy". Dùng `Hazard` + `telegraph`: M.

### D — Đầm cầu
```
~~~~~~ L(đảo cây sáng) ~~~~
~~~~~~~~~  [ ]  ~~~~~~~~~~~
~~ [?]~~~~~ = ~~~~ [mỏ] ~~~
~~~ ¦ ~~~ [ ! ] --- - ~~~~~
~~~~¦~~~~~~ = ~~~~~~~~~~~~~   ¦ = cầu gãy, cần thú Lội
~~~~ [ ] ====== [ ] ~~~~~~~
~~~~~~~~~~~~~~ = ~~~~~~~~~~
~~~~~~~~~~~~~~ R ~~~~~~~~~~
```
Chính: đảo nối đảo qua cầu 4 m. Phụ: cầu mục **sập sau khi đi qua một lần**, phải về đường khác. Nguy hiểm: quái bay đánh từ trên nước. **Đổi cách chơi:** vũ khí tầm xa đánh qua nước, quái đi bộ phải dồn qua cầu, hero giữ đầu cầu. Cần lớp va chạm mới, shader nước (biến thể `rua_river`, thêm vào `warm.gd`): M.

### T — Tổ (đấu trường vòng)
```
      # # # # #
   #     ---     #
  #   - [trứng] -  #
 #  -    #L#      - #
 #  = !   #    !  - #
  #  ==  [lồng]  --#
   #    =====     #
      ##  R  ##
```
Tổ khổng lồ giữa là mốc và vật che. Đập 3 trứng theo vòng; mỗi trứng gọi một đợt; lồng NPC mở khi hết. **Đổi cách chơi:** tự quyết khi nào đánh thức đợt kế; chạy vòng kéo quái quanh tâm. Dùng `spawn`, `brood`, `env_cage`: M.

### X — Xác cự thú
```
        L  (SỌ 8 m, mắt còn sáng)
      \  =  /      mỗi \ / là một xương sườn
    ?  \ = /  -
   - - -\=/- - -   khe sườn: chui ra bãi phụ
      \  =  /
    !  \ = /  ?
   - - -\=/- - -
         R
```
Xương sống là đường chính và cũng là **vệt dẫn tới sọ**. Khe sườn là nhánh phụ có mỏ, quái ngủ; một sườn nứt phá được. Trong sọ: di vật, đoạn kể chuyện bằng cảnh. **Đổi cách chơi:** đánh trong hành lang (đòn xuyên, nổ có giá trị). Cần asset xương: M (+art).

### V — Đảo dung nham (vùng 4)
```
~~~~~~~~ L(cổng lửa) ~~~~
~~~~~~~ [   ] ~~~~~~~~~~~
~~~~ [ ]~ : ~ [?] ~~~~~~~
~~~~~ :~~~ : ~~~ : ~~~~~~   : = bè đá chìm nổi theo nhịp 4 giây
~~~ [ ! ] === [   ] ~~~~~
~~~~~~~~~~ = ~~~~~~~~~~~~
~~~~~~~~~~ R ~~~~~~~~~~~~
```
**Đổi cách chơi:** canh nhịp đi; đứng trên đảo có giờ (nứt đỏ báo trước); quái lửa đẩy được xuống. Dùng `Hazard._disc`, chớp báo sẵn; khối chặn bật tắt: L. **Hoãn** tới sau slice.

**M — Bãi mở** (khung A, B, C, F hiện có) giữ làm ngày nghỉ nhịp, không tính là khuôn mới.

**Bậc thang di tích** (ba sân nối bằng tường phá được, không có độ cao thật) là biến thể của K, khác ở chỗ đi thẳng ba tầng; dùng mã `B`, chi phí S sau khi có K.

## 4. Hệ khám phá

### Vùng đặc biệt (không thêm loại đồ mới, chỉ đổi chỗ lấy thứ đã có)

| Loại | Dấu hiệu nhìn thấy | Được gì | Chi phí |
|---|---|---|---|
| Bí mật | vách nứt sáng viền, vệt dấu chân cụt | rương sẵn có, một mảnh chuyện | M (chung với cổng) |
| Hang nhỏ | cửa tối, trong dùng đèn `_lamp` | mạch quặng, quái hang | M |
| Di tích | cột `ley_pillar`, nền đá | rương cổ (`ruin` đã có) | S |
| Tổ thú | trứng, xương | theo dấu thú (`trail` đã có) | S |
| Khu nguy hiểm | đất đổi màu, biển xương ở cửa | thưởng ×, như lối dữ | S |

Không bắt đoán: mỗi cổng hiện **icon thứ cần** ngay trên cổng; thiếu thì chạm vào báo, theo luật nút thiếu đồ.

### Cổng theo thú (21 con gom thành 4 tư chất)

| Tư chất | Mở gì | Con (bậc đầu) |
|---|---|---|
| Húc | vách nứt | Lợn Gai, Tê Giác, Ma Mút, Ba Sừng, Trâu, Giáp Long |
| Nhảy | khe vực hẹp | Dê Núi, Đà Điểu, Linh Dương, Ngựa Vằn, Báo, Hươu |
| Lội | đoạn nước | Thằn Lằn Gió, Kỳ Nhông, Gấu Băng |
| Lửa | bụi gai, băng pha lê | Cáo Than, Phượng, Nghê, Công, Linh Cẩu, Chim Mỏ Sọ |

FACT danh sách từ `mounts.json`; phân tư chất là đề xuất. Luật: cổng thú **chỉ chắn phần thưởng phụ**, không chắn đường chính (thú mở muộn, có người chọn đi bộ). Chưa có thú thì thấy rương sau vách: lý do để theo dấu và quay lại. Công cụ: dùng công trình đã xây (ví dụ Chuồng, Bàn chế tạo), không thêm vật phẩm.

### Sự kiện có điều kiện (mở rộng `events` đang chạy vòng cố định `trader, ash, moon, ruin`)

| Sự kiện | Điều kiện | Trên bản đồ |
|---|---|---|
| Người kẹt | vừa đập vỡ cổng đầu tiên trong ngày | NPC đi theo (`_bup_follow` có sẵn) |
| Thú lạ | đang cưỡi con cùng tư chất | dấu chân phụ |
| Sập hầm | gom quá 70% bao mà còn >40 giây | đường về đổi, mũi tên chỉ lối vòng |
| Lái buôn lạc | kho đầy một loại | quầy `cur_stall` trong hốc |
| Bầy trả thù | đã đuổi quái con (`flags.nest = chase`) | thêm một đợt ở khuôn T |

### Mục tiêu phải chọn

Hai đích trong một bản đồ, chạm một bên thì bên kia sập: cứu thợ mỏ (người vào làng, khai thác giúp) **hoặc** phá mạch lớn (đá ngay). Hiện hai icon trên hai lối từ đầu ngày. Dùng `poi` + `flags`: M. Mỗi chương tối đa 2 lần để còn nặng ký.

### Nơi cũ thay đổi

Lưu cờ vào `rua.flags` (thêm khoá, giữ `schema_version` 3, mặc định vắng = chưa): cửa đã mở thì lần sau thành đường tắt; hang đã cứu người thì có đuốc, lều; tổ đã đuổi thì đầy mạng và quái; vùng 5 quay lại Rừng Sỏi có dấu tro và cây mọc lại. Cần khuôn đọc cờ: M.

### Giờ trong ngày — đề xuất đổi cấu trúc

**Ngày thám hiểm** mỗi chương một lần: không đồng hồ, rùa đỗ lại, hết khi hero về đuôi (hoặc gục, bị chim cõng về như cũ). Số mỏ, quái **giữ nguyên bằng ngày thường**, không sinh tốp `_packs` vô hạn, nên không thành ngày farm. Giúp người chơi thong thả nhìn, mở cổng, đọc cảnh. Rủi ro: thoát giữa chừng mất tiến độ từ sáng (lưu mỗi sáng), giữ bản đồ 2–3 phút. Cần: pha ngày không hết giờ, rùa `speed = 0`: M.

Ngày thường giữ 100–125 giây, nhưng **mỗi khuôn chỉ 1 đích chính + 1 ngách**: đi hết đường chính khoảng 60–70 giây (ƯỚC TÍNH, 5 m/s, có đánh).

## 5. 45 ngày

M mở, K vòng khoá, B bậc (biến thể K), R rượt, D đầm/khe, T tổ, X xác, V dung nham. Không hai ngày liền trùng khuôn (K và B tính là một).

| Vùng | Ngày: khuôn |
|---|---|
| 1 Rừng Sỏi | 1 M · 2 B · 3 D · 4 M (cứu Bụp) · 5 T (Đá Tim, đêm trùm) |
| 2 Hang Pha Lê | 6 K · 7 R · 8 D · 9 T (cứu Mèo) · 10 X · 11 M · 12 K thám hiểm · 13 M (ngắn, rồi trùm) |
| 3 Đồng Tro | 14 B · 15 X · 16 R · 17 D · 18 K · 19 T (cứu Vèo) · 20 M · 21 X · 22 D · 23 R · 24 B · 25 T (trùm) |
| 4 Tim Núi Lửa | 26 M · 27 V · 28 D · 29 K · 30 R · 31 T · 32 X · 33 V (cứu Gầm) · 34 M · 35 D · 36 K · 37 X · 38 R · 39 V · 40 T (trùm) |
| 5 Đất Xanh | 41 M · 42 D · 43 B · 44 X (nơi cũ đổi khác) · 45 T |

Hai lối chọn buổi sáng: **cùng một khuôn, hai nhánh** (nhánh dữ có đích và quái nặng hơn), không phải hai bản đồ. Như vậy thẻ chọn đường vẫn đúng và chi phí không nhân đôi. Đổi nội dung `HuntMap.code` từ chữ A/B/C/F sang mã khuôn; công tắc `layouts.json` `on` tắt được từng khuôn.

### Vertical Slice: vùng 2, ngày 6–13

Chọn vùng 2 vì: đã có bộ riêng (vòm, cây pha lê, đèn hang, 2 quái, trùm, cảnh cứu Mèo); khuôn K, T, X hợp hang; đúng chỗ người chơi bắt đầu thấy "lại nữa" (8 ngày dùng lại cùng hình). 7 ngày mới + đêm trùm sẵn có, **không** đổi độ dài vùng hay mốc kịch bản.

**Đánh đổi:** không chữa 5 ngày đầu, nơi dễ bỏ game nhất. Sau khi duyệt khuôn, áp D cho ngày 3 và T cho ngày 5 (S mỗi cái). Người duyệt cần bản lưu mẫu ở sáng ngày 6.

| Ngày | Bản đồ | Đích chính | Ngách / cổng | Cái để nhớ |
|---|---|---|---|---|
| 6 | K "Cửa hang" | mở cửa pha lê lần đầu | vách Húc (chưa mở được cũng thấy) | cửa bật sáng, cả hang lộ ra |
| 7 | R "Khe dơi" | chạy thoát trước đàn dơi | 2 hốc | trần sập sau lưng |
| 8 | D "Hồ pha lê" | qua cầu lấy mạch | cầu mục; đảo cần Lội | giữ đầu cầu, hồ phát sáng |
| 9 | T "Tổ bọ" | cứu Mèo | ổ quái con (ngã rẽ nuôi/đuổi) | tổ khổng lồ nứt ra |
| 10 | X "Cự thú hoá pha lê" | vào sọ | khe sườn | biết cự thú đời trước |
| 11 | M "Hầm thợ mỏ" | **chọn:** cứu thợ hoặc phá mạch | đường sắp sập | hậu quả còn tới ngày 12 |
| 12 | K+D thám hiểm, không giờ | đáy hang, thấy Thạch Vương từ xa | cửa ngày 6 thành đường tắt; rương vách Húc | nơi cũ đổi; hé trùm |
| 13 | M ngắn | Đá Tim, đêm trùm | không | giữ nguyên |

Bản đồ 12: cần thử riêng mắt "thấy trùm": dùng lướt máy quay, vì ngoài 19 m không thấy được.

## 6. Chi phí, rủi ro, thứ nên bỏ

| Việc | Cỡ | Cho slice |
|---|---|---|
| Dựng khuôn từ dữ liệu (tường, nước, cổng, mốc) trong `HuntMap`/`TurtleZones` | L | có |
| Lớp va chạm "chắn chân, không chắn đạn" | S–M | có |
| Cổng mở, vách phá, cổng thú | M | có |
| Khuôn K, D, T, X, R (mỗi cái M) | XL tổng | có |
| Vách liền vẽ gộp + shader nước, thêm `warm.gd` | M | có |
| Test tự động: mọi đích, mọi cờ, mọi cự thú đều tới được bằng AStar | M | có |
| Cờ nơi cũ, chọn một trong hai | M | có |
| Ngày thám hiểm | M | có (cắt được) |
| Sự kiện có điều kiện | M | 2 cái |
| Lướt máy quay, vệt dẫn | S | có |
| Khuôn V, mảnh phòng ghép ngẫu nhiên | L | hoãn |

Tổng slice ƯỚC TÍNH 25–45 giờ agent, chưa tính art.

**Asset mới tối thiểu** (ChatGPT vẽ concept rồi dựng 3D): (1) bộ xương cự thú: sọ, vòm sườn, đốt sống; (2) ván cầu lành/gãy; (3) tổ và trứng lớn. Cửa pha lê, vách nứt ghép từ `crystal_arch`, `crystal_rock`, `rock_wall`.

| Rủi ro | Phòng |
|---|---|
| Quái kẹt sau vách, không đánh tới được | vật cản lồi; quái quá 3 giây không nhích thì rút về `home`; test bot |
| Hero kẹt trong đảo/cầu sập | cầu sập chỉ khi còn đường khác; `_unstick` đã có cho lưng rùa, mở cho dưới đất |
| Đích đặt trong tường | `HuntPoi._clear`, `_cage_spot` phải biết tường và nước; giả định "x > 25 là phía rùa" trong `_steps` sai với khuôn mới |
| Cự thú đi đè tường ở làn đông | khuôn dừng ở x ≤ 26 |
| Node: mỗi khối chặn = 2 node, vùng 2 đang 643–649 | mỗi khuôn ≤ 20 khối hộp dài; bỏ trụ riêng cho bụi ở khuôn mới; vách dùng MultiMesh |
| Giật shader nước, dung nham | đưa vào `warm.gd` |
| Vệt đất: mask 180×180 tính lúc dựng | giữ một lần mỗi ngày, không cập nhật giữa trận |
| Bản lưu | chỉ thêm cờ; thiếu cờ = hành vi mặc định; công tắc tắt khuôn trả về khung cũ; có test migration |

**Bỏ hoặc hoãn:** chênh cao thật; minimap; đổi góc camera; sương che bản đồ để "mở dần"; thêm theme màu mới (18 là đủ); mê cung; ghép ngẫu nhiên hoàn toàn; V và ngày 14–45 cho tới khi slice được duyệt; 24 mỏ nhỏ rải đều trong khuôn mới (dồn theo phòng, tổng số món giữ nguyên, vì rải đều làm mọi nơi trông như nhau).

## 7. Đạt là khi (kiểm với người chơi)

- Chụp bất kỳ 2 ngày liền, người xem phân biệt được khi bỏ màu (ảnh đen trắng).
- Sau 7 ngày, kể được ít nhất 3 nơi.
- Có ít nhất 1 lần tự quay ra ngách không có mũi tên.
- Không ai kẹt quá 10 giây; không ngày nào trễ vì không hiểu đường.

## 8. Xin đổi quyết định

| Đổi | Lý do |
|---|---|
| Cho phép **vách, xương, cột không khai thác được** trong vùng đi được, là khối liền, hình khác hẳn mỏ | Luật "không rải cây đá trang trí" nhằm chống hiểu lầm; thiếu vật chắn cố định thì không thể có địa hình |
| Thêm **ngày thám hiểm không đếm giờ** mỗi chương một lần | Chữa "quá nhanh, không đọng lại" mà không tăng farm |
| Mốc "nhìn thấy từ xa" đổi thành **vệt dẫn + lướt máy quay đầu ngày** | Góc 59° không cho thấy xa quá ~19 m. Phương án khác: hạ về 50° khi đi săn (thấy ~26 m), phải thử lại toàn bộ khung hình và hiệu năng; chưa khuyên |

## 9. Chưa chắc

- GIẢ THUYẾT: tường và cầu làm người chơi một tay thấy vui hơn chứ không vướng. Phải thử bản thô K và D trước khi đặt art.
- GIẢ THUYẾT: quái đuổi thẳng chịu được vật cản lồi. Chưa chạy thử (không được chạy Godot).
- Số node hiện tại sau tối ưu chưa tự đo; hai nguồn trong dự án lệch nhau (585 và mốc 643–728).
- Vùng nhìn tính cho 9:16; máy 9:19,5 thấy dọc nhiều hơn.
