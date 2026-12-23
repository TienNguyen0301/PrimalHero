# Production checklist — Godot 4 mobile

Đây là checklist từ concept đến bản game chạy được, không phải dấu xác nhận rằng các model/animation đã tồn tại.

## 0. Khóa art direction
- [ ] Chủ dự án duyệt 5 hero gốc, palette, vật liệu và tỷ lệ qua camera gameplay.
- [ ] Chủ dự án duyệt roster sinh vật và đề xuất 4 vùng mở rộng.
- [ ] Xác nhận tier gear, cơ chế và reward theo GDD trước khi mở rộng.

## 1. Kiểm tra 5 model hiện có
- [ ] Import file GLB hoặc FBX thật, kiểm tra chiều cao/pivot, scale, hướng forward.
- [ ] Kiểm tra material, texture, UV, số triangle và skeleton/skin weighting.
- [ ] Thử idle, run, attack, hit, death; kiểm tra tóc/áo/phụ kiện xuyên mesh.
- [ ] Render từ cùng mesh: front, right, left, back, top, bottom, elevated 3/4.
- [ ] Chụp camera gameplay trên thiết bị mục tiêu; chỉ chỉnh kỹ thuật nếu cần, không đổi thiết kế.

## 2. Rừng Sỏi — vertical slice
- [ ] Pebble, rock lizard, graybox 60×60 m; movement và auto attack.
- [ ] Fire Bomb, Oil Flask, combo, knockback, cooldown và VFX/telegraph.
- [ ] Wild boar, wild monkey, elite rhino, Stonehorn King, NPC hướng dẫn và pet.
- [ ] 20 modular props, checkpoint, chest, boss gate, hub/arena riêng.
- [ ] HUD, level-up, inventory, craft, kết quả, pause/settings, loading.
- [ ] Audio và save; đo FPS, bộ nhớ, gameplay loop đầy đủ theo GDD.

## 3. Mở rộng sau khi vertical slice đạt tiêu chí
- [ ] Đầm Xương: kit, 2 enemy, boss, hazard và layout.
- [ ] Núi Lửa: kit, 2 enemy, boss, hazard và layout.
- [ ] Băng Nguyên: kit, 2 enemy, boss, hazard và layout.
- [ ] Thung Lũng Cổ: kit, 2 enemy, boss, layout và kết thúc progression.
- [ ] Ice Stone, Stone Hammer, Lightning Stone; unlock và combo theo GDD.
- [ ] Ba pet còn lại, modular gear, map flow, UI, VFX, SFX.

## 4. Tiêu chí nhận từng asset runtime
- [ ] Tên file và ID khớp ASSET_MANIFEST.csv, có nguồn/phiên bản.
- [ ] Mesh UV/material/skeleton đúng; không chỉnh GDD từ chữ trong concept.
- [ ] GLB import không lỗi; collider đơn giản; animation clip được test.
- [ ] Kiểm tra silhouette ở camera game, tầm nhìn telegraph và scale thật.
- [ ] LOD/texture/audio/mobile optimization, FPS và memory trên máy mục tiêu.

Không đánh dấu hoàn thành chỉ vì đã có concept PNG. Các sheet 7 góc là hướng dẫn modeler; xác nhận hình học bằng render của mesh thật.
