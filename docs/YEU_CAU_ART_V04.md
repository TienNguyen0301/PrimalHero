# Yêu cầu vẽ lại art V0.4: vũ khí, trang bị, kỹ năng, đồ Cụ Rùa, cửa hàng, bộ kit
Game: **Làng Trên Lưng Rùa** (mobile dọc 1080×1920, 3D stylized). Hình kèm theo: `ref_v04.png`.
- Hàng A là icon bạn đã vẽ, **đây là chuẩn phong cách**.
- Hàng B là hình tạm dựng từ khối đơn giản, **bỏ hết, thiết kế lại** theo chuẩn A. Chỉ giữ ý tưởng của món, không giữ hình dáng.
- Hàng C là màn hình đang chạy, **giữ bố cục**, nâng phần hình.

## 1. Luật phong cách (áp dụng cho mọi hình)
1. Chất liệu: đá xám vát cạnh, xương/ngà kem, da và gỗ nâu, dây thừng, vải xanh ngọc `#1F7F78`, viên ngọc xanh hình thoi, hoa văn xoáy vuông, chút rêu xanh. Khối to, tròn mập, cạnh dày, nhìn rõ ở cỡ 96 px.
2. Ánh sáng từ trên trái, bóng khối mềm, viền tối mảnh như hàng A. Không viền trắng, không low-poly phẳng, không màu nhựa bóng.
3. Màu nguyên tố chỉ chiếm phần lõi: lửa cam, băng xanh nhạt, sét vàng, độc xanh lá, dung nham đỏ cam. Phần vỏ luôn là đá, xương, da như trên.
4. Độ hiếm nhìn ra ngay từ món đồ: **Thường** = đá, da, gỗ mộc; **Hiếm** = thêm xương chạm và ngọc xanh; **Quý** = thêm vàng hổ phách, sừng tím than, ngọc lớn phát sáng.
5. Cùng góc nhìn 3/4 từ trên xuống nhẹ, cùng cỡ trong khung (chiếm khoảng 86%), cùng độ dày viền.
6. Không chữ, không khung, không nền, không bóng đổ xuống đất trong icon. Không lấy hình của game khác.

## 2. Đợt 1: icon món đồ (ưu tiên cao nhất)
File giao: PNG 512×512 nền trong suốt thật (alpha sạch, không lem màu quanh viền), mỗi món một file `concepts/v04/icons/<id>.png`, kèm tờ tổng `concepts/v04/sheets/<nhom>.png`.

**Vũ khí ném (nhom = weapons).** Đá là viên ném nguyên khối; bom là bình tròn có nắp hoặc ngòi. Hai họ phải phân biệt được ngay.
| id | Món | Ý tưởng |
|---|---|---|
| wp_pebble | Đá cuội | Viên đá xám khắc xoáy, chút rêu, buộc một vòng da |
| wp_stone_ice | Đá băng | Đá than có mũi băng, quấn dây, dựa theo `wp_ice_stone_turnaround.png` |
| wp_stone_boulder | Đá tảng | Tảng đá vuông to, hai dây da chéo, khoá xương |
| wp_stone_thunder | Đá sét | Đá đen nứt tia sét vàng, dựa theo `wp_lightning_stone_turnaround.png` |
| wp_stone_lava | Đá nham thạch | Đá đen nứt, lõi dung nham cháy, vòng xương ôm |
| wp_fire_bomb | Bom lửa | Giữ thiết kế ở hàng A |
| wp_oil_flask | Bình dầu | Giữ thiết kế ở hàng A |
| wp_bomb_ice | Bom băng | Bình đá bọc băng, sương lạnh, nắp xương |
| wp_bomb_poison | Bom độc | Hũ đất có sọ thú nhỏ, chất độc xanh sủi trào |
| wp_bomb_cluster | Bom chùm | Ba bom nhỏ buộc chụm bằng da, chung một ngòi |

Độ hiếm: Thường = `wp_pebble`, `wp_fire_bomb`; Hiếm = `wp_oil_flask`, `wp_stone_ice`, `wp_stone_boulder`, `wp_bomb_ice`; Quý = `wp_stone_thunder`, `wp_stone_lava`, `wp_bomb_poison`, `wp_bomb_cluster`.

