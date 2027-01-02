# Agent 6: UI/UX và luồng thao tác (31/12/2026)

Mã đọc: `~/lam_viec/ph_b432/goi_sach/game/`. Ảnh: `anh/{new,day,night,boss,danh}` (đúng bản 1.5) và `ph_b432/anh1, anh4, anh6` (ảnh cũ hơn, 29/12, chỉ để xem bố cục màn). `anh/{ui2,map,doi,toi}` chưa có lúc viết, nên phần Bản đồ, Làng, Dân làng, Nhiệm vụ, thẻ người chơi dựa trên mã.

## 0. Năm kết luận
1. **Mở khoá không có khoảnh khắc nào.** `unlocks.json` có `name`, `text` nhưng mã chỉ đọc `day`/`on` (FACT `tribe.gd:59-63`, không nơi nào khác dùng `Data.unlocks`). Chọn đường, dân làng, tiến hoá, đổi hero, sự kiện, đồng minh mở im lặng.
2. **Dồn cục ở sáng ngày 6**, trống ở giữa chặng dài (mục 2).
3. **Nhiều thứ chen một chỗ giữa màn**: chữ lớn, tối đa 3 dòng báo, thẻ nhặt đồ, chuỗi hạ quái, số sát thương (FACT ảnh `new/06_san`, `day/11_mo_da`, `danh/95_05`). Món mới hiện 2,4 giây giữa trận rồi mất, không so sánh.
4. **Giây đầu tiên đã có đủ**: 5 tab, chấm đỏ Cửa hàng, 4 ô tiền có dấu cộng, XP, 2 ô khoá (ảnh `new/02_thoai`).
5. **Không có "mục tiêu chương" nhìn được** trên màn chơi; phải tự mở Bản đồ.

## 1. Màn hình và luồng hiện tại

```mermaid
flowchart TD
  Boot[loading] --> W[Màn chơi: lưng thú / săn / đêm]
  W -->|thanh dưới| H[Nhân vật: Vũ khí, Trang bị, Thú, Skin] --> Card[thẻ món: Mang, Cầm chính, Nâng, Tiến hoá, nâng kỹ năng]
  W -->|thanh dưới| T[Cự thú: Đàn, Trang bị] --> Lay[Sắp chỗ nhà]
  W -->|thanh dưới| V[Làng] --> Vill[Dân làng]
  W -->|thanh dưới / ô ngày| J[Bản đồ 45 bước]
  W -->|thanh dưới / dấu cộng| S[Cửa hàng: Hôm nay, Rương, Trang trí, Đổi]
  W -->|chân dung| P[Người chơi, Cài đặt]
  W -->|cột trái| Q[Nhiệm vụ ngày] & E[Bảy đêm giữ làng]
  W -->|cột phải| G[Quà ngày -> Cửa hàng] & N[Ưu đãi, Nạp: đang tắt do sell=false]
  W -->|đứng ở ô| Pad[góp đồ xây] & Ev[Tiến hoá] & Vill
  W -. tự bật .-> Talk[thoại] & Route[chọn đường] & Lv[thẻ lên cấp] & Night[kết quả đêm] & Ch[gặp cự thú] & Hun[chọn hero] & Nest[ổ / Gùm] & Trader[lái buôn] & Lay
```
Nhiều tên dẫn về một màn (FACT `turtle_main.gd:87-105`): `quests/map/journey`, `skill/weapon/hero`, `inventory/craft/village`.

