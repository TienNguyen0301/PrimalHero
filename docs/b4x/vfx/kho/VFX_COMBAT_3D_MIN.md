# Combat VFX: high-fidelity stylized 3D (chuẩn hiện hành cho đòn đánh, kỹ năng)

**ĐÃ DUYỆT 01/01/2027:** chủ dự án chốt bản lai ba tầng ("chốt bản ba tầng"). Hai bản kia chỉ giữ để đối chứng. Redmi Note 8 chưa đo.

Trạng thái: cú đá rơi **ĐÃ DUYỆT**. Đòn thường Ná và Lao, Rừng lao, đánh vào giáp, vỡ giáp, húc đá, quái gục: **ĐÃ DUYỆT** 01/01/2027 (`fx_hit.gd`; chủ dự án: "đạt rồi"). Cung, nỏ, boomerang, ống thổi và kỹ năng của chúng, nổ lửa, băng, độc, sét, trạng thái trên thân, vùng đọng trên đất: **ĐÃ DUYỆT** 02/01/2027 (chủ dự án: "tôi thấy đạt rồi"; `fx_hit.gd`, `fx_elem.gd`). Thắng Bible, Playbook, bài học lửa trại khi nói về **chiến đấu**. Mã: `V/game/scripts/b4x/fx_fine.gd`, `fx_strike.gd`, `V/game/assets/shaders/min_*.gdshader`.

## 1. Phân chia phong cách
| Loại | Phong cách |
|---|---|
| Môi trường, lặp (lửa trại, khói bếp) | vẽ tay bằng mã, mép sạch. **Đã xong, không làm lại** |
| Chiến đấu (đòn, kỹ năng, báo vùng của ta, tụ lực, va chạm) | 3D mịn: gradient, alpha mềm, lõi sáng, dải, nhiều lớp có chiều sâu, đi cùng vật 3D thật |
| Báo nguy hiểm của địch | `telegraph` đỏ, không đổi khi chưa được yêu cầu |

Cấm trong chiến đấu: khối màu đặc mép sắc, vòng tròn kẻ dày, sao phẳng, đa giác đổi khung, cụm bụi hoạt hình, flipbook cartoon làm hình chính.
Cũng không đạt: chỉ rải hạt mịn (nhỏ, mờ, không điểm nhấn) hoặc tăng hàng nghìn hạt.

## 2. Ba tầng hình (bắt buộc ghi vào phiếu)
Cỡ thật: màn 540 rộng khoảng 14 m, **1 m ≈ 38 điểm ảnh**. Lấy r = bán kính tác dụng.
| Tầng | Số lượng | Cỡ | Việc | Ví dụ trong cú đá rơi |
|---|---|---|---|---|
| Primary | **một** | khoảng r (r 3,2 m: 120 px; r 2 m: 76 px) | đọc được trong 2 khung | lõi cháy + vương miện `crown`; lúc rơi là đuôi `tail` |
| Secondary | 2-4 | khoảng r/3, không dưới 20 px | hướng lực, diện rộng | sóng trong `shock`, nứt nóng `crack`, dải `ribbons`, vệt `streaks`, đá văng |
| Tertiary | nhiều | khoảng r/20, không dưới 4 px | độ mịn, dư âm | `sparks`, `motes`, `embers` |
- Trong một lớp hạt cũng chia ba bậc cỡ (`FxFine.tier`: 1/8 to, 3/8 vừa, còn lại nhỏ), rải theo tỉ lệ vàng. **Không** phóng đều tất cả.
- Thử nhanh: tắt Primary mà hiệu ứng còn gần như cũ thì nó chưa có Primary. Tắt Tertiary mà vẫn đọc được thì đúng.
- Thiếu lực thì sửa theo thứ tự: hình chính → tương phản nền → nhịp → cỡ. Không thêm hạt trước.