**Trang bị hero (nhom = gear).** Vẽ riêng món đồ, **không vẽ trên người**. Mỗi loại ba bậc Thường, Hiếm, Quý, bậc sau rõ ràng xịn hơn nhưng cùng họ.
| id | Món |
|---|---|
| gr_hat_1, 2, 3 | Băng đô lông chim · Mũ sừng xương · Vương miện lửa |
| gr_armor_1, 2, 3 | Áo vai lông thú · Giáp xương sườn · Giáp đá tím viền vàng |
| gr_boots_1, 2, 3 | Ghệt lông thú · Ghệt ống xương · Ghệt cánh vàng (vẽ một đôi) |
| gr_charm_1, 2, 3 | Vòng răng thú · Vòng ngọc cổ · Vòng mặt trời |

**Kỹ năng (nhom = skills).** Icon hành động, có chuyển động và mảnh văng, đọc được ngay chiêu làm gì.
| id | Chiêu |
|---|---|
| sk_slam | Dậm đất: nắm đấm đá nện xuống, đất nứt vòng tròn |
| sk_meteor | Mưa đá: ba tảng đá lửa rơi chéo, đuôi lửa |
| sk_tornado | Lốc xoáy: cơn lốc có khối, cuốn đá và lá |
| sk_shield | Khiên đá: các mảnh đá khắc xoáy bay vòng quanh lõi ngọc |
| sk_bombs | Vòng bom (của Bụp): vòng bom lửa toả ra |
| sk_claws | Vuốt lốc (của Mèo): ba vệt vuốt tím xoáy tròn |

**Trang bị Cụ Rùa (nhom = turtle).** Đồ cỡ khổng lồ, nặng, thô, buộc dây thừng to.
| id | Món |
|---|---|
| tg_catapult | Máy bắn đá (Thường) |
| tg_cuff_spike | Vòng chân gai (Thường) |
| tg_spike | Mai gai: bộ gai sừng gắn lên mai (Thường) |
| tg_horn | Mũ sừng húc (Hiếm) |
| tg_plate | Mai khiên đá: các phiến đá khắc xoáy ghép thành mai (Hiếm) |
| tg_cuff_stone | Giày đá nặng (Hiếm) |
| tg_ballista | Nỏ xương lớn (Quý) |
| tg_crown | Vương miện băng (Quý) |

**Thú, trang trí, cửa hàng (nhom = shop).**
| id | Món |
|---|---|
| mt_boar, mt_lizard, mt_rhino | Lợn Gai · Thằn Lằn Gió · Tê Giác Con, có yên cương, chân dung 3/4 |
| lk_sad_red, lk_sad_royal | Yên đỏ lửa · Yên hoàng gia (chỉ vẽ cái yên) |
| lk_shell_jade, lk_shell_lava | Mai ngọc xanh · Mai dung nham (chỉ vẽ cái mai) |
| lk_tent_red, lk_tent_star | Lều cờ đỏ · Lều trời sao |
| shell | Vỏ Sò, tiền chính: vỏ sò vàng có viên ngọc |
| tgem | Ngọc Rùa, tiền nạp: ngọc lục giác hình mai rùa, khác hẳn viên `gem` xanh cũ |
| ch_wood, ch_crystal | Rương gỗ · Rương pha lê, cùng dáng với `chest` ở hàng A |
| pk_gem1, pk_gem2, pk_gem3 | Túi ngọc · Hũ ngọc · Rương ngọc |
| pk_starter, pk_noads | Gói tân thủ · Gỡ quảng cáo |
| shop, turtle | Quầy hàng bộ lạc · Đầu Cụ Rùa hiền, mắt vàng |

