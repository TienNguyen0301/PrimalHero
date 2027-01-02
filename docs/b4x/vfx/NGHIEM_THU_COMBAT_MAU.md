# Bộ mẫu VFX chiến đấu 3D mịn: ĐÃ CHỐT bản lai ba tầng

01/01/2027 · nhánh `b4x/vfx_chung` @ `4a4be14` (cây `~/lam_viec/ph_b4x/vfx`). Chưa push, chưa merge. **Chủ dự án chốt bản lai ba tầng ngày 01/01/2027.**

## Xem
| Gì | Ở đâu |
|---|---|
| Showcase, 31 mẫu, 7 mẫu chiến đấu đứng đầu | `http://127.0.0.1:8786/?vfxshow=1` |
| Combat Sandbox | `http://127.0.0.1:8786/?vfxsan=1` |
| Video ba bản cùng một cú, 60 fps, tốc độ thật, hero đang chạy | [da_roi_ba_ban_60.mp4](hinh/da_roi_ba_ban_60.mp4) |
| Khung chính ba bản · ngày và đêm | [da_roi_ba_ban.jpg](hinh/da_roi_ba_ban.jpg) · [da_roi_ngay_dem.jpg](hinh/da_roi_ngay_dem.jpg) |
| Chuẩn làm VFX chiến đấu | [VFX_COMBAT_3D_MIN.md](kho/VFX_COMBAT_3D_MIN.md) |

## Đã kiểm
| Kiểm | Kết quả |
|---|---|
| Mốc trừ máu ba bản, 60 fps | giống hệt nhau (khung 111, 123, 125, 126, 233...) |
| `test_b4x_vfx`, `vfx_show/test` trên `4a4be14` | 57/57, 15/15 |
| Gói web 8786 | 53/53 |
| Hồi quy đầy đủ hệ thống cũ | 127/127 phần đạt trên nhánh `b4x/ba_ngay` (đã gộp `4a4be14`), chạy trong lúc chuyển từ `db684cb` sang `bf477b2`; phần đổi thêm chỉ chạy ở chế độ B4X |
| Lượt vẽ cả khung (bản lai) | 81; cartoon 76 |
| Web máy bàn, gói cuối, máy đang chạy hồi quy | bản lai p50 33 ms, p95 50 ms, chậm nhất 83 ms; cartoon đo trước đó cùng mức |
| Chấm độc lập | Chưa chấm lại sau vòng sửa 2. Lần chấm gần nhất (bản `7144705`): chưa đạt, điểm 5–7. Chủ dự án đã xem và chốt bản lai ba tầng ngày 01/01/2027 |

## Chưa đo, chưa làm
- Redmi Note 8 và mọi điện thoại thật: chưa đo.
- Cột cartoon trong video quay trước vòng sửa cuối (bản đó chỉ đổi màu đá vụn).
- Cung, nỏ, boomerang, ống thổi, nổ lửa, băng, độc đã chuyển 02/01/2027 trên `b4x/bay_ngay`, chủ dự án đã duyệt cùng ngày. Ná, Lao, Rừng lao đã chuyển trên `b4x/ba_ngay` ngày 01/01/2027, chủ dự án đã duyệt ("đạt rồi").

## Thấy khi làm, thuộc gameplay nên chưa sửa
- Đòn quái vẫn trúng tới 1,2 giây sau khi vùng báo tắt, nếu con quái bị choáng giữa chừng.
- Lao và đạn bay xuyên vách (hình), không trừ máu.
