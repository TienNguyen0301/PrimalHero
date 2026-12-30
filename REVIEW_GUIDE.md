# Hướng dẫn review: Beastback (PrimalHero)

Game mobile action RPG, **Godot 4.7.2**, GDScript. Bản đang review là chế độ "Lưng Rùa" (làng trên lưng cự thú, 45 ngày, 5 vùng). Tài liệu trung tâm: [docs/GAME_PROGRESSION_AND_BALANCE.md](docs/GAME_PROGRESSION_AND_BALANCE.md), mục 11 (B1), 12 (B2), 13 (B4), 14 (B4.1), 15 (B4.2). Phân tích vũ khí B3.1: [docs/B3_WEAPON_BALANCE_ANALYSIS.md](docs/B3_WEAPON_BALANCE_ANALYSIS.md).

## 1. Nhánh và checkpoint

Nhánh `checkpoint/game-source`. `main` chỉ có concept art, không có `game/`.

| Commit | Nội dung | Xem thay đổi |
|---|---|---|
| `ec87d3a` | Source trước B1 (mốc so sánh) | |
| `ac9291a` | B1: công thức sát thương, trần % máu, bộ đo đêm | `git diff ec87d3a ac9291a` |
| `e973042` | B2: nguồn nhận và mở khoá | `git diff ac9291a e973042` |
| `de5998e` | B4: trang bị, công trình, cự thú, lực chiến | `git diff e973042 de5998e` |
| `f5d6e33` | Hướng dẫn này, số đo thô, resource dạng text và font. Không đổi code | |
| `8e23982` | B4.1: ổn định nền tảng sau review (thua trùm, save, đổi thú/đổi nhà, generator) | `git diff f5d6e33 8e23982 -- game tools` |
| `c52068b` | B4.2: trần hoàn Vỏ Sò, hoàn cấp dư cửa hàng và lò rèn, `sinh.py` trả lại khi ghi lỗi | `git diff 8e23982 c52068b -- game tools` |
| `789d5e1` | B3.1: đo và phân tích 6 vũ khí. Không đổi gameplay | `git diff c52068b 789d5e1 --stat` |
| `abce476` | B3.2 D2: đếm phát ném gốc | `git show abce476` |
| `b94c88f` | B3.2 D3, D4: bậc 7 giữ bán kính, bậc 5 giữ giật lan | `git show b94c88f -- game tools` |
| `524ce5a` | B3.2 D1: lực cháy, độc theo từng nguồn | `git show 524ce5a -- game` |
| `094f660` | B3.2 D8: mô tả bàn chế tạo | `git show 094f660 -- game` |
| `65bcf4a` | **B3.2 PAUSED / DEFERRED**; roadmap, quy trình Multi-Agent, yêu cầu ALPHA 1 | `git diff 789d5e1 65bcf4a -- game tools` |
| `c2605b2` | B4.3.1: phân tích và thiết kế phương án B, chỉ có tài liệu | `git diff --stat 65bcf4a c2605b2` |
| `ad0aafd` | B4.3.1-R1: thiết kế phương án B+, chỉ có tài liệu | `git diff --stat c2605b2 ad0aafd` |
| `f696c18` | **B4.3.2.0**: bảo vệ bản lưu, khung chung (công tắc tắt), đo cửa | `git diff ad0aafd f696c18 -- game tools`, [báo cáo](docs/B432_IMPLEMENTATION_REPORT.md) mục 1 |
| `618bab4` | **B4.3.2.1**: sửa lỗi, luật Alpha, cấp thú chung, Tháp đồng | `git diff f696c18 618bab4 -- game tools`, [báo cáo](docs/B432_IMPLEMENTATION_REPORT.md) mục 2–4 |
| `9828377` | Hoãn MD-27, tiêu chí `.2`, `.3`. Chỉ tài liệu | `git diff --stat 618bab4 9828377` |
| `1d8cb6c` | **Cổng bản lưu trước `.2`**: ghi hỏng thì không coi là đã chốt, không giao món | `git diff 9828377 1d8cb6c -- game`, [báo cáo](docs/B432_IMPLEMENTATION_REPORT.md) mục 8 |
| `0f0d1d1` | **B4.3.2.2**: bốn khung bản đồ, rặng chắn, hai lối ngày 41–42, gộp lưới cây đá | `git diff 1d8cb6c 0f0d1d1 -- game`, [báo cáo](docs/B432_IMPLEMENTATION_REPORT.md) mục 9 |
| `493d503` | **Kiểm chứng bổ sung `.2`**: đo node lúc khai thác, sửa lỗi gỡ nhầm vật cản khi cứu người, kế hoạch `.3`. Lúc này cổng 700 chưa đạt từ ngày 46 | `git diff 0f0d1d1 493d503 -- game`, [báo cáo](docs/B432_IMPLEMENTATION_REPORT.md) mục 10, 11 |
| `c39a457` | **Phương án A**: gỡ hẳn mảnh cây, đá, thạch anh đã diễn xong. Đỉnh ngày chơi thật 713 → 585. **Dừng chờ review** | `git diff 493d503 c39a457 -- game`, [báo cáo](docs/B432_IMPLEMENTATION_REPORT.md) mục 12, [bàn giao](CHATGPT_HANDOVER.md) |
| `a4db891` | **B4.3.2.3**: dấu chân, chọn thú, thưởng MD-25, Gate A và B | `git diff c39a457 a4db891 -- game`, [báo cáo](docs/B432_IMPLEMENTATION_REPORT.md) mục 13, 14 |
| `4885efd` | **Batch `.4`, `.6`, `.7`** và F-4323A-04. Công tắc vẫn tắt | `git diff a4db891 4885efd -- game`, [báo cáo](docs/B432_IMPLEMENTATION_REPORT.md) mục 15 |
| `69a0b18` | **Ổn định cuối**: F-4323A-05, F-4323A-06, F-4324-01, test QA độc lập. Kèm số đo Endgame, kế hoạch B4.4 và B4.5. Đã nghiệm thu source tới `1c2bdc0` | `git diff a01ac32 69a0b18 -- game`, [báo cáo](docs/B432_IMPLEMENTATION_REPORT.md) mục 16 |
| `6892036` | **B4.4 và chuẩn bị B4.5**: phục hồi `.tmp`, búa, icon, lambda, UI màn nhỏ, bản thử nội bộ. Source game chốt ở `96524d4`, sau đó chỉ test, công cụ, tài liệu. Đã nghiệm thu tới `b09c4a0` | `git diff 1c2bdc0 96524d4 -- game`, [báo cáo](docs/B44_B45_BAO_CAO.md) |
| `d6993f8` | **B4.5 cuối**: gợi ý nâng Kho và sửa bàn chế tạo, vá công cụ kiểm gói. Kèm đo xác nhận P0/P1b, đầu đàn ×2, mức sẵn sàng Alpha. Không đổi số cân bằng. **Dừng chờ review** | `git diff b09c4a0 d6993f8 -- game tools`, [báo cáo](docs/B45_BAO_CAO_CUOI.md) |

