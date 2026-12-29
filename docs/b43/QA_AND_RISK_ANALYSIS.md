# B4.3.1 — Agent F: QA, Architecture & Risk

## 1. Baseline SHA

`65bcf4a60535d7fd66f05ba711243eef577dba67` (bản chụp chỉ đọc).

## 2. Phạm vi

- Phản biện năm báo cáo A–E, tự kiểm lại dẫn chứng trong source. Không chạy Godot, test, bot, bộ đo; không sửa gì.
- Mọi nhãn **FACT** ở mục exploit nghĩa là "đọc code thấy đúng", **chưa tái hiện bằng chạy game**.
- Mức: **P0** chặn (không bắt đầu B4.3.2 hoặc không build Alpha được) · **P1** xử lý trước Alpha · **P2** B5 hoặc sau Alpha · **P3** tuỳ chọn.
- Ghi chú của Lead được áp dụng: coach câm là chủ ý; chạm kỹ năng/vũ khí giữ nguyên; tính năng mới nằm trong cột nút hoặc màn có sẵn.

## 3. Hiện trạng thực tế

### 3.0. Nhiệm vụ → mục trả lời

| Nhiệm vụ | Mục | Nhiệm vụ | Mục |
|---|---|---|---|
| 1 Review A–E | 5.1, 5.2 | 8 Backlog B4.1/B4.2 | 3.2 |
| 2 Mâu thuẫn | 5.3 | 9 Hiệu năng | 3.4 |
| 3 Dependency, file chung | 7.1 | 10 Nguy cơ node/VFX/quái | 13 |
| 4 Kiến trúc | 3.1 | 11 Nghiệm thu, test | 7.4 |
| 5 Interface | 7.2 | 12 Tích hợp Multi-Agent | 7.5 |
| 6 Save, migration, rollback | 7.3 | 13 Ownership | 7.6 |
| 7 Exploit | 5.4 | 14 Tồn đọng B3.2 | 3.3 |

### 3.1. Kiến trúc Godot (FACT, đếm trên bản chụp)

| File | Dòng / KB | Dòng dài nhất | Trách nhiệm đang gánh |
|---|---|---|---|
| `game/scripts/turtle/turtle_world.gd` | 1.164 / 90 | 513 ký tự (77 dòng > 200) | dựng lưng và vùng săn, pha ngày, đêm, quái tốp, nhặt đồ, cứu người, xây, chống kẹt, công trình bắn |
| `game/scripts/progression/progress.gd` | 704 / 45 | 330 | ví, save/commit, vũ khí, trang bị, thú, đồ cự thú, cửa hàng, rương, chỉ số |
| `game/scripts/turtle/tribe.gd` | 399 / 28 | 350 | luật ngày, bản đồ (`cave_def`, `free_def`), sự kiện, đêm, công trình, dân |
| `game/tests/test_rua.gd` | 1.137 / 176 | – | gần như toàn bộ regression chế độ rùa |

| Khía cạnh | Đánh giá |
|---|---|
| Mật độ dòng | Nhiều lệnh một dòng: hai agent sửa hai việc khác nhau trên cùng dòng là xung đột, diff khó review. Đây là rủi ro merge lớn nhất, lớn hơn số dòng |
| Static state | `Tribe`, `Tasks` là lớp toàn `static` đọc/ghi thẳng `Progress.s.rua` (autoload). Dễ test, nhưng không có ranh giới: nơi nào cũng ghi được save. `ShopScreen.sub`, `KitScreen.sub`, `Projectile._shots`, `Warm._fx` sống suốt phiên |
| Tín hiệu | `TurtleWorld` → `TurtleMain` qua signal (`say`, `night_done`, `ask_route`…), sạch. `Progress` phát `loot/toast/stats_changed`. Phần còn lại gọi trực tiếp |
| Lưu | `_snap` là ảnh chụp toàn bộ; `save()` chế độ rùa ghi `_snap`, không ghi `s` (`progress.gd:44-48`). Hàm nào muốn bền giữa ngày phải tự chép (`settle`, `buy_pack`): mẫu dễ sai, xem E12 ở 5.4 |
| Tra cứu cứng theo id | `match e.kind` cho đồ rơi và `Data.turtle.tables[e.kind]` (`turtle_world.gd:1041-1047`); kind mới thiếu bảng là lỗi script |
| Dữ liệu sinh | `weapons.json` ← `tools/vu_khi.py`; `gear.json` ← `tools/trang_bi.py`; `beasts.json`, `mounts.json`, và bộ `vung_moi.py` (`turtle`, `buildings`, `enemies`, `map`, `nights`, `unlocks`) có generator **đã khoá** (`REVIEW_GUIDE.md` mục 3). Sửa JSON bị khoá = sửa tay; sửa `weapons/gear.json` phải qua script |

PROPOSAL: không tái cấu trúc lớn trước Alpha. Chỉ áp luật "tính năng mới = file mới + móc gọi 1 dòng do owner chèn".

### 3.2. Backlog B4.1/B4.2 ở baseline

| Mục (`GAME_PROGRESSION_AND_BALANCE.md` 14.7, 15.7) | Trạng thái (FACT đọc code/tài liệu) | Mức |
|---|---|---|
| Mở rương rồi thoát để đổi kết quả | **Còn**, và áp cho mọi rương (xem E1) | P1 trước khi bán thật; P2 cho Alpha |
| Vòng lời rương gỗ | **Đã đóng** bằng trần hoàn (`test_b42`) | – |
| Ngày thường chỉ lưu buổi sáng | **Còn** (chủ ý), kéo theo E13 | P2 |
| Vùng 5: hạ trùm rồi lều sập vẫn tính thua | **Còn**: `turtle_world.gd:693` chỉ cứu khi `boss_due()`, mà `boss_due()` loại `siege()` | **P1** (mất chiến thắng cuối game) |
| Chưa người chơi thử, chưa đo trên điện thoại | **Còn** | P1 |
| XP, Vỏ Sò cộng dồn khi đánh lại trùm | **Còn** (`:713` commit khi thua) | P2 |
| Lõi cày qua lượt chuẩn bị | **Còn**, rẻ hơn mô tả (E3) | P2 |
| Mua gần cấp 10 vẫn lỗ một phần | Còn (cân bằng) | P3 |

