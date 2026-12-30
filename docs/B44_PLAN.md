# B4.4 — Kế hoạch: hoàn thiện trải nghiệm sản phẩm

Agent E (Planning), 30/12/2026. **Được duyệt triển khai ngày 30/12/2026** trên baseline `1c2bdc0`. Kế hoạch đọc trên cây `a01ac32`; số dòng dẫn chứng theo cây đó. Nhãn: **FACT** đã mở source hoặc số liệu · **ESTIMATE** ước tính · **HYPOTHESIS** chưa kiểm · **TỰ THÊM** đề xuất không có trong tài liệu gốc. Đường dẫn source tính từ `game/`.

Roadmap đã chốt: B4.3 → **B4.4** → B4.5 → ALPHA 1 → góp ý → B4.6 → B5 → B6 (`docs/B43_ITEMIZATION_DESIGN_PLAN.md` mục 1).

**Điều kiện vào:** batch ổn định B4.3.2 (F-4323A-05, F-4323A-06, F-4324-01) được reviewer nghiệm thu. **Đã đạt ngày 30/12/2026** (source được chấp thuận; tiêu chí bot 12/12 chuyển sang cổng B4.5).

## 0. Trạng thái (30/12/2026)

Chi tiết: [báo cáo B4.4 + B4.5](B44_B45_BAO_CAO.md).

| Gói | Trạng thái |
|---|---|
| G1 | **Xong**, gồm cả `Lambda … freed` và phục hồi `.tmp` |
| G2 | Kịch bản và bản thử nội bộ xong ([kịch bản](B44_KICH_BAN_CHOI_TAY.md)). **Chờ người chơi** |
| G3 | Chờ kết quả G2 |
| G4 | Phần máy quét được: **xong** ở 6 cỡ màn. Cỡ nút, màu nút, tai thỏ iOS: chờ người chơi và thiết bị |
| G5 | Script đo xong, đã thử trên máy bàn (44–67 FPS). **CHƯA KIỂM** trên máy thật (D3 chưa chọn máy) |
| G6 | Chờ file âm thanh ([danh sách](AM_THANH_CON_THIEU.md)), không chặn việc khác |
| G7 | **Chưa làm**, chờ G2, G5 và chủ dự án |
| G8 | Công cụ kiểm gói xong, chạy đạt với công tắc tắt. Làm lại sau G7 |
| G9 | Lần 1 xong (công tắc tắt). Lần 2 sau G7 |

Bảng dưới là hiện trạng lúc lập kế hoạch, trước khi sửa.

## 1. Hiện trạng liên quan (FACT)

| Việc | Hiện trạng | Dẫn chứng |
|---|---|---|
| Bốn công tắc | đều `false`. Tắt thì người chơi **không có** dấu chân, mạch, rương lối, đầu đàn; 21 thú tự về theo chuồng | `data/poi.json:3`, `scripts/turtle/tribe.gd:435-438,454` |
| Màn bản lưu hỏng | đã có: khoá ghi, "Thử lại", "Phục hồi", hỏi lần hai | `scripts/turtle/turtle_boot.gd:9,16-31` |
| Gói mua | tắt | `data/shop.json` `sell: false`, `scripts/services/services.gd:20-21` |
| Quảng cáo `lost`, `mend`, `wait` | còn bật, là **khung giả 3 giây** | `data/shop.json` `ads`, `services.gd:9-16` |
| Nhạc ban ngày | một bản `bgm_rung` cho mọi vùng | `turtle_world.gd:556`, `services/audio.gd:7` |
| Nguồn âm thanh | toàn bộ tự tổng hợp bằng numpy | `assets/audio/CREDITS.md` |
| Preset xuất | chỉ có `Web`, đã loại `tests/*` | `export_presets.cfg:1-4` |
| Đo FPS | `tests/perf_rua.gd` chỉ dựng ngày 5, 4, 2; chưa có số máy thật | `tests/perf_rua.gd:5-6`; report 1.5, 15.11 |
| Lỗi `_hammer` | còn; `var s: Site = ham.site` cầm nhà đã xoá (nguyên nhân theo report 13.7) | `turtle_world.gd:978-990` |
| Icon `gold` | còn: `toast.emit(..., "gold")` trong khi `icons2/` không có `gold.png` | `progression/progress.gd:153,346,736`; `services/data_db.gd:27,75`; `ui/hud.gd:40` |
| `Lambda capture … freed` | còn, chưa biết nguồn | report 15.7 |