B+ được duyệt ngày 29/12/2026; toàn bộ MUST còn lại của B4.3.2 đã làm xong, source đã nghiệm thu, cổng bot chuyển sang B4.5. Xem [Master Design](docs/B43_MASTER_DESIGN_PROPOSAL.md) mục 12.

Kế hoạch kiểm thử: [B432_TEST_PLAN](docs/B432_TEST_PLAN.md). Theo thứ tự ([quy trình Multi-Agent](docs/MULTI_AGENT_WORKFLOW.md)): B4.4 ([kế hoạch](docs/B44_PLAN.md), xong phần code, chờ kiểm tay và thiết bị), B4.5 ([kế hoạch](docs/B45_PLAN.md)), [ALPHA 1](docs/ALPHA_1_REQUIREMENTS.md), góp ý, B4.6, B5, B6. Endgame giữ lại, vị trí đề xuất ở MD-19 (Master mục 12.2). **B3.2 chưa hoàn thành:** phần đo cân bằng còn lại đã chuyển sang B5.

## 2. Thư mục

| Đường dẫn | Nội dung |
|---|---|
| `game/scripts/` | `turtle/` (làng, đêm, cự thú), `progression/`, `combat/`, `actors/`, `world/`, `ui/`, `save/`, `services/`, `ai/` |
| `game/data/*.json` | Dữ liệu gameplay |
| `game/scenes/`, `game/project.godot`, `game/export_presets.cfg` | Scene và cấu hình |
| `game/tests/` | Test, bot (`bot_rua.gd`), bộ đo đêm (`do_dem.gd`), bản lưu mẫu (`luu_mau/`), kết quả B1 (`ket_qua_do/`) |
| `game/assets/` | Chỉ có shader, font, giấy phép (xem mục 8) |
| `tools/` | Sinh dữ liệu (Python), chạy test, bộ đo |
| `docs/` | GDD (`Primal_Hero_GDD_V0.1.docx`, cũ), kịch bản `KICH_BAN_LANG_TREN_LUNG_RUA.md`, kế hoạch `KE_HOACH_*.md`, lộ trình `lo_trinh/` |
| `docs/do_can_bang/` | Số đo thô B1, B2, B4; log và script tái hiện B4.1, B4.2; số đo vũ khí B3.1 (`b3/`), B3.2 dở dang (`b32/`) |