### 3.3. Tồn đọng B3.2 (FACT: `docs/B3_WEAPON_BALANCE_IMPLEMENTATION.md`)

| Vấn đề | Số đã đo | Mức | Ghi chú |
|---|---|---|---|
| Tụt DPS khi tiến hoá 50→51 | Ná, Cung −29–44% khi vây 50; ~−10% nhóm 5 không bàn | **P1 (cần quyết)** | Người chơi vừa trả Lõi để yếu đi; Alpha chạy trước B5 nên leader sẽ gặp |
| Tụt 70→71 | Ống thổi −15–29%, Lao −14% | P2 | Gặp muộn |
| Nỏ 40→41 (có từ trước); Nỏ bậc 7 nhóm 5 | −11–23%; ~−7% | P2 | |
| Lửa tháp, chòi, cự thú không còn ăn lực hero | 44 → 5 mỗi nhịp (ví dụ Lao bậc 8); chưa đo tác động đêm | **P1 đo ngắn** | Không biết vùng 3–5 khó lên bao nhiêu |
| Nguồn trạng thái | Mỗi nguồn giữ lực riêng, lấy mạnh nhất, không cộng dồn (`combat/status_set.gd` `apply`, `strength`) | P3 | Hiệu ứng mới ở B4.3 phải truyền `ngam` đúng nguồn (mặc định 1,0: `combat/health.gd` `hit`) |
| Số đêm sau B3.2 | **Không có** | **P1** | Mọi số đêm trong tài liệu là trước B3.2; không được dùng làm nền cho A–D |
| D5, D6, D7, D9, mô tả bậc 5/7 | Chưa làm | P2 | |

Không đề nghị chạy bộ đo dài. "Đo ngắn" = vài đêm trùm và đêm cuối vùng trong B4.5, có timeout và ghi từng phần.

### 3.4. Hiệu năng mobile

| Có | Chưa có |
|---|---|
| `tests/perf_rua.gd`: FPS, khung chậm nhất, draw call, tam giác; 3 cảnh (đêm trùm ngày 5, đêm 4, ban ngày), Cụ Rùa, 4 công trình cấp 3 | **Không tìm thấy số đo nào đã lưu** trong `docs/` hay `docs/do_can_bang/` |
| Mục tiêu GDD: 30 FPS máy thấp, 60 tầm trung (`docs/FULL_GAME_ART_BIBLE_V0.2.md:53`) | Đo trên điện thoại/trình duyệt di động; bộ nhớ; thời gian nạp; dung lượng gói |
| Chặn node < 700 (`test_rua.gd:1020`) | Chỉ trên bố cục `days[1]` với các theme; không có cho vùng săn từ vùng 2, không có cho lưng làng |
| `gl_compatibility`, `physics_interpolation=false` (`project.godot`) | – |

FACT: cảnh nặng nhất chưa hề được đo: `nights.json` có đêm tới **66 quái** (vùng 3–4, trước hệ số `nest_grow`, trần nhân 2,5 ở `_grown`), cộng 14 công trình, cự thú 3–6, đồ cự thú. `perf_rua` dừng ở ngày 5.
**P1**: một lượt đo thiết bị thật (ngày 25, 40, 45) trước khi thêm nội dung, làm mốc so.

## 4. Dẫn chứng source

| # | Nhận định | Vị trí (dưới `game/scripts/`) |
|---|---|---|
| S1 | `save()` chế độ rùa ghi `_snap` | `progression/progress.gd:44-48` |
| S2 | `settle` trừ Ngọc trên `_snap`, kẹp 0, giữ `own` | `progression/progress.gd:480-485` |
| S3 | `take_gift`, `Tasks.night_take` không commit | `progression/progress.gd:660`; `turtle/tasks.gd:51` |
| S4 | Thua đêm thường, sập lều ba đêm cuối: không commit | `turtle/turtle_world.gd:711-713` |
| S5 | Commit giữa ngày khi lên lưng ngày trùm | `turtle/turtle_world.gd:559-561` |
| S6 | Lều chết → `end_night(false)` | `turtle/turtle_world.gd:202`, `:693` |
| S7 | `new_mounts` đổi sang bậc cao hơn | `progression/progress.gd:577-582` |
| S8 | `loot_n` dùng cho cả thẻ chọn đường lẫn hệ số lối dữ | `turtle/tribe.gd:99-113`; `turtle/route_screen.gd:20` |
| S9 | `needs_route` quyết luôn sự kiện | `turtle/tribe.gd:66-69`, `:115-121` |
| S10 | `validate`: khoá cấp một lấy theo `fresh()`, khoá con trong dict được giữ; version lạ trả rỗng | `save/save_store.gd:92-105` |
| S11 | Coach câm chủ ý | `turtle/turtle_coach.gd:3-8` |
| S12 | `_hsol.pop_back()` sau khi đã `_unblock` lồng | `turtle/turtle_world.gd:893-896` |
| S13 | Bảng phần test và các kiểm có thể vỡ | `../tests/test_rua.gd:1020`, `:1051`, `:1077` |
| S14 | Regression đã cách ly `XDG_DATA_HOME` mỗi phần | `docs/do_can_bang/b32/script/reg.sh` |

## 5. Vấn đề phát hiện

### 5.1. Review đề xuất A–E

Đ = đồng ý · ĐK = đồng ý có điều kiện · PĐ = phản đối.