## 2. Phạm vi

### MUST (có nguồn)

| Mã | Việc | Nguồn |
|---|---|---|
| M1 | Chơi tay 8 việc và chốt bật công tắc | `B432_TEST_PLAN.md` mục 2, 4; Alpha mục 1 ("thuần hoá đúng cơ chế") |
| M2 | Dạy chơi lần đầu: người chưa biết game qua vùng 1, không cần giúp | Alpha mục 1, 5.4; Master mục 9 (.6), 11.7 |
| M3 | Giao diện: không tràn chữ, nút vừa ngón ở 360×640 và máy tai thỏ | Alpha mục 3 (UI/UX); Test plan mục 3 |
| M4 | Hiệu năng máy thật: ≥30 FPS ở đêm 30, 37, 39, 44 máy tầm thấp | Master 11.6, MD-23 (**chưa có máy**) |
| M5 | Bản dựng: diễn tập 3 kiểm tự động được của Alpha mục 5 (nội dung gói, máy sạch vào ngày 1, `data` trùng commit) | Alpha mục 2, 5.1-5.3 |
| M6 | Sửa `_hammer` | report 15.11; Alpha mục 3 ("không lỗi nghiêm trọng"). Xếp MUST là **TỰ THÊM** |
| M7 | Chơi tay màn bản lưu hỏng (hai nút, không bấm nhầm) | Test plan mục 2 việc 6, MD-37 |

### SHOULD

| Mã | Việc | Nguồn |
|---|---|---|
| S1 | Âm thanh theo vùng (nhạc hoặc tiếng nền ban ngày); có file rồi mới làm | Master P8 "nên có, B4.4"; `YEU_CAU_AM_THANH_V07.md` |
| S2 | Sửa icon `gold` (3 dòng, dùng `Data.RES_ICON.gold`) | report 15.11 |
| S3 | Tìm nguồn `Lambda capture … freed`; không tìm ra thì ghi lại, không chặn | report 15.7 |
| S4 | Sổ bộ lạc một trang (thú x/21, vũ khí x/6, công trình, cự thú) | Master P4; report 15.10 (hoãn) |
| S5 | Cảnh quanh lưng theo ngày; khung đường thứ 5 | Master mục 13 (cắt đầu tiên); report mục 10 ghi còn lại. Phải xác minh source trước khi giao |
| S6 | Giữ mức node dưới 700 khi thêm cảnh, âm thanh | Master P8 |

### Không làm trong B4.4

Cân bằng số, đêm có tên, Endgame vòng xoáy (B4.5). Biến thể trang bị, đêm thử thách, chuyến du hành (B4.6). Hiệu ứng bộ, độ hiếm, thanh toán thật, gói +9 cấp (MD-20), sửa rương Ngọc mở lại (trước khi bán thật). Mẻ cuối chuông (MD-33 đã quyết không làm trong B4.3.2; muốn làm lại phải duyệt). Không đổi `schema_version`, combat, `weapons.json`, `gear.json`.

## 3. Gói việc

Luồng **L1** (Lead) giữ file trung tâm suốt đợt: `scripts/save/save_store.gd`, `scripts/turtle/turtle_world.gd`, `scripts/progression/progress.gd`, `scripts/turtle/tribe.gd`, `tests/test_rua.gd`. Luồng **L2** (UI/Audio) không đụng các file này.