### File chính theo giai đoạn

- **B1:** `progression/progress.gd`, `turtle/tribe.gd`, `turtle/beast_power.gd`, `turtle/turtle_arms.gd`, `data/buildings.json`, `tests/do_dem.gd`, `tests/test_b1.gd`, `tools/do_can_bang.py`.
- **B2:** `progression/progress.gd`, `data/weapons.json` (`fam_rule.unlock`), `data/gear.json`, `data/buildings.json`, `turtle/shop_screen.gd`, `trader_screen.gd`, `turtle_world.gd`, `tests/test_b2.gd`.
- **B4:** `progression/progress.gd`, `turtle/tribe.gd`, `data/tgear.json`, `buildings.json`, `beasts.json`, `shop.json`, `turtle/village_screen.gd`, `tests/test_b4.gd`.
- **B4.1:** `turtle/turtle_world.gd`, `tribe.gd`, `turtle_main.gd`, `night_screen.gd`, `lay_screen.gd`, `turtle_screen.gd`, `progression/progress.gd`, `tests/test_b41.gd`, `test_rua.gd`, `tools/sinh.py`, `tools/test_sinh.py`.
- **B4.2:** `progression/progress.gd` (`gear_back_max`, `mat_worth`, `open_chest`, `buy_deal`, `forge`), `turtle/tribe.gd` (`forge_price`), `shop_screen.gd`, `trader_screen.gd`, `tests/test_b42.gd`, `tools/sinh.py`.

- **B3.1 (chỉ công cụ đo, không có file gameplay):** `tests/do_vu_khi.gd` (sân đo), `tests/do_vu_khi_dem.gd` (đêm đo), `tools/do_vu_khi.py`, `docs/do_can_bang/b3/`.

(đường dẫn tính từ `game/scripts/` hoặc `game/`)

- **B3.2:** `combat/` (`projectile.gd`, `status_set.gd`, `health.gd`, `cloud.gd`, `skill_fx.gd`), `turtle/turtle_world.gd`, `mount_perk.gd`, `data/weapons.json`, `data/buildings.json`, `tools/vu_khi.py`, `tests/test_b32.gd`.

### Kiểm nhanh B4.3.2