### Số chạm từ "nhận món mới" tới "thấy mình mạnh hơn" (đếm theo mã)
| Trường hợp | Chạm | Ghi chú |
|---|---|---|
| Trang bị cho ô còn trống | 0 để mặc; 2 để xem (tab, đóng) | Thẻ nhặt không bấm được (`turtle_hud.gd` `_draw_card`, lớp bỏ qua chuột) |
| Nâng cấp món vừa có | 5: tab, ô, Nâng, đóng thẻ, đóng màn | Số lực chiến nổi "+N" chỉ hiện trong màn Nhân vật (`kit_screen.gd` `_float`) |
| Đổi vũ khí chính | 5: tab, ô, Cầm chính, đóng thẻ, đóng màn | |
| Tiến hoá | đi tới bàn + 1 nút + Tiến hoá + đóng | |
| Thú mới | 0 nếu nhanh hơn và chưa tự chọn (`progress.gd:666`) | |

Sau các chạm đó còn phải chờ gặp quái mới cảm được. **Không có chỗ nào cho thấy "đòn mới khác đòn cũ".**

### Popup tự bật mỗi ngày (ƯỚC TÍNH từ mã, chưa đo)
| Loại ngày | Màn chặn | Thẻ/dòng tự trôi |
|---|---|---|
| Ngày 1 | khoảng 5: thoại sáng, 2 lên cấp, thoại đêm, kết quả đêm | 3 đến 6 |
| Ngày thường (3 đến 4) | 3 đến 4: thoại, chọn đường, 0-1 lên cấp, kết quả đêm | 3 trở lên |
| Ngày 5 sang 6 | thoại trùm, kết quả, thoại thắng, gặp cự thú, thoại sáng, sắp chỗ nhà | tới 7 thẻ mở khoá |

Trọn một ngày đầu khoảng 100 giây (đề bài), tức khoảng 20 giây lại bị chặn một lần.

### Trên HUD ngày 1 mà người mới chưa cần
| Thứ | Cần khi nào |
|---|---|
| Vỏ Sò, Ngọc + dấu cộng | lần đầu nhận / lần đầu có chỗ tiêu |
| Ô gỗ, đá = 0 | lần đầu nhặt |
| Dòng XP "0/50" | khi thẻ lên cấp đầu tiên sắp mở |
| 2 ô vũ khí khoá | khi có món thứ hai |
| 5 tab, chấm "!" Cửa hàng | mở dần (mục 4.2) |
| Cột Nhiệm vụ, Sự kiện, Quà ngày | hiện ngay khi người chơi nhích hơn 2 m (`turtle_hud.gd` `_run_rails`, `_coach._step > 0`) |
| Chữ "Gom đồ rồi về trước khi chuông reo", "Sáng: xây làng, rồi xuống đất", "Game lưu mỗi sáng..." | **trái chốt "không dải chữ hướng dẫn"** (`turtle_world.gd:514, 569`; câu lưu game thấy trong ảnh) |

### Vùng chạm và cỡ chữ ở màn rộng 412 (1 px game = 0,381 dp, khung 1080)
| Phần tử | px game | dp | So với 48 dp |
|---|---|---|---|
| Vòng kỹ năng chính | 200 | 76 | đạt |
| Nút cột, tab dưới | 124×128, 186×126 | 47, 48 | sát ngưỡng |
| Ô vũ khí phụ | 128×0,74 = 95 | 36 | thiếu |
| Tay nắm thu cột | 92×56 | 35×21 | thiếu |
| Nút X thẻ nổi | 116 | 44 | hơi thiếu |
| Tab con Nhân vật | cao 100 | 38 | thiếu |
| Chữ nhãn tab, cột | 26, 27 px | khoảng 10 dp | nhỏ hơn 11 pt tối thiểu của Apple |

## 2. Lịch mở khoá thật (giả định mỗi trùm hạ đúng ngày)
Chặng: ngày 1-5, 6-13, 14-25, 26-40, 41-45 (`tribe.gd:8`). Nguồn: `tribe.gd`, `weapons.json fam_rule`, `buildings.json`, `tgear.json`, `skins.json`, `unlocks.json`.

