# 08 — Luật VFX cho giao tranh thời gian thực (PrimalHero)

Ngày 01/01/2027. Trạng thái: **THỬ NGHIỆM, chưa nghiệm thu** (chỉ đọc mã và tài liệu, chưa chạy game). Bổ sung `02_GAME_FEEL.md`, `../STYLE_GUIDE_VFX.md`; không lặp bảng khựng/rung/phân cấp đã có ở đó trừ khi siết thêm. Mọi con số là điểm khởi đầu để thử.

## 0. Nguồn và độ tin
| Mã | Nguồn | Dùng được gì | Độ tin |
|---|---|---|---|
| R | [Riot, Clarity in League](https://www.leagueoflegends.com/en-us/news/dev/clarity-in-league/) | Độ nổi theo độ quan trọng; hình khớp vùng trúng thật; đòn quan trọng có báo trước | Chính chủ |
| G1 | [Godot 4.7, physics interpolation](https://docs.godotengine.org/en/4.7/tutorials/physics/interpolation/using_physics_interpolation.html) | Dời tức thời phải đặt transform rồi `reset_physics_interpolation()` | Chính chủ |
| G2 | [Godot 4.7, nội suy nâng cao](https://docs.godotengine.org/en/4.7/tutorials/physics/interpolation/advanced_physics_interpolation.html) | Bám vật nội suy trong `_process` thì đọc `get_global_transform_interpolated()` (dùng tiết chế). Trang không nói về hạt | Chính chủ |
| V | [V Rising dev update 3](https://blog.stunlock.com/v-rising-dev-update-3-art-mood/) | Giữ độ đọc; mỗi bộ vũ khí/phép có hình riêng; nhân vật đơn giản hoá để tách nền | Chính chủ |
| M | [MH Wilds khôi phục hitstop](https://www.pcgamer.com/games/rpg/monster-hunter-wilds-game-director-says-the-betas-missing-hitstop-has-already-been-tweaked-thanks-to-very-positive-feedback-from-hitstop-hungry-veteran-hunters) | Bớt khựng nhiều thì đòn mất lực; tiếng đi cùng khựng | Báo, đọc đoạn trích |
| D4 | [Diablo 4: người chơi xin tắt bớt hiệu ứng](https://www.icy-veins.com/d4/news/diablo-4-effect-toggles-players-renew-calls-for-this-feature/) | Phản ví dụ: hiệu ứng mặt đất che vùng báo trùm và cả nhân vật | Báo, đoạn trích |
| H2 | [Hades II Has a Legibility Problem](https://nex-3.com/blog/hades-ii-has-a-legibility-problem/) | Phản ví dụ về độ đọc | Bài cá nhân, chỉ thấy đoạn trích |

**Không tìm được** nguồn chính chủ về kỹ thuật VFX của Hades, Death's Door, Diablo. Chỗ nào gắn tên ba game này là [SUY LUẬN] từ quan sát chung, chưa đối chiếu video.

Mỗi luật ghi: Nguồn · Ví dụ · Áp · Kiểm.

## 1. Chỗ bám: bốn loại
| Câu hỏi (hỏi theo thứ tự) | Loại | Cách làm Godot | Người quay | Mục tiêu chạy | Mục tiêu biến mất |
|---|---|---|---|---|---|
| Nói về một con cụ thể, còn đúng khi nó đi (choáng, cháy, giáp, lao găm)? | Bám mục tiêu | Con của `Enemy`, hoặc mỗi `_process` đặt theo `e.get_global_transform_interpolated().origin + e._model.position` | xoay theo `_yaw` của nó | đi theo | nhả ra và kết êm 0,1–0,2 s tại chỗ cuối |
| Nói về vũ khí đang cầm (loé mũi, sỏi tụ)? | Bám vũ khí | Con của node `Held`/xương tay; toạ độ cục bộ | theo vũ khí | không đổi | cắt ngay khi đổi vũ khí/huỷ đòn |
| Nói về người (đà chạy, đỡ đòn, vòng xoáy)? | Bám người | Bám `player.seen()`; không kế thừa xoay trừ khi có hướng | vòng tròn không xoay; hình có hướng khoá hướng lúc sinh | không đổi | hero chết: cắt ngay |
| Còn lại: đã xảy ra ở một chỗ (nứt, bụi, mảnh, vệt chém đã vung) | Đứng riêng | `top_level`, giữ toạ độ lúc sinh, nội suy OFF | đứng yên | đứng yên | không liên quan |

- **L1.1** Chọn đúng một loại trước khi viết mã. [SUY LUẬN] · Hades/Diablo: vết đất ở lại, trạng thái đi theo quái · Áp: ghi loại vào chú thích mỗi hàm `Juice` · Kiểm: bài T1.
- **L1.2** Đạn đã rời tay không còn phụ thuộc người bắn. [SUY LUẬN] · mọi ARPG trong danh sách · Áp: `Projectile` đã đúng · Kiểm: quay hero sau khi ném, đường bay không đổi.
- **L1.3** Không đọc `global_position` vật lý để vẽ thứ bám vật nội suy. Nguồn G2 · Áp: dự án bật nội suy lúc chạy (`world.gd:45`), nên hero, quái, đạn được vẽ trễ tới một nhịp · Kiểm: quay 30 fps, thứ bám không được đi trước đầu vật.

## 2. Đồng bộ với thời điểm gameplay
- **L2.1** Gameplay là chuẩn: chớp, tiếng, khựng sinh trong cùng lệnh trừ máu; VFX không được dời giờ trúng. Nguồn R (hình khớp đòn), style guide mục 9 · LoL · Áp: giữ `Juice.hit` trong `_strike` · Kiểm: log khung trừ máu và khung sinh chớp, lệch 0.
- **L2.2** Đầu đạn và đuôi vẽ từ **cùng một** vị trí (bản nội suy). G2 · Áp: lao, sỏi, đạn thường · Kiểm: dừng hình, đuôi không thò quá mũi.
- **L2.3** Đạn ngắn hơn 3 khung: không dựa vào node bay; vẽ ngay một vệt từ nòng tới đích, sống 4–6 khung. [SUY LUẬN] · bắn tức thời trong Diablo · Áp: `Projectile` kẹp tối thiểu 0,12 s (7 khung) nên hiện chưa cần; sét, xuyên tên đã vẽ vệt tức thời · Kiểm: chặn fps 20 vẫn thấy đường đạn.
- **L2.4** Vệt thêm theo **quãng đường**, không theo số khung vẽ; đạn nhanh quá một đoạn mỗi nhịp thì nối đoạn trước tới đoạn này. [SUY LUẬN] · Áp: `FxImpact.streak` theo khoá · Kiểm: 30 và 60 fps cho vệt dài như nhau.
- **L2.5** Điểm chạm đặt trên mặt mục tiêu phía đòn tới, lấy từ hướng bay đoạn cuối (không phải từ chỗ ném nếu đạn cong/nảy). R · Áp: `fx_layer.hit` đã lùi theo bán kính · Kiểm: trúng từ bốn phía.
- **L2.6** Khựng chỉ trên hình con trúng; không dừng đồng hồ của đòn đang gồng. Nếu choáng làm đồng hồ AI dừng thì vùng báo phải dừng hoặc huỷ cùng. R (báo trước phải đúng) · Monster Hunter: khựng không đổi luật [SUY LUẬN] · Kiểm: T5.
- **L2.7** Chuyển động hiệu ứng dùng `dt`, không dùng giờ máy; dời chỗ tức thời gọi reset **sau** khi đặt transform. G1 · Kiểm: `grep get_ticks_msec` trong mã hiệu ứng; dịch chuyển không kéo vệt.

## 3. Vòng đời, huỷ, ngắt
Mọi hiệu ứng kéo dài khai bốn trạng thái: bắt đầu (≤6 khung) → duy trì → kết êm (6–30 khung) → cắt ngay (0).

| Sự kiện | Lấy đà/tụ | Đạn đang bay | Bám mục tiêu | Vết/bụi đứng riêng | Vùng báo địch |
|---|---|---|---|---|---|
| Hero huỷ/ngắt đòn | tắt 3 khung | giữ | giữ | giữ | giữ |
| Mục tiêu chết | chuyển mục tiêu hoặc tắt | bay tiếp tới điểm cuối | nhả, kết êm | giữ | tắt ngay (trừ đạn đã ném) |
| Quái bị ngắt/ghim | — | giữ | giữ | giữ | tắt hoặc đóng băng cùng AI |
| Đổi vũ khí | cắt | giữ hình cũ tới khi chạm | giữ | giữ | giữ |
| Hero chết | cắt | giữ | giữ | giữ | tắt |
| Đổi bản đồ/qua ngày | cắt | cắt, **không** phát hiệu ứng trượt | cắt | cắt | cắt |

- **L3.1** "Bị huỷ" khác "trượt" khác "trúng": ba đường kết riêng. [SUY LUẬN] · Kiểm: T6.
- **L3.2** Một cửa dọn chung `fx_clear(world)` gọi ở mọi chỗ đổi vùng: kỹ năng đang chạy, đám khói, `FxLayer`, `FxImpact`, `FxSheet`, vùng báo. [SUY LUẬN] · Kiểm: đổi vùng giữa Rừng lao, sau đó không còn tiếng, sát thương, hình.
- **L3.3** Hẹn giờ trễ (tung kỹ năng sau 0,38 s) phải kiểm lại còn sống và còn cùng vùng. [SUY LUẬN].

## 4. Độ rõ
- **L4.1** Thứ tự vẽ cố định (`render_priority`): vết đất ta −2…0 < bụi/mảnh/chớp ta 1–5 < **vùng báo địch 10** < số, dấu than, dấu thẻ. R, D4 · LoL, Diablo (phản ví dụ) · Kiểm: nổ bom đè lên vùng đỏ, viền đỏ vẫn liền.
- **L4.2** Hình không được rộng hơn tầm thật quá 10%; mảnh trang trí ra ngoài phải nhỏ, thấp, mờ. R · Kiểm: vẽ bán kính thật ở chế độ soi.
- **L4.3** Ngân sách mảng đục theo bậc (mục 6), tổng mọi hiệu ứng ta cùng lúc ≤25% màn; quanh hero bán kính 1,2 m không có mảng đục quá 6 khung. [SUY LUẬN], D4 · Kiểm: T7.
- **L4.4** Màu và hình theo phe; đỏ chỉ của địch. V · V Rising/Hades · Kiểm: ảnh đen trắng vẫn phân được vùng báo (có viền).

## 5. Máy quay
- **L5.1** Rung = lấy **cái mạnh nhất**, không cộng; trần `k` 0,30 (≈0,15 m), trùm 0,40. Đòn thường thua quái không rung (Lao trúng ≤0,10). M, 02 mục 2 · Monster Hunter · Kiểm: 10 đòn cùng khung cho biên độ bằng một đòn.
- **L5.2** Chỉ rung khi có thứ nặng chạm đất hoặc chạm hero; không rung khi tụ, khi quái chỉ đi. [SUY LUẬN].
- **L5.3** Giật hướng chỉ cho đòn nặng của hero, về trong 0,18 s, không đổi vị trí máy. [SUY LUẬN] (đã có `kick`).
- **L5.4** Điện ảnh (quay chậm, zoom) chỉ khi không còn quyết định nào: hạ trùm. Không bao giờ nhân `time_scale` hay khoá di chuyển khi còn quái/đạn. [SUY LUẬN]; Death's Door, Hades: kết trùm mới dàn cảnh · Áp: `_slow_kill` được, với điều kiện dọn đạn và vùng báo trước · Kiểm: đang chậm, hero không mất máu.
- **L5.5** Có công tắc giảm/tắt rung. [SUY LUẬN].

## 6. Năm bậc và trần
| Bậc | Diện tích đục | Thời gian đỉnh / dư âm | Đỉnh sáng | Mảnh + cụm bụi | Rung k | Tiếng |
|---|---|---|---|---|---|---|
| Thường | 2% (Lao 4%) | ≤4 / ≤10 khung (Lao 45) | chớp nhỏ, trắng ≤2 khung | ≤8 | 0 (Lao 0,10) | 2 lớp, <150 ms |
| Mạnh | 5% | ≤6 / 45 | trắng ≤4 | ≤20 | 0,16–0,22 | 3 lớp |
| Kỹ năng | 15% | ≤12 / 90 | một đỉnh, đèn 1 | ≤50 | 0,30 | riêng, ≤500 ms |
| Tuyệt kỹ (game chưa có, để dành) | 25%, vòng mảnh 40% | ≤18 / 120 | một đỉnh, nền không trắng | ≤80 | 0,30 + kick | riêng, đuôi ≤900 ms |
| Trùm | 20% nổ; vùng báo 40% alpha thấp | báo đủ `windup` / 60 | đỏ, không loá | ≤60 | 0,40 | cảnh báo riêng, ưu tiên cao nhất |

- **L6.1** Lên bậc bằng hình và nhịp trước, cỡ và sáng sau. R · Kiểm: tắt tiếng, người xem xếp đúng thứ bậc.
- **L6.2** Một đòn một đỉnh sáng. [SUY LUẬN].

## 7. Ưu tiên và giảm tải
Điểm = loại (vùng báo địch 100; hero trúng đòn 90; trùm 80; tuyệt kỹ 60; kỹ năng 50; mạnh/chí mạng 30; hạ quái 25; thường 10) +10 nếu trong 3 m quanh hero, −20 nếu ngoài màn.
- **L7.1 Không bao giờ cắt:** vùng báo địch, đạn địch, chớp hero trúng, hình chính của đạn ta, dấu trạng thái đổi cách chơi (đóng băng, giáp). R, D4.
- **L7.2 Cộng dồn:** nhiều trúng cùng khung: một tiếng, một rung, một số gộp; khựng tối đa 3 con. 02 mục 2.
- **L7.3 Thay thế:** cùng loại trên cùng mục tiêu thì kéo dài, không đẻ mới (như `FxStun.put`, `Cloud.drop`).
- **L7.4 Rút gọn theo bậc tải** (>12 quái hoặc >60% kho): 1 bỏ khói/tàn; 2 mảnh còn 40%; 3 đòn thường chỉ chớp + tiếng. [SUY LUẬN] · Áp: `FxTier` hiện chỉ theo fps, thêm theo tải.
- **L7.5** Kho đầy thì bỏ cái **điểm thấp và già nhất**, không phải cái già nhất. Vùng báo hết chỗ thì mở thêm, cấm lấy đè. [SUY LUẬN] · Kiểm: T8.

## 8. Đẹp khi đang di chuyển
- **L8.1** Bụi, tàn của người đang chạy thừa 20–40% vận tốc rồi cản nhanh; vết trên đất thừa 0. [SUY LUẬN].
- **L8.2** Vệt đi theo đường thật đã qua (chuỗi đoạn), không kéo thẳng từ đầu tới cuối khi đường cong/nảy. [SUY LUẬN].
- **L8.3** Bụi chân sinh **sau** gót, theo hướng vận tốc (không theo hướng nhìn); sinh theo mét đi được, không theo giây. [SUY LUẬN].
- **L8.4** Dấu có hướng tránh hình mũi tên sau lưng (đã gặp ở Ná, `fx_ready.gd`).
- **L8.5** Kiểm bắt buộc: chạy vòng tròn đủ 360°, đảo chiều gấp, đứng lại đột ngột; không có thứ trễ lại, vượt trước hay xoay theo thân sai. [SUY LUẬN].

## 9. Bộ bài thử (sân thử giao tranh, dựng trên `b4x/phong_thu`)
Mỗi bài có nút chạy lại, chậm 0,25 (chỉ trong sân thử), vẽ bán kính thật, đếm node/mảnh, chạy ở 30 và 60 fps.

| Bài | Làm | Đạt khi |
|---|---|---|
| T1 Bám | Một quái đeo giáp + choáng + lao găm, cho chạy và quay | Không trễ, không trượt khỏi thân |
| T2 360° | Hero chạy vòng, ném liên tục | L8.5 |
| T3 Đồng bộ | Bắn 100 phát, ghi khung trừ máu và khung chớp | Lệch 0 |
| T4 Chết giữa chừng | Giết mục tiêu khi đạn đang bay và khi đang bị găm | Không lỗi, không hình treo |
| T5 Ngắt gồng | Choáng/ghim/đóng băng quái đang gồng | Vùng báo dừng hoặc mất; không có đòn không báo |
| T6 Đổi vùng | Đổi vùng giữa kỹ năng, khói, đạn bay | Vùng mới sạch, không sát thương, không tiếng |
| T7 Che | 12 quái + nổ + vùng đỏ dưới chân | Thấy hero và viền đỏ trong mọi khung |
| T8 Dồn | 30 quái, mọi vũ khí bậc cao, 20 s | Vùng báo không mất; rung không vượt trần; fps ghi lại |
| T9 Wall | Ném lao vào vách | Lao cắm ở vách, không hiện phía sau |

## 10. Mã hiện tại vi phạm (đọc mã ở `~/lam_viec/ph_b4x/vfx/game/scripts`, chưa chạy để tái hiện)
| # | Chỗ | Hậu quả | Sửa ngắn |
|---|---|---|---|
| 1 | `ai/enemy.gd:281,287,314` + `world/telegraph.gd:43-46` (L2.6) | `_stun` (ngọc/đá choáng `projectile.gd:188`, Rừng lao `skill_fx.gd:211`) chặn `_think` nên `_t` gồng đứng, nhưng vùng báo vẫn chạy, chớp "đánh" rồi tắt; đòn thật tới sau, **không có báo**. `stagger`/đóng băng đã huỷ đúng, riêng `_stun` thì không | Đặt `_stun` đi chung `stagger` (huỷ gồng + `_tg.stop()`), hoặc cho `Telegraph` dừng `_t` khi chủ choáng |
| 2 | `world/telegraph.gd:13` so với `b4x/fx_impact.gd:23` (4), `fx_sheet.gd:170` (2), `fx_blast_pool.gd:110` (5), `fx_layer.gd:169` (2–3) (L4.1) | Vùng báo ưu tiên 1, khói, vệt, chớp của ta vẽ đè lên vùng đỏ | `render_priority = 10` cho telegraph, thử lại bằng T7 |
| 3 | `b4x/fx_layer.gd:306-309` (L3.1) | Đạn lao tắt vì lý do bất kỳ đều coi là trượt: đổi vùng (`p.stop()`) vẫn cắm lao + tiếng ở vùng mới; đâm vách (`projectile.gd:76-77`) thì lao hiện ở đích `_b` phía sau vách | `stop(reason)`: chỉ cắm khi "trượt"; va vách cắm tại `q.global_position` |
| 4 | `world/world.gd:105-113`, `turtle/turtle_world.gd:950-955`; `combat/skill_fx.gd:122`, `combat/cloud.gd:42` (L3.2) | Kỹ năng và đám khói là con của `World`, không ai dọn khi đổi vùng/qua ngày: Rừng lao, Xoáy, khói tiếp tục đánh và kêu ở chỗ mới; vết, lao găm của `FxLayer` cũng còn | `fx_clear()`: `queue_free` nhóm `skill_fx`, `cloud`; xoá kho `FxLayer` |
| 5 | `actors/player.gd:135-139` (L3.3) | Đổi vùng trong 0,38 s sau khi bấm kỹ năng thì kỹ năng nổ ở vùng mới, nhắm từ chỗ mới | Nhớ `zone` lúc bấm, khác thì bỏ; `cancel()` tăng một số thế hệ |
| 6 | `b4x/fx_layer.gd:312-322` (L2.2, L1.3) | Thân sỏi dùng vị trí nội suy nhưng vệt lao, bóng, bụi dùng `q.global_position`: đuôi vàng đi trước mũi chừng 0,2–0,3 m, giật theo nhịp | Lấy một `p` nội suy cho mọi lớp |
| 7 | `b4x/fx_layer.gd:422-426,647-649` (L1) | Lao găm bám `foe.global_position` (không nội suy), bỏ qua lùi hình `_model.position` (0,45–0,8 m) và `_yaw`: lao rời khỏi thân lúc trúng, rung khi quái chạy, không xoay theo | Đặt theo transform nội suy + `_model.position`; lưu `off` trong hệ của quái |
| 8 | `world/world.gd:192-193,202` (L5.1, L2.7) | `shake` cộng dồn tới 0,5 (trần lớp mới 0,3): nhiều vụ nổ rung mạnh gần gấp đôi; dao động theo giờ máy nên không khựng/chậm cùng game | `maxf` thay cộng, trần 0,3/0,4; pha tích luỹ theo `dt` |
| 9 | `world/world.gd:58,352-357` (L7.5) | Quá 14 vùng báo thì ghi đè `_tele[0]`: một đòn đang chờ mất cảnh báo | Tạo thêm `Telegraph` rồi đưa vào kho |
| 10 | `turtle/turtle_world.gd:1290-1293` (L5.4) | Hạ trùm: `time_scale` 0,22 hơn 1 s trong khi lính và đạn còn lại chưa được dọn; người chơi bị chậm tay giữa nguy hiểm | Trước khi chậm: `stop()` đạn địch, vùng báo, hero miễn thương tới `end_night` |

Đã đúng, giữ nguyên: đóng băng/`stagger` huỷ vùng báo (`enemy.gd:96,299-301`); khựng không dừng đồng hồ khi đang gồng (`enemy.gd:182`); quái chết tắt vùng báo (`enemy.gd:449`); `FxStun` tự huỷ theo quái; đạn reset nội suy khi phóng (`projectile.gd:55`).