- **`.0`:** `save/save_store.gd`, `progression/progress.gd`, `turtle/turtle_boot.gd`, `turtle/hunt_map.gd`, `hunt_poi.gd`, `turtle/tribe.gd`, `tests/test_b43_save.gd`, `test_b43_map.gd`, `b43_quay_lui.gd`.
- **`.1`:** `data/shop.json`, `data/mounts.json`, `progression/progress.gd`, `turtle/turtle_world.gd` (`end_night`, `_bronze`, `_chop`), `turtle/tribe.gd` (`ad_ok`, `mine_more`), `turtle/shop_screen.gd`, `ui/kit_screen.gd`, `tests/test_b43_exploit.gd`.
- **`.2`:** `data/layouts.json`, `turtle/hunt_map.gd`, `turtle/tribe.gd` (`needs_route`, `cave_def`, `free_def`, `_first`), `turtle/zones.gd` (`_more`), `turtle/harvest.gd` (`_whole`, `_open`), `tests/test_b43_tuyen.gd`, `test_b43_ro.gd`, `test_b43_khai.gd`, `test_b43_dinh.gd`, `test_b43_manh.gd` (phương án A).
- **`.3-A`:** `save/save_store.gd` (`_look`, `_hold_tame`, `_to_herd`), `progression/progress.gd` (`_herd_in`), `turtle/tribe.gd` (`mount_cond`, `by_trail`), `data/mounts.json` (`trail`), `tests/test_b43_thu.gd`, `b43_quay_lui.gd`, `tests/luu_thu/`.
- **`.4`:** `turtle/tribe.gd` (`plan_day`, `set_today`, `_by_kind`, `_add_foes`, `few_n`), `turtle/hunt_poi.gd`, `turtle/zones.gd`, `progression/progress.gd` (`gear_slot`, `gear_roll`, `route_pay`), `turtle/route_screen.gd`, `data/poi.json`, `tests/test_b43_rot.gd`, `test_b43_reward.gd`, `test_b43_poi4.gd`, `test_b43_luat.gd`, `test_b43_nut.gd`.
- **`.6`:** `turtle/turtle_world.gd` (`_morning_talk`), `turtle/turtle_guide.gd`, `turtle/turtle_hud.gd`, `ui/kit_screen.gd`, `data/turtle.json`, `tests/test_b43_thoai.gd`, `test_b43_day.gd`.
- **`.7`:** `turtle/tribe.gd` (`free_def`), `progression/progress.gd` (`night_pay`), `data/shop.json` (`night_cap`), `turtle/journey_screen.gd`, `tests/test_b43_cuoi.gd`.
- **F-4323A-04:** `save/save_store.gd` (`_whole`, `validate`, `put_back`), `turtle/turtle_boot.gd`, `tests/test_b43_khoa.gd`.
- **F-4323A-05, F-4323A-06:** `save/save_store.gd` (`_whole`, `_built`, `MUST`, `LATE`, `_fix_build`, `_opt_keys`), `tests/test_b43_vi.gd`, `test_b43_vi_lang.gd`, `test_b43_qa5.gd` phần `luu`.
- **F-4324-01:** `turtle/tribe.gd` (`goal_claimed`, `goals_got`, `got_goal`, `set_today`), `progression/progress.gd` (`route_pay`), `turtle/turtle_world.gd` (`count`), `tests/test_b43_thuong.gd`, `b43_lui_thuong.gd`, `test_b43_qa5.gd` phần `thuong`, `cong`.
- Test: `bash tools/ph_test.sh b43_save`, `b43_thu`, `b43_exploit`, `b43_tuyen`, `b43_ro`, `b43_map <cự thú>` (cần đủ asset). Regression: `docs/do_can_bang/b432/script/reg.sh`.

### Kiểm nhanh B4.3.1-R1 (phương án B+)

