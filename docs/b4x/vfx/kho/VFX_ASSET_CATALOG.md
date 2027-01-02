# Danh mục asset VFX

Gốc: `V = ~/lam_viec/ph_b4x/vfx`. Kiểm ngày 01/01/2027; cây đang được sửa, **kiểm lại bằng `ls` trước khi dùng**. "Tự tạo" = sinh bằng script trong `V/tools/vfx`, không lấy của ai. Không asset nào ĐÃ DUYỆT.

## Trong `game/assets/vfx/b4x/`
| File | Cỡ, lưới | Sinh bởi | Dùng ở | Trạng thái |
|---|---|---|---|---|
| `lua_a.webp`, `lua_b.webp` | 2048x1280, 8x5, 40 khung | `lua_mong.py` → `chieu_lua.py` → `to_mau.py` | `fx_bonfire.gd` | ĐÃ CHẠY trong phòng thử |
| `lua_tay.webp` | 1536x1024, 6x4, 24 khung | `ve_tay_lua.py` | `fx_bonfire.gd` | ĐÃ CHẠY trong phòng thử |
| `bui_tay.webp` | 2048x768, 8x3, 24 khung | `ve_khoi_cau.py bui 2` | `fx_sheet.gd` loại `bui` | ĐÃ CHẠY trong phòng thử |
| `no_tay.webp` | 2048x768, 8x3, 24 khung | `ve_khoi_cau.py no 2` | loại `no` | ĐÃ CHẠY trong phòng thử |
| `khoi_tay.webp` | 1024x512, 8x4, 32 khung | `ve_khoi_cau.py khoi 2` | loại `khoi` | ĐÃ CHẠY trong phòng thử |
| `min_nhieu.png` | 256x256, lặp kín, 4 kênh nhiễu | `anh_min.py` | mọi shader `min_*` | ĐÃ CHẠY trong trận |
| `min_khoi.png` | 512x512, lưới 2x2 | `anh_min.py` | `min_khoi` (bụi mềm) | ĐÃ CHẠY trong trận |
| `min_nut.png` | 512x512 | `anh_min.py` | `min_nut` (nứt nóng) | ĐÃ CHẠY trong trận |
| `min_ke.png` | kẽ nứt đất, có phân cấp | | `min_dau` (dấu chỗ đứng), vùng báo đòn | ĐÃ CHẠY trên PC và web |
| `khoi.webp` | 1024x512 | đường mô phỏng | không còn nơi dùng | **cần bỏ, chờ chủ dự án đồng ý** |
| `nhieu.png` | 128x128, lặp, 3 kênh | `khoi_lua.py hat` | `FxFire.noise()`, nhiều shader | ĐÃ CHẠY |
| `bep_cui.glb`, `bep_cui_mau.webp`, `bep_cui_than.webp` | 1024 | `mo_bep.py` | `fx_bonfire.gd` | ĐÃ CHẠY trong phòng thử |
| `bui.webp` | 560x560, 5x5 | `khoi_lua.py bui` | `fx_fire.gd` (khói) | **placeholder, cần bỏ** |
| `no.webp` | 640x640, 5x5 | `khoi_lua.py no` | không mã nào nạp | **placeholder, cần bỏ** |

Trong game chỉ nạp bản được chọn (`lua_tay`); `lua_a`, `lua_b` chỉ nạp khi xem so sánh.

## Shader `game/assets/shaders/`
`hat_chuoi` (hạt ảnh chuỗi), `va` (vết toé, vệt khí), `lua_chuoi` (lửa ảnh chuỗi), `bep_cui` (củi, than), `tan_lua` (tàn) — ĐANG THỬ, đã sửa theo đường màu đo được trừ chỗ chưa kiểm.
Bộ chiến đấu (ĐANG THỬ, gọi qua `FxFine`): `min_hat` tia/hạt/tàn, `min_dai` dải, `min_khoi` bụi, `min_song` sóng, `min_loe` loé/quầng/nền tối, `min_nut` nứt, `min_vanh` vương miện, `min_duoi` đuôi lao, `min_vung` vùng báo.
Thêm 02/01/2027 (ĐÃ CHẠY trên PC): `min_bang` gai băng 3D (kho `bang` 96, gọi `FxFine.ice`), `min_khi` vùng khí, hơi, đất nóng (`Cloud`).
Thay mọi vòng kẻ (ĐÃ CHẠY trên PC và web, chờ chủ dự án xem): `min_dau` ánh sáng thấm từ kẽ đất, `min_dom` đốm bốc lên; gọi qua `FxMark.make(TOI|GIU|TAM)`, nạp trước ở `warm.gd`.
**Cần bỏ:** `lua.gdshader`, `khoi.gdshader` (còn `fx_fire.gd` dùng; thay nơi dùng trước rồi mới xoá, và liệt kê cho chủ dự án trước khi xoá).

## Khác
- `game/tests/vfx_lab/`: `anh_hat_lua.png`, `anh_hat_khoi.png`, `anh_hat_nhieu.png` (`anh_hat.py`), `lua_tay.webp`; chỉ cho thí nghiệm.
- `game/assets/vfx/eteru/`: ảnh chuỗi kết xuất từ Eteru-ThreeJS-VFX, **Apache 2.0, không phải tự tạo**; ghi công ở `game/assets/licenses/eteru/`; đóng gói bằng `pack_flip.py`, `bake.mjs`.
- Lưới đá thủ tục: `game/scripts/b4x/fx_rock.gd`.

## Bản quyền
Chỉ dùng: tự tạo; CC0 hoặc giấy phép cho phép (ghi nguồn, giấy phép, file license) **sau khi chủ dự án đồng ý tải**; ảnh chủ dự án đưa. Không chép từ game, video, ảnh tham khảo.

## Mẫu yêu cầu asset
```
Tên file / đường dẫn đích:
Dùng cho (phiếu, lớp nào):
Loại: atlas | ảnh nhiễu lặp | mesh | tiếng
Lưới, số khung, ô px, tổng cỡ (ưu tiên luỹ thừa 2, gutter 4 px), VRAM:
Lặp: có/không (khung cuối nối khung đầu)
Gốc neo trong ô:            Hướng sáng:            Góc máy: cúi 57 độ
Nội dung kênh: RGBA màu | R nắng G nhiệt B trời | R nhiệt G ngưỡng xói A phủ
Alpha: thẳng, màu loang ra vùng trong suốt
Bảng màu (hex):            Mép: cứng/mềm %
Nhịp: khung nào đỉnh, tan thế nào
Nghiệm: phép thử Checklist nào
```
## Mẫu prompt (khi nhờ vẽ concept; kết quả là tham chiếu, phải dựng lại)
Chiến đấu: chỉ xin một ảnh concept khung đỉnh hoặc ảnh nhiễu lặp; **không** xin sprite sheet. Sprite sheet chỉ cho môi trường.
```
Stylized prehistoric survival game VFX, top-down-ish 3/4 view (camera pitched 57 deg).
Effect: <what physically happens>. Material: <stone/wood/dirt/...>. Style for COMBAT: high-fidelity stylized 3D, smooth gradients, soft alpha, one bright core with a dark backing, flowing energy ribbons, fine sparks only as detail, no flat solid shapes, no thick rings. Style for ENVIRONMENT (campfire): hand-painted, 3-4 flat value steps, clean torn edges. No outlines, no sparkle stars.
Deliver a <cols>x<rows> sprite sheet, <n> frames in reading order, transparent background, same anchor point in every frame at <position>, palette <hex list>.
Timing: frame <i> is the peak; last frames break apart into pieces, not fade.
```
