# Luật VFX giao tranh thời gian thực

Rút từ `../nghien_cuu/08_GIAO_TRANH_THOI_GIAN_THUC.md` (bảng đầy đủ, nguồn, lỗi mã hiện tại ở mục 10). Trạng thái: **LÝ THUYẾT / đọc mã**, chưa tái hiện trong game. Áp [CHUNG] cho hiệu ứng trong gameplay.

## 1. Bám: chọn đúng một loại trước khi viết
| Hỏi theo thứ tự | Loại | Cách | Mục tiêu biến mất |
|---|---|---|---|
| Nói về một con cụ thể, đúng cả khi nó đi? | bám mục tiêu | con của quái, hoặc theo `get_global_transform_interpolated()` + lùi hình | nhả, kết êm 0,1-0,2 s |
| Về vũ khí đang cầm? | bám vũ khí | con của node tay/vũ khí | đổi vũ khí/huỷ: cắt ngay |
| Về hero? | bám người | `player.seen()`, không kế thừa xoay nếu không có hướng | hero chết: cắt |
| Đã xảy ra tại một chỗ | đứng riêng | `top_level`, nội suy OFF, giữ toạ độ lúc sinh | không liên quan |
Đạn đã rời tay không còn phụ thuộc người bắn.

## 2. Đồng bộ
- Gameplay là chuẩn: chớp, tiếng, khựng sinh trong **cùng lệnh** trừ máu; VFX không dời giờ trúng; không hẹn Timer/Tween riêng.
- Đầu đạn, đuôi, bóng dùng cùng một vị trí (bản nội suy). Điểm chạm đặt trên mặt mục tiêu phía đòn tới.
- Chuyển động theo `dt`, sinh vệt theo quãng đường; không `Time.get_ticks_msec`, không "mỗi khung một hạt".
- Dời tức thời: đặt transform rồi mới `reset_physics_interpolation()`.
- Khung vừa sinh hiện trọn (không cộng `dt`).
- Khựng chỉ trên hình con trúng; không `Engine.time_scale`. Không làm sai thời điểm vùng báo.

## 3. Vòng đời, huỷ
Hiệu ứng kéo dài khai: bắt đầu (<= 6 khung) → duy trì → kết êm (6-30) → cắt ngay (0).
- "Trúng", "trượt", "bị huỷ" là ba đường kết riêng.
- Hero chết, đổi vùng/qua ngày: cắt mọi thứ, không phát hiệu ứng trượt; cần một cửa dọn chung.
- Mục tiêu chết: đạn bay tiếp tới điểm cuối, thứ bám nhả ra, vùng báo tắt.
- Hẹn trễ phải kiểm lại còn sống, còn cùng vùng.

## 4. Không che
- `render_priority`: vết ta -2..0 < bụi/mảnh/chớp ta 1..5 < vùng báo địch 10 < số, dấu.
- Tổng mảng đục của ta <= 25% màn; quanh hero 1,4 m không có mảng đục quá 6 khung.
- Đỏ chỉ của địch. Đòn đứng lâu phải thấp và mờ.

## 5. Máy quay
- Rung lấy cái mạnh nhất, không cộng; trần k 0,30 (trùm 0,40). Đòn thường không rung; không rung khi tụ hay khi quái chỉ đi.
- Không cắt cảnh, zoom, làm tối cả màn khi còn quyết định của người chơi. Quay chậm chỉ khi hạ trùm và đã dọn nguy hiểm.
- Có công tắc giảm rung.

## 6. Phân bậc chất lượng và ưu tiên
- `fx_tier.gd`: 2 đủ, 1 vừa (mảnh 65%), 0 gọn (mảnh 40%, bỏ khói/đèn phụ). Hình chính và vùng nguy hiểm không bao giờ bớt. `?vfx=0|1|2` để ép.
- Điểm ưu tiên: vùng báo 100, hero trúng 90, trùm 80, kỹ năng 50, mạnh 30, hạ quái 25, thường 10; +10 gần hero, -20 ngoài màn.
- Kho đầy: bỏ cái điểm thấp và già nhất. Nhiều trúng cùng khung: một tiếng, một rung; khựng tối đa 3 con. Cùng trạng thái cùng con: kéo dài, không đẻ mới.

## 7. Đang di chuyển
Bụi/tàn của người chạy thừa 20-40% vận tốc rồi cản; vết đất thừa 0; bụi chân sau gót theo vận tốc, theo mét đi được; vệt đi theo đường thật.
