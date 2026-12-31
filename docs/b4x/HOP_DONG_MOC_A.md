# Hợp đồng mốc A (ba ngày đầu chơi được)

Đọc trước khi viết. Khung đã có ở commit "add per-save calendar…". Thiết kế gốc: `/mnt/hdd/tiennh/GameFree/PrimalHero/docs/VERTICAL_SLICE_PLAN.md` mục 2, 3 và `docs/b4x/02…07`. Chỗ nào khác nhau thì theo file này.

## Mốc A phải chứng minh
1. Ngay ngày 1 biết: làng gặp chuyện gì, Cụ Rùa đi đâu, vì sao, nơi kế có gì.
2. Ba ngày là ba chuyện, ba địa hình khác nhau. Không phải farm.
3. Ná thưởng khi đang chạy, Lao thưởng khi đứng lại.
4. Thứ làm ban ngày nhìn thấy được và đổi trận đêm đó.
5. Bàn chế tạo được dựng vì có tường đá chặn đường, không vì "tới lượt".

Người chơi dùng **một ngón để chạy**, đánh tự động. **Không thêm nút lúc đánh. Không dòng chữ hướng dẫn dài.** Chỗ đứng là kỹ năng duy nhất.

## Ba ngày (nội dung chữ ở `data/story.json`, Lead giữ)
| Ngày | Địa hình | Việc | Đêm |
|---|---|---|---|
| 1 Bìa Rừng | bãi thoáng, một tảng đá lớn | 3 lần quái chui từ bụi (1, 2 hai bên, 3 chụm) → thẻ nét → lợn giáp đá: đứng trước tảng đá, nó húc vào đá thì vỡ giáp, choáng 2 giây → 10 gỗ → đất rung | phía tây |
| 2 Mỏ Đá Cũ | ba bậc đá nối bằng dốc hẹp, tường nứt chắn lối thẳng, **lối mòn vòng phía nam** cho người không phá | vết móng → phá tường (lao nặng, hoặc dụ lợn húc) → 10 đá → đầu đàn giáp đá → mảnh sừng | phía đông; mang đủ 10 đá về thì có **đống đá chặn cổng đông**, quái qua đó chậm |
| 3 Suối Gãy Cầu | suối sâu cắt ngang, thân gỗ dựng đứng, **bãi cạn phía đông** đi vòng được, đông quái hơn | dụ lợn húc đổ gỗ thành cầu, hoặc lội vòng → bóng sừng trên gờ đá → tiếng kêu cứu | hạ cầu rồi thì **không có đợt phía tây**; lội vòng thì đủ hai phía |

Không kẹt: mọi đích có ít nhất một đường khác. Bỏ dở, hết giờ, chết: sáng sau vẫn sang ngày mới, chỉ là không có lợi ích của việc chưa làm (không tự tặng).

## Chủ file (không ai sửa file của người khác; cần đổi thì ghi vào báo cáo)
| Người | File |
|---|---|
| **Lead** | `tribe.gd`, `progress.gd`, `save_store.gd`, `data_db.gd`, `b4x.gd`, `journey.gd`, `story.gd`, `data/b4x.json`, `data/journey.json`, chữ trong `data/story.json` |
| **Level** | `turtle_world.gd`, `world.gd`, `zones.gd`, `zone_builder.gd`, `turtle.gd`, `guide.gd`, `turtle_guide.gd`, `hunt_poi.gd`; file mới `scripts/b4x/story_day.gd`, `terrain.gd`; phần `map` và toạ độ trong `data/story.json` |
| **Combat** | `combat_controller.gd`, `projectile.gd`, `enemy.gd`, `night_enemy.gd`, `boss.gd`, `player.gd`, `health.gd`, `traits.gd`, `data/traits.json`; file mới `scripts/b4x/stance.gd` |
| **VFX** | `juice.gd`, `vfx.gd`, `flip.gd`, `warm.gd`, `skill_fx.gd`, `held.gd`, `telegraph.gd`, `assets/shaders/*`; file mới `scripts/b4x/fx_*.gd`, `tests/phong_vfx.*` |
| **UI** | `scripts/ui/*`, `turtle_hud.gd`, `turtle_main.gd`, `turtle_coach.gd`, `turtle_talk.gd`, `night_screen.gd`, `late.gd`; file mới `scripts/b4x/*_screen.gd`, `notice_queue.gd`, `hud_gate.gd` |

