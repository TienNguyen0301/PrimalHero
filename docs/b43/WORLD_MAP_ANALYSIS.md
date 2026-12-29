# B4.3.1 — Agent A: World Map & Migration

> **Ghi chú của Lead (không phải nội dung agent viết):** Số sự kiện đúng là 5–6 lần (báo cáo E), không phải 4–5. Không sửa `loot_n` (hàm này còn quyết định hệ số đồ lối dữ), chỉ sửa số hiển thị. Bản thống nhất: [B43_MASTER_DESIGN_PROPOSAL.md](../B43_MASTER_DESIGN_PROPOSAL.md).

## 1. Baseline SHA

`65bcf4a60535d7fd66f05ba711243eef577dba67` (đọc từ bản chụp chỉ đọc). Chưa chạy Godot, test hay bot: mọi nhận định đến từ đọc code/JSON và tính bằng script Python đọc JSON.

## 2. Phạm vi

Vùng săn dưới đất và hành trình 45 ngày của chế độ "rua": sinh bản đồ, chọn đường, cảm giác di cư, lặp lại, seed/save, khả năng tới đích. Không xét kinh tế sâu (B5) hay chế độ Primal Hero cũ. `docs/LEVEL_LAYOUTS.md` là graybox của chế độ cũ, không dùng làm căn cứ.

## 3. Hiện trạng thực tế

### 3.0. Nhiệm vụ → mục trả lời

| Nhiệm vụ | Mục |
|---|---|
| 1 Kiểm kê map/vùng/45 ngày | 3.1, 3.2 |
| 2 Bảng 45 ngày | 3.2 |
| 3 Kích thước, vật cản, mật độ | 3.3 |
| 4 Cảm giác di cư | 3.4 |
| 5 Mức lặp | 3.5 |
| 6 So sánh ba phương án | 7.1, 8 |
| 7 Đề xuất | 7.2 |
| 8 Chọn tuyến | 3.6, 7.3 |
| 9 Đặc trưng vùng | 3.7, 7.4 |
| 10 Seed/save/navigation/reroll | 3.8, 7.5 |
| 11 Không bị chặn | 3.9, 7.6 |
| 12 Hành trình 1–45 đề xuất | 7.7 |

### 3.1. Kiểm kê (FACT)

- **Một "map" vật lý duy nhất**: hình chữ nhật có tường vô hình, cự thú đi ở làn phía đông (x=36). Mỗi ngày dựng lại bằng `TurtleZones.hunt(day)`.
- **6 bố cục viết tay** trong `turtle.json`: `days[0..4]` và `danger`. Chỉ có **2 bộ đường đi**: A = days[0], [1], [2], [4]; B = days[3], `danger`.
- **4 vùng sau** không có bố cục riêng: mỗi ngày là `{name, base, flip, theme, kinds, goals}`; `cave_def()` mượn một bố cục, thay quái, màu, tên. 8 + 12 + 15 + 5 = 40 ngày.
- Lối an toàn dùng `src[base]`, lối nguy hiểm dùng `src[(base+2)%3]`, với `src=[days[1], danger, days[2], days[3], days[4]]`. Lối nguy hiểm vì thế chỉ dùng 3 trong 5 bố cục.
- **Sau ngày 45** (`stage()==6`): `free_def()` ghép 5 bố cục + 4 màu xanh + lật theo ngày chẵn/lẻ.
- `free.themes` (7 màu) **trong luồng thường không tới được**: thắng trùm 1 và đã cứu Bụp thì sáng sau `enter_land()` vào chặng 2 ngay; `free_def` chỉ gọi ở `stage()==6`, khi đó dùng danh sách xanh cứng trong code.

Ký hiệu bố cục: **B** = days[0] "Bìa rừng"; **M** = days[1] "Mỏ đá"; **L** = `danger`; **S** = days[2] "Ven suối"; **T** = days[3] "Tê Giác"; **H** = days[4] "Đá Tim"; dấu **′** = lật bắc–nam.

### 3.2. Bảng 45 ngày hiện tại

Giả định: thắng mỗi trùm đúng ngày, cứu người đúng ngày. "Đồ" = gỗ+đá mọc sẵn, **gồm 24 mỏ nhỏ rải thêm**, chưa gồm mỏ của dân làng và đồ rơi từ quái. "Quái" = quái đặt sẵn, chưa gồm tốp kéo tới. Seed: ngày 1–5 ghi trong JSON; từ ngày 6 = `300+(vùng−2)×200+ngày_vùng×11`, lối nguy hiểm +5. Tính theo công thức trong `tribe.gd`, chưa chạy game.

