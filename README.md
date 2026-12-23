# PRIMAL HERO — Kỷ nguyên nguyên thủy
Kho concept art / art bible cho game mobile action RPG PvE, 3D stylized, Godot 4.

## Mục tiêu
Vertical slice Rừng Sỏi: joystick một ngón, auto attack, combo Oil + Fire, khám phá, boss và quay về làng. Bộ concept này dùng 5 hero hiện có của chủ dự án làm chuẩn, **không thay model hero**.

## Nội dung
- [GDD gốc V0.1](docs/Primal_Hero_GDD_V0.1.docx)
- [Art direction & pipeline](docs/ART_DIRECTION.md)
- [Danh mục sản xuất](docs/ASSET_MANIFEST.csv)
- [Hero gốc](concepts/heroes/) (5 hình tham chiếu giữ nguyên)
- [Sinh vật](concepts/creatures/) (pet, 3 quái, elite, boss)
- [Vũ khí](concepts/weapons/) (3 vũ khí MVP)
- [Môi trường / công trình](concepts/environment/) (Rừng Sỏi, village hub, cổng boss)
- [UI](concepts/ui/) và [VFX](concepts/vfx/)

## Trạng thái bàn giao
Các hình PNG mới là **concept/reference sheet**, không phải mesh 3D, rig, animation, UV hoặc texture atlas. Chủ dự án đã có file model hero nhưng chưa cung cấp file nguồn để kiểm tra kỹ thuật. Hình 7 góc do AI tạo là thiết kế tham chiếu, không có đảm bảo camera orthographic tuyệt đối hoặc khớp hình học 100%; artist cần dựng mẫu duy nhất rồi tự render turnaround từ mesh đã duyệt. Chưa coi các asset là production-ready.

Repo không phải source code game hoàn chỉnh. Không đặt giấy phép public cho tài sản của chủ dự án khi chưa được duyệt.

## Thứ tự triển khai
1. Kiểm tra hero sẵn có trong Godot bằng camera gameplay.
2. Dựng đá cuội và quái thằn lằn, thử auto attack, hình khối và kích thước.
3. Dựng boar, wild monkey, bom lửa, bình dầu và combo.
4. Dựng elite, boss, pet, 20 props Rừng Sỏi và các station làng.
5. Hoàn thiện VFX, UI, texture/LOD, animation và benchmark mobile.
