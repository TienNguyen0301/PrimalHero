# Lead chốt khung (02/01/2027) — ĐỀ XUẤT, chờ chủ dự án duyệt

Bốn bản A, C, D, F gộp về **một vòng duy nhất**, không thêm tám hệ riêng:

> **Chuyến phụ** (buổi sáng, từ lưng cự thú, không tốn ngày) → thắng thì mở **cách chơi mới** (biến thể vũ khí, liên kết thú, đồ trưng bày) → đem cách chơi đó vào ngày, đêm, trùm và quay lại chuyến phụ để lấy dấu sao.

## Chốt
| Nhóm chủ dự án nêu | Quyết định |
|---|---|
| Di tích, dungeon ngắn | **MUST, prototype 1.** Là loại chuyến phụ đầu tiên |
| Tinh thông và biến thể vũ khí | **MUST, prototype 2.** Chỉ làm biến thể (chọn 1, có được có mất). Bỏ tinh thông dạng XP |
| Săn thú tinh anh, huyền thoại | **MUST, prototype 3.** Là loại chuyến phụ thứ hai |
| Thử thách bộ lạc chơi lại | **Gộp**: là ba dấu sao của mỗi chuyến phụ, không phải màn riêng |
| Liên kết thú | SHOULD: phần thưởng của săn huyền thoại |
| Sự kiện bất ngờ, rẽ nhánh | SHOULD: dùng bước `fork` và sự kiện sẵn có |
| Di vật | COULD: nếu làm thì là "thẻ cổ" trong thẻ nét, không dựng hệ thứ ba |
| Tinh thông XP, dòng trang bị mới, vé, tiền mới | **BỎ** |

## Luật chung của chuyến phụ
1. Vào từ **cổng đá trên lưng thú**, buổi sáng. Không tốn ngày, không vé, không hết hạn, không đồng hồ chờ.
2. Không rơi gỗ, đá, Vỏ Sò, Lõi, XP, trang bị. Không tính nhiệm vụ, không tính đêm.
3. Thua hay bỏ: về lưng thú, đầy máu, không mất gì.
4. Thưởng lần đầu là **cách chơi**, không phải số. Chơi lại chỉ lấy sao (đồ trưng bày) và kỷ lục.
5. Khoá ở ngày trùm, lúc chuẩn bị đánh lại trùm, và ba đêm vây 43–45.
6. Lưu ở `rua.side`, `schema_version` 3; tắt được bằng `b4x.on.side`; bản lưu cũ không có `cal = 2` thì không thấy gì.
7. Mỗi sáng nhiều nhất một thứ mới; mở đầu từ **ngày 9** (ngày 8 đã đầy vì Ma Mút và Cung).

## Chỗ các bản mâu thuẫn và cách xử
- Di vật (C cần, D gộp, F hoãn): thưởng di tích là **biến thể vũ khí**, nên không cần di vật.
- Lối vào (C: cổng trên lưng, F: tab Bản đồ): cổng trên lưng vì thấy được khi chơi; tab Bản đồ chỉ hiện nơi đã tới và sao.
- Bật `poi.on.*` (D, F): **không bật**. Săn thú đi bằng khung chuyến phụ, không đụng kinh tế ngày săn.
- Việc mở biến thể (D: đếm số lần): bỏ bộ đếm, di tích chính là bài dạy của biến thể đó.