## Giao diện giữa các phần (chữ ký cố định)
**Level cấp cho người khác**, trên `TurtleWorld`:
- `signal story_step(step: Dictionary, idx: int, total: int)`: bước mới bắt đầu; `{}` khi hết việc.
- `signal story_done(id: String)`: một bước vừa xong. `signal rumble(k: float)`: đất rung.
- `func in_fight() -> bool`: có quái sống, đang đuổi, trong 12 m; giữ thêm 1 giây sau khi hết.
- `var story: StoryDay` (null khi không có chuyện). `story.now() -> Dictionary` là bước đang làm.
- `StoryDay.on_strong_hit(p: Vector3, r: float)`: Combat gọi khi lao nặng hay Sỏi khổng lồ chạm đất/tường; Level quyết định tường nào vỡ.
**Combat cấp**, trên `Enemy`:
- `var rock: int` số lớp giáp đá, 0 là không có. `func give_rock(n: int)`. Còn giáp: đòn thường chỉ 15% sát thương và gọi `Juice.chip`; kỹ năng không tự tung vào nó.
- `func stagger(sec: float)`: choáng, đứng yên, không ra đòn (tính cả đang gồng). `func staggered() -> bool`.
- `signal crashed(col: Object, p: Vector3)`: con húc đâm vật cứng. Mất một lớp giáp, choáng 2 giây. Hụt không đâm gì thì không mất.
- `Stance.kind() -> String` ("run" cầm Ná, "still" cầm Lao, ""), `Stance.k() -> float` 0..1.
**VFX cấp**: ruột các hàm trong `juice.gd`. Combat và Level chỉ gọi, không tự vẽ hiệu ứng mới.
**UI cấp**: `Notice.say(kind, title, text, icon, prio)`; Lead nối các chỗ gọi cũ qua `TurtleHud`.

## Luật cứng
- Mọi hành vi mới phải nằm sau `B4x.on("…")`. Tắt công tắc hoặc bản lưu không có `cal` thì **y hệt bản 1.5**.
- `schema_version` giữ 3. Không đụng `~/.local/share/primal-hero*`. Chạy game tay phải đặt `XDG_DATA_HOME` riêng.
- Dưới 700 node trên đất săn; tối đa 20 khối chắn. Vật liệu, shader mới phải khai ở `warm.gd` (Level, Combat cần thì ghi vào báo cáo cho VFX).
- Đất phẳng, không đổi y. Bậc, vách, nước là hình + khối chặn. Khối chặn nước **không chặn đạn** (lớp va chạm mới, bit 5 = 16); vách đá chặn cả hai. Lối đi rộng ít nhất 3,5 m. Không góc chữ U vì quái không tìm đường.
- Không `Engine.time_scale` (trừ chỗ hạ trùm có sẵn). Không tăng máu, số quái để kéo dài. Không làm hero chậm đi.
- Chỉ dùng asset sẵn có. Thiếu thì ghi vào báo cáo: tên, dùng ở đâu, kích cỡ, mô tả để vẽ.
- Chữ trong game và chú thích mã: tiếng Việt, theo lối viết mã sẵn có (dòng ngắn gọn, chú thích nói vì sao).
- Không cài gói, không tải gì về. Không push, không merge, không đụng cây khác. Commit nhánh của mình được, tiếng Anh ngắn kiểu `feat(b4x): …`, **không** dòng tên AI.

## Chạy và kiểm
- Kiểm biên dịch: `bash tools/ph_test.sh check` (in ra số file, không có dòng lỗi là đạt).
- Mọi lệnh có Godot đi qua hàng đợi: `~/lam_viec/ph_b4x/xep.sh bash tools/ph_test.sh …`. Không chạy hồi quy toàn bộ, Lead chạy.
- Test riêng: `tests/test_b4x_<phần>.gd/.tscn`, in `B4X_<PHẦN>: N test, M hỏng`, gọi `bash tools/ph_test.sh b4x_<phần>`. Mẫu: `test_b4x_nen.gd`. **Mỗi hành vi quan trọng phải có test đỏ khi phá mã**; phá thử ít nhất ba chỗ và ghi lại.
- Chụp ảnh: `xvfb-run -a -s "-screen 0 1280x1400x24" <godot> --path game --resolution 540x960 --audio-driver Dummy …`; xem `mode=shots` trong `tests/bot_rua.gd`. Tự xem ảnh bằng mắt trước khi báo xong. Ảnh để ở `~/lam_viec/ph_b4x/log/anh_<phần>/`, chỉ giữ ảnh cần báo cáo.
- Godot: `~/Applications/godot/Godot_v4.7.2-stable_linux.x86_64`.

## Báo cáo cuối (dưới 60 dòng)
Đã làm gì; file đổi; test (số kiểm, đã phá thử chỗ nào); ảnh nên xem; chỗ chưa xong hoặc nghi ngờ, nói thẳng; việc cần người khác; asset thiếu.
