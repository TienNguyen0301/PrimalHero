# C — Hoạt động phụ: di tích, săn thú, thử thách, bất ngờ (02/01/2027)

Đề xuất, chưa sửa mã. Mã đọc ở `~/lam_viec/ph_b4x/bay/game` (đang có người sửa, số dòng có thể lệch). Số giờ và số cân bằng là ƯỚC TÍNH, chưa đo.

## 0. Đã thấy trong mã, cả nhóm cần biết
- `data/poi.json` `on`: `trail, vein, alpha, chest` đều **false**. Mã `hunt_poi.gd` (dấu thú, đầu đàn lớn) đã viết mà đang tắt.
- Đủ đồ nghề làm dungeon mà không cần mã mới nhiều: bước `lure/break/kill` (`story_day.gd`), 13 bước `story_late.gd`, khối `cliff/wall/gate/boulder/log/water` (`terrain.gd`), hiểm hoạ `ash/lava/đất nứt` (`hazard.gd`), 7 khuôn + soát đường (`tools/chuyen/khuon.py`).
- `Progress.save()` giữa ngày và khi app tạm dừng chỉ ghi **mốc sáng** (`progress.gd` `_mark`). Chạy hoạt động từ buổi sáng, chỉ `commit()` khi thắng thì tắt game giữa chừng không mất, không nhân đôi gì.
- Quái `stone_rhino/beetle_queen/raptor_chief/basalt_king` chết là rơi vũ khí, trang bị (`_loot`). Hoạt động phụ **phải chặn** chỗ này, không thì thành máy farm.

## 1. Khung chung "chuyến phụ" (dùng cho cả 4 nhóm trừ sự kiện bất ngờ)
- **Vào:** buổi sáng, trên lưng. Một cổng đá nhỏ (`env_gate_keystone`) cạnh chỗ xuống đất; đứng vào thì mở danh sách thẻ (hình + sao). Chỉ hiện sau `Tribe.beaten(1)`. Đã xuống đất trong ngày thì cổng khoá tới sáng sau.
- **Tốn:** không tốn ngày, không tốn đồ, không vé. Không đồng hồ, không chuông, không đêm. Nên không thể lỡ chuyện hay đêm thủ.
- **Thua/gục/bỏ:** về làng, đầy máu, không mất gì; thử lại ngay. Nút thoát nằm trong menu tạm dừng (không thêm nút lúc đánh).
- **Rơi đồ:** trong chuyến phụ không gỗ, đá, Vỏ Sò, XP, vũ khí, trang bị; chỉ tim hồi máu. Không tính vào nhiệm vụ ngày (`Tasks`).
- **Chơi lại:** thưởng lớn một lần. Sau đó mỗi nơi có 3 dấu sao, mỗi sao một lần: (1) qua không bị bẫy địa hình trúng, (2) hạ một quái bằng địa hình, (3) dưới mốc giờ. Đủ sao thì chỉ còn kỷ lục giờ.
- **Không tăng máu quái** theo cấp hero; dùng chỉ số gốc. Mạnh hơn thì dễ hơn, chấp nhận.
- **Lưu:** một lần `Progress.commit()` khi thắng, lúc đã về lưng. Tắt giữa chừng: mở lại đúng sáng đó.
- **Khoá:** `rua.side = {"v":1, "ruin":{"gieng":{"won":1,"star":5,"best":78}}, "beast":{}, "trial":{}, "enc":{}}` (`star` là bit). `rua` giữ khoá lạ khi nạp, `schema_version` 3 không đổi.
- **Mã:** file mới `scripts/side/side_run.gd` (vào, ra, thắng, thua, sao), `side_screen.gd` (danh sách), `data/side.json` (bản đồ + bước, cùng dạng `story_2.json`), `tools/chuyen/ben.py` (sinh + soát đường). Sửa:
  - `turtle_world.gd`: `_build_hunt(d := {})` nhận bản đồ ngoài; `side_enter()` cạnh `leave()` (chạy `cyc.start(DAY, 0.0)`, không đụng `day`); `late()` và `board()` rẽ sang `side_run` khi đang chuyến phụ; `on_enemy_died` bỏ rơi đồ; `ring_bell` tắt.
  - `story.gd`: `Story.side` đè `day()/late()/st()`, để cờ bước nằm trong bộ nhớ tạm, **không** ghi vào `rua.story.flags`.
  - `build`: cự thú đứng yên (`shell.speed = 0`) ở mép đông làm lối vào/ra.
- **Chi phí khung:** 10–12 giờ agent. Đây là phần đắt nhất, ba nhóm dùng chung.

## 2. Nhóm 1 — Di tích cổ (60–120 giây)
**Vui ở đâu:** giải một chỗ bằng địa hình và bầy quái; khác ngày thường vì không gom, không đồng hồ, phòng sau khoá cho tới khi làm xong phòng trước.