| Ngày | Mở | Nhận xét |
|---|---|---|
| 1 | Ná, kỹ năng tự tung, lên cấp, cả 5 tab, Nhiệm vụ, Sự kiện, Quà ngày, Bàn chế tạo khi đủ 10 gỗ | quá nhiều |
| 2 | Lao (xây bàn) | ổn |
| 3 | Chọn đường, đồ cự thú (Máy bắn đá) | 2 hệ một lúc |
| 4 | Dân làng (cứu Bụp), đồ cự thú thứ 2 | 2 |
| 5 | Đồ cự thú thứ 3, trùm 1 | ổn |
| **6** | Hang + quà gỗ đá, Ma Mút, bậc 2, Tiến hoá, Cung, Lều dân, Chuồng thú, Lán gỗ, Mỏ đá, Sừng cự thú, skin lửa | **khoảng 11 thứ** |
| 7-13 | đồ cự thú (ngày 7), Boomerang + Mèo (khoảng ngày 9), skin băng (8), Đổi hero (11), skin vàng (12) | đổi hero trễ 2 ngày so với lúc cứu Mèo |
| 14 | Bếp lửa, Đài pha lê, Ống thổi, Tê Tê (sau trùm 2), đồ cự thú | cụm |
| 15-25 | Sự kiện bất ngờ (18), Vèo (khoảng 19), nỏ lưng (20) | ngày 15-17, 21-25 trống |
| 26 | Nỏ, Lò rèn, Lò gạch, Ba Sừng, Gùm, Quái về phe, Vương miện | **khoảng 7 thứ** |
| 27-40 | Gầm + Tháp đồng (khoảng 33) | **hơn 10 ngày trống** |
| 41, 45 | Rồng, Tượng Tim; Hươu | |

### Thừa, trùng, xong mà không thấy giá trị (FACT trừ khi ghi khác)
- **Năm kiểu thưởng việc chạy song song**: mục tiêu trong ngày (+8 Vỏ Sò), Nhiệm vụ ngày, Bảy đêm, Quà ngày, thưởng giữ đêm. Ba cái sau không gắn truyện.
- Quà ngày có hai lối (cột phải và tab Cửa hàng).
- Thẻ lên cấp và trang bị cộng cùng loại số (máu, sát thương, tốc đánh, chí mạng, giáp, chạy): người chơi không phân biệt được hai nguồn (`progression.json`, `kit_screen.gd` `STAT`). Cộng thêm điểm kỹ năng là ba đường nâng.
- Tiến hoá có hai lối (màn riêng ở bàn, nút trong thẻ vũ khí). Giữ cả hai được, nhưng phải cùng một cảnh mừng.
- Màn Làng trùng với việc đứng vào ô; giá trị chính là xếp dân.
- `mount` trong `unlocks.json` ghi ngày 1 nhưng chuồng cần hạ trùm 1: mục này không có tác dụng.
- `quests.json` và khung nhiệm vụ cũ của HUD không dùng ở chế độ rùa (`_qbox.visible = false`).
- Đồ cự thú "tự đánh ban đêm": thẻ báo tới giữa trận săn (`danh/95_05`), lúc không xem được tác dụng. GIẢ THUYẾT: nhiều người không biết mình đã có.

