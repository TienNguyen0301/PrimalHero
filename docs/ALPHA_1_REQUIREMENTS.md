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
- Thuần hoá thú và săn đồ theo nghĩa mới **chưa có**, thuộc B4.3.
- **Mua gói trong cửa hàng là cổng giả**, bấm là nhận và không trừ tiền (`services/services.gd`). Để nguyên thì leader có Ngọc không giới hạn, trái mục 2. Cần tắt trong bản Alpha: MD-26 trong [Master Design](B43_MASTER_DESIGN_PROPOSAL.md), chờ duyệt.
- **Quảng cáo giả lập** có hai chỗ tạo tài nguyên (rương gỗ miễn phí, nhân đôi đồ dân gom). MD-38 đề xuất tắt hai chỗ này trong Alpha tới khi chốt luật phát hành, chờ duyệt.
- **Bản lưu hỏng hoặc của phiên bản mới hơn bị ghi đè khi mở game** (đọc code, chưa tái hiện). MD-37 đề xuất sửa trước Alpha, chờ duyệt.
- **Cửa hàng** bán 40 gỗ, 40 đá mỗi ngày trong game và rương gỗ không giới hạn. MD-30, MD-40 đề xuất giảm, chờ duyệt.

## 5. Kiểm trước khi gửi (đã duyệt 29/12/2026)

1. Xuất bản phát hành, liệt kê nội dung gói: không có `tests/`, bản lưu mẫu, công cụ đo.
2. Mở trên máy sạch, chưa có save: vào đúng ngày 1.
3. So `game/data` trong gói với commit được duyệt: trùng hoàn toàn, không có bản dữ liệu riêng.
4. Một người chưa biết game chơi phần đầu, không được hướng dẫn.
5. Chơi trọn 45 ngày từ save mới, ghi lại chỗ kẹt và lỗi.