| ID | Đề xuất | KQ | Lý do, điều kiện |
|---|---|---|---|
| A1 | Map bán ngẫu nhiên (B), không procedural sâu | Đ | Test được, không cần asset |
| A2 | 4 khung đường + bảng 45 ngày (khung, điểm nhấn, trọng tâm) + đổi tên 27 lối hai | ĐK | Quá rộng cho trước Alpha: ~45 dòng dữ liệu tay + ~27 tên mới, mỗi dòng phải qua test tới đích. Làm 2 khung trước; bảng điểm nhấn chỉ cho loại dựng được bằng hàm có sẵn (`_ruin`, `_trader`, mỏ) |
| A3 | Điểm nhấn "khe lửa một dải" | PĐ (trước Alpha) | `hunt` chỉ có **một** `Hazard` lấy từ `def.hazard`; sự kiện `ash` ghi đè `hazard` (`tribe.gd:127`), `Hazard._aim` nhắm quanh hero, không có chế độ dải cố định. Đây là code mới, không phải dữ liệu |
| A4 | Sửa số "Gỗ, đá" trong `loot_n` | PĐ như viết | `_harder` dùng `loot_n` để tính `mult` lối dữ (S8): sửa `loot_n` là đổi kinh tế. Chỉ cộng phần mỏ rải ở `route_screen` |
| A5 | Banner tên nơi buổi sáng | Đ | Banner sẵn, chỉ đổi phụ đề |
| A6 | Đổi màu lưng theo theme mỗi ngày | ĐK | `_under()` chỉ được gọi trong `_make_back()` (`turtle_world.gd:151`) và thêm node; gọi mỗi ngày phải gỡ bản cũ, nếu không rò node. P3 |
| A7 | Mở chọn đường ngày 41–42 | ĐK | Qua `needs_route` là mở luôn sự kiện ở vùng 5 (S9); ngày 42 có thể rơi `ash` lên Đất Xanh. Cần quyết cả hai cùng lúc |
| A8 | Seed theo bản lưu, RNG thưởng | ĐK | Seed map: sau Alpha. RNG thưởng: xem 5.4, chỉ seed tỉ lệ là chưa đủ |
| A9 | Test quét 45 ngày tới đích | Đ, **làm đầu tiên** | Phải chạy với cả 6 cự thú (bề rộng chiếm chỗ khác nhau) |
| B1 | Rương cho lối an toàn và vùng 5 | ĐK | Chỉ theo ngân sách E (thay mỏ, không cộng). Rương hiện cho `loot_weapon` + trang bị, đem sang lối an toàn là tăng Lõi |
| B2 | Sự kiện mở ngày 8, tách khỏi `needs_route` | ĐK | Lý do gắn là "báo trước được". Tách ra thì ngày không chọn đường phải có icon báo; lái buôn/di tích sẽ đè ngày cứu người, trùm nếu không loại trừ. Đổi kinh tế (E ước 5,7 → 7–8 lần) |
| B3 | Đầu đàn theo vùng | ĐK | Dùng lại `stone_rhino`, `beetle_queen`… thì `_loot` cho 2 cấp thay vì 1 (`turtle_world.gd:1042-1043`) và trùng quái canh lồng. Kind mới phải thêm `tables`, `enemies`, nhánh `match` |
| B4 | 2–3 điểm hẹn loại trừ nhau | PĐ trước Alpha | Chưa có số chứng minh thời gian chỉ đủ 2/3; "icon mép màn kèm số mét" thêm chữ lên màn chơi. Một điểm mỗi ngày là đủ |
| B5 | Luật farm riêng mỗi vùng; quái hiếm; sổ quái | PĐ trước Alpha | Chi phí M–L, không thuộc yêu cầu Alpha |
| B6 | Việc ngày thứ ba gắn địa điểm | ĐK | `Tasks._extra` chọn theo `(day-1) % n` và lưu trong `mis`; đổi danh sách giữa ngày chơi dở phải giữ `mis.extra` cũ hợp lệ |
| C1 | (a) nguồn có đặc sản (ưu tiên ô) | ĐK, P2 | `gear_pick` đang cân bằng 4 ô; ưu tiên ô làm lệch, thêm chữ trên bản đồ. Lợi ích cảm nhận thấp |
| C2 | (a+) biến thể + mảnh trước Alpha nếu kịp | PĐ trước Alpha | Thêm nội tại vào `projectile.gd` khi D2/D3 còn chưa đo đêm; "không mạnh hơn hẳn" không kiểm được khi nền chưa đo. Sau Alpha |
| C3 | Giới hạn rương gỗ theo ngày | ĐK | Ngày trong game ~2 phút nên giới hạn N/ngày ít tác dụng; `test_b42` đang mở 500 rương qua `open_chest`, giới hạn phải đặt ở màn/nút hoặc cập nhật test. P2 |
| C4 | `VERSION 4` cho kho nhiều món | PĐ | Hạ phiên bản sẽ **ghi đè mất save** (7.3) |
| C5 | Giữ viền = bậc | Đ | |
| D1 | Sửa tự đổi thú làm chậm | Đ, P1 | Đã kiểm: đúng (S7). Kéo theo đổi kỳ vọng `test_rua.gd:1051` |
| D2 | Sửa lợi thế Dê Núi | Đ, P1 | `hazard.gd` `_hurt` không truyền nguyên tố. Test `:1077` tự gán `ice` nên đang che lỗi |
| D3 | Dấu chân → Cứu → dắt về | ĐK | Là yêu cầu Alpha. Chỉ một kiểu "Cứu"; đối tượng riêng, không dùng `_cage/bup` (kèm lỗi `pop_back`, S12) |
| D4 | Áp cho 20 con, 1 dấu vết/ngày | PĐ như viết | ESTIMATE của D (~30 ngày hợp lệ) quá lạc quan: phải bắt thành công gần như mỗi ngày; 3 con bậc 8 chỉ có ngày 41–45, trong đó 43–45 là ba đêm cuối. Cần: chuồng cho sẵn bậc 1, săn chỉ một phần, con lỡ vẫn lấy được |
| D5 | Vai thú có vai khai thác (+gỗ) | PĐ trước Alpha | Gỗ là tài nguyên đang thiếu; thêm nguồn khi B3.2 chưa đo |
| D6 | Cấp thú theo vai | PĐ | Đổi cấu trúc `mounts`; giữ nguyên |
| D7 | Nét ngày cự thú; thú đi cùng dân | PĐ trước Alpha | Đụng `beast.gd`, `worker.gd`, thêm skinned mesh |
| D8 | Hạ ngưỡng chuồng 4–5 | ĐK | Vùng 2 trần chuồng là 4, đổi nhịp nhận thú; quyết cùng D3 |
| E1 | Một điểm đáng tìm mỗi lối mỗi ngày, chuyển chỗ đồ | Đ | Là cách duy nhất gộp A–D. Kèm ràng buộc test `nodes ≥ 28` (5.3 M3) |
| E2 | Bật vài câu coach (E-4) | **PĐ** | Trái quyết định 25/12. Onboarding đi qua thoại `talk`, mũi tên, icon, huy hiệu |
| E3x | Lõi đầu đàn 1 lần/ngày | ĐK | Phải lưu cờ ngày trong `rua` và commit cùng lúc; nếu không thì tải lại là hết cờ |
| E4x | Đóng băng thưởng theo `script_day` | ĐK | `script_day` tụt sau `day` **vĩnh viễn** sau bất kỳ lần kẹt trùm nào: người chơi yếu bị phạt mọi đêm về sau. Dùng `day` trừ đi số ngày quá hạn đang diễn ra, hoặc chỉ đóng băng khi `c() > span()` |
| E5x | RNG rương theo bộ đếm | ĐK | Xem 5.4 E1 |
| E6x | Endgame tối thiểu | ĐK | Chỉ "thông báo + không lỗi 46–55". "Đồ mọc không tụt" và Sổ bộ lạc: nếu còn sức |
| E7x | Giãn mốc ngày 6/14/26 | ĐK, P2 | Đổi `unlocks.json` động vào `Tribe.on` (quy tắc ngày phức tạp theo vùng) và nhiều test; chỉ dời lời giới thiệu, không dời mở khoá |
| E8x | Ẩn "Nạp" tới sau trùm đầu; bỏ +9 cấp gói tân thủ | Đ / chờ chủ dự án | Ẩn: rẻ. Gói: quyết định thương mại |

