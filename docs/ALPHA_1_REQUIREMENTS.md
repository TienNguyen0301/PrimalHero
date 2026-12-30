# ALPHA 1: yêu cầu bản gửi leader

Chủ dự án chốt ngày 29/12/2026. **Trạng thái: chỉ ghi nhận, chưa build.** Build Alpha chỉ làm sau B4.5 và khi chủ dự án cho phép.

**Nguyên tắc:** Alpha có thể chưa cân bằng hoàn hảo, nhưng trải nghiệm và tiến trình phải giống sản phẩm phát hành. Không phải demo, sandbox hay bản thử tính năng. Leader chơi như một người chơi bình thường.

## 1. Bắt buộc

- Bắt đầu từ ngày 1, save mới hoàn toàn.
- Tutorial và onboarding đầy đủ; chơi được mà không cần developer hướng dẫn.
- Mở khoá tự nhiên. Farm, thu thập, săn đồ, nâng cấp, xây dựng, thuần hoá thú đúng cơ chế game.
- Đủ hành trình di cư và chiến dịch 45 ngày.
- Nội dung, phần thưởng, tài nguyên, độ khó dùng **cùng quy tắc** dự kiến cho người chơi chính thức.

## 2. Không được

- Developer Playtest Menu, debug UI, cheat.
- Chọn ngày, chọn vùng trước; bỏ qua tutorial hoặc tiến trình bằng đặc quyền debug.
- Mở sẵn hoặc preset vũ khí, trang bị, thú cưỡi; cấp thêm tài nguyên.
- Tăng tỉ lệ rơi hoặc giảm độ khó riêng cho leader.

Công cụ debug và mô phỏng giữ lại cho nội bộ, **tách hẳn** khỏi bản gửi leader.

## 3. Trước khi build Alpha

- Xong gameplay chính, nội dung, UI/UX, tutorial, tiến trình, cân bằng sơ bộ.
- Chơi hết chiến dịch theo tiến trình tự nhiên, không lỗi nghiêm trọng, không rào cản bất hợp lý.
- Chưa cần cân bằng chuyên sâu bằng hàng nghìn lượt mô phỏng.

## 4. Hiện trạng liên quan (xem nhanh source 29/12/2026, chưa kiểm trên bản build)

- `game/scripts` không có menu debug, cheat, tham số dòng lệnh hay nhánh `is_debug_build` (tìm theo từ khoá).
- Bot, bộ đo, test nằm trong `game/tests/`; preset Web đã loại `tests/*` khỏi bản xuất. Preset nền tảng khác khi thêm phải loại tương tự.
- Thuần hoá thú (`trail`) và săn đồ theo lối (`vein`, `alpha`, `chest`) **đã có trong code từ B4.3.2, đang tắt** trong `game/data/poi.json`. Chưa bật thì Alpha chưa đạt mục 1. Chỉ bật chính thức khi đủ ba điều: kiểm tay đạt, FPS máy thật đạt, chủ dự án quyết định ([kế hoạch B4.4](B44_PLAN.md) gói G7).
- Mua gói giả: **đã tắt** ở B4.3.2.1 (`shop.json` `sell`), cả cổng mua lẫn hàm nhận gói (MD-26).
- Quảng cáo tạo tài nguyên (rương gỗ miễn phí, nhân đôi đồ dân gom): **đã tắt** ở B4.3.2.1. Giữ ba chỗ cứu nguy giả lập, một lần mỗi ngày trong game. Khi triển khai thật, hai chỗ kia tính theo ngày UTC (MD-38, duyệt 30/12/2026).
- Bản lưu hỏng hoặc của phiên bản mới hơn: **đã sửa** ở B4.3.2.0, không còn bị ghi đè (MD-37).
- Cửa hàng: 1 rương gỗ mua, 10 gỗ, 10 đá mỗi ngày trong game từ B4.3.2.1, là **thông số thử nghiệm Alpha** (MD-30, MD-40, duyệt 30/12/2026).
- **Cổng cân bằng chưa đạt:** bot bốn kiểu × ba seed phải 12/12 tới ngày 55 và không quá 5 lần thua tại một đêm; đo lại trên source B4.4 cuối (30/12/2026) vẫn 11/12, C seed 23 thua 6 lần liền ở trùm ngày 25 ([báo cáo](B44_B45_BAO_CAO.md) mục 8). Đây là cổng của [B4.5](B45_PLAN.md). Đợt xác nhận 31/12/2026: vẫn chưa đạt, xem [báo cáo cuối B4.5](B45_BAO_CAO_CUOI.md) và [mức sẵn sàng](ALPHA_READINESS.md).
- Bản thử nội bộ của B4.4 (bật bốn công tắc) **không phải** bản Alpha, không gửi leader.

## 5. Kiểm trước khi gửi (đã duyệt 29/12/2026)

1. Xuất bản phát hành, liệt kê nội dung gói: không có `tests/`, bản lưu mẫu, công cụ đo.
2. Mở trên máy sạch, chưa có save: vào đúng ngày 1.
3. So `game/data` trong gói với commit được duyệt: trùng hoàn toàn, không có bản dữ liệu riêng.
4. Một người chưa biết game chơi phần đầu, không được hướng dẫn.
5. Chơi trọn 45 ngày từ save mới, ghi lại chỗ kẹt và lỗi.