| Ngày | Vùng·ngày, tên | Bố cục | Theme | Seed | Đồ · quái (an toàn) | Loại quái | Lối nguy hiểm | Sự kiện cốt truyện |
|--|--|--|--|--|--|--|--|--|
|1|1·1 Bìa rừng|B|forest|11|92 · 5|tl con, thằn lằn|—||
|2|1·2 Mỏ đá cũ|M|quarry|22|124 · 9|thằn lằn, lợn|—||
|3|1·3 Lối ven suối|S|stream|33|130 · 7|thằn lằn, lợn|L · 205 đồ · 12 quái|mở chọn đường|
|4|1·4 Trảng Tê Giác|T|savanna|44|136 · 9|thằn lằn, lợn, khỉ, tê giác|—|cứu Bụp|
|5|1·5 Vực Đá Tim|H|heart|55|149 · 11|thằn lằn, lợn, khỉ|—|Đá Tim; đêm Vua Sừng Đá|
|6|2·1 Cửa hang|L|cave|311|221 · 10|bọ pha lê, thằn lằn|—|quà 75 gỗ 60 đá|
|7|2·2 Hang dơi|S′|cave_teal|322|211 · 10|dơi, bọ pha lê|L′ · 328 · 21||
|8|2·3 Đường hầm lợn rừng|M|cave_deep|333|200 · 12|lợn, bọ pha lê, dơi|S · 311 · 17||
|9|2·4 Tổ bọ chúa|T′|cave|344|221 · 12|bọ pha lê, dơi|—|cứu Mèo|
|10|2·5 Hồ pha lê|H′|cave_teal|355|243 · 14|bọ pha lê, dơi|M′ · 424 · 22||
|11|2·6 Rừng tinh thể|L′|cave|366|221 · 13|bọ pha lê, dơi, lợn|M′ · 368 · 21||
|12|2·7 Khe tối|S|cave_deep|377|211 · 11|bọ pha lê, dơi, khỉ|L · 328 · 23||
|13|2·8 Ngai Thạch Vương|H|cave|388|243 · 13|bọ pha lê, dơi|—|Đá Tim, ổ quái con; trùm|
|14|3·1 Mép Đồng Tro|L|ash_grey|511|262 · 11|tl con lửa, tl than, lợn|—|quà 60/60|
|15|3·2 Rừng cháy|S′|ash_field|522|250 · 9|tl than, tl con lửa, khỉ|L′ · 352 · 19||
|16|3·3 Đồi than hồng|M|ash_dusk|533|239 · 12|tl than, bọ bazan, lợn|S · 335 · 17||
|17|3·4 Khe bazan|L′|ash_field|544|262 · 10|bọ bazan, tl than, tl con lửa|M′ · 416 · 18||
|18|3·5 Bãi xương cháy|S|ash_grey|555|250 · 10|tl than, bọ bazan, dơi|L · 352 · 21|mở sự kiện ngẫu nhiên|
|19|3·6 Hang ổ đầu đàn|T′|ash_dusk|566|262 · 12|tl than, bọ bazan|—|cứu Vèo|
|20|3·7 Suối đã cạn|H|ash_grey|577|288 · 12|bọ bazan, tl than, khỉ|M · 479 · 20||
|21|3·8 Sườn đồi khói|M′|ash_field|588|239 · 13|tl than, bọ bazan|S′ · 335 · 20||
|22|3·9 Vết nứt đầu tiên|L|ash_dusk|599|262 · 14|bọ bazan, tl than, dơi|M · 416 · 22||
|23|3·10 Rừng cột đá|S′|ash_field|610|250 · 11|bọ bazan, tl than|L′ · 352 · 23||
|24|3·11 Trước cửa nhà Gùm|M|ash_dusk|621|239 · 15|tl than, bọ bazan, khỉ|S · 335 · 21||
|25|3·12 Sân nhà Gùm|H′|ash_field|632|288 · 13|tl than, bọ bazan|—|Đá Tim; trùm Gùm|
|26|4·1 Chân núi lửa|L′|basalt|711|282 · 11|bọ bazan, tl than|—|quà 80/80|
|27|4·2 Đường dung nham|S|lava|722|270 · 9|tl than, bọ bazan|L · 408 · 20||
|28|4·3 Cầu đá đen|M′|basalt|733|257 · 15|bọ bazan, tl than, dơi|S′ · 388 · 20||
|29|4·4 Giếng khói|L|lava|744|282 · 15|tl than, bọ bazan, khỉ|M · 446 · 23||
|30|4·5 Vách lửa|S′|lava_deep|755|270 · 11|bọ bazan, tl than|L′ · 408 · 22||
|31|4·6 Lòng chảo|H|basalt|766|309 · 13|tl than, bọ bazan|M · 511 · 21||
|32|4·7 Tiếng gọi dưới đất|M|lava|777|257 · 14|bọ bazan, tl than|S · 388 · 19||
|33|4·8 Lồng trên miệng núi|T′|lava_deep|788|282 · 13|tl than, bọ bazan|—|cứu Gầm|
|34|4·9 Rừng đá thuỷ tinh|L′|basalt|799|282 · 13|bọ bazan, tl than|M′ · 446 · 21||
|35|4·10 Dòng lửa đôi|S|lava|810|270 · 10|tl than, bọ bazan|L · 408 · 22||
|36|4·11 Hang tro nóng|H′|lava_deep|821|309 · 17|bọ bazan, tl than, dơi|M′ · 511 · 25||
|37|4·12 Bậc thang núi lửa|M′|basalt|832|257 · 16|tl than, bọ bazan|S′ · 388 · 21||
|38|4·13 Mạch dung nham|L|lava_deep|843|282 · 14|bọ bazan, tl than|M · 446 · 22||
|39|4·14 Cổng lửa|S′|lava|854|270 · 12|tl than, bọ bazan|L′ · 408 · 24||
|40|4·15 Tim Núi Lửa|H|lava_deep|865|309 · 14|bọ bazan, tl than|—|Đá Tim; trùm Hoả Gầm|
|41|5·1 Đất Xanh|L|green|911|289 · 13|lợn, khỉ, thằn lằn|—|quà 100/100|
|42|5·2 Suối trong|S′|green_river|922|276 · 9|lợn, khỉ, tl than|—||
|43|5·3 Đồi gió|M|green|933|263 · 13|tl than, lợn, khỉ, bọ bazan|—|đêm 1/3|
|44|5·4 Rìa rừng cháy|L′|green|944|289 · 15|tl than, bọ bazan, lợn|—|đêm 2/3|
|45|5·5 Cây cổ thụ|H|green_river|955|319 · 13|tl than, bọ bazan|—|đêm 3/3, trùm cuối|

Áp dụng chung (FACT):

