# B4X-08: Thiết kế kỹ thuật và QA cho Vertical Slice (Agent 8, 31/12/2026)

Mã đọc: `~/lam_viec/ph_b432/goi_sach/game` (bản 1.5), đối chiếu `w` (d5f526e): scripts giống hệt, data chỉ khác 4 công tắc `poi.json`. Không chạy Godot. **FACT** đã đọc trong mã; **ƯỚC TÍNH** tính tay; **GIẢ THUYẾT** chưa kiểm. Slice = vùng 1 dài 7 ngày, bản lưu mới, kết ở sáng ngày 8.

## 1. Lịch theo bản lưu

### 1.1 Nơi mã dựa vào lịch (FACT)
| Nơi | Chỗ dựa | Cal 2 (vùng 1 = 7) phải làm |
|---|---|---|
| `tribe.gd:4,5,9` | `LAST 5`, `LAST2 8`, `LENS [5,8,12,15,5]` | giữ const; thêm `last()`, `lens()`. `LAST2` không đổi |
| `tribe.gd:29-38` `span`, `script_day` | `LENS`, `mini(day(), LAST)` | dùng hàm |
| `tribe.gd:45-47` `siege` | `span()` | tự đúng |
| `tribe.gd:52, 69, 288, 399` | số ngày viết cứng (4, 3, 2, 3); `day() > LAST` | chỉ đổi `LAST` |
| `tribe.gd:59-63` `on()` | `u.day <= LAST ? day() : u.day <= LAST+LAST2 ? c2() : script_day()` | **bẫy**: đổi `LAST` thành 7 thì `evolve` (day 6) mở theo `day()`. Ngưỡng phân nhánh giữ 5; nhánh cuối trừ độ lệch |
| `tribe.gd:189-195, 215` | `turtle.days[day-1]`, `days[LAST-1]`, `days[2]`, `days[3]` | vùng 1 cal 2 đọc `days7`; `days[1..4]` cũ giữ làm khuôn |
| `tribe.gd:72, 199` `_cave`, `_free` | khuôn `T.days[1..4]` | không đụng |
| `tribe.gd:250-253` `foe_k` | `from 5`, `cap 13`, `day()`, `script_day()` | trừ độ lệch là ra đúng số cũ |
| `tribe.gd:256-267` `_night_def` | `nights[LAST-1]`, `day<LAST`, `free_grow*(day-LAST)`; vùng 2+ theo `cn` | vùng 1 đọc `nights7`; vùng 2+ tự đúng |
| `tribe.gd:513` `plan_day` | `poi.days[script_day]` | trừ độ lệch; vùng 1 đọc `days7` |
| `tribe.gd:544` `nights.named` | khoá không có trong `nights.json` | bỏ qua |
| `hunt_map.gd:8-20, 64` | `layouts.days[script_day]`, `at = 4` | như `plan_day` |
| `turtle_world.gd:524-532` | `LAST`, `LAST2`, khoá thoại `m%d` | `last()`; thêm `m6`, `m7` cho cal 2 |
| `turtle_world.gd:871, 874` | `mini(day,5)`, `alpha.from` | giữ; tắt đầu đàn ngày có chuyện |
| `progress.gd:676` `tg_open` | `tgear.day` so `script_day()` | trừ độ lệch |
| `progress.gd:216, 234, 365, 706, 793` | Lao `sure 6`, skin, hàng ngày, quà mốc theo `day` | giữ (cal 2 rộng hơn 2 ngày, chấp nhận) |
| `journey_screen.gd:6,49-71`, `route_map.gd:10-18` | `stages from/to/mid`, `FACE` theo ngày | slice ẩn tab Bản đồ; bản đầy đủ cần `stages(cal)` |
| `turtle_screen.gd:85` | `LENS[0] + c2` | dùng `lens()` |
| Test, công cụ | `LENS`/`SAVED` ở 10 file `test_*`, `do_dem`, `beast_try`, `bot_rua` | giữ const thì không file nào vỡ |