1. Không đổi gameplay: `git diff --stat 65bcf4a HEAD -- game tools` phải rỗng.
2. Đọc [Master Design](docs/B43_MASTER_DESIGN_PROPOSAL.md) mục 1 (tóm tắt), 3 (khác bản B), 12 (40 quyết định, ⛔ phải chốt trước khi viết code).
3. Rồi [chiều sâu gameplay](docs/b43/GAMEPLAY_DEPTH_BPLUS.md) mục 2 (ngày nối đêm) và 3 (luân phiên); [bốn kiểu chơi](docs/b43/PLAYER_STRATEGY_PROFILES.md) mục 2, 3; [kinh tế, rủi ro](docs/b43/BPLUS_ECONOMY_AND_RISK.md) mục 1.5 (cửa hàng), 3 (bản lưu).
4. Dựng lại số: `python3 docs/b43/mo_hinh_bplus/bon_kieu_choi.py` từ gốc repo (chỉ đọc `game/data`).
5. Soi kỹ các tiền đề đọc từ code: `turtle_world.gd` `_on_back` (lên lưng lúc hoàng hôn là vào đêm ngay), `night_enemy.gd` (dơi bay qua rào), `tribe.gd` `_harder`, `save_store.gd` `load_save` và `save`, `turtle_world.gd:422-441` (ba cổng chung máu rào), `shop.json` `deal` (bán gỗ, đá mỗi ngày).
6. Phản biện và cách xử lý: [REVIEW_BPLUS_DESIGN](docs/b43/REVIEW_BPLUS_DESIGN.md). **Phần sửa sau phản biện chưa được review lại**, nên soi kỹ nhất: đêm Phá Rào, mạch theo kho, MD-03, MD-30, MD-40.

### Kiểm nhanh B4.3.1 (bản B, đã thay)

1. Không đổi gameplay: `git diff --stat 65bcf4a HEAD -- game tools` phải rỗng.
2. Bản B nguyên văn: `git show c2605b2:docs/B43_MASTER_DESIGN_PROPOSAL.md`. Số mục ở các dòng dưới là của bản đó.
3. Sáu báo cáo agent và biên bản review: `docs/b43/`. Báo cáo A–F là ý kiến từng agent; chỗ nào khác nhau thì theo Master mới.
4. Nên soi kỹ: lối an toàn có thú và lối dữ có rương (4.2, MD-04, MD-25); chuyển đổi save không tăng `VERSION` (7.4); lỗi nhân Ngọc và mất chiến thắng cuối (8.3), mới đọc code, chưa tái hiện.

### Kiểm nhanh B3.2

1. Đọc [báo cáo](docs/B3_WEAPON_BALANCE_IMPLEMENTATION.md), nhất là mục 4 (tác dụng phụ) và 5 (chưa đo).
2. D1: `status_set.gd` `apply`, `step`, `strength`; mọi nơi gọi `status.apply` và `health.hit` có truyền lực đúng nguồn không.
3. D2: `projectile.gd` `_goc` trong `fire`, `_again`, `_land_fam`.
4. Test: `bash tools/ph_test.sh b32 d1` (hoặc `d2`, `d3`, `d8`), cần đủ asset. Regression: `docs/do_can_bang/b32/script/reg.sh`.

### Kiểm nhanh B3.1

1. Không đổi gameplay: `git diff --stat c52068b 789d5e1 -- game/data game/scripts game/scenes game/project.godot` phải rỗng.
2. Đọc báo cáo mục 1, 8, 10. Bốn đề xuất chính: D1 (độc theo buff), D2 (hồn thú đếm cả lần nảy), D3 và D4 (tiến hoá mất hiệu ứng diện).
3. Dựng lại bảng từ số thô: `python3 tools/do_vu_khi.py bang`. Đo lại: `gia`, `san`, `ba`, `dem` (`dem` mất khoảng 35 phút với 4 tiến trình).
4. `docs/do_can_bang/b3/script/thu_phuong_an.py` sửa tạm game để đo thử, chỉ chạy trên bản chép.

## 3. Nguồn dữ liệu chuẩn

**`game/data/*.json` đang commit là chuẩn.** Một số file do tool sinh ra rồi có chỉnh tay (`tgear.json`, `shop.json` chỉnh tay).

Chạy generator qua `python3 tools/sinh.py <tên>` (mặc định chỉ xem thử; `--ghi` mới ghi; đổi ngoài phạm vi thì từ chối). Test: `python3 tools/test_sinh.py`.