- Nguy hiểm môi trường: ngày 14–25 than hồng rơi (`ash`, mỗi ~5 s), ngày 26–40 dung nham (`lava`, ~4,4 s). Ngày khác không có, trừ sự kiện "Bão tro".
- Từ ngày 2: một Lợn đầu đàn giữa ngày ở **mọi vùng** (khi không có lồng). Tốp quái kéo tới mỗi 9 s nếu quanh hero dưới 6 con.
- Quái đêm: đọc `nights.json` theo ngày/vùng (cố định). Ngày 1–4 bốn đợt khác nhau; vùng 2 có 8 mục, vùng 3 12, vùng 4 15, vùng 5 5.
- Sự kiện ngẫu nhiên (lái buôn, bão tro, trăng đỏ, làng hoang): chỉ ngày có chọn đường từ 18 trở đi, cách 3–5 ngày. ESTIMATE: ngày đủ điều kiện = 18, 20–24, 27–32, 34–39 (18 ngày) ⇒ khoảng 4–5 sự kiện cả chiến dịch.
- Ngày có chọn đường: 3; 7, 8, 10–12; 15–18, 20–24; 27–32, 34–39 = **27/45 ngày**. Ngày 41–45 không có lần nào.
- Kẹt ở trùm: thiếu Đá Tim thì `cn()` vượt độ dài vùng, `clampi` giữ lại **ngày cuối** (tên, bố cục, màu), chỉ seed đổi. Chặng 1 kẹt thì trả thẳng days[4] (seed 55, y hệt).

### 3.3. Kích thước, vật cản, mật độ

| Chỉ số | Giá trị | Nhãn, cách tính |
|---|---|---|
| Vùng đi được | x∈[−30,46], z∈[−30,30] + hành lang 18×16 m ≈ **4.850 m²**; phần có nội dung (x∈[−30,30]) 3.600 m² | ESTIMATE từ `_walls()` (tường dày 2–3 m) |
| Hero/đồ rơi bị kẹp | [−29,45] mỗi trục | FACT `inside()` |
| Tổng đường vẽ trên nền | A ≈ 188 m, B ≈ 234 m | ESTIMATE: tổng độ dài polyline. Đường **chỉ là sơn**, không chặn |
| Khung nhìn | ≈ 375 m² (rộng ~10–19 m, sâu ~26 m); phần có nội dung ≈ 10 khung | ESTIMATE: cam 18,6 m, pitch 59°, fov ngang 34°, 1080×1920, bỏ qua HUD che |
| Mỏ/cây | ngày 1: 6+24; thường 9–10+24; cộng tối đa 8 mỏ dân | FACT `_more`, `_work` |
| Mật độ mỏ | 34/3.600 ≈ **0,9 mỏ/100 m²** ≈ 3–4 mỏ/khung | ESTIMATE |
| Bán kính chặn | cây 0,45; đá nhỏ 0,66; đá lớn 0,88; lồng 0,9; rương 0,7 m | FACT |
| Tỷ lệ diện tích bị chặn | < 2% (≈35–45 m²) | ESTIMATE: Σπr² |
| Địa hình chặn đường | **không có** (suối lội được; viền nằm ngoài tường) | FACT `_river`, `_hedge` |
| Cự thú chiếm chỗ | nửa trục khoảng 6×8 m (Rùa) tới 6×15 m (Tê Tê, Rồng) | ESTIMATE từ `Turtle.half()` × `hunt` |
| Thời gian băng ngang 60 m | ≈ 12 s (4 m/s × 1,25, chưa thú cưỡi) | ESTIMATE |

Kết luận: vùng săn là **bãi phẳng trống**, khác nhau giữa các ngày chủ yếu ở màu nền, vị trí mỏ và cụm quái.

### 3.4. Cảm giác di cư (người chơi thấy gì giữa hai ngày)

FACT:
- Sáng: banner "Ngày N — Sáng: xây làng, rồi xuống đất". **Tên nơi chỉ hiện sau khi đã xuống** (`banner.emit(def.name, …)` trong `leave()`).
- Trên lưng: nền cuộn (0,5–0,9 m/s), 16 đồ vật hai bên trôi qua. `_under()` chỉ được gọi từ `_make_back()`, tức khi **đổi vùng/đổi cự thú/lưng rộng ra**; trong một vùng cảnh quanh lưng không đổi.
- Chặng 1: cảnh lưng không theo theme ngày (`land_look()` chỉ từ stage ≥3; stage 2 dùng nền hang).
- Đổi vùng: thoại trùm, cự thú mới, quà gỗ đá, nền/sương mới.
- Bản đồ 45 ngày có 5 tranh và ghim, nhưng phải tự bấm mở.
- Vùng săn: cự thú luôn bên đông, đi về phía bắc, hero luôn xuống ở cùng góc đông nam.
- Nhạc ngoài đất chỉ có `bgm_rung` cho cả 45 ngày.

Kết luận: di cư **đọc được ở mốc đổi vùng (4 lần)**, gần như không đọc được giữa hai ngày trong cùng vùng.

### 3.5. Mức lặp (định lượng)

| Phép đo | Kết quả |
|---|---|
| Bộ đường đi khác nhau | 2 (4 nếu tính lật). Cả 45 ngày lối an toàn: A 19, A′ 11, B 7, B′ 8 |
| Ngày 6–45 (40 ngày) theo (bố cục, lật) | chỉ **9 tổ hợp**, trung bình 4,4 lần/tổ hợp; L xuất hiện 6 lần (6,14,22,29,38,41), S′ 6 lần (7,15,23,30,39,42) |
| Trùng vị trí mỏ viết tay (≤3 m) | M↔S 7/9, M↔H 6/9, S↔H 8/10, **T↔L 10/10** ⇒ thực chất 2 kiểu rải mỏ A, B |
| Phần đồ nằm đúng toạ độ cũ | ≈ 70% (vd ngày 45: 223/319); ≈30% là 24 mỏ nhỏ theo seed |
| Số lần tối đa một (bố cục, lật) xuất hiện trong cùng vùng | vùng 2: 1 (không lặp); vùng 3: 2; vùng 4: 2 (15 ngày, theme luân phiên basalt/lava/lava_deep) |
| Endgame `free_def` an toàn | 5 bố cục × 2 (màu + lật khoá cùng chẵn lẻ) = **10 biến thể**; green_river/stream chỉ có ở lối nguy hiểm |