## 3. Đợt 2: bộ kit giao diện
Mỗi mảnh một file PNG trong suốt ở `concepts/v04/kit/`, viền góc giống nhau để kéo giãn 9 mảnh, phần giữa trơn. Kèm tờ tổng `concepts/v04/sheets/kit.png`. Không có chữ trong hình.
- `slot_common`, `slot_rare`, `slot_epic`, `slot_empty`, `slot_locked` 256×256; `slot_select` là viền sáng đặt chồng lên
- `tab_on`, `tab_off` 360×128; `nav_on`, `nav_off` 240×240 cho năm nút dưới đáy; `nav_bar` 1080×280
- `header_bar` 1080×160, `section_plate` 520×90, `wallet_pill` 320×88, `stat_pill` 240×80
- `panel`, `popup`, `item_card`, `offer_card` 512×512
- `btn_gold`, `btn_green`, `btn_grey`, `btn_red` 480×150, và bản nhấn xuống `*_down`
- `stage_hero` 1000×620: nền sân khấu đặt nhân vật 3D, trong lều bộ lạc, có bệ đá tròn; `stage_turtle` cùng cỡ cho Cụ Rùa
- `badge_new`, `badge_up`, `badge_lock`, `badge_check` 96×96
Kèm bốn hình màn hoàn chỉnh 1080×1920 ráp từ đúng các mảnh trên, đúng bố cục hàng C: `concepts/v04/screens/` gồm `nhan_vat`, `cu_rua`, `cua_hang`, `the_mon_do`.

## 4. Đợt 3: tờ nhiều góc để dựng model 3D
Mỗi tờ 1536×1024, nền xám nhạt trơn, không phối cảnh, cùng tỉ lệ giữa các góc, ghi FRONT, RIGHT, BACK, LEFT, TOP, 3/4. Thiết kế phải **trùng với icon đợt 1**. Để ở `concepts/v04/model/<id>_turnaround.png`.
- Vũ khí: 10 món, mỗi món một tờ
- Trang bị: 12 món. Mũ, vòng vẽ riêng; giáp vẽ trên hình nộm xám; ghệt vẽ một đôi
- Cụ Rùa: 8 món
- Thú cưỡi: 3 con, tư thế đứng thẳng bốn chân, có yên, miệng ngậm, để gắn xương được
- `ch_wood`, `ch_crystal`, `shell`, `tgem`, `shop`

## 5. Cách giao
- Làm đúng thứ tự đợt 1, 2, 3. **Xong mỗi đợt thì commit và push ngay lên nhánh `main`** của `TienNguyen0301/PrimalHero`, không chờ xong hết.
- Chỉ thêm file trong `concepts/v04/`. Không sửa, không xoá file khác trong repo.
- Thêm `concepts/v04/MANIFEST.csv`: `id,ten,nhom,do_hiem,file,trang_thai`.
- Trước khi commit, xếp mọi icon đợt 1 cạnh hàng A trên nền `#1D2B24` và vẽ lại món nào lệch.

## 6. Kết quả (24/12/2026)
- ChatGPT giao đủ 6 đợt vào `concepts/v04/`. Đã lắp vào game: 58 icon, 33 khung giao diện, model vũ khí, trang bị, thú cưỡi, đồ rùa, đầu và 4 chân Cụ Rùa.
- **Thêm ngoài yêu cầu gốc:** đợt 4 (đầu, chân rùa), đợt 5 (Đá lăn, phiến khiên, thiên thạch), đợt 6 (icon Gai đá).
- **Đổi kỹ năng:** Lốc xoáy thành Đá lăn, Vuốt của Mèo thành Gai đá.
- **Hiệu ứng:** lấy từ Eteru-ThreeJS-VFX (Apache 2.0), chỉnh màu và góc máy, xuất thành ảnh chuỗi trong `game/assets/vfx/eteru/`. Danh sách mẫu đã dùng: `game/assets/licenses/eteru/README.txt`. Cách làm lại: `tools/vfx/`.
- **Đợt 7 (thêm ngoài yêu cầu gốc):** logo và tranh nền sảnh, `concepts/v04/ui/lobby_logo.png`, `lobby_bg.png`.
- **Dựng lại bằng tay** vì bản tự động bị chảy nét: Lợn Gai, 3 mũ, 3 giáp (`tools/v3/props_ph_v4b.py`).
- **Giao diện bớt viền:** khung đá chỉ còn ở dải trên, dải tab dưới, thẻ nổi và nút chính. Ô đồ có viền màu theo độ hiếm, Hiếm một vệt sáng chạy, Quý hai vệt.
- Chưa làm: model 3D `ch_crystal`, vẽ lại skin.
