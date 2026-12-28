# Hướng dẫn review: Beastback (PrimalHero)

Game mobile action RPG, **Godot 4.7.2**, GDScript. Bản đang review là chế độ "Lưng Rùa" (làng trên lưng cự thú, 45 ngày, 5 vùng). Tài liệu trung tâm: [docs/GAME_PROGRESSION_AND_BALANCE.md](docs/GAME_PROGRESSION_AND_BALANCE.md), mục 11 (B1), 12 (B2), 13 (B4).

## 1. Nhánh và checkpoint

Nhánh `checkpoint/game-source`. `main` chỉ có concept art, không có `game/`.

| Commit | Nội dung | Xem thay đổi |
|---|---|---|
| `ec87d3a` | Source trước B1 (mốc so sánh) | |
| `ac9291a` | B1: công thức sát thương, trần % máu, bộ đo đêm | `git diff ec87d3a ac9291a` |
| `e973042` | B2: nguồn nhận và mở khoá | `git diff ac9291a e973042` |
| `de5998e` | B4: trang bị, công trình, cự thú, lực chiến | `git diff e973042 de5998e` |
| đầu nhánh | Chỉ thêm hướng dẫn này, số đo thô, resource dạng text và font. Không đổi code | |

B3, B5, B6 (đầy đủ) và Endgame chưa làm.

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
| `docs/do_can_bang/` | Số đo thô B1, B2, B4 |

### File chính theo giai đoạn

- **B1:** `progression/progress.gd`, `turtle/tribe.gd`, `turtle/beast_power.gd`, `turtle/turtle_arms.gd`, `data/buildings.json`, `tests/do_dem.gd`, `tests/test_b1.gd`, `tools/do_can_bang.py`.
- **B2:** `progression/progress.gd`, `data/weapons.json` (`fam_rule.unlock`), `data/gear.json`, `data/buildings.json`, `turtle/shop_screen.gd`, `trader_screen.gd`, `turtle_world.gd`, `tests/test_b2.gd`.
- **B4:** `progression/progress.gd`, `turtle/tribe.gd`, `data/tgear.json`, `buildings.json`, `beasts.json`, `shop.json`, `turtle/village_screen.gd`, `tests/test_b4.gd`.

(đường dẫn tính từ `game/scripts/` hoặc `game/`)

## 3. Nguồn dữ liệu chuẩn

**`game/data/*.json` đang commit là chuẩn.** Một số file do tool sinh ra rồi có chỉnh tay (`tgear.json`, `shop.json` chỉnh tay).

| Tool | Ghi vào |
|---|---|
| `tools/vu_khi.py` | `weapons.json` |
| `tools/trang_bi.py` | `gear.json` |
| `tools/bo_tri_cu_thu.py` | `beasts.json` |
| `tools/v3/thu_so.py` | `mounts.json` |
| `tools/vung_moi.py` | `buildings`, `enemies`, `map`, `nights`, `turtle`, `unlocks`. **Đã lệch, không chạy** (mục 9, câu 13) |

## 4. Chạy test

Cần Godot 4.7.2 và **đủ asset** (xem mục 8). Đường dẫn Godot lấy từ biến `GODOT`.

```bash
bash tools/ph_test.sh check        # nạp asset, chạy một lần trước
bash tools/ph_test.sh rules        # cũng có: b1, b2, b4, world
T=600 bash tools/ph_test.sh rua 6  # một phần regression
```

Regression đầy đủ: `rules`, `b1`, `b2`, `b4`, `world`, `rua 1` … `rua 26`, `rua thu_ma|thu_te|thu_ro|thu_ba|thu_hu|cuoi|cuoi2`. Script đã dùng: `docs/do_can_bang/b4/script/reg.sh`. Kết quả cuối: 1.793 test, 0 hỏng (sau B4).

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

- **Không build và không chạy trọn được từ repo.** `game/assets/` thiếu model `.glb`, ảnh UI, âm thanh, ảnh VFX (khoảng 190 MB). Chỉ kèm shader, 3 font (OFL) và giấy phép. Với phần đó, `rules` chạy đạt 34/34; `b1`, `b2`, `b4`, `world`, `rua` và bot dừng vì thiếu model. Muốn chạy đủ cần xin chủ dự án thư mục `game/assets/`.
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
| 9 | Thua đêm trùm là đánh lại ngay, không có ban ngày để kiếm đồ: có vòng lặp thua không lối ra? Chưa kiểm người chơi nâng đồ được giữa hai lần đánh | `turtle_main.gd:50`, `turtle_world.gd:688` | `b4/vung4_cheo/`, `b4/chuoi/loai_bo/` |
| 10 | Trần công trình vùng 2 = 4 (đã chốt giữ) làm đêm 12 khó hơn cho người xây đầy | `tribe.gd:48` | Mục 13.6; `b4/dem/` |
| 11 | Tượng Tim đáng giá rất ít so với 1.500 gỗ, 1.500 đá | `tribe.gd:342`, `buildings.json` `heart` | Mục 13.7; `b4/dem/dem43.txt`, `dem45.txt` |
| 12 | Tháp đồng mở ngày 34, ô trên Ba Sừng; tác động đêm 39 | `tribe.gd:234`, `turtle_world.gd:622`, `beasts.json` | Mục 13.6; `b4/dem/dem_b4.txt` |
| 13 | `tools/vung_moi.py` lệch dữ liệu: chạy lại đổi chỉ số trong `enemies.json`, `nights.json` và chữ trong `turtle.json` | `tools/vung_moi.py` | Chạy trên bản chép rồi `git diff` |
| 14 | Tương thích bản lưu cũ: giữ món, cấp, công trình vượt trần; Tháp đồng cho bản đã có `won4` | `save_store.gd:92`, `tribe.gd:234` | Mục 11.6, 12.3, 13.11; `test_b2.gd`, `test_b4.gd` |
| 15 | Test đổi kỳ vọng. B1: không đổi test cũ. B2: 3 chỗ trong `test_rua.gd`, 2 cảnh chụp trong `bot_rua.gd`. B4: trần công trình vùng 2 từ 5 xuống 4, Ba Sừng dựng 12 nhà thay vì 11. Có hợp lý không? | `git diff ac9291a e973042 -- game/tests`, `git diff e973042 de5998e -- game/tests` | Mục 11.7, 12.4, 13.12 |
| 16 | Bot không tự xây Lò rèn, Lò gạch, Tháp đồng, Tượng Tim nên số đo bot thiếu bốn công trình này | `tests/bot_rua.gd`, `turtle/turtle_guide.gd` | Cột công trình trong dòng `KT` |
| 17 | Cùng seed cho kết quả khác nhau: tin được tới đâu, cần bao nhiêu lượt? | `tests/do_dem.gd`, `bot_rua.gd` | `b4/vung4_cheo/` |