Mở: sáng ngày 8 có cổng và di tích 1 (Agent B có thể dời sang 9 nếu ngày 8 đã đầy vì Ma Mút). Các di tích sau mở theo `cn`/trùm. Cửa phòng = khối `gate` mở theo `open_with`.

| Di tích (khuôn, `theme`) | Mở | Phòng 1 | Phòng 2 | Phòng 3 | Giờ | Thưởng lần đầu |
|---|---|---|---|---|---|---|
| **Giếng Đá** (K ba bậc, `quarry`) | ngày 8 | `lure`: dụ lợn rừng húc `boulder`, đá nứt đôi mở cửa | `nests`: 2 ổ `rock_lizard`, dập đủ thì cửa mở | `haul` tảng `env_heart_stone` tới bệ dưới mưa đá (`hazard`), rồi 1 `stone_rhino` húc | 90s | Di vật 1 (D) + bích hoạ 1 |
| **Hầm Pha Lê** (T ổ tròn, `cave`) | `cn≥4` vùng 2 | `break`: phá tường nứt `wall` trong khi `cave_bat` bổ nhào | `haul` 2 `env_quartz` đặt lên 2 `env_ley_pillar`, `crystal_beetle` giáp đi tuần | `guard` trong vòng sáng `env_crystal_arch` 40s, 3 đợt; cuối 1 `beetle_queen` | 110s | Di vật 2 |
| **Tháp Chuông Đổ** (X ngã tư, `ash`) | hạ trùm 2, `cn≥6` | `cross`: lựa nhịp băng qua đàn thú chạy ngang | `nests` ở 2 trong 4 góc, chọn góc nào trước | `guard` chuông `env_bell` 45s, `ember_raptor` + `ember_pup` | 100s | Di vật 3 |
| **Lò Cũ** (R khe dọc, đá đen) | vùng 4 | `trail` theo dấu búa, đất nứt (`hazard`) | `flee` dung nham dọc khe | `lure`: dụ `trau_lua` húc `log` bắc cầu; `basalt_beetle` giữ đầu cầu | 80s | Di vật 4 |

- Asset sẵn: `env_monolith`, `env_boss_gate`, `env_brazier`, `env_obsidian`, `env_steam_vent`, `mural()`, model quái kể trên. Vẽ mới: **0** cho bản đầu (icon thẻ dùng icon quái). Muốn đẹp: 4 ảnh bìa thẻ.
- Nối: `data/side.json.ruin.*`; khoá `rua.side.ruin`. Bẫy "đá rơi" Giếng Đá cần thêm một `kind` trong `hazard.gd` (hoặc dùng `ash`).
- Chi phí: 4 giờ di tích đầu, 2–3 giờ mỗi cái sau. Dưới 700 node, khối chắn ≤ 20 (khuôn đang 6–8 + 3 cửa).
- Rủi ro: bước `lure` phụ thuộc thú húc đúng hướng, phải thử tay; `boulder` chưa hỗ trợ ở khuôn chương 2+ thì soát `reserve`; chơi 4 cái liền một sáng rồi hết (chấp nhận, vì rải theo vùng).

## 3. Nhóm 2 — Săn thú tinh anh và huyền thoại
**Vui ở đâu:** một con to, đòn báo trước rõ, thắng nhờ đọc đòn và dụ nó vào địa hình; khác ngày thường vì cả trận chỉ một đối thủ có tên.

Hai tầng:
- **Tinh anh (trên bản đồ ngày thường):** bật lại lối `alpha` của `hunt_poi.gd` theo công tắc riêng `side.elite`, **không** bật `econ()` (đụng kinh tế và màn chọn đường). Từ ngày 10, 3–4 ngày một lần, đứng ở chỗ `spots.goal`, viền cam, không bắt buộc. Tốn giờ trong ngày đó; chuông vẫn như cũ. Gục thì theo luật `late()` hiện có. Thưởng: 1 Lõi + dấu tích của loài (mở chuyến huyền thoại). Không mọc ở ngày chuyện có `guard/escort/flee` và ngày trùm.
- **Huyền thoại (chuyến phụ, khung mục 1):** đủ 2 dấu tích của vùng thì thẻ sáng. 3 bước: `trail` 3 vết → `see` ổ → đánh. Model thú cưỡi phóng 1,8 lần, tô sắc riêng; không cần vẽ.

