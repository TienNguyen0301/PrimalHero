# Alpha 1: mức sẵn sàng (31/12/2026)

Đối chiếu `docs/ALPHA_1_REQUIREMENTS.md`. Source `d6993f8`. Số đo và quyết định đang chờ: [báo cáo cuối B4.5](B45_BAO_CAO_CUOI.md).
**ĐẠT** = có bằng chứng chạy được hoặc đọc được từ mã (ghi rõ loại). **CHƯA ĐẠT** = biết là chưa. **CHƯA KIỂM** = cần người chơi, thiết bị, hoặc chưa đo.

**Kết luận: chưa dựng được Alpha.** Chặn chính: bốn công tắc đang tắt, cổng cân bằng chưa đạt, chưa có lượt chơi tay và số FPS máy tầm thấp.

## Mục 1: bắt buộc

| # | Yêu cầu | Trạng thái | Bằng chứng | Chờ |
|---|---|---|---|---|
| 1.1 | Từ ngày 1, save mới hoàn toàn | diễn tập ĐẠT | `kiem_goi --may-sach` trên gói release dựng từ cây sạch: máy chưa có save vào ngày 1, cấp 1, 49/0. **Lưu ý:** máy leader từng mở bản công khai cùng địa chỉ (cùng origin) sẽ nạp save cũ | Quyết định: địa chỉ/thư mục lưu nào cho Alpha |
| 1.2 | Tutorial, onboarding đầy đủ; chơi không cần developer | CHƯA KIỂM | `turtle_coach.gd` chỉ có bàn tay mẫu và mũi tên, không hiện chữ. Đã có gợi ý nâng Kho, sửa bàn chế tạo bằng thoại (`test_b45_goi_y` 98/0) | Người chơi chưa biết game (kịch bản đoạn 1, 5) |
| 1.3 | Mở khoá tự nhiên; farm, thu thập, săn đồ, nâng cấp, xây, thuần thú đúng cơ chế | CHƯA ĐẠT | `game/data/poi.json`: `trail`, `vein`, `alpha`, `chest` đều `false` | G2 + G5 đạt, rồi chủ dự án quyết bật |
| 1.4 | Đủ di cư và chiến dịch 45 ngày | CHƯA KIỂM (người) | Bot, công tắc bật trong bộ nhớ: 11/12 lượt tới ngày 55 (báo cáo B4.4 mục 8). Đợt xác nhận: chưa phương án nào đạt đủ năm cửa | Một người chơi trọn 45 ngày |
| 1.5 | Nội dung, thưởng, tài nguyên, độ khó cùng quy tắc người chơi chính thức | ĐẠT phần code, số kinh tế còn thử nghiệm | Gói phát hành: `data/*.json` trùng commit, công tắc đúng commit (`kiem_goi.py`) | Quyết định số cuối (hệ số sửa, đầu đàn lớn): báo cáo cuối mục 7 |

## Mục 2: không được

| # | Yêu cầu | Trạng thái | Bằng chứng | Chờ |
|---|---|---|---|---|
| 2.1 | Không menu playtest, debug UI, cheat | ĐẠT (đọc mã + gói) | `game/scripts` không có `is_debug_build`, cheat, playtest, đọc tham số dòng lệnh; gói phát hành không có `tests/`, `thu/` | — |
| 2.2 | Không chọn ngày/vùng, bỏ tutorial | ĐẠT (đọc mã + gói) | `?nap`, `?fps` chỉ có trong `tools/ban_thu/`, không vào gói phát hành | Bản gửi leader phải dựng bằng `tools/web.sh`, **không** bằng `ban_thu.sh` |
| 2.3 | Không mở sẵn đồ, không cấp thêm tài nguyên | diễn tập ĐẠT | `--may-sach`: ví 0, chỉ ná cấp 1, không đồ/thú/nhà. `shop.json` `sell: false`; quảng cáo tạo tài nguyên (`chest`, `double`) tắt | Ba quảng cáo cứu nguy giả lập (`lost`, `mend`, `wait`) còn bật theo quyết định MD |
| 2.4 | Không tăng tỉ lệ rơi, không giảm khó riêng | ĐẠT (đọc mã) | Không có nhánh theo người chơi; dữ liệu trùng commit | — |
| 2.5 | Debug/mô phỏng tách khỏi bản gửi | ĐẠT cho Web | preset `exclude_filter` có `tests/*`; `kiem_goi.py` cấm test/bot/bản lưu | Preset Android/iOS (nếu thêm) phải loại tương tự. Khe để script chưa `git add` lọt gói đã vá |