Trong một vùng, hai ngày liền nhau **không trùng y hệt**, nhưng khác biệt nhỏ: cùng hình chữ nhật, cùng 3 model mỏ (`env_chop_tree/rock/quartz`), cùng kiểu viền, 1–3 loại quái. Nghi vấn "lặp nhiều" được **xác nhận** ở cấp hình học.

### 3.6. Chọn tuyến hiện có

FACT: đã có. `RouteScreen` hai thẻ An toàn/Nguy hiểm, mở ngày 3, hiện số quái, gỗ đá, rương, sự kiện. Lối nguy hiểm được ép ≥1,35 lần máu quái, ≥1,5 lần đồ mọc sẵn, có rương; `test_rua.gd` kiểm luật này.

Điểm yếu:
- Vùng 2–4: hai lối **cùng tên, cùng theme**, chỉ thêm "· lối sâu"; khác bố cục nhưng người chơi không biết trước.
- Số "Gỗ, đá" trên thẻ **thiếu 24 mỏ rải thêm** (`loot_n` chỉ cộng `day.nodes`). Ví dụ ngày 7 thẻ ghi 139/208, thực mọc 211/328 (ESTIMATE).
- Lối an toàn không có rương; chọn lựa một chiều "thêm khó = thêm đồ". Sức chứa bao (30–240) thường nhỏ hơn tổng đồ, nên "nhiều đồ hơn" ít ý nghĩa nếu không đi nhiều chuyến (HYPOTHESIS, cần log bot).

### 3.7. Đặc trưng vùng hiện có

| Vùng | Hình ảnh | Cơ chế riêng | Thiếu |
|---|---|---|---|
| 1 Rừng Sỏi | 5 theme | dạy việc | — |
| 2 Hang Pha Lê | tối, phát sáng, quartz | quái bay, không có cơ chế địa hình (kịch bản có "đường hẹp dễ lạc": chưa làm) | cơ chế |
| 3 Đồng Tro | xám/đỏ, than | than hồng rơi | địa hình, điểm nhấn |
| 4 Tim Núi Lửa | bazan/lava | vệt lửa | 15 ngày cùng một cơ chế |
| 5 Đất Xanh | xanh | không có; quái lại là quái tro | bản sắc |

### 3.8. Seed, save, navigation, reroll

| Mục | Hiện trạng (FACT trừ khi ghi khác) |
|---|---|
| Bản đồ | `rng.seed = day.seed`, seed hoàn toàn từ dữ liệu/công thức ⇒ **tải lại không đổi map**; mọi người chơi, mọi lượt chơi lại thấy y hệt |
| Ngẫu nhiên toàn cục | tốp quái, vị trí nguy hiểm, rơi đồ (`kill_p`, `heart_p`), bậc đồ (`loot_gear`), ô được đồ (`gear_pick` shuffle), giãn cách sự kiện |
| Lưu | chỉ ghi ảnh chụp `_snap` lúc `commit()` (sáng, mốc trùm, dọn làng). `save()` giữa ngày ghi lại `_snap` cũ |
| `route` | bị đặt `""` mỗi lần `morning()` (cả khi mở lại game) ⇒ tải lại được chọn lại lối |
| Sự kiện | loại và ngày lưu trong `d.event`, `ev_bag`, `ev_next` trước `commit()` ⇒ tải lại không đổi |
| Reroll đồ | rương, rương làng hoang, lái buôn, đồ rơi dùng RNG toàn cục và không lưu giữa ngày ⇒ thoát rồi vào lại được quay lại (HYPOTHESIS về hành vi thực, cần thử trên máy) |
| Chuẩn bị trùm | `prep_def` dựng lại đúng map của ngày, bỏ rương; làm lại không giới hạn |
| Navigation | `AStarGrid2D` ô 0,5 m, lưới dò đường 100×100 m (~40.000 ô) cho mũi tên; quái ban ngày đuổi thẳng theo tầm nhìn (`clear_line`), không dùng navmesh |

### 3.9. Bảo đảm không bị chặn

Đã có (FACT): mỏ cạn thì gỡ khối chặn; `_spot_near` chỉ sinh quái nơi `clear_line`; `inside()` kẹp đồ rơi; mũi tên luôn chỉ về đuôi; hết giờ có chim cõng (mất 30%, không kẹt); Đá Tim/lồng chưa lấy thì còn ở các ngày sau; gục thì về làng.

Test tới được đích: ngày 1–5; 8 ngày hang cả hai lối (`_loi`); ngày đầu vùng 2 và 3; một bố cục ngày 2 với mọi theme (`_map_gon`). **Không tìm thấy** test quét đích vùng 3–5 (ngày 15–45), đa số bản lật và lối nguy hiểm của các vùng đó. `_more()` và vị trí đặc biệt không tự kiểm tra liên thông; rủi ro thấp vì gần như không có vật cản (ESTIMATE).

Mục tiêu sát nút (ESTIMATE): ngày 43 "gom 80 đá" trên bố cục M chỉ mọc khoảng 89 đá (57 viết tay + 8 mỏ nhỏ × 4), chưa kể mỏ dân và quái. Không chặn cốt truyện nhưng nên có kiểm tra tự động.

