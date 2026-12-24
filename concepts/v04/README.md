# Làng Trên Lưng Rùa — Art V0.4

Bộ art mới theo brief V0.4; không thay file ngoài thư mục này. Chuẩn nghệ thuật là hàng A: đá xám vát cạnh, da/gỗ nâu, xương kem, teal #1F7F78, ngọc hình thoi, xoáy vuông, rêu. Hàng C là chuẩn bố cục cần giữ.

## Đợt 1 — 56 icon (hoàn thành)

PNG RGBA 512×512, trong suốt, một món một file trong [icons](icons/); vật thể fit tối đa 440×440, margin tối thiểu khoảng 36 px. Không có khung, chữ hoặc nền. Tên ID chính xác trong [MANIFEST.csv](MANIFEST.csv).
 
| Nhóm | Số món | Tờ tổng | Đối chiếu hàng A (nền #1D2B24) |
| --- | ---: | --- | --- |
| Vũ khí | 10 | [weapons](sheets/weapons.png) | [QA](sheets/weapons_qa.jpg) |
| Trang bị hero | 12 | [gear](sheets/gear.png) | [QA](sheets/gear_qa.jpg) |
| Kỹ năng | 6 | [skills](sheets/skills.png) | [QA](sheets/skills_qa.jpg) |
| Trang bị Cụ Rùa | 8 | [turtle](sheets/turtle.png) | [QA](sheets/turtle_qa.jpg) |
| Thú, trang trí & shop | 20 | [shop](sheets/shop.png) | [QA](sheets/shop_qa.jpg) |

Thứ tự tờ tổng từ trái sang phải, trên xuống theo từng nhóm trong manifest. Đá ném là khối đá (5); bom/bình có nắp hoặc ngòi (5). Đá cuội không gắn ngọc để phân cấp Thường. Trang bị tách rời, không vẽ trên hero. Các hạng không được brief quy định để trống. Icon là sprite 2D, không phải mesh 3D.
 
QA: 56 file đã đủ tên, 512×512 RGBA và alpha thật; đối chiếu các nhóm trên nền chuẩn. Bản đá cuội đã vẽ lại để bỏ ngọc không phù hợp cấp Thường.

## Đợt 2 — UI Kit 33 mảnh + 4 màn mẫu (hoàn thành)

- [Tờ tổng hợp kit](sheets/kit.png) — slot 6; tab/nav 5; header/pill 4; panel 4; button 8; stage 2; badge 4.
- [Kit PNG](kit/) — các texture riêng đúng tên/kích thước brief.
- [KIT_SPEC.md](KIT_SPEC.md) — margin 9-slice gợi ý, cách ráp UI trong Godot, trạng thái nút.
- Bốn màn theo hàng C: [Nhân vật](screens/nhan_vat.png) · [Cụ Rùa](screens/cu_rua.png) · [Cửa hàng](screens/cua_hang.png) · [Thẻ món đồ](screens/the_mon_do.png).
- [Layout JSON](screens/layout_reference.json) — lớp ảnh / label và tọa độ mẫu 1080×1920.
- Preview Róc là crop từ hero gốc; preview Cụ Rùa là concept render mới bám thiết kế hiện tại, không thay đổi model 3D của dự án. Các số chỉ là minh họa; chính thức đọc từ dữ liệu game.

## Đợt 3 — 38 tờ turnaround (hoàn thành)

- [Danh mục / hướng dẫn dựng model](MODEL_GUIDE.md) — 38 món có link từng icon và tờ sáu góc.
- [model/](model/) — PNG 1536×1024, FRONT / RIGHT / BACK / LEFT / TOP / 3/4: 10 vũ khí, 12 trang bị hero, 8 trang bị Cụ Rùa, 3 thú cưỡi, 5 vật phẩm/cửa hàng.
- Concept không phải mesh 3D/GLB. Các góc do AI tạo để tham khảo; artist cần dựng một mesh, xác định kích thước/pivot, render orthographic thật, UV, rig và animation.

## Trạng thái bàn giao

56 icon + 33 mảnh kit + 4 màn hình tham chiếu + 38 tờ model. Manifest liệt kê 131 mục có ID. Các tờ tổng và tài liệu đi kèm không phải asset gameplay. Toàn bộ chỉ thêm trong `concepts/v04/`; không đụng file cũ.
