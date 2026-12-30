# Âm thanh còn thiếu (B4.4, gói G6)

Lead, 30/12/2026. Đọc source và thư mục `game/assets/audio`, chưa nghe lại. **Không chặn gói MUST nào**: thiếu file thì game vẫn dùng tiếng hiện có. Yêu cầu chất lượng và định dạng: [V0.7](YEU_CAU_AM_THANH_V07.md).

## 1. Hiện trạng (FACT)

- Mọi tên tiếng gọi thẳng trong `game/scripts` đều có file; mọi bản phụ khai trong `audio.gd` đều có. **Không có tiếng nào gọi mà câm.**
- Toàn bộ là tiếng tự tổng hợp bằng mã. Chủ dự án đã chê bộ này nghe khô; đợt làm tiếng thật bằng ChatGPT (V0.7) chưa nhận file.
- Có 3 bản nhạc: `bgm_trai` (trên lưng cự thú), `bgm_rung` (dưới rừng, **mọi vùng dùng chung**), `bgm_boss` (**mọi đêm**, kể cả đêm thường).
- Có 2 tiếng nền được dùng: `amb_rung`, `amb_dem`. Cả 5 vùng nghe giống nhau.
- File không nơi nào gọi: `gai_moc`, `khien_xuong`, `nhat_da`, `nhat_vat_pham`, `amb_gio`. Chỉ ghi lại, chưa xoá.

## 2. Thay chất tiếng (đã yêu cầu ở V0.7, còn chờ file)

| Ưu tiên | File |
|---|---|
| 1 | `chat_go` ×4, `do_go` ×2, `dap_da` ×4, `nhat_go` ×2, `nhat_vo_so` ×2, `bua` ×4, `xay_xong`, `ban_cung` ×3, `da_trung_nguoi` ×4, `bgm_rung` |
| 2 | phần còn lại của bộ tiếng, `bgm_trai`, `bgm_boss`, `amb_rung`, `amb_dem` |

## 3. Âm thanh theo vùng (TỰ THÊM tên file, chờ duyệt)

| Vùng | Ngày | Nhạc đi săn | Tiếng nền ngày |
|---|---|---|---|
| Rừng Sỏi | 1–5 | `bgm_rung` (có sẵn) | `amb_rung` (có sẵn) |
| Hang Pha Lê | 6–13 | `bgm_hang` | `amb_hang`: giọt nước, vọng, pha lê ngân |
| Đồng Tro | 14–25 | `bgm_tro` | `amb_tro`: gió khô, tro bay |
| Tim Núi Lửa | 26–40 | `bgm_lua` | `amb_lua`: dung nham sôi, đá lở xa |
| Đất Xanh | 41 trở đi | `bgm_xanh` | `amb_xanh`: chim, suối, lá |

Thêm một bản `bgm_dem` cho đêm thường, để `bgm_boss` chỉ vang ở đêm trùm. Tổng: **5 bản nhạc, 4 tiếng nền**.

Dung lượng: nhạc hiện 0,7–1,2 MB mỗi bản. Thêm đủ bộ khoảng 5–6 MB (**ESTIMATE**), nên để ở gói tải sau của bản web.

## 4. Tiếng cho hệ thống mới (đang mượn tiếng khác)

| Việc | Đang dùng | Nên có |
|---|---|---|
| Chọn đường | tiếng bấm nút | `chon_duong`: gõ phiến đá, gió mở lối |
| Lần dấu thú | `do_tui` | `dau_chan` ×2: cỏ sột soạt, khám phá |
| Mở lồng thú | `bom_no` | `mo_long`: dây đứt, gỗ bật |
| Thuần được thú | nhạc mở khoá chung | `thu_theo`: thú kêu mừng, chuông nhỏ |

## 5. Khi có file

Đặt đúng tên vào `game/assets/audio/{sfx,music,amb}`, ghi nguồn và quyền dùng vào `CREDITS.md`, nối ở `services/audio.gd` và một dòng ở `turtle_world.gd`. Kiểm: mỗi vùng phát đúng bản, kích thước gói web trước và sau.