### 5.2. Chỗ sai hoặc thiếu trong báo cáo

| Báo cáo | Nhận định | Kiểm lại |
|---|---|---|
| C §13.1 | "Bản cũ nạp bản mới: khoá lạ bị bỏ, mất biến thể" | Chỉ đúng khoá **cấp một**. Khoá con trong `rua`, `pick`, `own`, `seen`, `claimed` được giữ (S10) và **không được kiểm kiểu** |
| E §5.2 E3 | Lõi cày qua "Chuẩn bị thêm" | Không cần thua: tải lại game trong trạng thái `prep` là có bản đồ mới (S5) |
| E §5.2 E1 | Seed `(seed lưu, loại, số đã mở)` là ra đúng món | Chưa đủ: `gear_pick` dùng `shuffle()` toàn cục và phụ thuộc cấp đang có; đổi cấp/thứ tự mở là đổi món |
| E §5.2 E10 | Cố thua đêm thứ 3 rồi lặp | Đúng, và còn lỗ ngược: thoát game trước khi sang ngày thì **không phải** làm lại ba đêm (S4) |
| E §5.2 E9 | Lặp ngày trùm, "không bị phạt" | Vùng 1–2 quái vẫn mạnh theo `day` không trần (`tribe.gd:216`), tự hãm một phần; vùng 3–4 có trần |
| B §3.6 | "5–7 sự kiện" / A "4–5" | E đúng: 18 ngày đủ điều kiện, 5–6 |
| D §13 | Coi mọi id trong `s.mounts` là đã bắt | Đúng hướng, nhưng thiếu cờ phiên bản chuyển đổi: không phân biệt được bản cũ chưa sang sáng với bản mới chưa bắt (7.3) |
| A §9 | Sửa số đồ trên thẻ cỡ S, `tribe.gd` | Xem A4 |

### 5.3. Mâu thuẫn giữa các hệ thống và báo cáo

| ID | Mâu thuẫn | Cách giải (PROPOSAL) |
|---|---|---|
| M1 | A (điểm nhấn), B (điểm hẹn), C (mảnh), D (dấu chân) đều chiếm lối dữ | Một khung `HuntPoi`, một ô mỗi ngày (E1) |
| M2 | A giữ tổng đồ và đổi tỉ lệ 24 mỏ; B lấy mạch quý **từ** 24 mỏ; D vai Thồ cộng thêm gỗ | Một owner cho "ngân sách đồ ngày"; Thồ hoãn |
| M3 | B/E gom mỏ nhỏ vào mạch quý ↔ `test_rua.gd:1020` đòi `nodes ≥ 28` | Gộp bằng tăng `amount`, giữ số mỏ; hoặc đổi kỳ vọng có ghi lý do |
| M4 | A đặt hai lối là hai nơi khác tên ↔ `route_screen` và `name.begins_with` dùng tên để gộp tiêu đề | Chỉ đổi dữ liệu + test tràn chữ |
| M5 | B muốn đầu đàn hang cho Lõi; C, E cấm thêm nguồn Lõi | Không thêm Lõi |
| M6 | C đề xuất mảnh trong ô `bone`; E mở thẳng | Trước Alpha không làm biến thể, nên hoãn |
| M7 | D: săn ở lối dữ; vùng 5 và nhiều ngày không có lối dữ | Con chưa bắt hiện ở lối duy nhất của ngày không chọn đường |
| M8 | E-4 bật chữ ↔ quyết định coach câm | Bỏ E-4 |
| M9 | A/B "sự kiện dấu chân" là loại mới ↔ E nói không | Không thêm loại sự kiện |
| M10 | A, B đều soạn bố cục mới trong `turtle.json` | Chỉ A (Map) soạn bố cục; B dùng `anchors` |
| M11 | D đổi "tự cưỡi bậc cao" ↔ "Mặc tốt nhất" vẫn chọn theo bậc (`best_mount`) | Sửa cả hai cùng một luật |

### 5.4. Exploit (lần theo code)