| Mã | Mục tiêu | File sở hữu | Luồng | Phụ thuộc | Giờ (ESTIMATE) | Rủi ro |
|---|---|---|---|---|---|---|
| G1 | Lỗi cũ: M6, S2, S3 | `turtle_world.gd`, `progress.gd`; mới `tests/test_b44_loi.*` | L1 | điều kiện vào | 2–4 | Lambda khó tái hiện không màn hình |
| G2 | Kịch bản và biên bản chơi tay (M1, M7); bản thử bật công tắc trong **cây riêng**, bản lưu riêng, chỉ chạy tại máy | không sửa source chính | người chơi + agent chỉ đọc | G1; đã được phép dựng (D2) | 1 (chuẩn bị) + giờ người chơi | không ai chơi thử thì M1, M2 đứng |
| G3 | Sửa sau chơi tay: dạy chơi (M2) | `turtle_coach.gd`, `turtle_guide.gd`, `turtle_hud.gd`, mục `talk` của `data/turtle.json` | L2 | G2 | 2–6 (chưa biết lỗi) | đụng `test_b43_day`, `test_b43_thoai` |
| G4 | Tràn chữ, cỡ nút (M3); S4 | `scripts/ui/screen.gd`, `journey_screen.gd`, các `*_screen.gd`; mới `tests/test_b44_ui.*` | L2 | G2 | 2–4 | thẻ tên dài (MD-06) |
| G5 | Đo FPS (M4) | `tests/perf_rua.gd` (thêm đêm 30, 37, 39, 44), tài liệu | L2 | MD-23: có máy | 1–2 + đo tay | số llvmpipe không thay được máy thật |
| G6 | Âm thanh theo vùng (S1) | `services/audio.gd`, `assets/audio/*`, `tools/am_thanh/*`; 1 dòng ở `turtle_world.gd:556` do L1 | L2 + L1 | có file tiếng | 1–3 | gói web phình |
| G7 | Bật công tắc chính thức (M1) | `data/poi.json` `on`; rà test đang giả định `false` | L1 | **đủ cả ba:** G2 kiểm tay đạt, G5 FPS đạt trên máy thật, chủ dự án quyết định | 2–4 | đổi mặc định làm test cũ đỏ: chỉ đổi kỳ vọng có ghi lý do |
| G8 | Diễn tập bản dựng (M5) | `export_presets.cfg`, `tools/web.sh`; mới `tools/kiem_goi.sh` (**TỰ THÊM**) | L2 | G7; chủ dự án cho dựng web | 1–2 | chỉ dựng local, không công khai |
| G9 | Tích hợp: regression, quay lui `.1`/`.3`, một lượt reviewer | tài liệu, `tests/` | L1 | tất cả | 3–5 | |

Tổng **ESTIMATE, tin thấp: 15–30 giờ** làm và test, không gồm giờ người chơi thử và chờ duyệt.

## 4. Phụ thuộc và song song

```
[B4.3.2 nghiệm thu] -> G1, G4 (phần máy quét được) -> G9 lần 1 (tích hợp, công tắc vẫn tắt)
                   \-> bản thử nội bộ -> G2 (chơi tay)  -> G3, G4 (phần cần người) --\
                                     \-> G5 (FPS máy thật) ------------------------> chủ dự án quyết -> G7 -> G8 -> G9 lần 2
                       G6 (khi có file tiếng): chạy riêng, không chặn MUST nào
```

- Nhóm song song A: G1 (L1) cùng G5 phần script (L2).
- Nhóm song song B: G3, G4 (L2) cùng G6/G7 chuẩn bị (L1). Tối đa **hai** luồng sửa source.
- G7 không chạy song song với sửa dạy chơi nếu cả hai đổi kỳ vọng cùng một test.

## 5. Tiêu chí nghiệm thu

| Gói | Đạt khi |
|---|---|
| G1 | đang gõ búa vào đêm trùm, sang cự thú mới: 0 `SCRIPT ERROR`; mọi icon gọi từ `toast` đều nạp được |
| G2 | 8 việc trong Test plan mục 2 có kết quả đạt/không đạt, ghi người chơi, ngày, máy |
| G3 | 1 người chưa biết game qua ngày 13, không ai chỉ, nói được vì sao chọn lối |
| G4 | 0 chỗ tràn ở 360×640 và 540×960 cho mọi màn, cả bản bật và tắt công tắc |
| G5 | ≥30 FPS ở bốn đêm trên máy đã chỉ định, 30 phút liền không tụt dần (Test plan mục 3); không có máy thì ghi **CHƯA KIỂM** |
| G6 | mỗi vùng phát đúng bản; bản tăng kích thước gói được ghi lại; CREDITS ghi nguồn |
| G7 | bật `vein`, `alpha`, `chest` **cùng lúc**, `trail` riêng; 16 tổ hợp 0 `SCRIPT ERROR`; bản lưu `.0`, `.3` không mất thú |
| G8 | gói không có `tests/`, bản lưu mẫu, công cụ đo; save trống vào ngày 1; `data` trùng commit |
| G9 | regression đầy đủ 0 hỏng, 0 `SCRIPT ERROR`; 700 node không vượt |

## 6. Test bắt buộc