### 1.2 So ba cách
| Cách | Nội dung | Giờ | Rủi ro | Đánh giá |
|---|---|---|---|---|
| A. `const` thành hàm, viết lại dữ liệu ngày theo cal | đúng chữ 00C | 10–14 | sửa mọi file JSON theo ngày; ~11 file test/công cụ không biên dịch | nặng |
| B. Nhánh slice đổi thẳng `LENS`, không cần tương thích | rẻ lúc đầu | 4–6 | nhiều test đỏ, phải làm lại khi gộp, không thử được bản lưu cũ | nợ |
| **C. Khuyên: "cal 2 = lịch cũ dịch đi 2 ngày sau vùng 1"** | `shift()` = 2 nếu `rua.cal == 2`; chỉ vùng 1 có dữ liệu mới (`days7`, `nights7`); vùng 2–5 tra bằng `day()-shift()`, `script_day()-shift()` | **6** | thấp | dữ liệu vùng 2–5 không đổi một byte |

Luật cho cách C:
- `SaveStore.fresh()` **không** ghi `cal`, vì mọi test dùng nó (FACT `test_rua.gd` `fresh`). Chỉ ghi ở `Progress.new_game()` và `load_game()` khi `source == "new"`. `reset` (bản hỏng) giữ lịch cũ.
- `validate()` giữ khoá lạ trong `rua` (FACT vòng gộp `save_store.gd`), nên 1.5 mở bản cal 2 không xoá `cal`. Thêm `cal` vào `OPT`, chỉ nhận 2. Giữ `schema_version` 3.
- `at_end()` thêm "đã có cờ `heart` mà chưa thắng": bản cal 2 bị 1.5 lấy Đá Tim ở ngày 5 vẫn gặp trùm.
- Cổng kiểm bằng máy: **mọi vùng ≥2, mọi `cn`, mọi lối, `day_def`, `night_def`, `foe_k`, `on()`, `today()` của cal 1 và cal 2 bằng nhau.**
- **Chưa bao gồm vùng 4 = 13.** Vùng 1 = 7 mà vùng 4 = 15 là 47 ngày. Slice không tới đó, nhưng phải chốt trước khi phát hành `cal = 2` ra ngoài; chốt sau thì thành `cal = 3`.

## 2. Bảng chi phí (ƯỚC TÍNH giờ agent, gồm test riêng; đã khử trùng)
Loại: T tận dụng, M mở rộng, A asset mới, K đổi kiến trúc. S<1h, M 1–4h, L 4–12h, XL>12h. "Slice": M = MUST, S = SHOULD, sau.