## 3. Phân cấp nhìn (Visual Hierarchy)
1. Thứ tự nổi: vùng nguy hiểm của địch > hero > điểm va chạm > quái > dư âm.
2. Chỉ **một** chỗ được gần trắng, tối đa 3-4 khung 60. Các lớp khác dùng dải giữa.
3. Nền tối đỡ lõi: `shade` (đất sẫm, mép mềm) ngay sau lõi. Giữa trưa trên cỏ, tối nền hiệu quả hơn tăng sáng.
4. Bụi chỉ ở mép vùng, chừa 1,4-1,5 m quanh hero, đục ≤ 0,35. Giữa vùng phải thấy được quái bị hất.
5. Đèn thật yếu và hẹp: năng lượng ≤ 0,6, tầm ≤ r. Đèn 4,0 làm trắng cả đàn quái.

## 4. Bố cục va chạm (Impact Composition), đo theo giờ game
| Lúc | Điều xảy ra |
|---|---|
| trước chạm | vật lên, **khựng ở đỉnh** (6 m), lao xuống theo luỹ thừa 3, kéo dài dọc 28%, đuôi lửa dài gấp 2-3 lần vật; vùng báo sáng dần và hút vào tâm |
| 0 ms (chỉ 2-4 khung đầu được sáng trắng) | trừ máu, lõi, vương miện, nền tối, nứt, rung, khựng: cùng một khung. **Vật nặng vẫn còn đó**, bẹp rồi nảy |
| 20-50 ms | sóng, dải |
| 33-66 ms | đá, đất văng |
| 80-100 ms | bụi mép, tàn bay lên |
| khoảng 430 ms | vật đứng yên đủ lâu rồi mới vỡ |
| tới 1,25 s | nứt nguội màu, nền tối hết ở 0,75 s, tàn tắt; không che lượt đánh kế |
Mọi mốc từ **một** đồng hồ game (`FxFine.gio`), không hẹn Timer riêng.

**Vật thật phải tách khỏi nền cả lúc nằm yên**: tảng đá mẫu từng trùng màu đường đất nên người chấm tưởng là bóng ma. Sẫm hơn nền khoảng 30% (`out_k` 0,7) và có viền nóng (`rim` 0,55). Lúc chạm thì tối hẳn (`out_k` 0,5, `rim` 0,22).
**Loé nằm SAU vật nặng** (`flare(..., day=0)`), không kéo về phía máy: bóng đen của vật cắt lên quầng sáng cho cảm giác nặng hơn hẳn so với loé phủ lên vật. Loé 0,10 s, đèn 0,09 s để quái không bị nhuộm màu.
**Hình vừa của đòn đá là khối đá thật**, không phải tia: 8 khối cỡ 1/4-1/3 vật chính, cùng màu, có bóng (`debris("tang", ..., true)`). Lúc vỡ phải văng trên 3 m/s, chậm hơn thì vật như biến mất rồi mới hiện mảnh.
Khựng và hất: `Juice.jolt(e, tâm, giây, lùi)`, `e.squash(hướng)`, rung `FxLayer.of(w).shake(0,18-0,30)`; gọi cùng khung trừ máu, không đổi trị số gameplay.

## 5. Báo phạm vi của kỹ năng ta: `FxFine.zone`
Chủ dự án chê vòng trắng dày. Thay bằng: mép là vệt sáng hổ phách mảnh, đứt nhịp, mềm trên đất; vệt nhỏ hút vào tâm; sáng lên đúng lúc trúng; lòng vùng đầy dần từ tâm ra mép theo thời gian rơi để biết lúc nào chạm. Mép phải trùng bán kính thật (lệch ≤ 10%). Không tô đặc, không viền đều.

## 6. Màu và ánh sáng
- Cỏ ban ngày: cộng sáng làm vàng **ngả xanh**. Quầng phải phủ (alpha 0,72-0,95) màu cam, chỉ lõi mới cộng.
- Nhiệt: trắng ngà → vàng → hổ phách → cam đỏ → nâu khói. Hết nhiệt thì về nâu, không về đỏ tươi (đỏ là của địch).
- Premultiplied alpha cho mọi lớp: `ALBEDO = mau * a; ALPHA = a * che` (che 0 là cộng, 1 là phủ).
- Glow giả nướng trong shader: lõi nhỏ + quầng `exp(-r²)`. Không dựa vào glow của engine.