## 4. Dẫn chứng source

| Dẫn chứng | Nội dung |
|---|---|
| `game/scripts/turtle/zones.gd:37-59` | `hunt()`: seed, đường, nền, mỏ |
| `game/scripts/turtle/zones.gd:53-55` | ground, suối, `day.nodes + _more(day)` |
| `game/scripts/turtle/zones.gd:69-75` | 24 mỏ rải thêm |
| `game/scripts/turtle/zones.gd:99-104,163-164` | viền và tường cố định |
| `game/scripts/turtle/zones.gd:151-161` | suối lội được |
| `game/scripts/turtle/tribe.gd:66-69` | `needs_route` |
| `game/scripts/turtle/tribe.gd:70-93` | `cave_def`: seed, base, flip, rương |
| `game/scripts/turtle/tribe.gd:99-114` | `loot_n`, `_harder` |
| `game/scripts/turtle/tribe.gd:115-121` | `roll_event` |
| `game/scripts/turtle/tribe.gd:150-178` | `_day_def` (kẹt trùm → days[4]), `free_def` |
| `game/scripts/turtle/tribe.gd:39-44` | `enter_land` |
| `game/scripts/turtle/turtle_world.gd:189-199` | cảnh quanh lưng, `land_look` |
| `game/scripts/turtle/turtle_world.gd:225-248` | `_build_hunt`, prep, hazard |
| `game/scripts/turtle/turtle_world.gd:478-504` | `morning`: roll sự kiện, xoá route, commit |
| `game/scripts/turtle/turtle_world.gd:521-540` | `leave`: hỏi lối, banner tên nơi |
| `game/scripts/turtle/turtle_world.gd:829-861` | tốp quái, lợn đầu đàn |
| `game/scripts/turtle/turtle_world.gd:1069-1074` | `inside` |
| `game/scripts/turtle/route_screen.gd:17-20` | số liệu trên thẻ chọn đường |
| `game/scripts/progression/progress.gd:44-53` | `save`/`commit` qua `_snap` |
| `game/scripts/progression/progress.gd:293-327` | ngẫu nhiên đồ |
| `game/scripts/world/guide.gd:42-60` | lưới A* |
| `game/data/turtle.json` khoá `days`, `danger`, `risk`, `more`, `cave`, `lands`, `themes`, `events` | dữ liệu map |
| `game/tests/test_rua.gd:124-133,226-247,315-323,1010-1021` | phạm vi test tới đích |

## 5. Vấn đề phát hiện

| # | Vấn đề | Mức |
|---|---|---|
| V1 | 40/45 ngày tái dùng 5 bố cục, thực chất 2 kiểu đường và 2 kiểu rải mỏ | Cao |
| V2 | Không có địa hình/điểm nhấn: mọi ngày là cùng một bãi chữ nhật | Cao |
| V3 | Không thấy đã đi tới nơi mới giữa hai ngày; tên nơi hiện muộn | Cao |
| V4 | Hai lối ở vùng 2–4 trông giống nhau; số đồ trên thẻ sai thiếu | Vừa |
| V5 | Ngày 41–45 không chọn đường, không cơ chế, quái tro trên đất xanh | Vừa |
| V6 | Mọi người chơi, mọi lượt chơi lại giống hệt; endgame 10 biến thể | Vừa (sau Alpha) |
| V7 | Reroll đồ bằng cách thoát game | Thấp–vừa |
| V8 | Chưa có test quét 45 ngày tới đích | Vừa (khi đổi map) |
| V9 | Khóa theme `walls`, `bush`, `logs` không còn được đọc; `free.themes` không tới được | Thấp (dọn dữ liệu) |

## 6. Nguyên nhân

- Vùng 2–5 được dựng bằng cách "mượn bố cục + đổi màu + lật" để ra nhanh nội dung (chú thích ở `tribe.gd:70`).
- Quyết định 28/12 (cây đá nào cũng khai thác được, giảm lag) bỏ toàn bộ đồ trang trí trong vùng, nhưng chưa có loại "điểm nhấn" thay thế.
- "Đường đi" trong JSON chỉ tô nền nên đổi đường không đổi cách chơi.
- Cảnh quanh lưng gắn với vùng, không gắn với ngày.

## 7. Phương án cải tiến (toàn bộ PROPOSAL)

### 7.1. So sánh ba phương án

| Tiêu chí | A. Map cố định có biến thể | B. Bán ngẫu nhiên từ mảnh thiết kế sẵn | C. Procedural sâu |
|---|---|---|---|
| Cách làm | Viết thêm bố cục tay, gán cứng từng ngày | Khung đường + chỗ neo + điểm nhấn viết tay; lịch ngày cố định nhịp, seed chọn chi tiết | Sinh địa hình, đường, vật cản bằng thuật toán |
| Chống lặp | Vừa: hết bản viết tay là lặp | Cao: khung × lật × điểm nhấn × trọng tâm đồ | Cao trên giấy, dễ "khác mà như nhau" |
| Kiểm soát độ khó/kinh tế | Tốt nhất | Tốt (tổng đồ, máu quái chốt theo ngày) | Khó, cần cân bằng lại (B5) |
| Công sức | M (nhiều dữ liệu tay) | M | L+ |
| Asset mới | 0 | 0 | có thể cần địa hình mới |
| Rủi ro kẹt/lag | Thấp | Thấp, kiểm được bằng test | Cao trên mobile |
| Hợp quyết định "không trang trí" | Có | Có | Dễ vi phạm |

### 7.2. Đề xuất: B (bán ngẫu nhiên), làm theo hai bậc

