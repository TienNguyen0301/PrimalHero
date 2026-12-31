# Hợp đồng "chơi là hiểu" (ba ngày đầu, làm lại)

Thay phần nội dung của `HOP_DONG_MOC_A.md`; các **Luật cứng**, cách chạy, cách báo cáo ở file đó vẫn giữ nguyên, đọc cả hai. Nền: nhánh `b4x/moc_a`. Bản đối chứng: nhánh `b4x/doi_chung`, không ai sửa.

## Chủ dự án yêu cầu gì
Người chơi bỏ qua mọi thoại, không đọc chữ nào, chỉ nhìn và kéo một ngón vẫn phải: tìm được mục tiêu, hiểu vũ khí mới, biết vì sao xây, thấy Cụ Rùa có vấn đề và cả làng đang tiến tới một nơi, phân biệt được ba ngày, và thấy vui. Tắt tiếng vẫn hiểu.
- Mỗi cơ chế theo thứ tự: **thấy vấn đề → thử → nhận công cụ → dùng → kết quả đổi rõ trước mắt**.
- Tối đa **3 khoảnh khắc dừng game** (mỗi ngày một, `moment` trong story.json). Không mở khi đang đánh hay đang giữ cần. Bỏ qua được ngay.
- **Không thay hộp thoại bằng dải chữ khác.** Trong lúc chơi: hình, số, hiệu ứng, động tác. Bong bóng có chữ nhiều nhất 4 chữ và bỏ chữ đi vẫn phải hiểu.
- Không biến thành chuỗi bài học. Ít bước hơn, mỗi ngày một khoảnh khắc đáng nhớ, có chỗ để tự khám phá. Không farm, không cảnh dài không bỏ qua được. Không cướp cần điều khiển quá 1,5 giây.

## Ba ngày
| | Nhịp chính (nhiều nhất 5) | Nhớ mãi | Mang về → thấy ở làng | Đêm |
|---|---|---|---|---|
| **1 Bìa Rừng** | bụi rung → **cứu người làng bị vây** (thẻ nét) → dụ lợn húc vỡ tảng đá → nhặt **mảnh đá ấm** trong đá vỡ → gỗ | đá nứt đôi, lộ thứ phát sáng | mảnh đá ấm đặt lên mai: **sương tan quanh nó**, Cụ mở mắt. Người được cứu đi lại trong làng | từ phía bụi cỏ (tây) |
| **2 Mỏ Đá Cũ** | (sáng) sỏi nảy khỏi đá chắn đường → dựng Bàn, lao được vót ra → đứng yên ném **vỡ tường** → đá → đầu đàn giáp đá → mảnh sừng | tường sập một phát | đống đá chặn cổng đông | có đá: quái bị cản; không: con to vào |
| **3 Suối Gãy Cầu** | ba con lợn húc **đổ cây thành cầu** → sang bờ → lần dấu chân tới cái túi → bóng Vua Sừng Đá → tiếng kêu | cây đổ thành cầu | cầu nối, Cụ Rùa sang suối | có cầu: hết đợt tây |
Mục đích lớn: Cụ Rùa **lạnh dần** (sương trên mai, hơi thở khói, bước chậm), nguồn ấm là Đá Tim cuối đường. Mảnh đá ấm ngày 1 nguội dần qua mỗi đêm, nên phải đi tiếp. Nó chỉ là hình, không cộng chỉ số.

## Khung đã có (Lead, commit trên moc_a)
- `NoRead.on()`, `NoRead.mute()`, `NoRead.t(s)`: chế độ thử không chữ. Bật bằng `-- khongchu=1` hoặc `?khongchu=1`. **Mọi chữ không thiết yếu của ba ngày đầu phải bọc `NoRead.t()`.** Thiết yếu: số máu, số đồ, đồng hồ, nhãn nút.
- `tw.tell(k)`: k là khoá trong `moment` hoặc `pics` của ngày. `signal bubble(q)`, `signal moment(k)`. `Bubble` vẽ bong bóng hình trên đầu `tw.speaker(who)`; muốn thêm người nói thì cho node vào nhóm `"noi:<tên>"` (đang dùng: chief, turtle, roc, bup, dan).
- `Teach` (node con của tw): `made(id)` được gọi khi vừa có "bench", "fence", "spear"… Màn UnlockScreen **không còn mở** trong ba ngày đầu; lao tự lên tay chính ở ngày 2.
- `BeastMood` (node con của tw).
- Bước trong story.json có `pic: [icon, …]` cho ô việc; `pic_tay` khi chưa có lao. Kiểu bước mới phải làm: `rescue`; `look: "ember"`; `scene` có `near: [x, z, r]` (tới gần mới diễn); `flee: true` (đất rung kèm đàn thú chạy).
- `diary` mỗi ngày: lời đầy đủ, chỉ xem lại ở bản đồ hành trình.