## Mục 3: trước khi build

| # | Yêu cầu | Trạng thái | Bằng chứng | Chờ |
|---|---|---|---|---|
| 3.1 | Xong gameplay, nội dung | CHƯA ĐẠT | Bốn hệ đang tắt (1.3) | như trên |
| 3.2 | UI/UX | CHƯA KIỂM | `test_b44_ui` xanh ở 6 cỡ (headless). Nút dưới 36 dp còn; tai thỏ iOS Safari chưa kiểm (`UiKit.safe` trả 0 trên web) | Thiết bị, người chơi |
| 3.3 | Tiếng | CHƯA ĐẠT chất lượng mong muốn, không chặn | `docs/AM_THANH_CON_THIEU.md`: không tiếng nào câm, bộ tiếng tự tổng hợp chờ thay | File V0.7 |
| 3.4 | Cân bằng sơ bộ | CHƯA ĐẠT | Cổng bot 12/12, ≤5 lần thua một đêm: 11/12 (C seed 23). Đợt xác nhận: chưa phương án nào đạt đủ năm cửa | Quyết định thông số |
| 3.5 | Chơi hết chiến dịch không lỗi nghiêm trọng, không rào cản | CHƯA KIỂM | Chỉ có bot | Người chơi |

## Mục 5: kiểm trước khi gửi

| # | Việc | Trạng thái | Bằng chứng | Chờ |
|---|---|---|---|---|
| 5.1 | Gói không có test, bản lưu mẫu, công cụ đo | diễn tập ĐẠT | dựng release từ cây sạch, `kiem_goi` 0 hỏng. Thiếu một file `.pck` nay bị từ chối | — |
| 5.2 | Máy sạch vào ngày 1 | diễn tập ĐẠT | `tools/kiem_goi.sh <web> --may-sach`, 49/0 | — |
| 5.3 | `game/data` trùng commit | diễn tập ĐẠT | như 5.1 | — |
| 5.4 | Người chưa biết game chơi phần đầu | CHƯA KIỂM | — | Người chơi |
| 5.5 | Chơi trọn 45 ngày từ save mới | CHƯA KIỂM | — | Người chơi |

## Ngoài tài liệu Alpha nhưng là cổng bật công tắc

| Việc | Trạng thái | Chờ |
|---|---|---|
| FPS ≥30 máy Android **tầm thấp** (đêm 30, 37, 39, 44, 30 phút) | CHƯA KIỂM | Chủ dự án xác nhận Redmi Note 8 và cho phép chạy `tools/do_android.sh` |
| iPhone Safari | CHƯA KIỂM | Cho phép mở cổng LAN ([checklist](B44_CHECKLIST_THIET_BI.md)) |
| Regression, quay lui, migration, 16 công tắc, node | ĐẠT: 121 phần, 7.143 kiểm, 0 hỏng; node đỉnh dưới 700 | — |

## Chờ ai

- **Người chơi:** 1.2, 1.4, 3.2, 3.5, 5.4, 5.5.
- **Thiết bị:** FPS Android tầm thấp, iPhone, web; tai thỏ; âm thanh iOS.
- **Quyết định:** bật bốn công tắc; số cân bằng; địa chỉ/thư mục lưu của bản gửi leader; nền tảng gửi (Web hay APK; hiện chỉ có preset Web).