| Tool | Ghi vào |
|---|---|
| `tools/vu_khi.py` | `weapons.json` |
| `tools/trang_bi.py` | `gear.json` |
| `tools/bo_tri_cu_thu.py` | `beasts.json`. **Khoá** |
| `tools/v3/thu_so.py` | `mounts.json`. **Khoá** |
| `tools/vung_moi.py` | `buildings`, `enemies`, `map`, `nights`, `turtle`, `unlocks`. **Khoá** vì đã lệch (mục 9, câu 13) |

## 4. Chạy test

Cần Godot 4.7.2 và **đủ asset** (xem mục 8). Đường dẫn Godot lấy từ biến `GODOT`.

```bash
bash tools/ph_test.sh check        # nạp asset, chạy một lần trước
bash tools/ph_test.sh rules        # cũng có: b1, b2, b4, b41, b42, world
T=600 bash tools/ph_test.sh rua 6  # một phần regression
```

Regression đầy đủ: `rules`, `b1`, `b2`, `b4`, `b41`, `b42`, `world`, `rua 1` … `rua 26`, `rua thu_ma|thu_te|thu_ro|thu_ba|thu_hu|cuoi|cuoi2`. Script đã dùng: `docs/do_can_bang/b42/script/reg.sh` (biến `SCRATCH`; tham số: thư mục bản chép, tên lượt). Kết quả cuối: 2.004 test, 0 hỏng (sau B4.2).

## 5. Bộ đo và bot

```bash
python3 tools/do_can_bang.py do <tên>     # đo cả bảng đêm, ghi JSONL (biến OUT, JOBS, SEEDS, DAYS)
godot --headless --fixed-fps 60 --path game res://tests/do_dem.tscn -- ngay=39 do=chuan cach=dung seed=7 nha=bronze:2
bash tools/ph_test.sh ruaplay 7 thuong safe                              # bot chơi từ ngày 1
EXTRA="from=land n=4 max=9000 thu=1" T=2400 bash tools/ph_test.sh ruaplay 7 lo safe   # chơi tiếp vùng 4
```

- `do_dem`: `do=chuan|max|yeu|file`, `cach=choi|dung|vang` (né và đánh / đứng yên / không đánh).
- Bot: `who=thuong|tham|nhat|lo`. `thu=1` cho bot cưỡi cự thú mới nhất. Dòng `KT {json}` là sổ kinh tế mỗi sáng.
- Bot lưu tiến độ trong `XDG_DATA_HOME`; chơi tiếp phải dùng lại đúng thư mục đó.

## 6. Số đo thô (`docs/do_can_bang/`)

`$SCRATCH` trong file là thư mục tạm trên máy đo, đã thay tên.

| Thư mục | Nội dung |
|---|---|
| `b1/bot/` | `truoc_*` trước B1, `b1_*` sau B1 |
| `b1/regression_truoc`, `regression_sau` | Log test. Trước B1 có 1 lỗi đo thời gian tìm đường (`rua_18`), mục 11.7 |
| `game/tests/ket_qua_do/*.jsonl` | Đo đêm trước và sau B1 |
| `b2/bot/sau_*` | Bot sau B2 (mốc so là `b1/bot/b1_*`) |
| `b2/luu_dem_ngay5/`, `do5.py` | Bản lưu và script cho bảng đêm ngày 5 (mục 12.4). Output gốc không được lưu |
| `b2/regression` | Log test sau B2 |
| `b4/dem/` | Đo đêm 12, 24, 39, 43–45. **`dem12.txt` có các dòng `b2tree bench:3…` sai** (cây cũ chưa đọc `nha=`); dùng `dem12b.txt` cho các dòng đó |
| `b4/chuoi/sau_b2`, `sau_b4`, `b4_gia_truoc_b2` | Bot 45 ngày. `sau_b2/*_v1,v2` chạy trên code B2 không có `thu=1` |
| `b4/chuoi/loai_bo/` | Lượt bị loại khỏi bảng (chạy từ bản lưu dựng sẵn vì vùng 4 kẹt) |
| `b4/vung4_cheo/` | Chơi lại riêng vùng 4, đổi chéo code và bản lưu |
| `b4/do_cu_thu.txt` | Đổi từng món đồ cự thú |
| `b4/regression` | Log test sau B4 (bản cuối, sau khi sửa lỗi) |
| `b4/script/` | Script đã chạy; `kt.py`, `kt2.py` đọc dòng `KT` |