| Con (model) | Dựa AI | Đòn và địa hình | Khuôn | Thưởng lần đầu |
|---|---|---|---|---|
| Heo Đá Già (`mount_boar`) | `charge` | húc 2 lần liền; húc `boulder` thì choáng 4s | M | bạn đồng hành/biến thể thú (D) |
| Tê Giác Pha Lê (`mount_rhino`) | `charge` | giáp chỉ vỡ khi húc `wall`; gọi 2 bọ | T | như trên |
| Phượng Tro (`mount_phoenix`) | `ranged` + `fly` | thả than (`hazard ash`), hạ thấp khi đứng trên `env_brazier` tắt | X | như trên |
| Trâu Nham Vương (`mount_lavabuffalo`) | `charge` | để vệt lửa; dụ xuống `water` thì nguội giáp | D | như trên |

- Thua: về làng, không mất gì. Chơi lại: 3 sao (không trúng đòn húc; choáng nó 3 lần; giờ).
- Nối: `data/enemies.json` thêm 4 mục (`model` trỏ thú cưỡi, clip `idle/run` khác quái, cần ánh xạ clip đòn); `side.json.beast`; `rua.side.beast.<id>` và `rua.side.mark.<vùng>`. Nhận thú qua `Progress.tame()` nếu D chốt.
- Chi phí: tinh anh 3 giờ; huyền thoại 5 giờ con đầu (AI, clip) + 2–3 giờ mỗi con. Asset mới: 0.
- Rủi ro: model thú cưỡi **không có hoạt ảnh đánh**, đòn phải diễn bằng gồng, vạch đỏ, lắc thân; có thể trông yếu. Phải thử trước khi làm con thứ hai. `water` làm nguội giáp là mã mới.

## 4. Nhóm 3 — Thử thách bộ lạc chơi lại
**Vui ở đâu:** một luật lạ, ngắn 45–75 giây, đua với kỷ lục của chính mình; khác ngày thường vì bị bó tay bó chân có chủ đích.

Mở: ngày 11–12 (Mèo làm chủ trò, sau khi di tích đã quen). Vào từ cổng, tab trống da. Mỗi lần chỉ bày 2 thử thách, xoay theo `day()/3` (ngày trong game, không theo giờ thật). Thua thì làm lại. Cả bốn đều chạy trên bản đồ phụ, **không dùng làng thật** nên lều và rào không hỏng.

| Thử thách | Luật | Bước dùng lại | Bản đồ | Đổi lối chơi |
|---|---|---|---|---|
| Chạy Đá Lở | tới đích trước đá, 45s | `flee` quake | R | chỉ né, không đánh được gì đáng |
| Giữ Lửa | đứng trong vòng 60s, 4 hướng | `guard` fire | K | vũ khí **cho mượn** theo tuần (Lao/Ná/Boomerang...) |
| Dắt Đàn | đưa 5 thú về chuồng qua đàn chạy ngang | `lead` + `cross` | D | canh nhịp |
| Mượn Tay Núi | hạ hết khi vũ khí gần như không sát thương | `lure` | M | chỉ thắng bằng địa hình |

- Thưởng: 3 mốc đồng/bạc/vàng, mỗi mốc một lần: đồ trang trí (mai, yên, lều qua `Progress.s.look`), trang phục người săn (`skins.json`), 3 Ngọc ở mốc vàng. Không sức mạnh.
- Chơi lại: xoay vòng; đủ mốc thì còn kỷ lục. Khoá `rua.side.trial.<id> = {"medal":0..3,"best":s}`.
- Nối: `side.json.trial`, cần "cho mượn vũ khí" tạm trong `side_run` (không ghi `equipped`) và hệ số sát thương tạm.
- Chi phí: 6 giờ bốn cái (sau khung). Asset mới: 0; đồ trang trí mới do Agent D/E quyết.
- Rủi ro: dễ bị cảm giác "bài tập"; kho đồ trang trí có thể không đủ 12 mốc; mượn vũ khí đụng `combat` là chỗ dễ sinh lỗi.

## 5. Nhóm 4 — Rẽ nhánh và sự kiện bất ngờ
**Vui ở đâu:** đang đi săn thì gặp chuyện không báo trước, làm hay bỏ tuỳ mình; khác ngày thường vì bản đồ quen bỗng có thứ lạ.

- Không phải chuyến phụ: một node `encounter.gd` gắn vào bản đồ ngày thường (cùng kiểu `HuntPoi`), 3–4 ngày một lần từ ngày 8, 15–30 giây, không đồng hồ riêng, chuông vẫn như cũ. Lệch lịch với `Tribe.roll_event` (bão tro, lái buôn, trăng đỏ, làng hoang) và tinh anh: **mỗi ngày tối đa một thứ lạ**.
- Bỏ qua hay trễ: biến mất, không phạt, vài ngày sau có thể gặp lại. Gục/trễ theo `late()` sẵn có.
- Rẽ nhánh: dùng `fork` (đứng cạnh 1 nhịp để chọn), không mũi tên. Nhánh chỉ đổi **nơi phụ nào mở và thưởng ngoài lề**, không đổi cốt truyện, không đổi trùm.

