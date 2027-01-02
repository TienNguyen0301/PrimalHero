# B4X-05 — VFX, hoạt ảnh và cảm giác đòn (Agent 5, 31/12/2026)

Đường dẫn mã tính từ `~/lam_viec/ph_b432/goi_sach/game/`. Ảnh đã xem: `anh/danh`, `boss`, `night`, `new`, `day`, `vung*`, `hang*`, `trum2`. Chưa có ảnh `vk kn cuoi t3 t4` lúc viết, nên **6 kỹ năng và vũ khí bậc cao chỉ được đánh giá từ mã**. Chưa chạy game, chưa nghe tiếng.

## 0. Kết luận
1. Nền kỹ thuật dùng được: đạn là model thật, hero có động tác IK riêng từng loại, hạt vẽ gộp MultiMesh. **Không viết lại, không thêm thư viện hạt.**
2. Nhìn rẻ vì **thiếu phân cấp**: chớp trắng, số, vỏ sò rơi, thông báo cùng sáng như nhau; quái thành khối trắng đúng lúc người chơi cần thấy nó.
3. Đòn không nặng vì **rung máy gần bằng 0** và **không có khựng khung**.
4. Sáu loại vũ khí **trúng đòn giống nhau**: cùng chớp sao, cùng một tiếng, màu theo bậc chứ không theo loại.
5. **Cơ chế vũ khí gần như vô hình** (choáng, xuyên, đẩy, lan độc).
6. Đạn của quái **dùng đúng model viên sỏi của hero** (`world/world.gd:341`, `"wp_pebble"`).

## 1. Chấm hiện trạng (thang 5)

| Hạng mục | Điểm | FACT từ mã | Thấy trên ảnh / nhận xét |
|---|---|---|---|
| Anticipation đòn thường | 3,5 | giương trước 280 ms, theo đà 240 ms (`actors/held.gd:12-13`), nhả sau 160 ms (`combat/combat_controller.gd:15`) | Ổn, giữ. Ở cỡ hero khoảng 60 px thì dáng giương khó thấy |
| Anticipation kỹ năng | 1,5 | chỉ clip `Ultimate` và trễ 380 ms (`actors/player.gd`, `use_skill`) | Không tụ lực, không báo trên đất. Kỹ năng tự tung, người chơi không biết nó sắp tới |
| Attack animation | 3,5 | IK riêng cung, nỏ, ná, ống, lao, boomerang (`held.gd`) | Tài sản tốt nhất của phần này |
| Đọc đạn | 2 | hai vệt mềm, sống 0,20 s, rộng 0,2–0,46 m (`world/vfx.gd` `trail`, `combat/projectile.gd`) | Ở khoảng 50 px/m (ƯỚC TÍNH: khoảng cách 17,6, fov 34, rộng 540 px) viên đạn chỉ 15–20 px; thứ thấy được là vệt, mà vệt 6 loại giống nhau |
| Hit impact | 2 | chớp sao 130–180 ms và 7–11 tia (`vfx.gd:109`). Bậc 1, 2, 7, 8 cùng hình `"hit"` (`projectile.gd:34`) | Bậc 8 trúng y như bậc 1, chỉ khác màu |
| Hit stop | 1 | không có; chỉ `_stun 0.07` khi `knock`, hoạt ảnh vẫn chạy | Đòn "lướt qua" quái |
| Screen shake | 1 | tắt dần 1,6/s, biên độ `k*0.5` m (`world.gd:192-193,202`). Đòn thường `0.025` = 16 ms, lệch 0,012 m (dưới 1 px); chí mạng 38 ms; hạ trùm 0,5 = 310 ms | Coi như không có ở đòn thường. Rung hình sin 11 Hz, không theo hướng đòn |
| Damage feedback | 3 | chớp trắng 0,55 tắt trong 140 ms (`ai/enemy.gd:124`), bẹp người ±28%, số gộp 80 ms (`enemy.gd:279`), chết thì văng cung 0,42 s | Cơ bản tốt. Ảnh `boss/43_*`: trùm bị đánh liên tục nên **trắng hồng gần như suốt**, mất màu và khối; số "25 29 5" chồng nhau. Ảnh `danh/95_03-05`: thằn lằn thành mảng trắng |
| Particle lifetime | 3,5 | tia 140–240 ms, mảnh 450–900 ms, ảnh chuỗi 0,38–2,0 s (`assets/vfx/eteru/flip.json`) | Hợp lý. Riêng bụi đá tảng che quái (ảnh `vung`, "Tổ bọ chúa") |
| Màu và silhouette | 2 | đạn quái vệt đỏ, đạn hero bậc 5–6 vệt cam đỏ; vùng báo một màu đỏ (`assets/shaders/telegraph.gdshader:9`) | Hang: bọ tím trên đất tím, khó tách. `danh/95_08-15`: vỏ sò, đá, ngọc rơi **sáng và đông hơn quái** |
| Tiếng | 2 (từ mã, chưa nghe) | hầu hết trúng đòn dùng `da_trung_nguoi` (17 chỗ gọi); lao và boomerang chung `nem_vut`; sỏi khổng lồ nổ bằng `bom_no_to` | Không nghe ra đang đánh giáp đá, pha lê hay thịt; ném đá mà nổ như bom |
| Hiệu năng | 4 | không GPUParticles; bể cố định 380 vệt, 220×2 mảnh, 28 đĩa, 14 chớp, 26 ảnh chuỗi, 6 cầu lửa; `warm.gd` phủ gần đủ | Ghi nhớ 24/12: 6 vụ nổ thêm khoảng 0,5 ms; giật là do dịch shader. Chưa đo điện thoại |

