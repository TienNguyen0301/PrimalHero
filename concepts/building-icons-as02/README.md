# AS-02 — ICON CÔNG TRÌNH

Bổ sung icon độc lập cho 14 họ công trình được audit AS-02; 10 họ chính bench/store/tower/fence/home/pen/lumber/quarry/kitchen/spire và 4 họ mở rộng forge/brick/bronze/heart. Bản ASSET_BATCHES.md Batch 9 chưa có trên GitHub tại thời điểm thực hiện, vì vậy danh sách dựa trên audit 7852c908997692c224b5804cbecd1ef95ab6ead6 và hình concept V1. Kiểm tra tên đích trong Batch 9 trước khi gắn vào source.

- source_sheets: 4 tờ nguồn PNG RGBA; thứ tự trong mapping.
- icons_192: từng món được tách cơ học theo ô, căn giữa, chừa lề và resize 192×192 RGBA, đề xuất dùng cho UI.
- icons_1024: bản 1024×1024 RGBA căn giữa từ cùng ô nguồn (nội suy từ sheet, không phải ảnh tạo riêng native 1024).
- AS02_MAPPING.csv: tên đề xuất độc lập và khóa building ID. Không ghi đè icon chỉ số cũ (shield, heart, target, fire, ...), vì chúng còn được dùng ở màn khác.

Icon thể hiện công trình thực ở góc 3/4 trên, đọc được khi thu nhỏ. Dùng cùng icon họ cho các cấp nếu UI không yêu cầu hình riêng mỗi cấp. Các concept tiến hóa đầy đủ ở ../visual-assets-v1/03_buildings_progression. Sau khi gắn icon, kiểm tra ở 64px, trạng thái khóa, nâng cấp, thiếu tài nguyên, bị hỏng và chọn công trình. Nếu model thực tế khác concept thì giữ đúng chức năng và duyệt đối chiếu trước khi đổi icon.