Bảng "lực chiến trước/sau" ở mục 13.2 không có file output; tái tạo bằng cách nạp bản lưu mẫu và gọi `Progress.power()`.

## 7. Bản lưu mẫu

`game/tests/luu_mau/ngay<NN>_<chuan|max>.json`, tổng 16 file, **dựng bằng máy**, không phải dữ liệu người chơi. Định dạng là bản lưu thật của `save/save_store.gd` (`validate` tại dòng 92, di chuyển bản cũ ở `_to_fam`, `_to_slot`). Khoá chính: `level`, `weapons` (tổng cấp), `gear`, `tgear`/`tworn`, `rua.day`, `rua.build`, `rua.flags`. Tạo lại: `tools/do_can_bang.py luu` (sẽ cho kết quả theo code hiện tại, không phải code lúc tạo).

## 8. Giới hạn: thiếu asset, test và simulation

- **Không build và không chạy trọn được từ repo.** `game/assets/` thiếu model `.glb`, ảnh UI, âm thanh, ảnh VFX (khoảng 190 MB). Chỉ kèm shader, 3 font (OFL) và giấy phép. Với phần đó, `rules` chạy đạt 34/34 và `tools/test_sinh.py` 26/26; `b1`, `b2`, `b4`, `b41`, `b42`, `world`, `rua` và bot dừng vì thiếu model. Muốn chạy đủ cần xin chủ dự án thư mục `game/assets/`.
- Test kiểm quy tắc và đường đi, không kiểm cảm giác chơi. Chưa có người chơi thử, chưa thử bản lưu người chơi thật, chưa đo trên điện thoại.
- Bot theo mũi tên dẫn đường. Bot không mua rương, không vào cửa hàng, **không tự xây Lò rèn, Lò gạch, Tháp đồng, Tượng Tim**.
- Đo đêm (`do_dem`) dùng bản lưu dựng theo giả định, không phải trạng thái từ lối chơi thật.
- Cùng seed vẫn ra khác nhau, nhất là chuỗi bot dài: cùng code và cùng bản lưu vùng 4 có lượt thua 0 đêm, có lượt thua hơn 20 đêm.
- VFX chuyển thể từ Eteru-ThreeJS-VFX (Apache 2.0, `game/assets/licenses/eteru/`).

## 9. Vấn đề cần review (chưa giải quyết hoặc cần kiểm lại)