Bổ sung từ `trum2` (đêm 13): vùng báo quạt đỏ **đọc tốt**, gai pha lê rõ hình; một đòn trúng làm Thạch Vương trắng gần hết thân (khung t3); hero đứng sau trùm bị che gần kín, chỉ còn mũi tên chỉ. Đề xuất bóng mờ viền ngọc cho hero khi bị che (S, thêm vào `warm.gd`).

Ngoài phần VFX, chuyển cho Agent UI: hộp "Đồ cho cự thú", "Xong: ..." và chữ tên vùng **đè đúng giữa trận** (`danh/95_*`, `boss/43_1`, `vung`). Đề xuất: đang có quái trong tầm thì hoãn thông báo hoặc đẩy lên sát HUD (S).

## 2. Nghiên cứu (rút nguyên lý, không chép)

| Nguồn | Độ tin | Điều áp dụng |
|---|---|---|
| [Godot: giảm khựng do biên dịch pipeline](https://docs.godotengine.org/en/stable/tutorials/performance/pipeline_compilations.html) | đã đọc trang | Ubershader và dịch trước **không áp dụng cho Compatibility/web**; phải cho vật liệu hiện ít nhất một khung lúc nạp. `warm.gd` đang làm đúng, giữ |
| [Godot: particle trails](https://docs.godotengine.org/en/4.7/tutorials/3d/particles/trails.html), [bảng renderer](https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html) | đã đọc trang | Particle trails **không chạy** trên Compatibility (glow thì có). Giữ cách vẽ vệt bằng MultiMesh |
| [Sakurai, cột báo về hitstop (bản dịch của người hâm mộ)](https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/) | đã đọc một phần | Khựng cả hai bên, đòn đạn khựng ít hơn, có trần; game đánh bầy dùng rất ít. Suy ra: chỉ khựng **con trúng đòn** |
| [Riot: LoL VFX style guide](https://nexus.leagueoflegends.com/en-us/2017/10/dev-leagues-vfx-style-guide/) | chỉ thấy đoạn trích (link đã chuyển hướng) | Phần chính tương phản và độ đục cao, phần phụ nhỏ, mờ; tránh trắng, đen tuyệt đối; dễ đọc đứng trên chủ đề |
| [VFX Apprentice: 10 ý từ bản hướng dẫn trên](https://www.vfxapprentice.com/blog/10-league-of-legends-vfx-design-tips) | chỉ thấy đoạn trích | Đỉnh sáng chỉ ở chớp đầu; thân hiệu ứng dùng màu trung |
| [Juice It or Lose It (GDC Vault)](https://gdcvault.com/play/1016789/Juice-It-or-Lose) | chỉ thấy mục tìm kiếm, chưa xem | Phản hồi nhiều lớp cho một hành động |

Trail3D (tìm kiếm có nhắc) chưa kiểm được: **không đưa vào kế hoạch**.

## 3. Ngôn ngữ VFX Beastback

**Một câu:** đồ của làng là đá, gỗ, xương buộc dây, sáng lên bằng hoa văn ngọc như trên mai rùa; đồ của địch là gai nhọn, lõi tối, viền đỏ.

| Chất | Hình | Chuyển động | Dùng ở |
|---|---|---|---|
| Đá | khối 5 mặt cụt, ít mà to | bay thẳng, dừng gắt, nứt đất; **không nảy** | ná, trùm đá |
| Gỗ, xương | thanh dài, dăm mảnh | cắm, rung đuôi | lao, cung, nỏ, boomerang |
| Băng | lăng trụ 6 cạnh | mọc ra rồi nứt | bậc 3 |
| Sét | gãy khúc 2 nhịp | tức thì, 70 ms chớp lại | bậc 4 |
| Lửa, dung nham | giọt tròn loang | bốc lên, để đất nóng | bậc 5–6 |
| Cổ vật | vòng ký tự mai rùa (`rune.webp`, đã có, chưa dùng) | xoay chậm, đóng dấu | bậc 7–8, lên bậc, xây xong |

| Phe | Lõi | Viền/vệt | Luật cứng |
|---|---|---|---|
| Ta | ngà `#fff4dc` | ngọc `#37d0c2` hoặc vàng `#ffd35a`; bậc 3–6 đổi **vệt ngoài**, lõi vẫn ngà | không bao giờ dùng đỏ |
| Địch | tối `#4a1420` | đỏ hồng `#ff4a5a`, gai | đạn quái có model riêng |
| Nguy hiểm | — | đỏ cam, mép ngà | **chỉ vùng báo** được tô mảng đỏ trên đất |
| Đồ rơi | — | màu như `Pickup.TINT` | sáng thấp hơn đòn; không chớp khi đang có quái gần |

- **Độ sáng:** trắng thuần chỉ ở lõi chớp, tối đa 80 ms, bán kính tối đa 1 m. Chớp trắng quái 0,55 → 0,4 và 90 ms; trùm 0,15, không chớp lại trước 200 ms.
- **Ba pha (ms):** đòn thường: chuẩn bị 160–280 / trúng 60–80 / dư âm ≤180. Kỹ năng: 300–400 / 100–150 / ≤500. Đất nứt, khói được lâu hơn nhưng alpha dưới 0,5.
- **Ngân sách (ƯỚC TÍNH, kiểm bằng đo):** đòn thường ≤12 vệt, 0 mảnh đá, 0 ảnh chuỗi (bậc 1–2), phủ ≤3% màn. Kỹ năng ≤90 vệt, ≤30 mảnh, ≤3 ảnh chuỗi lớn cùng lúc, phủ ≤30% trong tối đa 300 ms. Cả trận ≤250/380 vệt.
- **Thứ tự nhìn:** vùng báo > hero > quái > đòn của ta > đồ rơi > trang trí.

## 4. Thiết kế từng thứ

### 4.1 Lớp chung (làm trước, lợi nhất, không cần asset)

| Việc | Thiết kế | Sửa ở | Chi phí |
|---|---|---|---|
| Khựng khung riêng con trúng | quái: `_ap.speed_scale=0` + rung model ±0,05 m; thường 0, chí mạng 60 ms, kỹ năng 90 ms, trùm 40 ms (cách nhau ≥300 ms). Không đụng `time_scale`, hero không khựng | `ai/enemy.gd` | M |
| Rung theo nấc | S0 đòn thường: không; S1 chí mạng: 2 px/90 ms; S2 kỹ năng chạm: 6 px/180 ms; S3 trùm nện: 10 px/250 ms; S4 hạ trùm: 14 px/350 ms. Giật theo hướng đòn rồi dội tắt | `world.gd` `shake` | S |
| Sửa chớp trắng, số trùm | như mục 3; số trùm gộp 250 ms, lệch chỗ | `enemy.gd`, `nums.gd` | S |
| Viền tách quái khỏi nền | tham số `rim` sẵn trong `toon.gdshader`, đổi màu đỏ ấm, bật ở vùng tối (hang, đêm) | `toon.gdshader`, `enemy.gd` | S |
| Đạn quái | hòn gai lõi tối, vệt đỏ hồng | `world.gd:341` + 1 model | S + asset |
| Tiếng theo chất | bảng `chất quái → tiếng trúng` (vảy, lông thịt, giáp đá, pha lê) thay `da_trung_nguoi` | `projectile.gd`, `skill_fx.gd`, `audio.gd`, `enemies.json` | M + asset |

**"Cho phép khựng hình" — xem mục 8.** Phương án mặc định ở trên đã là phương án không đụng thời gian toàn cục.

### 4.2 Sáu đòn thường
Giữ động tác `held.gd`. Mỗi loại có **một dấu riêng** ở đường bay, chỗ trúng và tiếng.

| Loại | Chuẩn bị / bay / dư âm (ms) | Đường bay | Chỗ trúng | Cơ chế phải thấy | Rung / tiếng | Chi phí |
|---|---|---|---|---|---|---|
| Ná | 280+160 / ~250 / 150 | sỏi lăn, vệt ngắn đậm | chớp tròn + 3 dăm đá rơi thẳng, không nảy | phát 4: túi ná sáng; **phát 5: sỏi to 1,4 lần, 3 viên đá quay trên đầu quái đủ 700 ms** (nay chỉ chớp 200 ms) | S0; dây bật + "cộc" đá; "bốp" trầm khi choáng | M |
| Lao | 280+160 / ~350 / 500 | cả cây lao, vệt mảnh, bóng trên đất | cắm nghiêng, rung đuôi 300 ms, vòng bụi | đầu đàn/trùm (+30%): vệt xương văng ngược hướng ném, số to hơn | S1 khi trúng đầu đàn; "phập" gỗ sâu | S |
| Cung | 280+160 / ~200 / 150 | vệt rất mảnh, thẳng | chấm sáng nhỏ, tên găm 200 ms | xuyên: **mũi tên bay tiếp thật** sang con sau (nay vẽ một đường tức thì) | S0; "phựt" dây, "tách" | M |
| Nỏ | 280+160 / ~230 / 250 | tên to, vệt dày | nón chớp mở theo hướng bắn | đẩy: hai vạch bụi cày sau chân quái bị hất | S1; "thụp" nặng, lẫy gỗ | S |
| Boomerang | 280+160 / đi+về ~900 / 100 | đĩa xoay, vệt cong; lượt về vệt ngọc | gạch chéo theo chiều xoáy | về trúng lần hai: tiếng cao hơn một nốt; về tay: chớp nhỏ + "cạch" | S0; "vù vù" lặp ngắn | M |
| Ống thổi | 280+160 / ~220 / 300 | kim mảnh, đốm xanh | phun bụi độc nhỏ (không quả khói to) | lan khi chết: **3 bào tử bay cung 250 ms từ xác sang con bên** (nay dính tức thì) | S0; "phụt" hơi, "xì" độc | M |

Lớp bậc (dùng chung 6 loại): 1–2 vật lý; 3 `icehit` + quái ngả xanh; 4 sét nối; 5–6 `lava`, đất nóng viền ngà để không lẫn vùng báo địch; 7 dấu `rune` ngọc nhỏ khi ngọc bay ra; 8 mỗi phát thứ 6 `Spirit.rush` (giữ), thêm 6 vạch đếm quanh ô vũ khí cho biết sắp ra. Đá nảy (`bounce`, bàn chế tạo): vệt cong sang con kế, không tung mảnh.

### 4.3 Sáu kỹ năng
Chung: **tụ 380 ms** = vòng hoa văn ngọc dưới chân hero + vật to dần trên tay + tiếng hút hơi; kỹ năng ngắm vùng thì đặt dấu ngà nhạt ở chỗ sẽ trúng (khác hẳn vùng đỏ của địch).

| Kỹ năng | Chuẩn bị / đòn / dư âm | Hình, chuyển động | Cơ chế thấy được | Rung / tiếng | Tận dụng / việc |
|---|---|---|---|---|---|
| Sỏi khổng lồ | 500 / 160–460 / 600 | ná kéo căng quá cỡ, viên đá to dần 1,4→4 (đã có); trúng: nứt đất + 1 vòng, bụi **thấp và mờ 50%** | mảnh sỏi cắm vào từng con, nằm lại 500 ms | S2; dây da căng, "ầm" đá vỡ (bỏ `bom_no_to`) | `skill_fx._do_boulder`. M |
| Mưa tên | 400 / 1050 / 550 | chùm tên bay lên; bóng nhiều chấm rải trong vòng ngà; tên cắm xuống | tên đứng lại thành bụi tên; vòng tắt khi hết | S1 mỗi nhịp; rít trên cao, lộp bộp | `_do_rain`. S |
| Loạt tên xuyên | 300 / 540 / 200 | hero trụ chân, giật lùi mỗi phát; 1 đường ngắm ngà 200 ms | qua mỗi con để lại vòng thủng nhỏ; đẩy cả hàng | S1 mỗi phát; 6 tiếng nỏ lên nốt | `_do_volley`. S |
| Rừng lao | 400 / 900 / 900 | bó lao lên trời, rơi xiên từng cây | ghim: lao xuyên đất **đứng đủ 900 ms**, vòng dây ngọc quấn chân; trùm không ghim thì lao gãy | S2 cây đầu, S1 sau; "phập" liên hoàn, dây siết | `_do_javelins`. M |
| Vòng xoáy | 300 / 4500+ / 350 | 3 boomerang quỹ đạo, bán kính mở 350 ms | vành mờ đúng bán kính đánh; hết giờ bay về tay, chớp + "cạch" | S0 (kéo dài, không rung); vù lặp, to theo số con trúng | `_do_whirl`. S |
| Ba hơi độc | 300 / 900 / 3000 | ba quạt 32 độ, hơi sau mạnh hơn (hero phình ngực) | đám khói xanh viền rõ đúng vùng ngấm (đã có `Cloud`); đốm độc trên con dính | S1 hơi cuối; ba tiếng thổi tăng dần, sủi bọt | `_do_darts`. S |

### 4.4 Trúng, hạ, telegraph, nhặt, xây, lên bậc

| Sự kiện | Thời gian | Hình và chuyển động | Rung / tiếng | Việc |
|---|---|---|---|---|
| Trúng thường | chớp 90, bẹp 150 | như 4.2 | S0; theo chất | — |
| Chí mạng | khựng 60, chớp 120 | chớp sao vàng 4 cánh to, số to (đã có) | S1; `chi_mang` | S |
| Hạ quái | văng 420 + tan 200 | giữ cách văng; thêm **khói hình bóng con vật** nhỏ, xương văng ra trước khi vỏ sò bay (đồ rơi trễ 150 ms cho cái chết được nhìn) | S0, đầu đàn S2; `quai_guc` | S |
| Hạ trùm | giữ quay chậm hiện có (`turtle_world._slow_kill`: 0,22 lần trong 0,8 s) | đổ người, nứt đất theo ký tự, hoa văn ngọc trên mai rùa sáng dần từ đầu tới đuôi (1,5 s) | S4; `boss_ha` + rùa rống | M |
| Vùng báo quái | windup 450–800 (dữ liệu) | giữ 4 hình; thêm mép chạy sáng khi đầy và **chớp ngà 80 ms lúc đánh**; quạt bắt đầu từ mép thân để trùm không che | tiếng "gầm lấy đà" theo loại đòn: cận, húc, ném | S |
| Nhặt đồ | hút 340–950 (đã có) | giữ; đang giao chiến thì bỏ lấp lánh, vệt, vòng | lên nốt (đã có) | S |
| Xây xong | 0 / 120 / 900 | công trình phồng lên rồi lắng, bụi chân tường, dấu `rune` đóng xuống, dân làng quay lại | S2; `xay_xong` | M |
| Lên bậc vũ khí | 800 tụ / 150 / 1200 | ở màn đồ: model cũ bay vòng, mảnh ngọc bao kín, nứt ra model mới; sau đó **phát đầu tiên ngoài trận có chớp ngọc** | rung máy không; tiếng rèn + trống + chuông | L |

## 5. Quy trình làm và kiểm
1. Viết bảng ms và ảnh phác 3 khung (chuẩn bị, trúng, dư âm) trước khi sửa mã.
2. **Phòng thử VFX:** một cảnh test nạp đúng máy quay 59°, khoảng cách 17,6, nền từng vùng (nhất là hang và đêm), 5 bia; chọn món, chọn bậc, chụp 30 khung/giây. Godot có chế độ Movie Maker `--write-movie` (hiểu biết chung, chưa đọc tài liệu lại). (M, làm đầu tiên)
3. Ghép chuỗi bằng `ghep.py`; xem ở **đúng cỡ điện thoại** (ảnh rộng 540 rồi thu về khoảng 65 mm). Đạt khi: che tên món vẫn đoán được loại; khung trúng đòn vẫn thấy hình con quái; vùng báo không bị che.
4. Kiểm trong trận thật: 8 quái + kỹ năng + đồ rơi, ngày và đêm; quay video 10 s cho chủ dự án, vì ảnh tĩnh không cho thấy nhịp.
5. Đo frame time trên trình duyệt thật, xen kẽ bản cũ/mới (theo ghi nhớ giật lag): trung bình, p95, khung >50 ms.
6. Vật liệu/shader mới: thêm vào `warm.gd` (có đèn và không đèn), danh sách `tools/ghi_shader.mjs`, `data/vao_lang.json`; tiếng mới vào `tools/goi_dau.txt` và `Audio.VARS`. Ưu tiên **thêm tham số vào shader đã có**.
7. Tiếng do chủ dự án nghe duyệt; agent chỉ đo mức và phổ.

## 6. Gói Vertical Slice
Đề xuất làm tới hoàn thiện **ba loại: Ná, Lao, Boomerang** (thẳng, ném cong, đi và về; khác nhau nhất). Cần Lead khớp với lịch mở khoá của chương; nếu chương mở loại khác thì thay, khung vẫn vậy. Ba loại còn lại chỉ hưởng lớp chung. Bậc 1–4 là đủ cho 5–7 ngày; **không đánh bóng bậc 5–8 trong slice**.

| Thứ tự | Gói | Chi phí |
|---|---|---|
| P0 | phòng thử VFX + đo nền | M |
| P0 | lớp chung 4.1 (khựng, rung, chớp, viền, đạn quái) + vùng báo | L |
| P0 | tiếng theo chất, ghép vào game | M |
| P1 | Ná + Sỏi khổng lồ (làm trọn trước, đưa chủ dự án duyệt làm chuẩn) | L |
| P1 | Lao + Rừng lao; Boomerang + Vòng xoáy | L |
| P1 | hạ trùm chương, xây xong, lên bậc | L |
| Tổng | ƯỚC TÍNH 30–45 giờ làm của agent, chưa tính chờ asset và góp ý | XL |

**Asset nhờ vẽ (ChatGPT concept rồi dựng 3D):**
- Đạn gai của quái (1); đá choáng nhỏ (1); xương/dăm vỡ (2 kiểu).
- Vòng hoa văn mai rùa cho tụ lực, lên bậc (1 tấm phẳng, nền trong).
- Tờ phong cách VFX 1 trang: chớp trúng, bụi, vết cắm cho đá, gỗ, xương.

**Tiếng nhờ tạo (không tổng hợp bằng mã):**

| Nhóm | Tiếng | Bản |
|---|---|---|
| Trúng theo chất | vảy, lông thịt, giáp đá, pha lê | 4 bản mỗi loại = 16 |
| Ba vũ khí | dây ná bật, sỏi cộc; lao rời tay, lao cắm; boomerang vù, chụp "cạch" | 6 × 3 = 18 |
| Kỹ năng | tụ lực (3), đá khổng lồ vỡ, lao cắm liên hoàn + dây siết, vòng xoáy lặp | khoảng 8 |
| Quái | lấy đà cận, húc, ném; choáng | 4 × 2 = 8 |
| Sự kiện | lên bậc, rùa rống khi hạ trùm | 2 |

## 7. Bỏ hoặc hoãn
- **Bỏ** ảnh chuỗi kỹ năng cũ không còn ai gọi: `quills orbit nails briar claws rift_* bone` và hàm `Vfx.skill` (tổng cả `rune` là 5,7 MB; **giữ `rune`**). Kiểm gói xuất và test trước khi xoá.
- Bỏ lấp lánh, vòng nhặt trong lúc giao chiến; bỏ quả khói độc to ở mỗi phát ống thổi thường.
- Hoãn: GPUParticles, particle trails, hậu kỳ glow, chớp toàn màn hình, hiệu ứng riêng cho đủ 48 món, đánh bóng 3 loại còn lại và bậc 5–8, rung điện thoại theo nấc.
- Không làm: đá nảy, mảnh đá văng ở đòn thường (chủ dự án đã chê), quay chậm ngoài hạ trùm.

Lợi cho người chơi: thấy rõ mình đánh ai, vũ khí đang làm gì (vui, "đã tay"); thấy đếm tới phát choáng, hồn cự thú, khoảnh khắc lên bậc (có cái để chờ); đọc được vùng báo thì né là quyết định của mình.

## 8. Xin đổi quyết định, mâu thuẫn, điều chưa chắc
- **Xin phép (không mặc định làm):** khựng toàn màn 40–50 ms khi Sỏi khổng lồ chạm. Không phải quay chậm, nhưng có đụng thời gian toàn cục. **Khuyên không cần**: thử khựng riêng từng quái trước, chủ dự án xem video rồi quyết.
- **Cần chủ dự án biết:** khựng khung riêng quái là "đứng hình", không quay chậm; nếu vẫn bị coi là quay chậm thì bỏ, giữ rung model.
- Vệt màu theo bậc đổi thành "lõi ngà, vệt ngoài theo bậc" là chỉnh nhẹ quy ước hiện tại.
- **Chưa chắc:** 6 kỹ năng chưa thấy ảnh; tiếng chưa nghe; khoảng 50 px/m và mọi ngân sách là ƯỚC TÍNH; chưa kiểm ảnh chuỗi cũ có thật sự nằm trong gói web; nguyên nhân các đường mảnh dài như dây ở ảnh `night` khung 4 (GIẢ THUYẾT: vệt đồ nhặt hoặc đạn chòi), cần xem video.