| ID | Đường lợi dụng | Nhãn | Mức |
|---|---|---|---|
| E1 | Mở rương (gỗ, pha lê, quảng cáo, pha lê miễn phí Bảy đêm), lò rèn, rương bản đồ: thoát trước khi commit → Ngọc/Vỏ Sò/cờ hoàn lại, quay lại kết quả. `open_chest` không `settle`, RNG toàn cục | FACT | P2; **P1 trước khi bán thật** |
| E12 (**mới**) | **Nhân Ngọc**: sáng có `_snap.gem = G`; nhận quà/Bảy đêm/nhiệm vụ (chỉ vào `s`); mua đồ trang trí giá C với `G < C`; `settle` kẹp `_snap.gem = max(0, G−C) = 0` và giữ `own`; thoát, mở lại: có món, quà và ô thưởng lại chưa nhận (S2, S3). Trả G cho món giá C | FACT | P1 (rẻ để sửa; Ngọc là tiền bán) |
| E13 (**mới**) | **Xoá mọi hình phạt ngày thường bằng tắt app**: về trễ mất 30%, gục, thua đêm (rào/nhà hỏng) đều chưa commit → mở lại sáng cũ, làng nguyên (S4) | FACT | P2 (chủ dự án quyết có coi là lỗi) |
| E14 (**mới**) | Ba đêm cuối: thua đêm 2 hoặc 3, tắt app trước khi sang ngày → chỉ làm lại đêm đó, bỏ luật "tính lại từ đêm 1" (`siege_back` chưa ghi) | FACT | P2 |
| E3 | Ngày trùm đã lấy Đá Tim: săn → giết đầu đàn → lên lưng (commit) → tắt app → mở lại là `prep`, bản đồ mới, đầu đàn mới. Lõi, gỗ, đá, XP không giới hạn, **không cần thua, không rủi ro** | FACT | P2 (B4.1 cho phép không giới hạn; tải lại làm rẻ hơn) |
| E9 | Không nhặt Đá Tim: ngày trùm lặp mãi, mỗi đêm trả `15+3×ngày`, +1 SP, mốc Ngọc mỗi 5 ngày, tiến Bảy đêm | FACT | P2 |
| E10 | Cố thua đêm vây thứ 3, lặp: mỗi vòng 2 đêm có thưởng | FACT | P2 |
| E2 | XP/Vỏ Sò cộng dồn khi đánh lại trùm | FACT | P3 |
| E15 | Tắt app để chọn lại lối (`route` xoá mỗi sáng), chọn lại quái con, mua lại ở lái buôn: mọi thứ cùng hoàn | FACT | P3 |
| – | Reroll **map**: không (seed cố định). Reroll **sự kiện**: không (roll trước commit, `tribe.gd:115-121`). Lặp thưởng trùm: không (`won` + `_boss_down`). Reroll thành phần tốp quái: có, vô hại | FACT | – |

Ghi chú sửa (PROPOSAL, không sửa ở đợt này): E12 — `settle` chỉ trừ được khi `_snap` đủ tiền, nếu không thì `commit` cả trạng thái; hoặc cờ nhận thưởng cũng chép sang `_snap`. E1 — RNG cục bộ cho **cả** tỉ lệ và `gear_pick`, khoá theo `(salt, loại, số lần)`; hoặc đơn giản hơn: `commit` ngay sau khi mở rương khi đang ở trên lưng buổi sáng.

### 5.5. Danh sách theo mức

| Mức | Vấn đề |
|---|---|
| **P0** | (1) Thuần hoá thú chưa có trong khi là yêu cầu bắt buộc của Alpha, cần chủ dự án chốt phạm vi. (2) Worktree chưa chạy được Godot vì asset ngoài git (`MULTI_AGENT_WORKFLOW.md` mục 5): chặn chạy song song, **không** chặn làm tuần tự. Không tìm thấy lỗi crash hay mất dữ liệu P0 ở baseline |
| **P1** | Lều sập sau khi hạ trùm cuối; E12; thú tự đổi làm chậm; Dê Núi; tụt DPS 50→51 (cần quyết); chưa có số đêm sau B3.2; chưa đo thiết bị; chưa ai chơi trọn 45 ngày; 17 ngày đầu và vùng 5 đơn điệu; bản đồ lặp |
| **P2** | E1, E13, E14, E3, E9, E10; nguồn đặc sản; giới hạn rương; giãn mốc; biến thể; Endgame sâu; các bậc thang B3.2 còn lại |
| **P3** | E2, E15; `_hsol.pop_back` thừa; nhánh `walk` chết; theme không tới được; đổi màu lưng theo ngày |

## 6. Nguyên nhân

1. "Bền" và "tạm" phân bằng ảnh chụp toàn cục; ngoại lệ được vá từng chỗ (`settle`, `buy_pack`), nên mỗi ví trả tiền mới là một lỗ mới.
2. Luật ngày suy ra từ cờ cốt truyện + số ngày trong cùng file tĩnh; một điều kiện (`needs_route`) kéo theo nhiều hành vi (sự kiện, rương).
3. Năm báo cáo viết độc lập, cùng nhắm vào "một thứ đáng tìm mỗi ngày" mà không chung khung.
4. Test gắn vào con số bố cục hiện tại (28 mỏ, tự cưỡi bậc cao), nên đổi thiết kế phải đổi kỳ vọng có ghi lý do.

## 7. Phương án cải tiến (PROPOSAL)

### 7.1. Dependency và file dùng chung

```
Save contract (khoá, mặc định) ─┬─> Thuần hoá ──┐
                                ├─> Thưởng/RNG  ├─> HuntPoi trên bản đồ ─> Onboarding ─> Test 45 ngày, đo máy
Def bản đồ (anchors) ───────────┘   Đầu đàn ────┘
```

| File | A | B | C | D | E |
|---|---|---|---|---|---|
| `turtle/turtle_world.gd` | x | x | x | x | x |
| `turtle/tribe.gd` | x | x | | x | x |
| `progression/progress.gd` | x | | x | x | x |
| `data/turtle.json` | x | x | | x | x |
| `save/save_store.gd` | x | | x | x | x |
| `turtle/route_screen.gd` | x | x | x | x | |
| `turtle/zones.gd` | x | x | | x | |
| `turtle/turtle_guide.gd` | | x | | x | x |
| `ui/kit_screen.gd` | | | x | x | |
| `tests/test_rua.gd` | x | x | x | x | x |

### 7.2. Interface để viết song song (Lead commit bộ khung rỗng trước)