| # | Đề xuất (nguồn) | Loại | Cỡ, giờ M | giờ S | Bản lưu | Hiệu năng | Slice |
|---|---|---|---|---|---|---|---|
| 1 | Lịch `cal` (00C, 02§8) | K | L 6 | | **cao** | – | M |
| 2 | Dữ liệu 7 ngày, 7 đêm (02§7) | M | L 6 | | TB | – | M |
| 3 | Bản đồ hành trình theo cal (02, 06) | M | M | 2 | thấp | – | S |
| 4 | Việc ngày khai bằng dữ liệu, cờ, luật không kẹt (02§4, 07A) | K | L 5 | | TB (cờ) | thấp | M |
| 5 | Lần dấu, cứu lồng + Bụp (02) | T | M 3 | | thấp | – | M |
| 6 | Đá lở rượt ngày 5 (02, 03) | T `Hazard` | M 3 | | – | thấp | M |
| 7 | Khối chắn trong dữ liệu + khuôn R (ngày 5), T (ngày 7) (03) | M | L 8 | | – | node, AStar | M |
| 8 | Khuôn B, D, lợn đổ cầu (03, 02 ngày 2–3); gồm lớp va chạm chắn chân, shader nước | K | XL | 10 | – | shader | S |
| 9 | Khuôn K, X, V (03) | M+A | XL | | – | node | sau |
| 10 | Lựa chọn ngày 6 + đêm đọc cờ (02, 07) | M | L 5 | | TB | – | M |
| 11 | Ngày không đồng hồ (02, 03); cần chủ dự án cho phép | M | M | 3 | thấp | quái không tốp mới | S |
| 12 | Trùm đâm cọc, trứng tắt, sáng ngày 8 trao đá (02, 04§5, 07§5) | M | L 8 | | TB | thấp | M |
| 13 | Thoại, sửa logic ủ/trao đá (07) | T | M 2 | | – | – | M |
| 14 | 1 bia hình (07B) | A | M | 2 | – | – | S |
| 15 | Trận đầu đời + kỹ năng tự tung kén hơn (04§4) | M | L 4 | | thấp | – | M |
| 16 | Ná chạy bắn nhanh, Lao đứng ném nặng (00C) | M | M 3 | | – | – | M |
| 17 | 6 thẻ nét, không màn đổi (04§3) | K | L 6 | | **TB** | hiệu ứng | M |
| 18 | 2 thẻ còn lại + màn đổi thẻ (00C) | M | L | 5 | TB | – | S |
| 19 | Lợn choáng khi đâm vật (04) | M | S 1 | | – | – | M |
| 20 | Máu quái ngày 4–7, đo rồi chốt (04, 00C) | M | M | 3 | – | – | S |
| 21 | Phòng thử VFX + lớp chung: khựng con trúng, rung, chớp, đạn quái, vùng báo (05§4.1) | M | L 8 | | – | **shader** | M |
| 22 | Dấu riêng Ná, Lao ở đường bay, chỗ trúng (05) | M | L 4 | | – | TB | M |
| 23 | Sỏi khổng lồ, Rừng lao làm đầy đủ; hạ trùm, xây xong (05) | M+A | XL | 9 | – | TB | S |
| 24 | Tiếng theo chất (05) | A | M | 4 | – | gói web | S |
| 25 | Hàng đợi thông báo, im khi đánh, lên cấp chờ (05, 06) | M | M 3 | | – | – | M |
| 26 | HUD/tab mọc dần, lịch mở khoá ngày 1–7 (06§4) | M | L 4 | | TB | – | M |
| 27 | Dải chấm chương (06§4.7) | M | M 3 | | – | vẽ lại HUD | M |
| 28 | Cảnh "nhận món mới" (06§4.4) | M | L | 6 | cờ đã xem | SubViewport | S |
| 29 | Tổng kết đêm có "ngày mai" (06§4.8) | M+A | M | 4 | – | – | S |
| 30 | Thẻ chọn đường bằng hình, vùng chạm, cỡ chữ (06) | M+A | M | 4 | – | – | S |
| 31 | QA: migration, bất biến, hồi quy, đo web (mục 6) | M | L 8 | | – | – | M |
| 32 | Quái gỡ tro, cảnh lên bậc, Cung/Boomerang/bọ pha lê, mốc bậc 2+, lựa chọn kể/giấu, vùng 2–5 | M+A | XL | | | | sau |
| | **Cộng** | | **MUST 90** | **SHOULD 52** | | | |

## 3. Hệ đã nghiệm thu phải bảo vệ
| Hệ | Nơi | Test đang canh |
|---|---|---|
| Bản lưu: tạm → đổi tên, `.bak`, `.tmp`, cất bản hỏng, chặn bản mới hơn | `save_store.gd` | `b43_save`, `b43_ghi`, `b44_tmp`, `b44_qa_d` |
| Phục hồi một phần: ví, công trình, đàn | `_whole`, `_fix_build` | `b43_vi`, `b43_vi_lang`, `b43_khoa` |
| Migration `tame_v`, quay lui | `_to_herd` | `b43_thu`, `b43_qa5`, `b43_qa5_cu`, `b43_gateb_lui` |
| Chỉ ghi mốc buổi sáng | `progress.gd` `commit` | `test_rua`, `b43_gateb` |
| Chuẩn bị trùm (`wait/lost/prep/retry/won`) | `tribe.gd` `prep_*` | `b41`, `b42` |
| Hoàn cấp dư không quá số đã trả | `loot_gear`, `mat_worth` | `b42`, `b43_exploit` |
| Thưởng R, A một lần một ngày | `goal_claimed` | `b43_thuong`, `b43_reward` |
| 4 công tắc `poi.json` (16 tổ hợp), kế hoạch ngày | `econ`, `plan_day` | `b43_qa5`, `b43_rot`, `b43_luat`, `b43_poi4` |
| Làm nóng shader, gói chia | `warm.gd`, `vao_lang.json`, `tools/chia_goi.py` | `kiem_goi.sh` (test headless **không** canh: `reveal` thoát sớm) |
| Cân bằng đêm vùng 2–5, 6 vũ khí, trần | `foe_k`, `nights.json` | `b1`, `b32`, `b4`, `do_dem` (công cụ đo, không chặn) |
| Tìm đường, mọi đích tới được, không đi lọt vật | `guide.gd`, `hunt_poi.gd` | `b43_map`, `b43_khai`, `b43_tuyen`, `b45_xuyen` |
| Ngân sách 700 node | | `b43_dinh`, `b43_nut`, `b43_map` |
| Mốc mở vũ khí | `weapons.json fam_rule` | `b2` |
| Giao diện 6 cỡ máy, mũi tên, thoại sáng | | `b44_ui`, `b43_day`, `b43_thoai`, `b45_goi_y` |
| Sau ngày 45, rò bộ nhớ | | `b43_cuoi`, `b43_ro` |