**Bậc 1 (trước Alpha, chủ yếu dữ liệu):**
1. Thêm 4 khung đường vào JSON: C "vòng cung", D "chạc ba", E "hai bờ suối", F "bãi giữa" (cùng A, B hiện có ⇒ 6 khung, 12 với lật). Mỗi khung có 8–12 chỗ neo (cụm quái, mỏ lớn, điểm nhấn). Chỉ lật bắc–nam vì cự thú luôn ở phía đông.
2. Mỗi ngày một **điểm nhấn** làm bằng thứ tương tác được hoặc nằm phẳng trên nền: rừng dày (nhiều cây chặt được), mạch quartz/đá lớn, suối/hồ (shader sẵn), làng hoang (`_ruin`), ổ quái, quầy lái buôn, khe lửa (dùng `Hazard` lava khoanh một dải), giếng hơi (`env_steam_vent`, hiện chưa dùng).
3. Mỗi ngày một **trọng tâm đồ** (gỗ / đá / cân / quái): đổi tỷ lệ 24 mỏ rải thêm; giữ tổng đồ như bảng hiện tại để không đụng kinh tế.
4. Báo nơi đến ngay buổi sáng (banner kèm tên) và đổi màu nền/đồ trôi quanh lưng theo theme hôm đó.

**Bậc 2 (sau Alpha):** seed riêng mỗi bản lưu chọn chỗ neo và điểm nhấn trong bộ cho phép; áp cho endgame.

Không làm C.

### 7.3. Chọn tuyến: cải tiến cái đã có

Giữ 2 thẻ, không thêm màn, không thêm lựa chọn thứ ba.
- Hai lối là **hai nơi khác tên, khác theme hoặc điểm nhấn** (ví dụ "Hồ pha lê" và "Mạch quartz").
- Mỗi thẻ thêm một icon điểm nhấn và icon trọng tâm đồ (tái dùng icon có sẵn), bớt chữ.
- Sửa số "Gỗ, đá" tính cả mỏ rải thêm.
- Ngày 41–42 mở lại chọn đường; 43–45 giữ một lối.
- Sau Alpha: lối đã chọn ảnh hưởng nhẹ ngày sau (ví dụ vào "làng hoang" thì mai gặp lái buôn).

### 7.4. Đặc trưng từng vùng

| Vùng | Luật hình ảnh | Luật chơi | Điểm nhấn |
|---|---|---|---|
| 1 | sáng, nhiều cây | an toàn, dạy | suối, trảng, vực đá |
| 2 | tối | mỏ quartz sáng dẫn lối; đồ giàu ở cuối nhánh | hồ ngầm, rừng pha lê, ổ bọ, cổng pha lê (`env_crystal_arch`) |
| 3 | tro | than hồng; vài ngày "lặng gió" không có | rừng cháy (nhiều gỗ), làng hoang, suối cạn |
| 4 | đỏ đen | khe lửa theo dải, giếng hơi theo nhịp; luân phiên để 15 ngày không một kiểu | obsidian/đá lớn, cổng lửa |
| 5 | xanh | không nguy hiểm, nhiều đồ; quái tàn lửa chỉ ở ngày 43–45 | suối trong, cổ thụ (rừng dày) |

### 7.5. Seed, save, chống reroll

- `day_def` là hàm thuần của (world_seed, ngày, lối). Thêm `rua.seed`; bản lưu cũ thiếu khóa ⇒ 0 = hành vi hiện tại. **Đụng cấu trúc save**, chỉ làm ở B4.3.2 sau khi duyệt.
- Phần thưởng ngẫu nhiên (rương, lái buôn, làng hoang): RNG cục bộ seed = hash(seed, ngày, nguồn) ⇒ tải lại ra đúng món cũ. Đồ rơi từ quái giữ nguyên.
- Không cần commit giữa ngày; giữ luật "lưu mỗi sáng". Chọn lại lối sau khi tải lại chấp nhận được nếu thưởng đã cố định.
- Lưu ngày dựng map theo mã khung/điểm nhấn trong JSON, không lưu toạ độ.

### 7.6. Bảo đảm không bị chặn

1. Test headless quét 45 ngày × lối × (vài seed): mọi mỏ, rương, lồng, Đá Tim, ổ, quầy, cụm quái có đường A* tới từ đuôi và quay về.
2. Test dữ liệu: mục tiêu "gom gỗ/đá N" ≤ 70% lượng mọc sẵn đúng loại.
3. Lúc dựng: đích bắt buộc không có đường thì dời về chỗ neo gần nhất đi được (dùng `guide.path` sẵn có).
4. Luật dữ liệu: nguy hiểm không phủ đĩa bán kính 4 m quanh đuôi, lồng, Đá Tim; địa hình không chặn kín (chỉ làm chậm hoặc gây sát thương).
5. Luôn chừa làn cự thú x∈[30,46].

### 7.7. Ví dụ hành trình 1–45 theo phương án

Khung A–F (+′ lật). Cột "trọng tâm": G gỗ, Đ đá, C cân, Q quái. Sự kiện cốt truyện và quái giữ như hiện tại.