```gdscript
# turtle/hunt_map.gd  (owner: Map) — thuần, tất định, KHÔNG dùng randf/shuffle toàn cục
class_name HuntMap
static func apply(def: Dictionary, day: int, route: String) -> Dictionary
# trả bản sao def hiện có {paths, clusters[{center,radius,enemies}], nodes[[kind,x,z,amount]],
# theme,name,seed,sec,mult,goals,hazard,...} thêm anchors = {"poi": [[x,z], ...]}
# Gọi trong Tribe.day_def/route_def TRƯỚC _with_event (route_screen gọi để xem trước)

# turtle/hunt_poi.gd  (owner: Gameplay)
class_name HuntPoi extends Node3D
signal done(kind: String, id: String)
static func plan(def: Dictionary, day: int, route: String) -> Dictionary
#   {} hoặc {"kind":"trail|chest|vein|alpha", "id":String, "pos":[x,z], "guards":Array[String], "icon":String}
func setup(tw: TurtleWorld, b: TurtleZones, plan: Dictionary) -> void
func tick(dt: float, hero: Vector3) -> void
func targets() -> Array        # [{"p":Vector3,"icon":String,"done":bool}] cho TurtleGuide và test
func on_board() -> void        # về tới lưng
func on_late() -> void         # trễ hoặc gục

# progression/progress.gd  (owner duy nhất)
func mount_owned(id: String) -> bool
func tame(id: String) -> bool          # ghi s.mounts[id]=1, phát loot
func trail_next() -> String            # id thú đang theo dấu, "" nếu không
func trail_set(id: String) -> void
func roll_rng(tag: String) -> RandomNumberGenerator   # hash(salt, tag, rolls[tag]++)
func gear_pick(rng: RandomNumberGenerator = null) -> String

# turtle/tribe.gd
static func mount_cond(id: String) -> bool   # chuồng + cờ (luật mount_open cũ)
static func mounts() -> Array                # đổi nghĩa: id đang SỞ HỮU
static func pay_day() -> int                 # ngày dùng tính thưởng đêm
```

Móc trong `turtle_world.gd` (owner chèn, mỗi móc một dòng): `_build_hunt` → `plan/setup`; `_hunting` → `tick`; `board` → `on_board`; `late` → `on_late`; `done` → `count("poi", kind, 1)`. Loại mới trong `goals`/`Tasks`: `"poi"`.
Dữ liệu mới đặt ở **file riêng** `data/poi.json`, `data/layouts.json` (đăng ký trong `services/data_db.gd` do Lead làm) để không tranh `turtle.json`.

### 7.3. Save cũ, migration, rollback

| Khoá mới (đều dưới `s.rua`) | Mặc định | Validate khi nạp |
|---|---|---|
| `tame_v: int` | 0 | 0 → chuyển đổi một lần |
| `trail: {"id":String,"step":int}` | `{}` | id không có trong `mounts.json` → `{}`; `step` qua `int()` |
| `salt: int` | 0 → sinh một lần | `int()` |
| `rolls: {tag:int}` | `{}` | không phải dict → `{}`; giá trị `int()` |
| `core_day: int` | 0 | `int()` |

Quy tắc:
- **Không tăng `VERSION`.** FACT: `validate` trả rỗng khi `v > VERSION` (`save_store.gd:94`), `load_save` rơi về `.bak` rồi `fresh()`, và lần `commit` sáng kế tiếp ghi đè file. Hạ phiên bản sau khi tăng = mất save.
- Khoá mới để trong `rua` vì bản cũ giữ lại được (S10); khoá cấp một bị bản cũ bỏ rồi ghi mất.
- `validate` không kiểm kiểu khoá con: mỗi khoá mới phải tự kiểm, số JSON về là `float`.
- Chuyển đổi thú (`tame_v == 0`): cấp mọi id thoả `mount_cond` vào `s.mounts` (giữ cấp cũ nếu có), rồi `tame_v = 1`. Bản mới tạo `tame_v = 1` ngay. Bản cũ nạp save mới: mở thú theo cờ như trước, không hỏng.
- Rollback: lúc chuyển đổi lần đầu, chép file gốc thành `save_rua.pre_b43.json` (`.bak` hiện bị ghi đè mỗi sáng).
- Giữ 16 bản lưu mẫu `tests/luu_mau/` nạp được; thêm 1 mẫu "giữa lượt prep" và 1 mẫu "ngày 46+".

### 7.4. Nghiệm thu và test tự động (file mới, không nối vào `test_rua.gd`)

| Test | Điều kiện đạt |
|---|---|
| `test_b43_save` | Mọi mẫu cũ nạp: ví, vũ khí, trang bị, thú không giảm; khoá mới đúng mặc định; khoá mới sai kiểu không gây lỗi; nạp hai lần không đổi thêm; `schema_version` vẫn 3 |
| `test_b43_exploit` | Kịch bản E12: sau tải lại, Ngọc + giá trị món không vượt số trước; hạ trùm cuối rồi lều chết → thắng; (nếu duyệt) mở rương, tải lại → cùng món |
| `test_b43_map` | 45 ngày × mọi lối × 6 cự thú: mọi mỏ, rương, lồng, Đá Tim, ổ, quầy, POI có đường đi tới và về (≤ 2 m); số mỏ ≥ 28; node vùng săn < 700; `route_def` gọi hai lần cho cùng kết quả; hai ngày liền không cùng (khung, lật); tổng gỗ đá mỗi ngày lệch ≤ 5% baseline |
| `test_b43_poi` | Tối đa 1 POI/ngày; không có ở ngày trùm, ngày cứu người, lượt prep; trễ/gục: POI còn, không thưởng đôi; hoàn thành thưởng đúng một lần kể cả tải lại |
| `test_b43_tame` | Đủ điều kiện → có dấu, chưa có thú; cứu + về → `mounts` có; lỡ → hôm sau còn; sau ngày 45 vẫn săn được con thiếu; chuyển save không mất thú; có thú chậm hơn không tự đổi |
| `test_b43_campaign` (`bot_rua`) | Từ save mới tới `stage()==6` không lỗi script, không kẹt > N ngày ở một trùm; 46–55 chạy được |
| `test_b43_ui` | Thẻ chọn đường, popup thú, màn đồ không tràn chữ ở 540×960 |
| `perf_rua` mở rộng | Thêm cảnh ngày 25, 40, 45; lưu số trước/sau; draw call và tam giác không tăng quá 10%; máy thật ≥ 30 FPS |
| Regression cũ | 46 phần, 2.141 test xanh; mọi kỳ vọng phải đổi (`test_rua.gd:1051`, `:1077`, có thể `:1020`) ghi rõ lý do trong báo cáo |

