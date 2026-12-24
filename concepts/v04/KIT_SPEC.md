# Bộ UI Kit V0.4 (Godot 4)

- 33 PNG RGBA riêng, đúng kích thước brief. Không có chữ trong texture; badge chứa ký hiệu trực quan. Nền chính #1D2B24, text kem #F4E6CD; text nhấn vàng #F3C976; tab active xanh lá rêu.
- Có 4 màn mẫu 1080×1920; hình tổng được ráp bằng đúng các texture V0.4, icon V0.4 và một số icon hàng A đang có. Không dùng các layout/UI Kit V0.3.
- Godot: mỗi ô đồ = TextureRect slot + TextureRect icon + Label + badge; `slot_select` đè trên ô, không che icon. TextureRect dùng STRETCH_KEEP_ASPECT_CENTERED cho icon; dùng NinePatchRect/StyleBoxTexture cho khung panel, tab và nút. Dùng theme text riêng để hỗ trợ đa ngôn ngữ. `*_down` là trạng thái pressed, không dùng cho disabled.
- `stage_hero` và `stage_turtle` là hình nền không chứa model. Đặt SubViewportContainer transparent và camera preview ở tâm. Bố cục lấy từ hàng C: header, stage/slot trang bị, stat, tab con, lưới đồ, 5 nút nav. Safe area của thiết bị phải được xử lý trong game.
- `screens/layout_reference.json` là tọa độ lớp tham chiếu (px trên canvas 1080×1920), không phải scene hoặc engine layout chạy thật. Dữ liệu text/số lấy từ ref hoặc minh họa, không chốt balance kinh tế. Giá trị chưa có ghi “—”.
- Gợi ý 9-slice: texture edge cần được giữ nguyên, stretch phần giữa theo trục; kiểm tra trên kích thước đích để chỉnh biên chính xác. Với tab/nút có đầu xương/đá, giữ nguyên đầu trái/phải, không kéo ngang biểu tượng góc. Không kéo giãn icon/portrait. Các frame có chi tiết nhỏ ở giữa mép có thể giãn nhẹ; dùng tile hoặc vẽ border trong engine nếu cần pixel-perfect.

## Margin NinePatchRect gợi ý (px texture nguồn)

| Texture | L/R | T/B |
|---|---:|---:|
| slot_* | 32 | 32 |
| tab_on/off | 44 | 24 |
| nav_on/off | 42 | 42 |
| nav_bar | 96 | 48 |
| header_bar | 36 | 20 |
| section_plate | 32 | 16 |
| wallet_pill | 42 | 20 |
| stat_pill | 34 | 18 |
| panel | 64 | 64 |
| popup | 64 | 64 |
| item_card | 54 | 54 |
| offer_card | 60 | 60 |
| btn_* và *_down | 68 | 26 |

Badge 96×96 và stage 1000×620 không dùng nine-slice. Tờ tổng `sheets/kit.png` theo thứ tự danh sách trong yêu cầu, trái sang phải từ trên xuống, không có chữ trong hình. Các kích thước xác thực trong manifest.