## 7. Kỹ thuật và renderer (Godot 4.7.2 Compatibility)
Thử bằng `V/game/tests/vfx_lab/kt.tscn` (tham số `hat`, `glow`), máy Linux render phần mềm. **Web và Android chưa đo từng mục.**
| Kỹ thuật | Kết quả | Dùng gì |
|---|---|---|
| GPUParticles3D cơ bản, turbulence, lực hút | ĐÃ CHẠY | vẫn chọn MultiMesh + công thức kín trong shader: một lượt vẽ mỗi loại, khựng/quay chậm theo giờ game, không trễ khung đầu |
| Trail của hạt | **không hỗ trợ** (engine in cảnh báo) | dải lưới tự dựng `min_dai`; vệt dài thì kéo giãn quad theo vận tốc |
| Sub-emitter, `emit_particle` | LÝ THUYẾT: tài liệu ghi không hỗ trợ | gọi lớp sau theo mốc giờ |
| Mờ theo độ sâu (depth texture) | ĐÃ CHẠY | chỉ khi lộ đường cắt; thường đặt quad nằm đất hoặc mờ chân bằng UV cho rẻ |
| Méo nền (screen texture) | ĐÃ CHẠY | **không dùng trong trận**: chép màn đắt trên máy yếu. Sóng trong mờ `min_song` thay thế |
| Glow môi trường | chạy, nhưng cả cảnh sáng bệch | glow giả mục 6 |
| HDR 2D | LÝ THUYẾT: không có | tương phản + nền tối |
| Nhiễu cuộn, bẻ UV, tan bằng ngưỡng | ĐÃ CHẠY | `min_nhieu.png` (4 kênh, lặp kín) |
- `atan` trong shader gây đường nối do mip: dùng `textureLod`.
- Hạt: transform của MultiMesh là **dữ liệu** (vận tốc, giờ sinh, đời, cỡ, cản, rơi), CPU ghi một lần lúc sinh.

## 8. Bài học từ repo mẫu (chạy thử dưới máy quay game)
`kai777123/godot-4-free-vfx`, `memo1918/GodotExplosionVFX` (MIT; chỉ học cách làm, không chép mã, ảnh). Ảnh: `../hinh/repo_tham_khao_duoi_camera_game.png`.
- Đọc rõ nhất là nổ lựu đạn: lõi ~120 px, khói **tối** ~45 px ngay sau lõi, tia 5 px dài 20-25 px. Khói của nó sống quá lâu cho game bầy đàn.
- Mẫu chỉ có tia và vòng mịn thì mờ nhạt dù kỹ thuật tốt: thiếu hình chính.
- Cả hai đều dùng lưới tĩnh, chuyển động trong shader.

## 9. Hàm có sẵn (`f = FxFine.of(w)`, tham số đầy đủ đọc trong mã)
| Tầng | Hàm |
|---|---|
| 1 | `crown(chân, r, đời, cao)` (mép thật rộng 0,9-1,7 r), `flare(p, r, đời, mạnh)`, `tail(p, đuôi, rộng, mạnh)` gọi mỗi khung, `charge(p, r, giây)`, `burst(p, r, hướng)` trọn bộ |
| 2 | `shock(p, r, đời)`, `crack(p, r, đời, nhiệt)`, `ribbons(...)` tối đa 4 sợi cho một cú (nhiều hơn trông như tóc), `streaks(...)`, mảnh `FxImpact.of(w).debris("da"\|"dat", ...)` |
| 3 | `sparks`, `motes`, `embers` |
| Đỡ, báo | `shade`, `ground_light`, `lamp`, `dust(..., tránh hero)`, `zone(p, r, giây)` |
Dàn mẫu: `FxStrike.heavy_rise / heavy_fall / heavy_hit / heavy_break`. Trần kho: hạt 420, bụi 56, dải 28. Ngay điểm chạm được chồng hơn 4 lớp trong tối đa 10 khung, vì diện tích nhỏ.

