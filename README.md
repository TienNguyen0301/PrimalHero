# PRIMAL HERO — Kỷ nguyên nguyên thủy

Kho concept art và art bible cho game mobile action RPG PvE 3D stylized, Godot 4. **Giữ nguyên 5 hero do chủ dự án thiết kế và đã dựng model.**

## Bắt đầu tại đây

- [GDD gốc V0.1](docs/Primal_Hero_GDD_V0.1.docx) — nguồn phạm vi và gameplay.
- [Full-game Art Bible V0.2](docs/FULL_GAME_ART_BIBLE_V0.2.md) — định hướng 5 vùng, sinh vật, boss, vũ khí, trang bị, UI, animation, audio và quy trình production.
- [Art direction & pipeline MVP](docs/ART_DIRECTION.md).
- [Asset manifest CSV](docs/ASSET_MANIFEST.csv) — asset ID, phase, hình tham chiếu, cần dựng gì.
- [Level graybox](docs/LEVEL_LAYOUTS.md) và [tọa độ seed JSON](docs/level_layout_proposals.json) — bố cục đề xuất, không phải level đã chạy.
- [Production checklist](docs/PRODUCTION_CHECKLIST.md) — chuyển từ concept thành runtime asset và game.

**Bộ V0.2:** 71 hình tham chiếu (5 hero gốc + 66 concept mới), 35 sheet turnaround 7 góc, 195 mục danh sách sản xuất.

## Art gallery

| Nhóm | Thư mục | Phạm vi |
|---|---|---|
| 5 hero gốc | [heroes](concepts/heroes/) | Reference do chủ dự án cung cấp, giữ nguyên |
| Creature | [creatures](concepts/creatures/) | Pet, NPC, quái, elite, boss; turnaround 7 góc |
| Weapon | [weapons](concepts/weapons/) | 6 loại vũ khí, visual evolution |
| Regional kit | [environment/regions](concepts/environment/regions/) | Bốn vùng mở rộng, props, mood scene, arena |
| Forest & village | [environment](concepts/environment/) | Rừng Sỏi, hub, boss gate, arena |
| Props chi tiết | [environment/props](concepts/environment/props/) | Craft station, checkpoint, chest, chief tent, pet pen 7 góc |
| Gear | [gear](concepts/gear/) | Trang bị modular, đề xuất tier |
| Animation | [animation](concepts/animation/) | Key poses, storyboard, không phải clip runtime |
| UI | [ui](concepts/ui/) | Prototype HUD, menu, icons và loading |
| VFX | [vfx](concepts/vfx/) | Combat, telegraph và hướng hiệu ứng nguyên tố |

## Trạng thái bàn giao và giới hạn

- Đây là concept art, hình tham chiếu và art direction, **không phải mesh 3D, GLB, rig, animation, UV, texture atlas hoặc game đã chạy**.
- Năm hero gốc vẫn giữ nguyên; file mesh chưa được cung cấp nên không xác minh topology, rig, material, pivot/scale hoặc tối ưu hiệu năng. Các hình gốc chỉ có 5 góc; chỉ bổ sung side view bằng render từ chính mesh của chủ dự án, không tự thay thiết kế.
- Hình 7 góc do AI tạo không phải camera orthographic từ một mesh chung; sai lệch giữa các view có thể xảy ra. Modeler chọn front + 3/4 làm chuẩn, dựng blockout rồi render 7 góc thật.
- Các prop trang trí và các vùng nhỏ dùng board 3/4; không có 7 ảnh riêng cho từng prop nhỏ. UI mockup và scene có chữ, số, tỷ lệ minh họa; GDD và asset turnaround là ưu tiên nếu mâu thuẫn. Ví dụ UI Map không phải thứ tự vùng chính thức.
- Sinh vật, boss, tier gear, props và layout cho vùng sau MVP là **đề xuất cần duyệt**. Không tự khóa chỉ số gameplay.
- Repo công khai theo yêu cầu của chủ dự án; không tự áp license cho tài sản chưa được duyệt.

## Thứ tự triển khai

1. Import hero hiện có trong Godot, kiểm tra camera 45°, skeleton, animation và texture.
2. Dựng Rừng Sỏi graybox, pebble, 3 quái chính, fire/oil, combo và telegraph.
3. Dựng elite, boss đầu, pet, NPC, hub và UI/VFX đủ vertical slice.
4. Playtest core loop và benchmark mobile, sau đó dùng modular kit mở 4 vùng tiếp theo.
5. Duyệt gear tiers, animation, audio, balancing, save và QA trước release.
