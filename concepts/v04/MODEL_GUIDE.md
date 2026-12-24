# Đợt 3 — Tờ tham chiếu model 3D V0.4

**38 PNG 1536×1024** — mỗi tờ 6 góc FRONT, RIGHT, BACK, LEFT, TOP, 3/4 trên nền xám nhạt, thiết kế bám theo PNG icon V0.4 tương ứng.

## Sử dụng khi dựng model

- Icon là nguồn chuẩn của silhouette, vật liệu, màu và độ hiếm; sheet định hướng hình khối, thứ tự chi tiết và mặt khuất.
- Đây là **concept AI**, không phải render sáu camera orthographic từ một mesh. Một số góc (đặc biệt TOP vòng cổ, FRONT nỏ xương) có thể nghiêng nhẹ; hướng và tỷ lệ chi tiết giữa các góc có thể sai lệch. Artist dựng một mesh duy nhất theo front + 3/4, rồi render các góc thật để kiểm tra.
- Độ dày/tỷ lệ vật thể là khái niệm, chưa phải đơn vị mét hoặc kích thước collider thật. Xác định scale/camera/pivot theo game.
- Trang bị giáp dùng hình nộm xám để thấy vị trí mặc; mũ/vòng là vật thể riêng, ghệt đủ đôi. Thú cưỡi có yên, bốn chân đứng và miệng ngậm; chưa có rig, UV, animation hay GLB.
- Các hiệu ứng lửa, băng, độc, sét là mỹ thuật giả tưởng; phần hạt/khói và phát sáng có thể tách thành VFX trong engine.

## Danh mục

### Vũ khí (10)

| Món | Icon | Turnaround |
|---|---|---|
| Đá cuội | [wp_pebble](icons/wp_pebble.png) | [6 góc](model/wp_pebble_turnaround.png) |
| Đá băng | [wp_stone_ice](icons/wp_stone_ice.png) | [6 góc](model/wp_stone_ice_turnaround.png) |
| Đá tảng | [wp_stone_boulder](icons/wp_stone_boulder.png) | [6 góc](model/wp_stone_boulder_turnaround.png) |
| Đá sét | [wp_stone_thunder](icons/wp_stone_thunder.png) | [6 góc](model/wp_stone_thunder_turnaround.png) |
| Đá nham thạch | [wp_stone_lava](icons/wp_stone_lava.png) | [6 góc](model/wp_stone_lava_turnaround.png) |
| Bom lửa | [wp_fire_bomb](icons/wp_fire_bomb.png) | [6 góc](model/wp_fire_bomb_turnaround.png) |
| Bình dầu | [wp_oil_flask](icons/wp_oil_flask.png) | [6 góc](model/wp_oil_flask_turnaround.png) |
| Bom băng | [wp_bomb_ice](icons/wp_bomb_ice.png) | [6 góc](model/wp_bomb_ice_turnaround.png) |
| Bom độc | [wp_bomb_poison](icons/wp_bomb_poison.png) | [6 góc](model/wp_bomb_poison_turnaround.png) |
| Bom chùm | [wp_bomb_cluster](icons/wp_bomb_cluster.png) | [6 góc](model/wp_bomb_cluster_turnaround.png) |

### Trang bị hero (12)

| Món | Icon | Turnaround |
|---|---|---|
| Băng đô lông chim | [gr_hat_1](icons/gr_hat_1.png) | [6 góc](model/gr_hat_1_turnaround.png) |
| Mũ sừng xương | [gr_hat_2](icons/gr_hat_2.png) | [6 góc](model/gr_hat_2_turnaround.png) |
| Vương miện lửa | [gr_hat_3](icons/gr_hat_3.png) | [6 góc](model/gr_hat_3_turnaround.png) |
| Áo vai lông thú | [gr_armor_1](icons/gr_armor_1.png) | [6 góc](model/gr_armor_1_turnaround.png) |
| Giáp xương sườn | [gr_armor_2](icons/gr_armor_2.png) | [6 góc](model/gr_armor_2_turnaround.png) |
| Giáp đá tím viền vàng | [gr_armor_3](icons/gr_armor_3.png) | [6 góc](model/gr_armor_3_turnaround.png) |
| Ghệt lông thú | [gr_boots_1](icons/gr_boots_1.png) | [6 góc](model/gr_boots_1_turnaround.png) |
| Ghệt ống xương | [gr_boots_2](icons/gr_boots_2.png) | [6 góc](model/gr_boots_2_turnaround.png) |
| Ghệt cánh vàng | [gr_boots_3](icons/gr_boots_3.png) | [6 góc](model/gr_boots_3_turnaround.png) |
| Vòng răng thú | [gr_charm_1](icons/gr_charm_1.png) | [6 góc](model/gr_charm_1_turnaround.png) |
| Vòng ngọc cổ | [gr_charm_2](icons/gr_charm_2.png) | [6 góc](model/gr_charm_2_turnaround.png) |
| Vòng mặt trời | [gr_charm_3](icons/gr_charm_3.png) | [6 góc](model/gr_charm_3_turnaround.png) |

### Trang bị Cụ Rùa (8)

| Món | Icon | Turnaround |
|---|---|---|
| Máy bắn đá | [tg_catapult](icons/tg_catapult.png) | [6 góc](model/tg_catapult_turnaround.png) |
| Vòng chân gai | [tg_cuff_spike](icons/tg_cuff_spike.png) | [6 góc](model/tg_cuff_spike_turnaround.png) |
| Mai gai | [tg_spike](icons/tg_spike.png) | [6 góc](model/tg_spike_turnaround.png) |
| Mũ sừng húc | [tg_horn](icons/tg_horn.png) | [6 góc](model/tg_horn_turnaround.png) |
| Mai khiên đá | [tg_plate](icons/tg_plate.png) | [6 góc](model/tg_plate_turnaround.png) |
| Giày đá nặng | [tg_cuff_stone](icons/tg_cuff_stone.png) | [6 góc](model/tg_cuff_stone_turnaround.png) |
| Nỏ xương lớn | [tg_ballista](icons/tg_ballista.png) | [6 góc](model/tg_ballista_turnaround.png) |
| Vương miện băng | [tg_crown](icons/tg_crown.png) | [6 góc](model/tg_crown_turnaround.png) |

### Thú cưỡi & vật phẩm (8)

| Món | Icon | Turnaround |
|---|---|---|
| Lợn Gai | [mt_boar](icons/mt_boar.png) | [6 góc](model/mt_boar_turnaround.png) |
| Thằn Lằn Gió | [mt_lizard](icons/mt_lizard.png) | [6 góc](model/mt_lizard_turnaround.png) |
| Tê Giác Con | [mt_rhino](icons/mt_rhino.png) | [6 góc](model/mt_rhino_turnaround.png) |
| Vỏ Sò | [shell](icons/shell.png) | [6 góc](model/shell_turnaround.png) |
| Ngọc Rùa | [tgem](icons/tgem.png) | [6 góc](model/tgem_turnaround.png) |
| Rương gỗ | [ch_wood](icons/ch_wood.png) | [6 góc](model/ch_wood_turnaround.png) |
| Rương pha lê | [ch_crystal](icons/ch_crystal.png) | [6 góc](model/ch_crystal_turnaround.png) |
| Quầy hàng bộ lạc | [shop](icons/shop.png) | [6 góc](model/shop_turnaround.png) |
