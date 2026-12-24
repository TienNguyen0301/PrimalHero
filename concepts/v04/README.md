# Làng Trên Lưng Rùa — Art V0.4
Bộ art mới theo yêu cầu V0.4, không thay đổi file cũ ngoài thư mục này. Chuẩn phong cách là hàng A trong ảnh chủ dự án cung cấp: đá xám vát cạnh, da/gỗ nâu, xương kem, vải teal #1F7F78, ngọc hình thoi, xoáy vuông và rêu. Icon vẽ riêng, không có nền/khung/chữ. Hàng C là chuẩn bố cục UI cần giữ.

## Đợt 1 — icon
- PNG RGBA 512×512, một món một file trong `icons/`; vùng hiển thị tối đa xấp xỉ 440×440, có padding trong suốt.
- `sheets/weapons.png`: tờ tổng nhóm 10 vũ khí, thứ tự trái sang phải, từ trên xuống theo MANIFEST.csv; `sheets/weapons_qa.jpg`: so sánh trên nền #1D2B24 với hàng A.
- Manifest: 56 món; trạng thái `da_tao_kiem_tra` đã có file và kiểm tra hình ảnh, `cho_tao` chưa có file.
- 5 đá nguyên khối, 5 bom/bình có nắp hoặc ngòi; đá cuội không ngọc để phân cấp Thường. Icon là art 2D, không phải GLB/model 3D.

## Kế hoạch giao
1. Hoàn tất 56 icon (weapons, gear, skills, turtle, shop).
2. Bộ kit riêng từng mảnh, bố cục 4 màn hình.
3. Turnaround nhiều góc bám icon đã chốt (concept tham chiếu, không phải render orthographic từ cùng một mesh).