| # | Câu hỏi | Code | Bằng chứng |
|---|---|---|---|
| 1 | Một nhóm cộng sát thương (B1); Tượng Tim không nhân bàn, lò rèn. Công thức có đúng và đủ không? | `progress.gd:99` `weapon_mult`, `tribe.gd:337`, `:342` | Mục 11; `test_b1.gd`; `ket_qua_do/` |
| 2 | Trần 35% máu tối đa trong 10 giây cho mọi nguồn %. Có lọt nguồn nào không? | `beast_power.gd:9–22`, `turtle_arms.gd:65–70` | Mục 11; `test_b1.gd` |
| 3 | Nguồn nhận và mốc mở vũ khí (B2). Lao trao muộn nhất ngày 6 có làm mất ý nghĩa bàn chế tạo? | `progress.gd:198` và phần sau, `weapons.json` `fam_rule.unlock` | Mục 12; `test_b2.gd` |
| 4 | Ngày sống (`day`) và ngày tiến trình (`script_day`). Đồ cự thú dùng ngày tiến trình; Lao (`progress.gd:200`) và skin (`progress.gd:325`) vẫn dùng ngày sống. Có chỗ nào sai? | `tribe.gd:8`, `:31`; `progress.gd:198`, `:325`, `:575` | `test_b4.gd` |
| 5 | Lực chiến mới, hệ số 2 (sát thương) và 0,5 (sức chịu) là tự chọn | `progress.gd:510–537` | Mục 13.8; `test_b4.gd` |
| 6 | Hết lựa chọn khi lên cấp thì +20 Vỏ Sò (tự thêm) | `progress.gd:134`, `ui/main.gd:61`, `shop.json` `earn.spare_level` | `test_b4.gd` |
| 7 | Gỗ thiếu suốt game, Vỏ Sò dư từ vùng 4 | `buildings.json`, `gear.json` | Mục 13.3, 13.9; `b4/chuoi/` |
| 8 | Nỏ xương lớn cần 80 gỗ, 3/7 lượt bot B4 không chế được. Đề xuất 30 gỗ + 50 đá chưa làm | `tgear.json` `back_ballista` | Mục 13.5; `b4/chuoi/sau_b4/` |
| 9 | **B4.1 đã thêm "Chuẩn bị thêm".** Rà máy trạng thái `rua.prep`: còn đường nào bỏ qua trùm, nhận thưởng hai lần hay kẹt không? | `turtle_world.gd` `end_night`, `begin_night`, `board`, `morning`, `begin`, `prepare`; `tribe.gd` `prep_state` | Mục 14.2; `test_b41.gd` |
| 10 | Trần công trình vùng 2 = 4 (đã chốt giữ) làm đêm 12 khó hơn cho người xây đầy | `tribe.gd:48` | Mục 13.6; `b4/dem/` |
| 11 | Tượng Tim đáng giá rất ít so với 1.500 gỗ, 1.500 đá | `tribe.gd:342`, `buildings.json` `heart` | Mục 13.7; `b4/dem/dem43.txt`, `dem45.txt` |
| 12 | Tháp đồng mở ngày 34, ô trên Ba Sừng; tác động đêm 39 | `tribe.gd:234`, `turtle_world.gd:622`, `beasts.json` | Mục 13.6; `b4/dem/dem_b4.txt` |
| 13 | `tools/vung_moi.py` lệch dữ liệu (`enemies.json`, `nights.json`, `turtle.json`), đã khoá. Muốn mở khoá phải đồng bộ script theo JSON | `tools/vung_moi.py`, `tools/sinh.py` | `python3 tools/sinh.py vung_moi` |
| 14 | Tương thích bản lưu cũ: giữ món, cấp, công trình vượt trần; Tháp đồng cho bản đã có `won4` | `save_store.gd:92`, `tribe.gd:234` | Mục 11.6, 12.3, 13.11; `test_b2.gd`, `test_b4.gd` |
| 15 | Test đổi kỳ vọng. B1: không đổi test cũ. B2: 3 chỗ trong `test_rua.gd`, 2 cảnh chụp trong `bot_rua.gd`. B4: trần công trình vùng 2 từ 5 xuống 4, Ba Sừng dựng 12 nhà thay vì 11. Có hợp lý không? | `git diff ac9291a e973042 -- game/tests`, `git diff e973042 de5998e -- game/tests` | Mục 11.7, 12.4, 13.12 |
| 16 | Bot không tự xây Lò rèn, Lò gạch, Tháp đồng, Tượng Tim nên số đo bot thiếu bốn công trình này | `tests/bot_rua.gd`, `turtle/turtle_guide.gd` | Cột công trình trong dòng `KT` |
| 17 | Cùng seed cho kết quả khác nhau: tin được tới đâu, cần bao nhiêu lượt? | `tests/do_dem.gd`, `bot_rua.gd` | `b4/vung4_cheo/` |
| 18 | B4.2 đã đặt trần hoàn theo số đã trả. Còn đường nào mua rồi hoàn mà lời không (kể cả qua lò rèn, lái buôn, Ngọc)? | `progress.gd` `gear_back_max`, `paid_worth`, `mat_worth` | Mục 15.1–15.3; `test_b42.gd` |
| 19 | Rương Ngọc: thoát game giữa ngày rồi mở lại ra kết quả khác. Phải sửa trước khi bán bằng tiền thật | `progress.gd` `open_chest`, `commit` | Mục 14.7 |