Quy mô (FACT): 44 cảnh `test_*.tscn`, chạy theo phần. Báo cáo B45: **121 phần, 7.143 kiểm, 0 hỏng**. Log `log/reg_s7` cũng 121 phần: tổng thời gian các phần 1.715 giây, tức **khoảng 15 phút với 2 Godot** (ƯỚC TÍNH; lượt 127 phần `reg_a8_full` khoảng 23 phút).

## 4. Kế hoạch triển khai

### 4.1 Cách ly
| Việc | Cách |
|---|---|
| Nhánh, worktree | `b4x/<gói>` từ d5f526e, tại `~/lam_viec/ph_b432/s_<gói>`; không gộp `main`, không push |
| Asset | git chỉ giữ 18 file trong `game/assets` (193 MB trên đĩa): **chép**, không symlink, theo `cach_ly.sh` |
| Lưu khi test | `tools/ph_test.sh` tự đặt `XDG_DATA_HOME` theo cây |
| Chạy tay | **luôn** đặt `XDG_DATA_HOME`. `project.godot` ở `w` ghi `primal-hero`, mở thẳng là ghi vào bản lưu thật |
| Bản đóng gói slice | `tools/ban_alpha.sh <cây> <đích> primal-hero-alpha-b4x` (sửa `custom_user_dir_name` ở bản chép; tên phải bắt đầu `primal-hero-alpha`) |
| Web | cổng riêng 8796+ (`ban_thu.sh` đã cấm 8791–8795), UPXO thì alias khác. GIẢ THUYẾT: IndexedDB tách theo origin và `/userfs/<tên>`; đổi cả hai. `goi_sach` ghi `primal-hero-alpha1`: **kiểm tên bản công khai đang dùng trước khi đóng gói** |

### 4.2 Công tắc lùi: file mới `data/b4x.json`
`cal_new` (bản lưu mới nhận cal nào), `story`, `terrain`, `cards`, `feel` (VFX), `calm_ui`, `hud_gate`. Tắt = hành vi 1.5. Riêng `cal_new` chỉ tác động bản lưu **tạo sau đó**; bản đã cal 2 vẫn cần dữ liệu `days7`. Kiểm: tắt hết, bật hết, tắt từng cái (9 tổ hợp).

### 4.3 Điểm nóng
`tribe.gd` 561, `turtle_world.gd` 1.201, `progress.gd` 795, `enemy.gd` 316, `projectile.gd` 235, `turtle_hud.gd` 354 dòng. Gói nền **đi trước, một mình**: thêm file mới và cắm sẵn lời gọi một dòng, sau đó agent chỉ viết trong file của mình.

| File mới | Lời gọi cắm vào file nóng |
|---|---|
| `turtle/cal.gd` (`shift`, `last`, `lens`) | `tribe.gd`, `hunt_map.gd`, `progress.gd` |
| `turtle/story.gd` (dựng, tick, đêm, sáng) | `turtle_world.gd` `_build_hunt`, `_process`, `begin_night`, `morning` |
| `combat/traits.gd` (`on_hit`, `on_kill`, `tick`) | `projectile.gd`, `turtle_world.gd` `on_enemy_died`, `combat_controller.gd` |
| `world/juice.gd` (rung theo nấc, khựng) | `world.gd` `shake`, `enemy.gd` `_on_damaged` |
| `ui/notice_queue.gd`, `turtle/hud_gate.gd` | `turtle_hud.gd` `_on_loot`, `_draw_big`; `turtle_main.gd` `_try_level` |

