# BEASTBACK — VISUAL ASSETS V1

Bộ hình gốc mới phục vụ PrimalHero / Làng Trên Lưng Rùa, dựa trên audit `audit/visual-assets-v1` (7852c908997692c224b5804cbecd1ef95ab6ead6), baseline game 51c6609ef1c4d97c7baaa8681c991299aba6daf1.

**Phạm vi:** thiết kế hình mới và bảng tiến hóa; chưa chỉnh source, chưa thay asset runtime, chưa push/merge. Đây là bộ concept và nguồn hình cho pipeline dựng game, không phải toàn bộ GLB, UV hay animation đã hoàn thiện.

## Nội dung

- 01_icons: 3 sheet PNG RGBA, mỗi tờ 2×2, tổng 12 icon. Xem ASSET_MAPPING.csv. Cắt từng ô và xuất PNG RGBA 192×192, xem thử ở 64×64; giữ bản nguồn, căn lại tỷ lệ và padding. Các sheet không phải từng icon 1024×1024 như spec.
- 02_turnarounds: 13 tờ 1536×1024 3×2, gồm 10 công trình trong audit, 2 quái và mũi tên Cung Phượng Tro. Thứ tự dự kiến trước / 3/4 trước / bên; 3/4 sau / sau / trên. Kiểm nhất quán chi tiết giữa các góc, ưu tiên silhouette góc gameplay và các đặc điểm công dụng. Nền RGB trung tính, không phải PNG trong suốt.
- 03_buildings_progression: 14 họ công trình × 5 cấp = 70 mẫu. Sáu họ có hai hàng, trên là góc 3/4, dưới là góc từ trên; bốn sheet còn lại mỗi sheet hai họ (mỗi hàng một họ) ở góc 3/4. Cấp tăng từ trái sang phải. Chưa có turnaround riêng cho đủ cả 70 mẫu.
- 04_equipment_progression: 4 họ × 8 bậc = 32 mẫu. Trái sang phải và trên xuống dưới: bậc 1–4 / 5–8. Khớp tên bậc trong ASSET_MAPPING.csv. Các tờ là concept vật liệu + thiết kế hình dáng cho từng bậc, **không phải UV texture map**. Sáu món bậc 1–2 của audit cần được bake/vẽ lại theo UV thực tế. Không tự động thay các bậc 3–8 đã có art duyệt; dùng sheet đối chiếu để giữ nhất quán, chỉ thay nếu có lý do.
- 05_projectiles: 8 mẫu mũi tên theo bậc. Bậc 5 có tờ riêng trong 02_turnarounds.
- 06_boss_animation_reference: 3 storyboard (Thạch Vương, Gùm, Hoả Gầm), 4 hàng chiêu quét / dập / lao / gọi gai; 3 cột chuẩn bị / phát đòn / hồi. Chỉ là pose tham khảo; không dùng hình thay rig hay model đã duyệt, không coi là clip GLB.
- 07_cliff_material_reference: ba mẫu texture vách rừng / tro / hang, 2:1. Cần kiểm tra đường nối 2×2 hoặc 4×4, sửa seam nếu cần, rồi xuất 1024×512. Không cam kết seamless trước khi thử.
- 00_existing_references: ảnh đối chiếu từ commit audit, **không phải hình mới**. Có sáu họ vũ khí, 8 bậc/họ (48 vũ khí) cùng bộ đạn theo bậc, và trang bị/công trình cũ. Giữ vũ khí đã duyệt, sửa những lỗi hiện có từ audit bằng model/material/icon thích hợp thay vì phá thiết kế.
- ASSET_MAPPING.csv: ID thật, tên, vị trí trong sheet, loại bàn giao (H = hàng, C = cột). Một ID có thể có cả tờ concept cấp và turnaround riêng.
- AUDIT_QUEUE_ORIGINAL.md: bản sao queue 35 mục. Đường dẫn ảnh tương đối trong file này trỏ vào repo audit, không chứa toàn bộ ảnh gốc trong ZIP. Xem https://github.com/TienNguyen0301/PrimalHero/tree/audit/visual-assets-v1/docs/visual-audit.

## Hướng cho Claude triển khai

1. Đọc audit và file mapping; dùng đúng ID. So sánh asset hiện hành với concept trước khi thay đổi. Ưu tiên P1/P2 và lỗi mismatch công dụng. Không thay các chỉ số gameplay, save schema, lịch mở khóa hay kinh tế.
2. Công trình: giữ footprint, collision, pivot, hướng vào, vị trí tương tác và slot xây hiện có. Phân biệt chức năng từ góc camera top-down: Bếp có lửa/nồi/thức ăn; Bàn chế tạo có đe/dụng cụ/giá vũ khí; Kho có thùng/xếp hàng; Lán gỗ có gỗ tròn/rìu/cưa. Cấp cao thêm kết cấu, vật liệu và chi tiết chức năng rõ rệt chứ không chỉ đổi màu. Đối chiếu toàn chuỗi 1–5; tránh che lối đi. Nếu chi tiết giữa tờ riêng và bảng cấp khác nhau thì thống nhất theo công dụng, lấy tờ riêng làm tham khảo chính ở mục audit, không trộn tùy ý.
3. Trang bị: giữ rig/socket, kích thước khi mặc, độ gọn của silhouette và bảng màu từng bậc. Dùng bảng concept để vẽ/bake albedo theo đúng UV, không dán cả tờ hình lên mesh. Bậc 3–8 và vũ khí hiện có chỉ sửa khi có finding cụ thể. Chỉ những cấp có thay đổi visual trong dữ liệu mới cần model variant; nâng chỉ số +1...+9 không tự ý biến thành bậc hình mới.
4. Hai quái hoang không yên/cờ; Heo Đá Già phải phân biệt giáp nguyên và giáp vỡ theo logic hiện tại. Dựng idle/walk/run/attack/hit/death trên đúng rig. Đạn Cung Phượng Tro vẫn nhìn là tên, không là đuốc.
5. Boss: dùng hiện vật model cũ và storyboard làm nhịp. Tách anticipation, impact, recovery; dùng clip riêng cho mỗi chiêu; giữ hit timing, telegraph và logic sát thương hiện có. Không thay boss model bằng concept.
6. Icon: tách từng ô, kiểm RGBA mép trong suốt, không nhiễm màu nền, readable ở 64px. Dùng đúng vật phẩm/công dụng và ID; không dùng icon của Thẻ số thay Thẻ nét.
7. Vách đá và lửa: chuẩn hóa material, giảm độ bóng sai, thử lặp vách. Lửa dùng VFX đã duyệt riêng, không biến lửa thành mesh vàng cứng. Không cần chạy lại nghiên cứu VFX từ đầu.
8. Test trực quan: contact sheet old/new cùng camera và tỷ lệ; screenshot toàn bộ cấp trong làng, hero mặc đồ, projectile giữa trận; kiểm lỗi clipping/overlap/animation và FPS mobile. Chạy regression liên quan. Không tự quyết thay toàn bộ 70 model và 32 món nếu chưa cần; tách các batch có thể nghiệm thu, có backup, không merge main.

**Nghiệm thu:** 35 mục audit có hình hoặc storyboard tham khảo, nhưng chưa phải 35 asset runtime hoàn chỉnh. Asset GLB, UV maps, clip animation, crop icon, seam và hiệu suất phải được Claude hoàn thiện/kiểm riêng.
