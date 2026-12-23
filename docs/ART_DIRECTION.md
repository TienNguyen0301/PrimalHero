# Art Direction v0.2 — đồng bộ bộ 5 hero

## Quyết định thiết kế
- Giữ nguyên 5 hero của chủ dự án: Bụp, Gầm, Mèo, Róc, Vèo (tên lấy theo tên file). Không redraw, không tạo base hero khác.
- Đề xuất mở một hero linh hoạt làm starter, 4 hero còn lại mở sau; thông số/kit class phải được Game Design duyệt, không tự thay đổi combat GDD.
- Chất liệu sculpted 3D stylized: khối lớn có bevel, đá xám, xương/da màu ấm, vải xanh ngọc, màu đặc trưng cho từng archetype. Giữ shading matte và volumetric thay vì outline 2D.
- Thế giới tiền sử kỳ ảo hư cấu, không mô phỏng một dân tộc ngoài đời. Thiết kế original.
- Môi trường ưu tiên xanh rêu, nâu đất, đá xám trầm hơn hero để combat đọc tốt từ camera 45°.
- Quái thường có màu/motif tương đối dịu; elite có giáp đá; boss định danh bằng cặp sừng cực lớn và lõi cam. Pet dễ phân biệt bằng khăn turquoise và biểu cảm vui.
- UI GDD: than đá #202B29, xanh rêu #527B55, hổ phách #E4B15B, kem #F6EBD6, đỏ cảnh báo #C94D43. Giữ vùng chạm >=48dp. Màn hình dọc, canvas 1080×1920, safe area.

## Concept và kiểm tra
Sáu góc trực chiếu: front, right, back, left, top, bottom; góc 3/4 là góc gameplay. Hình AI là tham chiếu, không phải bản vẽ cơ khí; không dùng mỗi góc làm một model độc lập. Dùng mặt front/back và gameplay 3/4 làm chủ, kiểm tra kích thước side/top và re-render từ mesh cuối. Các concept hero gốc chỉ có front/back/top/bottom/3-4; vì đã có model, xuất trực tiếp side trái/phải từ model thay vì gen lại. Atlas props group chỉ là thiết kế hình khối 3/4; cần dựng orthographic từ blockout khi cần.

## Kích thước tương đối (đề xuất)
Hero = H; pet = 0,55H; rock lizard = 0,65H; wild boar/wild monkey = 0,9H; elite rhino = 1,5H; Stonehorn King = 2,8H (tính đến đỉnh sừng). Kiểm chứng trong gameplay vì chiều cao chưa được chốt. Khu vực MVP 60×60m theo GDD, có 3 cụm quái, điểm checkpoint, rương và cổng boss.

## Blender → Godot
- Đơn vị mét. Apply scale/rotation; export glTF/GLB; Godot Y-up, mặt -Z; pivot chân/điểm gắn. Giảm chi tiết nhỏ bằng atlas hoặc normal map tùy thiết bị.
- Hero 3–6k triangles; pet 1–3k; quái 1,5–4k; boss 8–12k. Ngân sách GDD, phải benchmark.
- Texture 512–1024; reuse atlas khi thích hợp. VFX ngắn, hạn chế dynamic light.
- Skeleton/animation clip in-place: idle, run, attack, hit, death. Pet: idle, run, pickup. Boss: sweep, charge, stomp, recover, death; event release đồng bộ combat.
- Tách mesh vũ khí và socket; projectile independent. Tách phần emissive boss khỏi VFX để hiển thị điểm yếu và phase.
- Kiểm tra GLB import, hướng mặt, contact feet, tap/click target, shadow, clipping, performance 25 quái/40 projectile. QA kiểm tra camera gameplay thực tế chứ không chỉ studio.

## Chuẩn tên
chr_hero_<id>.glb, pet_stone_monkey.glb, enemy_rock_lizard.glb, wp_pebble_01.glb, env_<id>.glb, fx_<id>, ui_<id>. Mỗi asset phải có ID, source, version, quyền sử dụng và trạng thái duyệt.

## Phạm vi chưa tạo mesh
Không có rig/GLB/texture hoặc audio mới. Ba cấp tiến hóa, vũ khí băng/búa/sét, pet ngoài khỉ, các vùng Đầm Xương/Núi Lửa/Băng Nguyên/Thung Lũng Cổ là backlog, không ép vào prototype. GDD V0.1 vẫn là nguồn cơ chế chính.

## Lưu ý khi làm kit
Rune turquoise dùng cho tương tác (checkpoint, cổng, rương, công trình) và hero; giảm/mất rune trên các cây, đá, log thường để tránh rối. Các ô terrain trên atlas là mẫu vật liệu/biên chuyển tiếp; triển khai tile phẳng, mép nối khớp, không để viền lá/đá lồi chặn collider giữa các tile. Icon atlas cần tách bằng khoảng cách an toàn, kiểm tra alpha và readability 48px trước khi import. UI mockup là tham chiếu bố cục, nhãn/số minh họa không thay đổi data contract GDD.

Các storyboard và mockup không phải bản thiết kế thông số hình học: nếu hình quái/boss khác đôi chút so với turnaround, turnaround là master; storyboard chỉ lấy động tác. HUD mockup có hero lớn và camera thấp hơn mong muốn cho góc nhìn chiến đấu đông quái; khi dựng cần zoom out và chỉnh camera về 45° thật, thử arena 25 quái. Số XP/HP/tiền và text trong mockup chỉ làm ví dụ hiển thị, không phải dữ liệu cân bằng.

UI mockup dùng một vài trang bị, tiền premium, chi phí và reward minh họa ngoài phạm vi MVP. Khi implement phải bám GDD: MVP offline, không giao dịch tiền thật, gem sau MVP, cây nâng cấp và cost do data-driven. Level up chọn một trong ba nâng cấp và quay lại gameplay; không cần thêm bước confirm nếu đã chọn.