### 7.5. Tích hợp Multi-Agent ở B4.3.2

Thứ tự merge:

| Đợt | Việc | Song song |
|---|---|---|
| 0 (Lead, tuần tự) | Commit B4.3 khung: file rỗng, chữ ký 7.2, móc 1 dòng, khoá save + `test_b43_save`; thêm case vào `tools/ph_test.sh` | không |
| 1 | Sửa lỗi P1 (thú, Dê Núi, E12, trùm cuối) — một agent giữ `progress.gd` | không |
| 2 | Map (`hunt_map.gd`, `layouts.json`, `test_b43_map`) và POI+Thuần hoá (`hunt_poi.gd`, `poi.json`) | 2 agent |
| 3 | Onboarding, Endgame tối thiểu | 1 agent |
| 4 | Regression toàn bộ, đo máy, bot chiến dịch | Lead |

Cách ly:
- Asset: một thư mục `game/assets` chung chỉ đọc, symlink vào mỗi worktree. **HYPOTHESIS**: Godot ghi `.import` cạnh file nguồn, nên import lại ở một worktree có thể sửa kho chung; phải thử trước. Phương án lùi: chép (~190 MB nguồn mỗi worktree, cộng `.godot`), rẻ so với rủi ro.
- **Save test**: `user://` dùng chung `primal-hero` cho mọi worktree (`project.godot` `custom_user_dir_name`), tên file test cố định → hai lượt song song đè nhau, và test chạy trên máy chủ dự án có thể nằm cạnh save thật. Bắt buộc đặt `XDG_DATA_HOME` riêng mỗi agent (mẫu đã có ở `reg.sh`), nên đưa vào `ph_test.sh`.
- Tối đa 2 Godot: Lead giữ lịch; regression toàn bộ chạy một mình; mọi lệnh có `timeout`; đo hiệu năng không chạy song song.
- Nếu chưa giải được asset: chỉ một agent được chạy Godot trên cây chính, các agent khác viết code rồi Lead chạy.

### 7.6. Ownership file trung tâm

| File / nhóm | Owner đợt B4.3.2 | Người khác |
|---|---|---|
| `progression/progress.gd`, `save/save_store.gd` | Economy/Save | gửi yêu cầu hàm |
| `turtle/turtle_world.gd` | Lead | chỉ xin móc |
| `turtle/tribe.gd` | Map | Gameplay xin qua interface |
| `turtle/zones.gd`, `hunt_map.gd`, `layouts.json`, `turtle.json` (bố cục) | Map | |
| `hunt_poi.gd`, `poi.json`, `turtle_guide.gd` | Gameplay/Thuần hoá | |
| `route_screen.gd`, `kit_screen.gd`, `journey_screen.gd`, `turtle_hud.gd` | UI (một người) | |
| `services/data_db.gd`, `tools/ph_test.sh`, `tools/goi_dau.txt`, `unlocks.json` | Lead | |
| `combat/`, `weapons.json`, `gear.json` | **đóng băng** (B3.2 treo) | |
| `tests/test_rua.gd` | Lead (chỉ đổi kỳ vọng) | test mới ở file riêng |

## 8. Ưu, nhược điểm (phương án tích hợp đề xuất)

| Ưu | Nhược |
|---|---|
| Ít đụng file trung tâm, merge được | Đợt 0 phải làm tuần tự trước |
| Không tăng VERSION, rollback được | Dữ liệu rải thêm 2 file JSON |
| Một POI mỗi ngày giữ kinh tế đã đo | Ít nội dung hơn A–D cộng lại |
| Đóng băng combat giữ nền B3.2 | Tụt DPS 50→51 còn nguyên trừ khi duyệt riêng |

## 9. Chi phí

| Việc | Cỡ | Lý do |
|---|---|---|
| Khung interface + khoá save | S | 4 file mới rỗng, 5 móc |
| Sửa 4 lỗi P1 + test | S | `progress.gd`, `turtle_world.gd`, `mount_perk.gd`, `mounts.json` |
| Sửa E1 (RNG rương) | M | RNG cục bộ xuyên `gear_pick`, rương, lò, lái buôn |
| Thuần hoá tối thiểu | L | hệ mới, save, chuyển đổi, guide, UI thẻ, test |
| POI rương/đầu đàn trên cùng khung | S–M | dùng `_special`, `_come` |
| 2 khung đường + gán ngày | M | dữ liệu tay + test tới đích |
| Endgame tối thiểu | S | thông báo, chạy 46–55 |
| Test `b43_*`, mở rộng `perf_rua` | M | thời gian chạy tăng |

## 10. Asset hiện có tái sử dụng được

Đã đối chiếu `ASSETS.tsv` theo tên; chưa xem hình.
- POI: `models/env/env_chest.glb`, `env_cage.glb`, `env_obsidian.glb` (~192 KB), `env_steam_vent.glb` (~235 KB, chưa nơi nào dùng), `models/creatures/mount_*.glb`, `ui/icons2/ev_*.png`, `paw.png`.
- Lưu ý: model chưa từng dùng phải được kiểm gói tải web (`tools/chia_goi.py --do`) và làm nóng shader (`world/warm.gd`).

## 11. Asset mới thực sự cần

Không bắt buộc model. Cần 1 hình vết chân (hoặc dựng bằng mã). Không có asset nào của A–D chặn Alpha.

## 12. Tác động gameplay, kinh tế, tiến trình

- Thuần hoá làm thú đến chậm hơn; đêm không đổi vì thú không dùng ban đêm (đồng ý D).
- Đổi khung đường đổi quãng đi → đổi số đồ mang về thực tế dù tổng mọc như cũ: B4.5 đo ngắn.
- Sửa E12/E1 không đổi người chơi trung thực.
- Sự kiện sớm, rương lối an toàn, đầu đàn elite đều **tăng** nguồn; cấm làm cả ba cùng lúc.