## 3. Nguồn
| Nguồn | Mức đọc | Rút ra |
|---|---|---|
| [Apple, Onboarding for Games](https://developer.apple.com/app-store/onboarding-for-games/) | đã đọc (qua agent đọc trang) | dạy từng bước đúng lúc, nhiều bài ngắn; cho bỏ qua |
| [NN/g, Progressive Disclosure](https://www.nngroup.com/articles/progressive-disclosure/) | đã đọc | đưa ít lựa chọn trước; tối đa hai tầng |
| [NN/g, Onboarding Tutorials vs Contextual Help](https://www.nngroup.com/articles/onboarding-tutorials/) | đã đọc | giúp đúng tình huống hơn là tua hướng dẫn đầu game |
| [Android, Touch target size](https://support.google.com/accessibility/android/answer/7101858?hl=en) | đã đọc | tối thiểu 48×48 dp, cách nhau 8 dp |
| [Laws of UX, Goal-Gradient](https://lawsofux.com/goal-gradient-effect/) | đã đọc | càng gần đích càng muốn làm; cho thấy tiến độ |
| [Game Accessibility Guidelines, cỡ chữ](https://gameaccessibilityguidelines.com/use-an-easily-readable-default-font-size/) | đã đọc | cỡ mặc định lớn, coi mức tối thiểu là sàn |
| [Xbox XAG 101](https://learn.microsoft.com/en-us/gaming/accessibility/xbox-accessibility-guidelines/101) | chỉ thấy đoạn trích (trang chuyển hướng) | cỡ chữ trên mobile phải tăng theo mật độ điểm ảnh |
| [Apple HIG, Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility) | chỉ thấy đoạn trích | 17 pt mặc định, 11 pt tối thiểu; vùng chạm 44 pt |

Chưa tìm được nghiên cứu đáng tin về nhịp mở khoá hay cách trình bày phần thưởng; hai phần đó ở mục 4 là GIẢ THUYẾT thiết kế, phải thử với người thật.

## 4. Đề xuất

### 4.1 Bốn luật (mục đích: luôn biết nhìn vào đâu)
1. **Một lúc một việc ở giữa màn.** Một hàng đợi chung cho chữ lớn, dòng báo, thẻ đồ, cảnh mở khoá. Đang đánh (quái trong tầm) thì chỉ còn số sát thương và chuỗi.
2. **Mỗi ngày tối đa một hệ mới**, mở bằng việc xảy ra trong truyện.
3. **Chưa dùng được thì chưa hiện** (ẩn, không khoá mờ). Ngoại lệ: món nằm trên đường tới mục tiêu chương thì hiện bóng đen.
4. **Không chữ hướng dẫn**: bỏ các dòng ở mục 1.

### 4.2 Lịch mở khoá theo sự kiện (ngày 1-7 là slice)
| Ngày | Sự kiện trong truyện | Mở đúng một thứ | Hiện thêm trên màn |
|---|---|---|---|
| 1 | tỉnh dậy, núi lửa; đêm đầu | chạy, tự đánh, giữ lều | máu, kỹ năng, ô ngày; gỗ hiện khi nhặt |
| 2 | Cụ Rùa thấy lều rách, cần đồ | Bàn chế tạo, Lao | tab Nhân vật (bay ra từ cây lao) |
| 3 | đường rẽ, Rùa hỏi đi lối nào | Chọn đường | tab Bản đồ, vạch mục tiêu chương |
| 4 | cứu Bụp | Dân làng làm việc | tab Làng |
| 5 | dấu chân Vua Sừng Đá | Máy bắn đá, lắp để đánh trùm | chưa mở tab; chế ngay tại lưng |
| 6 | Ma Mút nhận Đá Tim | vùng mới + cự thú mới (chỉ vậy) | tab Cự thú |
| 7 | hạ quái hang đầu tiên rơi Lõi Thú | Tiến hoá | |
| 8 | thấy dấu chân thú | Chuồng + thú đầu | |
| 9 | cứu Mèo | Boomerang + đổi người săn (gộp một cảnh) | |
| 10+ | xây thêm | Cung trao ở đây, Lều dân, Lán, Mỏ mỗi ngày một | Nhiệm vụ ngày, Quà ngày, Cửa hàng (khi có Vỏ Sò để tiêu) |

Sau chặng 2: rải cụm ngày 26 ra 26-31 và đặt 2 mốc vào khoảng 27-40. Phối với người làm nội dung. Skin mở theo ngày gộp vào tổng kết đêm, không tự bật thẻ.

### 4.3 HUD theo giai đoạn
| Giai đoạn | Góc trên | Hai cột | Đáy |
|---|---|---|---|
| A (ngày 1) | chân dung+máu; ô ngày | không | kỹ năng |
| B (ngày 2-5) | thêm gỗ, đá; vạch chương | không | thanh tab mọc dần 1 đến 3 |
| C (ngày 6+) | đủ 4 ô | 1 cột trái thu gọn (Nhiệm vụ, Quà) | đủ 5 tab |
| Đang đánh | chỉ máu, ô ngày | ẩn | kỹ năng |

```
HUD A, 412×780                   HUD C, ở làng
+----------------------------+   +----------------------------+
|(1)[HP=====]      [☀ 1 0:58]|   |(9)[HP===] [sò 40][ngọc  5] |
|                            |   |   [xp= ]  [gỗ 48][đá   40] |
|                            |   |           [☀ 7   sáng    ] |
|                            |   |           ●─●─○─○─○─○─▲    |
|          (hero)            |   |[≡]                         |
|                            |   |[nv]                        |
|    (cần kéo)        ( KN ) |   |[quà]      (hero)      (KN) |
+----------------------------+   | [NV] [Thú] [Làng] [Đồ] [CH]|
                                 +----------------------------+
```

### 4.4 Khoảnh khắc "nhận món mới" (thấy giá trị, cảm phần thưởng)
| Hạng | Gì | Lúc hiện | Cách | Dài |
|---|---|---|---|---|
| Nhỏ | đồ trùng, lên cấp món | ngay | hình bay vào tab Nhân vật, số chấm đỏ nảy; không thẻ giữa màn | 0,6 s |
| Vừa | món lần đầu, thú mới | khi hết quái hoặc đã lên lưng | thẻ cũ → mới, mũi tên lực chiến; tự đóng | 2 s |
| Lớn | loại vũ khí mới, tiến hoá | như trên, ưu tiên sáng hôm sau | toàn màn: hero 3D vung thử đúng đòn của món | 3 s, chạm để đóng sau 0,8 s |

Không quay chậm (chỉ dành cho hạ trùm). Không nút mới: chạm thẻ = mở thẻ món. Tiến hoá tại bàn đã có phóng to (`evolve_screen.gd` `_evolve`), chỉ cần thay bằng cảnh hạng lớn. Sân hero 3D đã có (`kit_screen.gd` `_hero`, `held.demo`).

```
 Hạng vừa                         Hạng lớn
+----------------------------+   +----------------------------+
|        (nền tối 45%)       |   |        ỐNG THỔI  ◆3        |
|  +------+      +------+    |   |                            |
|  | cũ   |  ➜   | MỚI  |    |   |      (hero 3D vung thử,    |
|  +------+      +------+    |   |       đạn bay ngang màn)   |
|   ⚔ 351   ▲▲▲   ⚔ 402      |   |                            |
|   [biểu tượng: lan/xuyên]  |   |  [1 mục tiêu] ➜ [nhiều]    |
+----------------------------+   |        (chạm)              |
                                 +----------------------------+
```
Khác biệt giữa sáu loại vẽ bằng 4 biểu tượng (một mục tiêu, lan, xuyên, quay lại), do ChatGPT vẽ.

### 4.5 Thẻ chọn đường (hiểu khác biệt giữa lựa chọn)
Hiện có: biểu tượng, tên loại, đầu lâu, tên nơi, phần thưởng, số gỗ, số đá, nút (`route_screen.gd` `_goal_way`). Đề xuất: **tranh nơi đến + một phần thưởng to + đầu lâu**; bỏ hai dòng số gỗ đá; lối nào đẩy mục tiêu gần nhất thì đeo huy hiệu đích.
```
+----------- CHỌN ĐƯỜNG -----------+
| [tranh suối]     | [tranh khe]   |
|   bóng con thú   |   rương  ◎    |  ◎ = gần mục tiêu
|       ☠          |     ☠ ☠       |
|     [ Đi ]       |    [ Đi ]     |
+----------------------------------+
```

### 4.6 Thẻ lên cấp
- Không bật giữa trận: chờ hết quái quanh hero hoặc lúc lên lưng. Ngày 1 không quá một lần (phối người làm cân bằng).
- Thẻ: hình to chiếm nửa trên, một dòng dưới 20 ký tự; chấm sao giữ nguyên. Ba thẻ dọc như cũ.
- **UI không chữa được "ba thẻ toàn số"**: nội dung thẻ phải đổi cách đánh (việc của người thiết kế chiến đấu). Khung thẻ cần chỗ cho một hình động nhỏ.

### 4.7 Một chỗ duy nhất cho mục tiêu chương (biết mình gần gì)
Dải chấm ngay dưới ô ngày: một chấm một ngày, đầu dải là mặt trùm. Chấm đầy sau mỗi đêm; việc cốt truyện (Đá Tim, người bị nhốt) là icon trên đúng chấm. Chặng dài hơn 8 ngày thì chấm nhỏ lại, không xuống hàng. Chạm cả ô vẫn mở Bản đồ (vùng chạm đã có, `_zone(_clock, ..., "journey")`). Không chữ, không nút mới. Mũi tên vàng vẫn là "việc kế tiếp", không đổi.

### 4.8 Tổng kết đêm nối sang mai (lý do quay lại)
Thay đoạn chữ dài (`night_screen.gd`) bằng ba nhịp, khoảng 3 giây, chạm để nhảy qua.
```
+---------- GIỮ ĐƯỢC LÀNG ----------+
| 1) sò +15   gỗ +12   đá +9        |
|                                   |
| 2) ●──●──●──◉──○──▲ (Vua Sừng Đá) |
|              ^ vừa đầy            |
| 3)   NGÀY MAI                     |
|    [ bóng đen nơi/quái/lồng ]     |
|       "Ai đó đang gọi..."         |
|        [ Sang ngày mới ]          |
+-----------------------------------+
```
Nhịp 3 lấy từ dữ liệu ngày kế (`turtle.json days`, `cave.days`); không lộ hết. Thua đêm thì nhịp 3 thành "sửa làng". Nút quảng cáo giữ dưới nhịp 1.

## 5. Gộp, ẩn, bỏ
| Việc | Thứ | Vì sao |
|---|---|---|
| GỘP | Bảy đêm vào màn Nhiệm vụ (một tab), bỏ nút Sự kiện | hai nút, cùng loại quà |
| GỘP | Quà ngày chỉ một lối ở cột | tránh hai chấm đỏ cho một quà |
| GỘP | mọi báo mở khoá, mở bậc, chiến lợi phẩm vào một hàng đợi và một kiểu cảnh | hết chồng nhau |
| ẨN | tab, ô tiền, ô khoá, XP theo 4.2-4.3 | người mới bớt nhiễu |
| ẨN | cột nút phải khi trống; Ưu đãi/Nạp vẫn tắt (`sell=false`) | |
| ẨN | thẻ đồ cự thú và skin khi đang săn | xem được đâu mà báo |
| BỎ | chữ phụ hướng dẫn dưới chữ lớn, dòng "Game lưu mỗi sáng" trên màn chơi (chuyển vào Cài đặt) | trái chốt |
| BỎ | số gỗ đá trên thẻ chọn đường | không giúp quyết định |
| HOÃN | thiết kế lại Cửa hàng, Bản đồ 45 bước, màn Cự thú, Skin | không chữa feedback chính |

## 6. Phần cho Vertical Slice (ngày 1-7)
| # | Việc | Tận dụng | Cỡ | Cần asset |
|---|---|---|---|---|
| 1 | Hàng đợi thông báo, im khi đang đánh | `_later`, `_loot`, `_big` | M | không |
| 2 | Cổng hiện HUD/tab theo trạng thái lưu | `Tribe.on`, `_run_rails`, `nav` | M | không |
| 3 | Lịch mở khoá mới ngày 1-7 | `unlocks.json`, `fam_rule.unlock`, `opened` | L (đụng cân bằng) | không |
| 4 | Cảnh mở khoá + "nhận món mới" 3 hạng | thẻ `_draw_card`, sân hero 3D | L | 4 biểu tượng kiểu đòn |
| 5 | Dải chấm chương | ô ngày, `script_day` | M | icon mặt trùm (đã có `ava_*`) |
| 6 | Tổng kết đêm có "ngày mai" | `night_screen`, dữ liệu ngày | M | 5-7 tranh bóng |
| 7 | Thẻ chọn đường bản hình | `_goal_way` | M | tranh nơi đến (mượn cảnh Bản đồ nếu được) |
| 8 | Lên cấp chờ lúc an toàn | `_try_level` | S | không |
| 9 | Vùng chạm thiếu chuẩn, chữ nhãn 26-27 lên 30 | | S | không |

Tổng ƯỚC TÍNH 20-35 giờ agent, chưa gồm vẽ. Ưu tiên nếu phải cắt: 1, 2, 5, 4, 6.

**Bản lưu:** cổng hiện phải suy từ ngày và cờ đã có, để bản lưu đang chơi dở không mất tab hay món nào; cờ "đã xem cảnh" đặt trong `rua.flags`, không đổi `schema_version` 3. Đổi lịch ở việc 3 chỉ áp cho món chưa nhận; cần test migration với bản lưu ngày 3, 6, 12. Vật liệu mới vào `warm.gd`.

### Cách kiểm
| Kiểm | Tiêu chí |
|---|---|
| Cỡ màn 360×640, 412×780, 412×915, 1080×2400 | không tràn, không chữ dưới cột nút; test tràn chữ mọi màn đổi |
| Vùng chạm (test duyệt cây Control) | mọi nút từ 48 dp ở rộng 412 |
| Số chạm | nhận món → thấy so sánh: 0; → đổi vũ khí chính: tối đa 3 |
| Chồng thông báo (test ghi log) | không lúc nào quá 1 khối giữa màn |
| Nhịp mở | ngày 1-7 mỗi ngày tối đa 1 hệ; ngày 1 tối đa 3 màn chặn |
| Người thật, 3-5 người chưa chơi, không giải thích | dừng ở giây 30, hết ngày 1, 3, 5 hỏi: "giờ làm gì?", "đang cố tới đâu?", "món vừa nhận hơn chỗ nào?", "mai có gì?". Đạt: ít nhất 4/5 trả lời đúng hai câu đầu |

## 7. Xin đổi quyết định
| Chốt cũ | Xin đổi | Lý do |
|---|---|---|
| 4 tài nguyên ở góc phải trên | ô chỉ hiện từ lần đầu có món đó (vị trí giữ nguyên) | ngày 1 bốn số 0 |
| Cột nút hai bên | ngày 1-5 không có cột | chưa dùng tới |
| 5 tab dưới luôn đủ (hiện trạng, chưa thấy ghi là chốt) | tab mọc dần | mỗi tab mọc là một phần thưởng |
| "Cấp chỉ là số", Ưu đãi/Nạp trong cột | không đổi | |

## 8. Chưa chắc
- Số màn chặn và lịch ngày 7-45 suy từ mã, giả định thắng trùm đúng ngày; chưa chơi xác nhận.
- Ảnh có dòng "Xong: Nâng cấp 1 món đồ" ngay giây đầu chuyến săn ngày 1 và 2 (`new/05`, `day/11`); có thể do kịch bản chụp, cần người chơi tay kiểm.
- Ẩn tab có thể làm người chơi cũ chơi lại thấy thiếu; bản lưu đã qua mốc phải thấy đủ.
- Hoãn thẻ lên cấp làm hero yếu hơn đôi chút trong chuyến đang đi (GIẢ THUYẾT, cần bot đo).
- Người chơi có đọc dải chấm không nếu không có chữ: phải thử.
