# BEASTBACK — BESTIARY EXPANSION V2

Concept art bổ sung, dựa trên audit visual-assets-v1 (7852c908997692c224b5804cbecd1ef95ab6ead6). Không thay thế quái/boss cũ; không thay đổi cân bằng, lịch 45 ngày, dữ liệu, save hoặc code. Tên và ID dưới đây là đề xuất để duyệt, chưa phải ID runtime.

## Đọc hình

- 01_enemies: 6 tờ × 4 loài, mỗi hàng một loài, từ trên xuống theo manifest. Ba cột: trước 3/4, bên, trên. 20 quái thường, 4 tinh anh (24 loài). Không phải tờ sáu góc riêng.
- 02_bosses: 8 tờ, mỗi tờ một boss có 6 góc dự kiến trước, 3/4 trước, bên, 3/4 sau, sau, trên. Đối chiếu giải phẫu và thống nhất chi tiết trước dựng mesh. Ảnh nền studio RGB, concept không phải GLB/animation.
- Giữ visual của Beastback: tiền sử, đá/gỗ/da/xương/rêu, ngọc xanh điểm nhấn, stylized 3D. Không tự thêm yên, vật trang trí không có công dụng.

## Thiết kế gameplay

Mục đích của quái mới là tăng lựa chọn di chuyển và chiến thuật, không chỉ tăng máu hoặc đổi màu. Tất cả đòn nguy hiểm phải có dấu hiệu đọc được ở góc top-down, có khoảng né hoặc cách đối phó; không yêu cầu đọc chữ. Giữ điều khiển một tay. Các hành vi trong BESTIARY.csv chỉ là gợi ý thiết kế, không phải thông số đã cân bằng.

Ưu tiên nhân bản archetype code hiện có trước: lao, quét, bắn xa, đào, nhảy, hỗ trợ. Chỉ thêm mechanic mới khi thiết kế được duyệt. Tạo các cụm quái có bổ trợ nhau (khiên + ném, đào + săn đuổi, hỗ trợ + cận chiến), tránh spam nhiều hiệu ứng cùng lúc. Mở dần theo vùng, khám phá, chuyến săn tự chọn hoặc cấp nâng trang bị phù hợp trước ngày 45; không cần chờ hoàn thành hành trình. Không tự thay lịch trùm cốt truyện đã có.

### Triển khai đề xuất

1. Chọn 6–8 mẫu có hình dáng/hành vi khác nhau làm batch đầu; các mẫu khác là thư viện để mở rộng.
2. Dựng model, kiểm silhouette ở đúng zoom mobile và rig, animation idle/walk/run/attack/hit/death. Quái bay, đào đất, trườn dùng locomotion riêng. Boss có ít nhất 2–3 đòn phân biệt, có anticipation/impact/recovery rõ.
3. Giữ pivot, kích cỡ hitbox, đường đi và tiết kiệm bone/material/texture. Không tăng số quái đồng thời nếu chưa đo FPS. Đừng dùng concept nguyên tờ như texture.
4. Tạo arena thử, đo hành vi ở nhiều hướng camera, tránh đòn chồng kín hero. Test gameplay thật, đối chiếu cũ/mới, chụp video.
5. Mỗi batch có review độc lập và regression; ghi rõ asset nào đã thật sự tích hợp. Không đổi boss hiện hữu chỉ vì có concept mới.

## Lưu ý

Các hình là concept tĩnh. Cần dựng lại model nhất quán, rig, UV, animation, collider, hitbox, shader và VFX. Không cam kết các góc có tuyệt đối cùng số chi hoặc chi tiết; kiểm và sửa khi dựng. Không tự động thêm các asset này vào build game.