## 13. Rủi ro kỹ thuật (kể cả node, VFX, quái, draw call, bộ nhớ)

| Đề xuất | Nguy cơ | Chặn |
|---|---|---|
| A rừng dày, mạch đá | mỗi mỏ là node `Harvest` riêng cộng `StaticBody3D`; lưới A* thêm ô chặn | node < 700; không tăng số mỏ quá ~40 |
| A dải lửa | mỗi đĩa là một `MeshInstance3D` + `ShaderMaterial`, `Hazard` trần 14 | hoãn |
| B nhiều điểm + bầy canh | quái đuổi không mất dần: xa hero vẫn tồn tại, tốp mới vẫn sinh khi trong 15 m < 6 (`_packs`) → cộng dồn | POI dùng cụm có sẵn, không thêm cụm; đếm `enemies.size()` trong test (trần đề xuất 40 ban ngày) |
| B quái hiếm, đầu đàn mới | model nạp lần đầu giữa ngày → khựng (HYPOTHESIS) | `Warm.models` trong `leave()` |
| C biến thể | đạn/VFX mới, shader dịch lần đầu; `MAX_PROJ=40` dùng chung | hoãn; thêm vào `Warm.effects` |
| D thú hoang + thú đi cùng dân | skinned mesh thêm (tới 3 con × ~4.200 tam giác theo `Y_TUONG_THU_CUOI.md`) + 5 thợ | tối đa 1 thú hoang; bỏ thú đi cùng dân |
| D mỗi ngày một model thú khác | `Data.trim` mỗi sáng nên nạp lại; bộ nhớ web | chỉ giữ 1 |
| Chung | pool `Pickup` 60: POI thưởng nhiều món lúc đầy pool thì cấp thẳng (`drop`), chấp nhận được | – |
| Chung | hết 60 s/300 s timeout của test khi thêm quét 45 ngày | tách phần, ghi từng phần |

## 14. Đề xuất ưu tiên

| Khi | Việc |
|---|---|
| Trước khi viết code | Chủ dự án chốt mục 15; thử asset cho worktree; cách ly `XDG_DATA_HOME` |
| Trước Alpha | 4 lỗi P1; thuần hoá tối thiểu; một POI/ngày; 2 khung đường + tên nơi; test 45 ngày; đo máy; một người chơi thử |
| Sau Alpha | biến thể, vai thú, nét cự thú, luật vùng, Endgame sâu, seed theo bản lưu |
| B5 | số liệu, giá, E3/E9/E10, bậc thang B3.2 |
| Bỏ | tăng VERSION cho kho nhiều món; chữ coach; thêm nguồn Lõi |

## 15. Quyết định cần chủ dự án duyệt

| # | Vấn đề | Lựa chọn | Đề xuất |
|---|---|---|---|
| F1 | Phạm vi thuần hoá cho Alpha | 20 con / một phần / không | Bậc 1 cho sẵn, một phần còn lại săn bằng kiểu "Cứu"; con lỡ vẫn lấy được |
| F2 | Tụt DPS 50→51 (đụng phạm vi B3.2 đang treo) | sửa hẹp trước Alpha / để B5 | Sửa hẹp nếu được phép mở lại; không thì ghi vào ghi chú Alpha |
| F3 | Tắt app xoá hình phạt ngày thường (E13, E14) | chấp nhận / ghi mốc khi thua | Chấp nhận cho Alpha |
| F4 | Lỗ Ngọc (E12) và rương quay lại (E1) | sửa E12 ngay, E1 trước khi bán / sửa cả hai | Vế đầu |
| F5 | Lều sập sau khi hạ trùm cuối | tính thắng / giữ | Tính thắng |
| F6 | Cày ngày trùm (E3, E9, E10) | chặn trước Alpha / B5 | B5 |
| F7 | Cách chạy song song | symlink asset / chép / tuần tự | Thử chép trước; không được thì tuần tự |

## 16. Phạm vi tối thiểu để Alpha đạt yêu cầu

Bảy việc cho B4.3.2, theo thứ tự:

| # | Việc | Vì sao | Đạt khi |
|---|---|---|---|
| 1 | Nền an toàn: khoá save + chuyển đổi + cách ly save test + mốc đo máy hiện tại | mọi việc sau dựa vào | `test_b43_save` xanh; có số FPS mốc |
| 2 | Sửa lỗi P1: trùm cuối, E12, thú tự đổi, Dê Núi | rẻ, người chơi thấy ngay | `test_b43_exploit` |
| 3 | Thuần hoá tối thiểu (một kiểu Cứu, khung `HuntPoi`) | yêu cầu bắt buộc duy nhất còn thiếu hẳn | `test_b43_tame` |
| 4 | Một điểm đáng tìm mỗi ngày trên cùng khung (dấu chân, rương, đầu đàn thay nhau) | chống "chỉ chạy quanh nhặt", không thêm nguồn | `test_b43_poi`, tổng đồ lệch ≤ 5% |
| 5 | Chống lặp map bằng dữ liệu: 2 khung đường mới, tên nơi buổi sáng | góp ý cũ của người chơi | `test_b43_map` |
| 6 | Onboarding không chữ: mũi tên/huy hiệu/thoại cho dấu chân, tiến hoá; ẩn Nạp tới sau trùm 1 | Alpha đòi chơi được không cần hướng dẫn | một người lạ qua được vùng 1 |
| 7 | Chạy trọn 45 ngày + 46–55, đo máy, vài đêm trùm sau B3.2 | chưa ai xác nhận chơi hết được | không lỗi, không kẹt cứng |

Cắt theo thứ tự khi quá tải (cắt trước ở trên): luật farm vùng, quái hiếm, sổ sưu tầm → biến thể vũ khí, đặc sản nguồn, giới hạn rương → vai thú, nét ngày cự thú, thú đi cùng dân → Endgame ngoài "không lỗi" → giãn mốc mở → khung đường thứ 2 → luân phiên POI (chỉ còn dấu chân + rương sẵn có). **Không cắt** việc 1, 2, 3 và 7.