## 9b. Đòn thường khác kỹ năng ở đâu (`FxHit`)
- Nhiệt (`nong` 0..1 của `tail`, `crown`, `lance`): đòn thường 0-0,2 (bụi đá sáng, ngà), chí mạng 0,6, đòn mạnh và kỹ năng 0,85-1 (lửa). Để 1 cho mọi đòn thì viên sỏi thành cầu lửa.
- Hình chính bán kính 0,86 m, đời 0,26 s; chí mạng 1,1 m; đòn mạnh 1,4 m. Nhỏ hơn thì giữa trận không thấy (F47). Đòn thường không sóng, không nứt, không nền tối.
- Hướng lực là thứ phân biệt vũ khí: Ná toé NGƯỢC về người bắn (`crown(..., truc)` nghiêng), Lao xuyên TỚI (`lance`), dăm ra sau lưng con vật.
- Đòn trúng nhiều con: chỉ con gần tâm nhận hình đầy đủ, con cạnh một cú toé nhỏ.
- Điểm toé đặt ở mặt con vật phía người đánh, cao hơn lưng; đặt ở tâm thì chìm trong thân, không thấy gì.

## 9c. Bốn vũ khí còn lại và nguyên tố — ĐÃ DUYỆT 02/01/2027 (đo trên PC)
- Bốn hướng lực: Cung = mũi kim xuyên, không bụi; Nỏ = cú húc đẩy cả khối tới trước; Boomerang = vết chém ngang; Ống thổi = hơi độc vỡ ra (`FxHit.shot4/fly4/hit4`).
- Đuôi vẽ theo chính viên đạn (`FxLayer._duoi4`), nên lượt boomerang về và viên sỏi nảy cũng có. Mỗi vật một khoá; trần 18 đuôi.
- `FxLayer.dau()`: trong 90 ms chỉ con đầu tiên nhận hình đầy đủ, tính bằng giờ trong game.
- `FxElem`: `no` nổ, `bang` bùng băng, `doc` vỡ bọc độc, `set_` tia sét, `cham` nguyên tố của vũ khí bậc 3-8, `dong/vo` đóng băng và tan, `am` cháy hay ngấm độc trên thân.
- Gai băng là khối 3D đục (`min_bang`), không phải hạt trong. Vùng đọng (`min_khi`): khí, hơi, đất nóng, mép tan đúng bán kính tác dụng.
- Màu lạnh và xanh độc không đi qua vàng cam: hàm `lanh()` trong `min_vanh/duoi/loe/hat`. Ảnh: `../hinh/bon_vu_khi.jpg`, `../hinh/nguyen_to.jpg`.

## 10. Cách làm một đòn mới
1. Phiếu Playbook mục 2, thêm ba dòng Primary/Secondary/Tertiary kèm cỡ px.
2. Thử lớp đơn trong Showcase: thêm một dòng vào `V/game/scripts/b4x/san_vfx/bang.gd`, hoặc `V/game/tests/vfx_lab/nen.tscn`.
3. Ghép bằng hàm có sẵn của `FxFine`; chỉ viết shader mới khi hình chính không có sẵn.
4. Xem **trong trận, hero đang chạy, cỡ thật, tốc độ thật**: `V/game/tests/phong_vfx_quay.tscn` với `chup=<tiền tố>` (mọi khung của một lần tung, dưới 30 giây) để sửa nhanh, `--write-movie` để nghiệm thu.
5. So với `kieu=0|1|2` (cartoon, chỉ hạt mịn, lai) cùng khung. Ảnh mẫu: `../hinh/da_roi_ba_ban.jpg`.
Không mở rộng hàng loạt kỹ năng trước khi chủ dự án duyệt bộ mẫu.