## Người và file (không sửa file người khác; cần thì ghi vào báo cáo)
| Agent | Cây làm việc | File |
|---|---|---|
| **A Visual Tutorial** | `vfx` | `scripts/b4x/teach.gd` (và file mới `teach_*.gd`), `turtle_coach.gd`, `coach.gd`, `turtle_guide.gd`, `site.gd` (công trường), `tests/test_b4x_day.*` |
| **B Level** | `level` | `story_day.gd`, `terrain.gd`, `turtle_world.gd`, `zones.gd`, `zone_builder.gd`, `hunt_poi.gd`, `map`/`steps`/`night` trong `story.json`, `tests/test_b4x_chuyen.*`, `test_b4x_dia_hinh.*`, `b4x_level.gd`, `do_dem_b4x.*` |
| **C Combat, VFX** | `combat` | `combat_controller.gd`, `projectile.gd`, `enemy.gd`, `night_enemy.gd`, `player.gd`, `stance.gd`, `traits.gd`, `juice.gd`, `fx_*.gd`, `vfx.gd`, `held.gd`, `telegraph.gd`, `warm.gd`, shader đánh nhau, `tests/test_b4x_danh.*`, `test_b4x_vfx.*` |
| **D UI** | `ui` | `bubble.gd`, `story_hud.gd`, `turtle_hud.gd`, `turtle_talk.gd`, `night_screen.gd`, `trait_screen.gd`, `stick_art.gd`, `unlock_screen.gd`, `notice_queue.gd`, `hud_gate.gd`, `ui_kit.gd`, `tests/test_b4x_ui.*` |
| **E Journey** | `journey` | `beast_mood.gd` (và file mới `folk_*.gd`), `turtle.gd`, `journey_map_screen.gd`, `journey.gd`, `data/journey.json`, shader sương, `tests/test_b4x_hanh_trinh.*` |
| **F QA** | `qa` | `no_read.gd`, `tests/test_b4x_khong_chu.*`, `bot_b4x.*`, `test_b4x_nen.*`, tài liệu thử người chơi `docs/b4x/THU_KHONG_CHU.md` |
| **Lead** | `lead` | `turtle_main.gd`, `story.gd`, `b4x.gd`, `tribe.gd`, `progress.gd`, `save_store.gd`, `data/b4x.json`, `moment`/`pics`/`diary` trong `story.json`, ghép nhánh |

## Giao diện giữa các phần (chữ ký cố định, bên gọi phải chịu được khi bên kia chưa có: dùng `has_method`, `flag`)
- Cờ chuyện: `cuu_dan`, `manh_am`, `pha_tuong`, `du_da`, `chan_cong`, `manh_sung`, `cau`, `qua_suoi`, `thay_tui`, `thay_bong`, `nghe_keu`. B đặt; A, D, E đọc bằng `Story.flag()`.
- B phát `tw.story_done(id)` khi xong bước, `tw.rumble(k)` khi đất rung. B thêm `signal back_home(carried: Dictionary)` lên TurtleWorld, phát sau khi lên lưng: `{"ember": bool, "npc": bool, "stone": int, "wood": int, "horn": bool}`. A và E nghe tín hiệu này để diễn cảnh đồ mang về (E: mảnh ấm và người; A: đá thành đống chắn, gỗ vào ô xây).
- B thêm `var night_look: Vector3` (như `story.look` nhưng cho lúc ở làng); A gán để máy quay liếc ra cổng đầu đêm, `Vector3.INF` là thôi. Chạm cần là thôi ngay.
- C cấp `Juice.ping(p: Vector3)`: viên sỏi nảy khỏi vật quá cứng (tia lửa trắng, vành xám, viên sỏi văng ngược). A, B gọi khi thử sỏi vào tường.
- C cấp vòng tích thế trên người hero đọc `Stance.k()`: đứng yên cầm lao thì vòng đầy dần và mũi lao sáng, đầy thì loé; chạy thì vỡ. Phải hiểu được mà không cần chữ.
- E đặt người làng: `chief` luôn đứng cạnh lều trong ba ngày đầu, trong nhóm `noi:chief`. B đặt người bị vây dưới đất trong nhóm `noi:dan`.

## Ngân sách và luật thêm
- Không `Engine.time_scale`. Không thêm nút lúc đánh. Không nhân vật, hệ thống ngoài bảng trên. Dưới 700 node trên đất săn, trên lưng thêm không quá 60 node, không thêm quá 2 đèn thật.
- Tài nguyên và cân bằng không đổi: phần thưởng mới chỉ là hình (người được cứu, mảnh ấm). Đêm giữ đúng tổng số quái và máu hiện có.
- Hình mới chỉ ghép từ model, icon, shader sẵn có. Hình người que hiện có của thẻ nét là tạm: D thay bằng cảnh nhỏ dựng từ model thật nếu làm được trong ngân sách, không thì ghi vào danh sách asset.
- **Không `git add -A`** (cây có nhiều asset chưa theo dõi): add từng file, trước khi báo xong chạy `git show --stat`. Không dòng tên AI trong commit.
- Test cũ gắn với chuỗi cũ: chủ file test sửa cho đúng chuỗi mới, không xoá kiểm tra vẫn còn nghĩa.
- Chỉ chạy test của phần mình, qua `~/lam_viec/ph_b4x/xep.sh`. Tự nhìn ảnh chụp với `khongchu=1` trước khi báo xong.