### 4.4 Gói và đợt (tối đa 2 agent chạy Godot cùng lúc; Lead không chạy Godot khi 2 agent đang chạy)
| Đợt, gói | Agent | File được sửa | Phụ thuộc | Nghiệm thu đo được | Test thêm |
|---|---|---|---|---|---|
| 0 · G0 Nền (#1, khung 4.3) | Kiến trúc | `save_store`, `progress`, `tribe`, `hunt_map`, `data/b4x.json`, các file mới rỗng, `tools/ph_test.sh` (nhận `b4x_*`) | – | tắt công tắc: 121 phần 0 hỏng; cổng bất biến cal 1 = cal 2 ở vùng ≥2 đạt 100% | `b4x_lich` |
| 1 · G1 Thế giới (#2,4,5,6,7) | World | `story.gd`, `zones.gd`, `zone_builder.gd`, `hunt_poi.gd`, `turtle_world.gd`, `turtle.json`, `nights.json`, `layouts.json`, `poi.json` | G0 | 7 ngày × 2 lối: mọi đích tới được bằng AStar; node <700; không sửa số nào của vùng 2–5 | `b4x_chuong`, `b4x_diahinh` |
| 1 · G2 Đánh (#15,16,17,19) | Combat | `traits.gd`, `combat_controller.gd`, `projectile.gd`, `enemy.gd`, `progress.gd` (`upgrade_choices`), `progression.json` | G0 | mỗi thẻ có ca đỏ trước xanh sau; bản lưu cũ giữ nguyên `upgrades`; `b32` không đổi khi tắt `cards` | `b4x_the` |
| 2 · G3 Cảm giác (#21,22) | VFX | `juice.gd`, `vfx.gd`, `world.gd`, `warm.gd`, `shaders/`, `projectile.gd`, `enemy.gd` (nhận bàn giao từ G2) | G2 xong | không đụng `Engine.time_scale`; vật liệu mới đều trong `warm.gd`; frame time đạt mục 6 | `b4x_feel` (khựng chỉ con trúng) |
| 2 · G4 Giao diện (#25,26,27) | UI | `notice_queue.gd`, `hud_gate.gd`, `turtle_hud.gd`, `turtle_main.gd`, `unlocks.json` | G0, cờ của G1 | không lúc nào quá 1 khối giữa màn; bản lưu qua mốc vẫn thấy đủ tab; `b44_ui` 6 cỡ đạt | `b4x_hud` |
| 3 · G5 Cao trào (#10,12,13) | World | `night_boss.gd`, `ai/boss.gd`, `story.gd`, `turtle_world.gd`, `turtle_talk.gd`, `turtle.json`, `nights.json` | G1, G3 | hạ trùm được cả khi không dùng cọc; thua rồi chuẩn bị thêm vẫn giữ lựa chọn; sáng 8 lên Ma Mút | `b4x_trum1` |
| 4 · G6 QA (#31) | QA | chỉ `tests/`, `tools/` | tất cả | mục 6 đạt | ma trận migration |
| 4 · Review | `advanced-reviewer`, 1 lượt | chỉ đọc | G6 | không còn P0, P1 | – |

Asset (ChatGPT vẽ, người duyệt) xin **ngay đợt 0**: đạn gai quái, cọc đá (nếu đá sẵn không đủ), icon 6 thẻ. Thiếu art thì dùng model, icon có sẵn; không chặn đợt. Sau mỗi đợt Lead gộp, chạy hồi quy một lần, mới mở đợt sau.

## 5. Phạm vi
**MUST 90 giờ** (đã cắt xuống; cộng thẳng các đề xuất của 02–07 là hơn 130). Sai số ƯỚC TÍNH ±30%, chưa gồm chờ art, chờ góp ý, giờ Lead gộp.
**SHOULD 52 giờ**, thứ tự làm nếu còn: #8 (nơi ngày 2–3 khác hẳn), #29 (lý do quay lại), #28, #23, #11, #18, #30, #24, #20, #3, #14.

Đã cắt khỏi MUST để về 90, so với đề xuất gốc:
| Cắt | Thay bằng | Người chơi mất gì |
|---|---|---|
| Khuôn K ngày 6, khuôn B, D | ngày 1–4, 6 dùng khung A/B/C/F và màu có sẵn; chỉ ngày 5, 7 có hình học mới | ngày 2–3 ít khác; đưa lại đầu tiên |
| Lợn húc đổ cầu ngày 3 | đàn lợn ở suối như trảng thường + bóng sừng | bớt một lần dùng địa hình |
| 8 thẻ còn 6 (bỏ Đánh lưng, Né sát), bỏ màn đổi | **trái 00C #4, cần Lead duyệt** | ít lựa chọn |
| VFX kỹ năng làm đầy đủ, tiếng theo chất | lớp chung + dấu Ná, Lao | kỹ năng vẫn hơi nhạt |
| Cảnh nhận món 3 hạng, tổng kết đêm có hình | thẻ cũ qua hàng đợi; dải chấm chương | phần thưởng ít cảm |
| Bản đồ 45 bước cập nhật cho 7 ngày | ẩn tab Bản đồ trong slice | không xem được bản đồ |

Không được cắt vì làm nên chương: mỗi ngày một chuyện (#4–6), nơi của trùm và đá lở (#7), lựa chọn và khoảnh khắc trứng tắt (#10, #12), thẻ và vũ khí đổi cách chơi (#16, #17), đòn đọc được (#21).

## 6. Ma trận kiểm thử

### 6.1 Hồi quy
Toàn bộ 121+ phần, 0 hỏng, 0 `SCRIPT ERROR`, ở hai cấu hình: công tắc tắt hết (không được đổi kỳ vọng test cũ nào) và bật hết.

### 6.2 Migration (bản lưu thật do 1.5 tạo, không tự viết JSON)
| Ca | Đạt khi (mở bằng bản mới) |
|---|---|
| Vùng 1 ngày 1, 2, 3, 4, 5 | không có `cal`; `day_def`, đêm, mở khoá y hệt 1.5; tab đang có không biến mất |
| Ngày 5 đã lấy Đá Tim; prep `wait`, `lost`, `prep`, `retry` | đúng trùm, không nhân đôi thưởng, không bỏ qua trùm |
| Vùng 1 kẹt ngày ≥6 | vẫn thoát được |
| Vùng 2 (`c2` 1, 7, 8, ổ đã/chưa chọn) | số đêm không đổi một đơn vị |
| Vùng 4 (`cn` 1, 8, 13, 15); vùng 5 ba đêm vây | như trên; `siege_back` đúng |
| Sau ngày 45 | chơi tự do như cũ |
| Bản mới → `new_game` | `cal = 2`; mở lại vẫn 2; `.bak` cũng 2 |
| Bản cal 2 mở bằng **1.5** rồi mở lại bằng bản mới | 1.5 không lỗi script, không xoá `cal`, ví và đồ còn đủ, vẫn gặp trùm. Thử ở ngày 4, 6, 7, 8 |
| `cal` hỏng kiểu, bản hỏng một phần | bỏ khoá, không mất gì khác |

### 6.3 Không kẹt chuỗi nhiệm vụ
Mỗi ngày 1–7 × hai lối, ép từng tình huống: chết, hết giờ, lên rùa bỏ dở, không chọn ở ngã rẽ, thua đêm, tắt game giữa ngày, bao đầy, không cưỡi thú. Đạt: sáng sau luôn tiến được; bước lỡ tự đóng một lần; trùm không đòi bước phụ nào.

### 6.4 Hiệu năng
| Chỉ số | Ngưỡng |
|---|---|
| Node không kể quái | <700 mọi vùng (đỉnh đo được 582–585, FACT B432); bản đồ mới ≤20 khối chắn |
| Frame time web và desktop, xen kẽ cũ/mới, cùng cảnh, 3 lượt | p95 không quá 1,1 lần bản 1.5 |
| Khung >100 ms sau màn chờ | 0 lần ở lần đầu dùng mỗi thẻ, đòn, khuôn (đo trên web thật) |
| Trận nặng: 8 quái + kỹ năng + đồ rơi | vệt ≤250/380 |
| Gói web | ghi số MB tăng; `kiem_goi.sh` đạt |

Redmi Note 8 đo tham khảo, không chặn (đã chốt).

### 6.5 Bot
Chỉ để tìm lỗi: treo, kẹt, không tới được đích, `SCRIPT ERROR`, rò node, lệch kinh tế lớn. **Không dùng bot để kết luận vui, khó vừa hay chưa**; cổng bot 12/12 cũ vẫn CHƯA ĐẠT (B45), không đặt làm điều kiện slice. Vui hay không: 3–5 người chưa chơi, theo câu hỏi ở 06 §6 và 04 §6.

## 7. Rủi ro
| # | Rủi ro | Xác suất | Tác hại | Dấu hiệu sớm | Xử lý |
|---|---|---|---|---|---|
| 1 | Phạm vi trượt: 90 giờ thành 130+ (khung việc ngày, địa hình, cảnh đều mới) | cao | cao | hết đợt 1 đã dùng >45 giờ | cắt ngay đá lở dạng khuôn, lựa chọn ngày 6 còn bản thoại; không làm SHOULD |
| 2 | Khối chắn làm quái, hero kẹt (quái đuổi thẳng, không tìm đường, FACT `enemy.gd`) | TB–cao | cao | bot đứng yên >10 giây; quái quá 3 giây không nhích | vật cản lồi, lối ≥4 m, quái rút về `home`; công tắc `terrain` |
| 3 | Lịch cal sót một chỗ dùng `day()`: vùng 2+ lệch độ khó hoặc mở sai | TB | cao, lâu mới thấy | cổng bất biến (1.2) đỏ | cổng đó là điều kiện gộp G0; `grep 'day()'` trong diff mọi đợt |
| 4 | Ghi đè bản lưu thật khi chạy tay hoặc chung origin | TB | rất cao | xuất hiện file mới trong thư mục `primal-hero` | 4.1; chép dự phòng bản lưu trước đợt 0 |
| 5 | 1.5 mở bản cal 2 (cùng link, cache cũ) lệch mạch | thấp (slice tách link) | TB | ca 6.2 | alias riêng; phát hành thật thì cân nhắc chặn bằng `schema_version` 4 (cần duyệt) |
| 6 | Giật do shader của thẻ, khuôn, VFX mới (test headless không thấy) | cao | TB | khung >100 ms trên web | `warm.gd` + đo web sau đợt 2, 3 |
| 7 | Thẻ nét làm trùm 1 quá dễ hoặc người mới gục vì kỹ năng kén | TB | TB | `do_dem` đêm 5/7 lệch >20% | công tắc `cards`; ngưỡng tự tung để trong dữ liệu |
| 8 | Art, tiếng về trễ | cao | TB | hết đợt 1 chưa có | dùng đồ sẵn có |

## 8. Chỗ báo cáo khác lệch với mã
| Báo cáo | Nói | Mã |
|---|---|---|
| 00B #3 | bản lưu đã qua vùng 1 không bị lệch | đúng với ngày trong vùng, sai với `foe_k` và `on()` (dùng `day()`) |
| 00C #1, 02 §8.1, §8.3 | đổi const thành hàm, sửa `unlocks`, `tgear`, `layouts`, `poi`, thêm `flags.len5` | không cần: cách C dùng một độ lệch, dữ liệu vùng 2–5 giữ nguyên |
| 00C #1 | khoảng 20 file test khoá theo lịch cũ | `LENS`/`SAVED` chỉ 10 file test + 3 công cụ; file khác đặt `rua.day` trực tiếp, vẫn chạy vì `fresh()` không có `cal` |
| 02 §2, §9 | Cung trao sáng 9 | `unlock_weapons` trao ngay sáng sau cờ `won`, tức sáng 8 (00C đúng) |
| 03 §1 | node đã vượt 700 ở vùng 3–5 | số cũ trước tối ưu; nay đỉnh 582–585, `b43_dinh` 12/12 |
| 04 §2, §6 | bậc 2 sau trùm ngày 5, Cung từ ngày 6 | vùng 1 dài 7 ngày thì cả hai nằm ngoài slice (00C đã bỏ) |
| 06 §1, §5 | còn dòng "Game lưu mỗi sáng" trên màn | không còn trong scripts (d5f526e); hai dòng ở `turtle_world.gd` 514, 569 thì còn |

**Cần Lead/chủ dự án quyết:** (1) cách C thay cho "hàm theo cal"; (2) 6 thẻ thay 8 trong MUST; (3) chốt vùng 4 = 13 hay 15 trước khi `cal = 2` ra ngoài; (4) ngày không đồng hồ (đang để SHOULD).