| Mẫu | Diễn | Bước | Asset | Thưởng |
|---|---|---|---|---|
| Con non lạc | tiếng kêu, dắt về tổ | `lead` | `con_non` | sau 2 ngày mẹ nó thả đồ trang trí; đếm tới 3 con thì có thú (D) |
| Lái buôn bị vây | hạ bầy rồi đưa tới mép đường | `nests` + `escort` | `npc_villager_b`, `cur_stall` | mở quầy `trader` sẵn có hôm đó |
| Sao rơi | cột sáng, vác mảnh về | `see` + `haul` | `env_obsidian` | mảnh di vật (D), đủ 3 ghép 1 |
| Hố sụt | đất rung, lộ cửa | `see` | `env_boss_gate` | mở di tích **ẩn** thứ 5 trong cổng |
| Hai tiếng gọi | `fork`: cứu tổ chim hay mở bia cổ | `fork` | `env_monolith`, `env_chest` | một trong hai nơi phụ; cái kia gặp lại sau ≥ 6 ngày |

- Nối: gọi ở cuối `_build_hunt` khi không `prep`, không `story` có bước giữ người; `rua.side.enc = {"next":day,"seen":{id:n}}`. Ghi cùng mốc sáng hôm sau (như thú bắt bằng dấu chân), tắt giữa ngày thì gặp lại.
- Chi phí: 5 giờ khung + 1–2 giờ mỗi mẫu. Asset mới: 0.
- Rủi ro: ngày chuyện đã có bước riêng, chồng thêm làm rối mũi tên (chỉ một mũi tên: của chuyện; sự kiện chỉ có dấu sáng và tiếng); phải soát chỗ đặt không đè khối chắn trên cả 45 ngày.

## 6. Cần từ Agent D
- 4 di vật cho di tích, đổi **cách chơi** chứ không cộng sát thương (ví dụ: húc địa hình choáng lâu hơn, đứng yên dựng khiên nhỏ) để không phá cân bằng đêm. Thêm 1 di vật ghép từ 3 mảnh sao rơi.
- Chốt thưởng huyền thoại: thú mới hay biến thể thú đã có; con non lạc cho thú nào.
- Di vật đeo ở màn nào, khoá bản lưu nào (`rua.side` chỉ lưu "đã lấy").

## 7. Chấm điểm
Hấp dẫn, giữ chân, tái dùng: 5 là tốt nhất. Chi phí: 5 là đắt nhất. Ảnh hưởng xấu: 5 là nguy hại nhất.

| Nhóm | Hấp dẫn | Giữ chân | Chi phí | Tái dùng asset | Ảnh hưởng xấu | Giờ (cả khung) |
|---|---|---|---|---|---|---|
| 1 Di tích | 5 | 4 | 3 | 5 | 1 | 20–25 |
| 2 Săn tinh anh/huyền thoại | 5 | 4 | 4 | 4 | 2 | 15–18 thêm sau khung |
| 3 Thử thách | 3 | 3 | 2 | 5 | 2 | 6 thêm sau khung |
| 4 Bất ngờ/rẽ nhánh | 4 | 4 | 3 | 5 | 3 | 10–14, không cần khung |

## 8. Xếp hạng và đề xuất
1. Di tích (MUST) 2. Bất ngờ/rẽ nhánh (SHOULD) 3. Săn huyền thoại (SHOULD; tinh anh làm trước vì rẻ) 4. Thử thách (COULD).

**Prototype đúng một thứ: di tích "Giếng Đá".** Lý do: mở được ngay sau trùm đầu; dựng ra khung chuyến phụ mà nhóm 2 và 3 dùng lại; tách khỏi ngày thường và bản lưu nên không thể làm kẹt chiến dịch; không cần vẽ gì; kiểm được câu hỏi lớn nhất là "bỏ gom, bỏ đồng hồ thì có vui không".

**Bản tối thiểu chơi được (ƯỚC TÍNH 10–12 giờ):**
- Cổng hiện khi `beaten(1)`, đứng vào là xuống luôn (chưa có màn danh sách); mở thử bằng tham số URL như `?ngay=8`.
- Một bản đồ khuôn K, 3 phòng đúng bảng mục 2, 2 khối `gate`; đá rơi dùng `hazard ash`.
- Thắng: bích hoạ sáng, một phần thưởng giả (một món trang trí) tới khi D có di vật. Chưa có sao.
- Thua: về làng ngay. Không rơi đồ, không XP.
- Đạt khi: chủ dự án chơi không cần đọc chữ, qua trong 60–150 giây, tự muốn vào lại; tắt app giữa chừng mở lại đúng sáng đó, ví không đổi; test cũ ngày 1–7 không đổi kết quả.
