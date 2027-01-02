# Ngân sách hiệu năng VFX

Đích: web + Android yếu (Redmi Note 8), Compatibility. Trạng thái: **LÝ THUYẾT** (không có số chính thức, **chưa đo trên Android/web thật**). Chủ dự án đã chốt ưu tiên PC trước: máy yếu không chặn bản, nhưng vẫn ghi số.

## Trần (phần thêm so với bản 1.5)
| Mục | Trần |
|---|---|
| Lượt vẽ VFX thêm | <= 10 |
| Hạt ảnh chuỗi sống | <= 150 (vệt cũ giữ 380) |
| Diện tích trong suốt lúc đỉnh | <= 2 lần màn hình |
| Lớp chồng một điểm | <= 4 (lửa <= 3) |
| Ảnh VFX nạp cùng lúc | <= 48 MiB VRAM |
| Đèn thật của VFX | 1-2, không bóng, dựng sẵn, không bật/tắt `visible` giữa trận |
| Khung p95 khi bật hiệu ứng | tăng <= 2 ms; không khung > 100 ms lần đầu |

## Tính nhanh
- VRAM = rộng x cao x 4 byte (WebP chỉ nhỏ file), mipmap x 1,33. Ví dụ `lua_tay.webp` 1536x1024 = 6 MiB, có mipmap 8 MiB.
- Bộ ngày 1 (có mipmap): lửa 8 + bụi 8,4 + nổ 8,4 + khói 2,7 = **khoảng 27,5 MiB**. Bỏ hai tấm mô phỏng `lua_a/b` tiết kiệm khoảng 28 MiB.
- 26 tấm `assets/vfx/eteru` nếu nạp hết khoảng 133 MiB (đo kích thước, `../nghien_cuu/03` mục 4): không nạp hết.
- Một kho MultiMesh = một draw; node riêng = ít nhất một draw.

## Đo
1. Trong phòng thử: `Performance.get_monitor` (draw calls, primitives, texture mem) như dòng in của `tests/vfx_lab/lab.gd`; A/B bật tắt hiệu ứng.
2. Khung p50/p95/max 600 khung: đoạn mã ở `../nghien_cuu/06_MESH_HAT_ANH_SANG.md` mục 6.
3. Số trên xvfb (render phần mềm) chỉ dùng để **so tương đối**, không phải FPS thật.
4. Máy thật: release export, `adb logcat -s godot` hoặc `chrome://inspect`. Chỉ chủ dự án có thiết bị.

## Khi vượt trần (theo thứ tự)
Bỏ lớp phụ, khói → giảm mảnh (`FxTier.count`) → ảnh nhỏ hơn (ô 112-128 đủ cho <= 250 px) → gộp kho. Không bớt hình chính và vùng nguy hiểm.

## Số đo bộ chiến đấu 3D mịn (01/01/2027, gói web `706abb0` + sửa màn chờ, trình duyệt WebGL 2 trên PC, máy đang tải nặng)
Phòng bày `?vfxshow=1`, mục "Cú đá rơi", lặp liên tục 10 giây, 5 quái bia:
| Bản | Khung p50 | p95 | Lâu nhất |
|---|---|---|---|
| lai ba tầng | 33,3 ms | 50,1 ms | 83,4 ms |
| chỉ hạt mịn | 33,3 ms | 50,0 ms | 83,3 ms |
| cartoon cũ | 33,3 ms | 50,0 ms | 83,4 ms |
Chỉ kết luận được là **không chậm hơn bản cũ**; số tuyệt đối bị máy bận kéo xuống. Lượt vẽ cả khung trong trận thật (12 quái): lai 80, cartoon 76, hạt mịn 74, tức thêm 4 so với cartoon.
**Android thật (Redmi Note 8): chưa đo.**

Bốn vũ khí và nguyên tố, 02/01/2027 (PC, `phong_vfx` `do=1`, lượt vẽ cao nhất cả khung, 2-7 quái): nổ 55, băng 51, độc 51, đóng băng 45, Vòng xoáy 66, Ba hơi độc 76, Loạt tên 83, Mưa tên 120 (phần lớn là model tên cắm trên đất). Redmi Note 8: chưa đo, không có máy cắm.
