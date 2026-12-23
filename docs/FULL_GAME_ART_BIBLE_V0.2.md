# PRIMAL HERO — Full-game visual concept V0.2
## Phạm vi, quyết định và nguồn
GDD V0.1 (23/12/2026) là nguồn phạm vi game. Giữ nguyên 5 hero và model hiện có của chủ dự án, không thay thiết kế. Concept mở rộng ở đây là **đề xuất art/design** cho backlog 4 vùng còn lại; không thay số liệu, cơ chế hoặc thứ tự unlock của GDD trước khi Product/Game Design duyệt. Các hình là concept, không phải GLB/mesh, rig, animation clip, texture atlas, UI runtime hoặc bản đồ đã chạy được.

## Lộ trình hình ảnh
| Vùng | Art identity | Quái mới (đề xuất) | Boss | Cơ chế |
|---|---|---|---|---|
| Rừng Sỏi | Đất sáng, cây olive, đá xám, rune turquoise | Thằn lằn đá, Lợn rừng, Khỉ hoang; elite Tê giác | Vua Sừng Đá | Oil + Fire |
| Đầm Xương | Đá fossil xương ngà, nước olive, độc tím | Cóc đầm, Cá sấu xương | Bogbone Jaw / Hàm Xương Đầm | Vùng nước/độc, đường hẹp |
| Núi Lửa | Basalt, than tro, lõi cam, lava có đường biên rõ | Ember Raptor, Basalt Beetle | Ember Shell / Quy Thiết Nham | Vùng nóng và địa hình nguy hiểm |
| Băng Nguyên | Tuyết kem-xanh, đá lạnh, tinh thể lam | Frost Wolf, Ice Ram | Glacial Tusk / Nanh Băng | Băng, trượt, Chill + Hammer |
| Thung Lũng Cổ | Di tích sandstone, cổ thạch, teal/gold | Ruin Scarab, Relic Guard | The First Guardian / Hộ Vệ Cổ Đại | Địa hình di tích, boss cuối; có thể dùng phản ứng Wet + Lightning khi hợp lý |

Các tên và sinh vật mới là phương án mở rộng để art có mục tiêu cụ thể. Không cam kết đây là enemy roster cuối cùng, cơ chế boss phải playtest. Mỗi vùng đề xuất ít nhất 2 quái riêng, reuse rig/AI kiểu cơ bản để tạo variant elite sau khi mẫu gốc được duyệt. Tất cả vùng dùng 3/4 camera cố định, tối ưu đọc hình từ cao.

## Hero và hệ thống tiến hóa
- Model 5 hero gốc không thay. Tier gear phụ họa tách mesh theo socket (shoulder, wrist, waist, charm); không bake các món vào thân hero.
- Ba tier concept là lộ trình ngoại hình; GDD chỉ xác nhận thay model/FX vũ khí ở Lv5. Level 10 trong concept là giả định, chờ duyệt.
- Hero starter dùng đá cuội, unlock slot hai ở Lv3, vũ khí khác theo GDD. Không biến mỗi hero thành một class khác khi chưa có game-design approval.
- Tách 6 loại vũ khí: đá cuội, bom lửa, bình dầu, đá băng, búa đá, đá sét. Đặt pivot/socket và hand scale chung; bản 3D quay đủ góc sau model blockout.
- Pet MVP Khỉ Nhặt Đá; tương lai Thằn Lằn Lửa (Burn), Mammoth con (phòng thủ), Chim cổ đại (rương).

## Boss art và đọc telegraph
| Boss | Silhouette | Đề xuất chuỗi đòn |
|---|---|---|
| Vua Sừng Đá | Đứng hai chân, sừng ngang, lõi cam | Quét hình quạt; lao đường thẳng; đập tròn phase 2 theo GDD |
| Hàm Xương Đầm | Thân dài, hàm cá sấu, giáp hóa thạch | Quét đuôi; lao thẳng; vùng độc rõ biên |
| Quy Thiết Nham | Mai basalt rất rộng, khe cam | Đập chân; phun năng lượng lửa theo vùng cảnh báo; nứt đất theo hình rõ |
| Nanh Băng | Vóc mammoth, nanh băng dài | Quét vòi; lao thẳng; vòng băng thông báo trước |
| Hộ Vệ Cổ Đại | Golem biped, rune vàng/cyan, lõi ngực | Đập tay; dải năng lượng; vòng cổ thạch |