| Ngày | Vùng, nơi | Khung | Điểm nhấn | TT | Lối hai (nếu có) |
|--|--|--|--|--|--|
|1|R1 Bìa rừng|A|bãi cỏ mở|G|—|
|2|R1 Mỏ đá cũ|C|mạch đá|Đ|—|
|3|R1 Lối ven suối|E|suối|C|Lối đá lở (B)|
|4|R1 Trảng Tê Giác|B|trảng + lồng|C|—|
|5|R1 Vực Đá Tim|F|Đá Tim|C|—|
|6|R2 Cửa hang|D|cổng pha lê|Đ|—|
|7|R2 Hang dơi|C|rừng nấm/cây hang|G|Khe dơi (A′)|
|8|R2 Đường hầm lợn|E′|bầy lợn lớn|Q|Mạch quartz (D′)|
|9|R2 Tổ bọ chúa|B′|ổ bọ + lồng|C|—|
|10|R2 Hồ pha lê|E|hồ ngầm|C|Rừng pha lê (F)|
|11|R2 Rừng tinh thể|A|cụm quartz|Đ|Làng thợ mỏ bỏ hoang (C′)|
|12|R2 Khe tối|D′|đồ giàu cuối nhánh|G|Hang sâu (B)|
|13|R2 Ngai Thạch Vương|F′|Đá Tim, ổ quái|C|—|
|14|R3 Mép Đồng Tro|A′|cổng đá cháy|G|—|
|15|R3 Rừng cháy|C|rừng cháy dày|G|Bãi than (D)|
|16|R3 Đồi than hồng|F|bão tro dày|Đ|Sườn khuất (E′)|
|17|R3 Khe bazan|D|khe lửa một dải|Đ|Đường vòng (A)|
|18|R3 Bãi xương cháy|B|bầy đông|Q|Làng hoang (C′)|
|19|R3 Hang ổ đầu đàn|F′|lồng|C|—|
|20|R3 Suối đã cạn|E|lòng suối khô|C|Rừng cháy sâu (D′)|
|21|R3 Sườn đồi khói|C′|giếng hơi|Đ|Trảng tro (B′)|
|22|R3 Vết nứt đầu tiên|D′|khe lửa|Đ|Gỗ sót (A′)|
|23|R3 Rừng cột đá|A|mạch đá lớn|Đ|Bãi lợn (F)|
|24|R3 Trước nhà Gùm|E′|làng của Gùm|Q|Lối sau (C)|
|25|R3 Sân nhà Gùm|F|Đá Tim|C|—|
|26|R4 Chân núi lửa|C′|cổng lửa nhỏ|C|—|
|27|R4 Đường dung nham|E|sông lửa (hazard dải)|Đ|Bờ đá (A)|
|28|R4 Cầu đá đen|D|hai khe lửa|Q|Vòng xa (B′)|
|29|R4 Giếng khói|F|giếng hơi|Đ|Rừng khô (C)|
|30|R4 Vách lửa|A′|khe lửa|C|Mỏ obsidian (D′)|
|31|R4 Lòng chảo|F′|bầy tụ giữa|Q|Mép chảo (E′)|
|32|R4 Tiếng gọi dưới đất|B|làng hoang|C|Lối tắt (C′)|
|33|R4 Lồng miệng núi|D′|lồng|C|—|
|34|R4 Rừng đá thuỷ tinh|C|quartz đen|Đ|Gỗ cháy (A)|
|35|R4 Dòng lửa đôi|E′|hai dải lửa|C|Bãi xương (F)|
|36|R4 Hang tro nóng|B′|ổ quái|Q|Mạch sâu (D)|
|37|R4 Bậc thang|A|giếng hơi theo nhịp|Đ|Đường cũ (E)|
|38|R4 Mạch dung nham|F|mạch đá lớn|Đ|Khu rừng sót (C′)|
|39|R4 Cổng lửa|D|cổng lửa|Q|Lối hẹp (B)|
|40|R4 Tim Núi Lửa|F′|Đá Tim|C|—|
|41|R5 Đất Xanh|A′|đồng cỏ|C|Bờ rừng (C)|
|42|R5 Suối trong|E|suối trong|G|Đồi hoa (D)|
|43|R5 Đồi gió|C′|bãi đá trắng|Đ|—|
|44|R5 Rìa rừng cháy|B|khe lửa tàn|Q|—|
|45|R5 Cây cổ thụ|F|rừng dày quanh cổ thụ|C|—|

Mục tiêu kiểm được: không hai ngày liền cùng khung; mỗi (khung, lật, điểm nhấn) xuất hiện tối đa một lần trong một vùng.

## 8. Ưu, nhược điểm (phương án đề xuất)

Ưu: giảm lặp thấy rõ mà không cần model mới; giữ nguyên tổng đồ, máu quái, save cốt truyện; kiểm bằng test; hợp "chơi một tay" và "mỗi ngày một nơi khác".

Nhược: vẫn là bãi phẳng cùng kích thước; phải viết tay 4 khung + bảng 45 dòng; điểm nhấn phẳng tạo khác biệt ít hơn địa hình thật; thêm nhánh code trong `zones.gd`.

## 9. Chi phí

| Hạng mục | Cỡ | Lý do / file |
|---|---|---|
| Sửa số đồ trên thẻ lối | S | `tribe.gd` (`loot_n`/thẻ), 1 assert test |
| Banner tên nơi buổi sáng + màu lưng theo theme | S | `turtle_world.gd` (`morning`, `_under`); không màn mới |
| Test quét 45 ngày | S–M | `tests/`, 1 file; chạy lâu vì nạp model |
| 4 khung đường + chỗ neo | M | `turtle.json` (~4 khối, mỗi khối ~60 dòng), `cave_def` chọn khung theo ngày; test lối nguy hiểm |
| Bảng điểm nhấn + trọng tâm 45 ngày | M | `turtle.json` (~40 ngày), `zones.gd` (~5 hàm dựng), tái dùng `_ruin`, `_trader`, `_river`, `Hazard` |
| Hai lối khác tên/theme, icon trên thẻ | M | `turtle.json` (tên lối), `route_screen.gd`, test tràn chữ |
| Seed theo save + RNG thưởng | M | `save_store.gd` (mặc định), `tribe.gd`, `turtle_world.gd`, `progress.gd`; cần review vì đụng save |
| Procedural sâu (không đề xuất) | L | viết lại dựng cảnh, navigation, cân bằng |