- **Có sẵn:** toàn bộ `tools/ph_test.sh` (`rules`, `b1`, `b2`, `b4`, `b41`, `b42`, `b32`, `world`, `rua`, mọi `b43_*`), trong đó trọng tâm `b43_khoa`, `b43_day`, `b43_thoai`, `b43_poi4`, `b43_reward`, `b43_rot`, `b43_nut`, `b43_quay_lui`, `b43_gateb_lui`.
- **Mới, đỏ trước:** `test_b44_loi` (`_hammer`; icon trong `toast`); `test_b44_ui` (quét tràn chữ 360×640); `test_b44_tat` (mặc định bật: bản lưu cũ chuyển đúng) — tên là **TỰ THÊM**.
- G5, G2, G3 là kiểm tay, không được báo "đạt" bằng bot.

## 7. Quay lui và bản lưu

- Không đổi cấu trúc lưu, `VERSION` 3. Mỗi gói một commit.
- G7 quay lui bằng cách trả `on` về `false`. **Giới hạn:** thú đã bắt ở chuồng thấp có thể bị ẩn ở code cũ (Master P5.5); dấu đã nhận thưởng thì giữ được khi quay về `.1`, `.3` (F-4324-01, đã nghiệm thu).
- Trước khi người chơi thật dùng bản bật công tắc: giữ bản chép `save_rua.pre_b43.json`; chơi thử dùng thư mục lưu riêng, không dùng bản lưu đang chơi.

## 8. Quyết định cần chủ dự án duyệt

**Đã chốt ngày 30/12/2026:** D1 (a), chỉ bật chính thức sau G2, G5 và quyết định của chủ dự án · D2 có, chỉ chạy tại máy, bản lưu riêng · D5 giữ ba chỗ cứu nguy giả lập, một lần mỗi ngày game · D6 theo code hiện có, hai chỗ tạo tài nguyên tắt, sau này tính UTC · D8 giữ (MD-18) · D9 chưa làm (SHOULD đã hoãn). **Còn mở:** D3 máy đo FPS, D4 nền tảng Alpha, D7 file âm thanh theo vùng ([danh sách thiếu](AM_THANH_CON_THIEU.md)).

| # | Câu hỏi | Lựa chọn | Khuyến nghị | Nếu chưa quyết |
|---|---|---|---|---|
| D1 | Bật công tắc khi nào, ai quyết | (a) chủ dự án, sau G2+G5; (b) bật ngay đầu B4.4; (c) để tắt tới sau Alpha | **(a)**, đúng cổng Test plan mục 4 | chơi tay chỉ làm trên bản thử; Alpha thiếu thuần hoá nên trái Alpha mục 1 |
| D2 | Cho dựng bản thử bật công tắc (web 8791, không công khai)? | có / không | có | G2 chỉ chơi được trên máy dựng |
| D3 | MD-23: máy đo FPS nào | máy cụ thể Android thấp, vừa, iOS / chỉ web máy bàn | chỉ định 1 máy Android tầm thấp | M4 không kiểm được |
| D4 | Alpha phát hành nền tảng nào | chỉ Web / thêm Android | chỉ Web (đã có preset) | G8 chỉ kiểm Web |
| D5 | Ba quảng cáo giả `lost`, `mend`, `wait` trong Alpha | giữ / tắt / đổi thành nút không chờ | cần chủ dự án; MD-26, MD-38 đã duyệt. Tôi nghiêng **giữ** (chỉ hoàn lại) và nói rõ với leader | leader thấy "quảng cáo" giả |
| D6 | MD-38: "mỗi ngày" là ngày game hay ngày thật | game / thật UTC | xác nhận theo code hiện có: `chest`, `double` tắt, khi phát hành tính UTC | Alpha mục 4 treo |
| D7 | Âm thanh theo vùng ai làm file | ChatGPT (V0.7) / tự tổng hợp / bỏ | ChatGPT, bỏ nếu trễ | S1 rơi |
| D8 | "!" và câu dạy hệ thống chung hiện cả khi tắt công tắc | giữ / ẩn | giữ (MD-18; batch này yêu cầu giữ) | không chặn |
| D9 | S4 Sổ bộ lạc làm trong B4.4? | có / B4.6 | có nếu còn giờ, vì sau ngày 45 thiếu mục tiêu đếm được | Endgame mỏng trong Alpha |