Đây là đề xuất storyboard, không phải timeline combat final. Dùng telegraph có shape/dải sọc/viền, tránh chỉ dựa màu. Không thêm tốc độ báo đòn tùy tiện. Mỗi boss phải né được bằng di chuyển 1 ngón, frame attack/recover đồng bộ collider. Test arena 60–120 giây (chỉ mục tiêu GDD boss đầu, chưa áp số sau này).

## Art kit môi trường
Mỗi vùng có atlas 10 props modular, mood scene, landmark và arena direction. Scene minh họa không phải terrain baked; props, terrain, collider, water/lava/hazard phải riêng. Dùng blockout top-down trước, từ các bản concept dựng mesh thật rồi render 7 góc nếu cần. Các atlas đơn giản 3/4 là mẫu visual, không có orthographic 7 góc cho từng asset phụ. Mô tả hình chiếu có thể sai lệch nhẹ; chọn view 3/4 + front làm chủ và chỉnh trên mesh.

Giữ tông tương phản môi trường thấp hơn hero. Chỉ vật tương tác / checkpoint / cổng dùng rune phát sáng. Phần lối đi giữa camera phải thoáng, foliage dày ở biên không che telegraph. Bảng arena để tham khảo kích thước và bố cục; test kích thước theo thực nghiệm.

## UI & hệ thống chuyển cảnh
- Boot/Loading: splash logo riêng bởi engine, illustration loading đi khám phá hoặc về làng; thanh tiến trình thật, lỗi có nút retry.
- HUD: HP/XP/level, vàng & pause, mục tiêu nhỏ, joystick động, 1 skill active và 2 vũ khí auto. Không chiếm quá nhiều tầm nhìn. Hero/select/gear ở hub, không ép chạy menu.
- Level up, Inventory, Craft, Map, Boss Result, Settings theo GDD.
- Quest/Pet quản lý tại làng. Chưa có store tiền thật trong MVP; gem/giá tiền/số HP trong ảnh là minh họa không phải data.
- Text Việt: Noto Sans, safe area, dynamic sizes, 48dp min. Sử dụng art panel và icon concept làm tham chiếu, sau khi duyệt xuất texture UI thật.
- UI render screenshot có thể sai góc camera, scale hoặc item placeholder; không copy cơ chế từ ảnh, tham chiếu bố cục và style.

## Bản đồ bố cục / QA
Xem LEVEL_LAYOUTS.md và level_layout_proposals.json để dựng graybox. Giữ core loop đi — đánh — loot — combo — boss — quay hub, không thành menu-only. Bản đồ GDD cố định 60 × 60m cho MVP; các vùng mở rộng sử dụng footprint này như hướng xuất phát, cần playtest.

## Audio và production
Concept âm thanh (brief, không chứa audio file): bước chân đất/đá/nước/băng, hit đá/da/xương, oil spill, magic fire/ice/lightning, coin/XP/chest, UI tap/confirm, boss telegraph riêng, ambience 5 vùng, nhạc hub/ambient combat/boss. Prioritize 20 audio cue MVP; không thêm nhạc không rõ license.

Quy trình: blockout → silhouette gameplay → mesh/UV/material → rig/clip → GLB export → import Godot → test FPS. Mục tiêu GDD 30 FPS thiết bị thấp, 60 FPS tầm trung. Không coi hình AI là asset runtime. GDD còn yêu cầu QA, save, data-driven progression, balancing và analytics; art concept không đồng nghĩa hoàn thành game.

## Điều chưa được kiểm tra
File nguồn 5 hero .blend/.glb chưa cung cấp, không xác minh topology / rig / texture / animation. Tên quái, boss, props mở rộng, tiến hóa visual và layout là đề xuất mới; Product cần duyệt trước khi sản xuất biến thể hàng loạt. Repo chỉ chứa concept, art bible và tài liệu thiết kế, không có source game Godot mới.