## 10. Asset hiện có tái sử dụng được

Model (`game/assets/models/env/`): `env_steam_vent.glb` (chưa dùng trong code turtle), `env_obsidian`, `env_ley_pillar`, `env_crystal_tree`, `env_crystal_arch`, `env_monolith`, `env_quartz`, `env_basalt_spire`, `env_lava_wall`, `env_burnt_trunk`, `env_hollow_log`, `env_boss_gate`, `env_gate_keystone`, `env_checkpoint`, `env_welcome_sign`, `env_chest`, `env_cage`, `env_chief_tent`/`env_storage_hut`/`env_fence` (làng hoang), `cur_stall`, `env_chop_tree/rock/quartz`.
Shader: `rua_river.gdshader`, `rua_ground.gdshader`, `ground.gdshader`.
UI: `ui/art/map_1..5.png`, `ui/icons2/ev_ash.png`, `ev_moon.png`, `ev_ruin.png`, `ev_trader.png`.
Lưu ý: model đặt trong vùng săn mà không khai thác được phải là điểm nhấn có việc (cổng, lồng, rương, hazard), không phải trang trí.

## 11. Asset mới thực sự cần

Bắt buộc: **không**. Nên có (sau Alpha): 3–4 bản nhạc/ambient theo vùng (hiện chỉ `bgm_rung`); 2–3 decal nền (khe nứt, vũng nước, xương); 1 biến thể mỏ quý (obsidian dạng khai thác được, theo kiểu `env_chop_*`).

## 12. Tác động gameplay, kinh tế, tiến trình

- Gameplay: đường chạy và điểm đến thay đổi theo ngày; lựa chọn lối có lý do ngoài "nhiều đồ hơn".
- Kinh tế: giữ tổng đồ và hệ số theo ngày; trọng tâm gỗ/đá làm lệch thu nhập từng ngày, cần chặn biên (gỗ 35–65% như `_more` đang làm). Điểm nhấn có rương/mạch quý **không được** thêm nguồn đồ ngoài bảng khi chưa duyệt.
- Tiến trình: cốt truyện, ngày trùm, ngày cứu người không đổi. Mở lại chọn đường ngày 41–42 tăng nhẹ đồ nếu chọn lối nguy hiểm (B4.5 kiểm).
- Số đo bot/đêm cũ về đồ mỗi ngày có thể lệch sau đổi vị trí mỏ (quãng đường khác): B4.5 đo lại ngắn.

## 13. Rủi ro kỹ thuật

- Khung mới đặt đích sát cự thú to (Tê Tê, Rồng dài ~30 m) hoặc quá xa so với giờ ngày: test phải chạy với cả 6 cự thú.
- `_more` phụ thuộc đường đi: đường ngắn có thể không đủ 24 chỗ (vòng lặp dừng ở 900 lần thử, ra ít mỏ hơn).
- Đổi số lần gọi RNG trong `hunt()` làm đổi bố trí mỏ của mọi ngày.
- Node/draw call: `_map_gon` chặn < 700 node; hazard dải lửa và rừng dày phải trong ngưỡng.
- Test cũ gắn tên/luật (`danger.name`, "ngày hang c chọn lối", tỷ lệ lối) phải cập nhật.
- `fresh(d≥6)` trong test tự vào chặng 2 ngày 1 (`enter_land`), dễ tưởng đang test ngày d: viết test quét phải đặt `ch*` rõ ràng.

## 14. Đề xuất ưu tiên

| Việc | Khi nào |
|---|---|
| Sửa số đồ trên thẻ; tên nơi buổi sáng; test quét 45 ngày | Trước Alpha |
| 4 khung đường, điểm nhấn + trọng tâm theo ngày, hai lối khác nơi | Trước Alpha (lõi của chống lặp) |
| Cơ chế vùng 2 và đa dạng nguy hiểm vùng 4 | Trước Alpha nếu còn sức, ưu tiên sau khung |
| Cố định RNG thưởng (chống reroll), seed theo save | Sau Alpha |
| Endgame nhiều biến thể, chuỗi ảnh hưởng lối | Sau Alpha |
| Cân lại đồ theo quãng đường và trọng tâm | B5 |
| Procedural sâu; thêm màn chuyển ngày; lựa chọn tuyến thứ ba | Bỏ |

## 15. Quyết định cần chủ dự án duyệt

| ID | Vấn đề | Lựa chọn | Đề xuất |
|---|---|---|---|
| MAP-1 | Cách chống lặp | A cố định + biến thể / B bán ngẫu nhiên / C procedural | B, bậc 1 trước Alpha |
| MAP-2 | Điểm nhấn không khai thác được trong vùng săn (cổng, giếng hơi, khe lửa) có trái luật "không trang trí"? | cho phép nếu có tương tác hoặc nằm phẳng / chỉ đồ khai thác | cho phép nếu có việc hoặc phẳng |
| MAP-3 | Hai lối vùng 2–4 | giữ cùng nơi / hai nơi khác tên và điểm nhấn | hai nơi khác |
| MAP-4 | Chọn đường ở Đất Xanh | giữ không / mở ngày 41–42 | mở 41–42 |
| MAP-5 | Báo nơi đến và đổi cảnh lưng theo ngày | không / banner + màu, không màn mới | làm |
| MAP-6 | Seed riêng mỗi bản lưu (thêm khóa save) | không / trước Alpha / sau Alpha | sau Alpha |
| MAP-7 | Reroll đồ bằng tải lại | chấp nhận / cố định RNG rương–lái buôn | cố định, sau Alpha |
| MAP-8 | Nguy hiểm vùng 4 | giữ lava suốt 15 ngày / xen giếng hơi và ngày lặng | xen kẽ |
