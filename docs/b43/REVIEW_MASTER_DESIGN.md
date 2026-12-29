# B4.3.1 — Biên bản review Master Design

Reviewer: `advanced-reviewer` (Opus), một lượt, chỉ đọc, ngày 29/12/2026, 4 phút 1 giây, 263.880 token. Đối tượng: bản nháp đầu của [B43_MASTER_DESIGN_PROPOSAL.md](../B43_MASTER_DESIGN_PROPOSAL.md). Nội dung nhận xét được Lead rút gọn, không đổi ý.

**Kết luận của reviewer:** cần sửa trước khi trình. Hướng B và cách chia 7/14 con đứng vững; có 4 lỗi nặng.

**Sau review:** Lead đối chiếu lại với code và **chấp nhận cả 13 nhận xét**. Bản đã sửa **chưa được review lại** (giới hạn một lượt Opus cho mỗi nhiệm vụ).

Đường dẫn tính từ `game/scripts/`, trừ khi ghi khác.

| Mã | Mức | Vấn đề | Bằng chứng | Xử lý trong Master |
|---|---|---|---|---|
| R1 | Nặng | Mua gói luôn thành công, không trừ tiền; gói Ngọc mua lại không giới hạn, Ngọc đổi ra Vỏ Sò. Ẩn "Nạp" tới trùm đầu là chưa đủ cho Alpha | `services/services.gd:20`; `game/data/shop.json:199-227`; `progression/progress.gd:654`, `:689` | Thêm MD-26, việc bắt buộc ở `.1`; sửa mục 4.9, 8.3, 12 |
| R2 | Nặng | "File rỗng = như bản cũ" sai với thuần hoá: tắt dấu chân là mất đường lấy 14 con. File `{}` bị báo hỏng | `turtle/tribe.gd:389-392`; `progress.gd:577`; `services/data_db.gd:48` | 7.3: công tắc riêng từng loại; tắt `trail` thì mở theo luật cũ; có test |
| R3 | Nặng | Số 13,4/14 con giả định ngày nào cũng đi lối an toàn. Đi tìm thú là bỏ rương, thú không dùng ban đêm, nên người săn thú yếu đi về đêm | `turtle/turtle_world.gd:880-885`, `:548`; `progress.gd:288-291` | Tính lại (mục 4.4): chia đều hai lối thì 9,2–11,6 con, thấp hơn ước tính 10–11 của reviewer. Nêu cái giá ở 4.2, thêm MD-25, so ba kiểu chơi ở `.7` |
| R4 | Nặng | `.2` và `.3` cùng cần `tribe.gd`, `route_screen.gd`; bảng ownership thiếu file | `tribe.gd:389`; `progress.gd:32`; `turtle/zones.gd:69`; `turtle_world.gd:840` | Đưa phần chung vào `.0`; viết lại file sở hữu từng milestone và 7.5 |
| R5 | Vừa | Chuyển đổi bằng bảng chuồng mới sẽ tặng thêm tới 8 con; về bản cũ thì con bắt ở chuồng 3 bị ẩn | `tribe.gd:389-392`; `game/data/mounts.json` | 7.4 mục 3 và 5: bảng chuồng cũ đóng băng; ghi giới hạn |
| R6 | Vừa | Hàm bản đồ bọc ngoài chạy sau khi đã đặt rương, lồng, chia quái thì các điểm lệch chỗ | `tribe.gd:71-92`, `:103-111`, `:159-177` | 7.3: `HuntMap.base` cấp bố cục gốc, luật cũ chạy sau |
| R7 | Vừa | Sau ngày 45 lối an toàn cũng có rương | `tribe.gd:157-162` | Luật riêng ở 4.1 |
| R8 | Vừa | `gear_pick` có ưu tiên ô thiếu, ô thấp cấp; khoá ô theo ngày làm mất phần bù | `progress.gd:293-303` | 4.2: gọi luật hiện có một lần mỗi sáng, ghi lại, đầy thì chọn lại |
| R9 | Vừa | "Mặc tốt nhất" vẫn chọn theo bậc; chưa rõ công thức so tốc độ | `progress.gd:518-520`, `:572-576` | 4.4, MD-17: một luật chung, nêu hệ quả |
| R10 | Vừa | Về trễ cũng đi qua `board`, nên có thể bắt được thú khi trễ; "trước chuông" sai mốc | `turtle_world.gd:542-553`, `:572-584` | 4.4 và 7.3: chỉ nhận khi `carried` là false; "trước khi hết hoàng hôn" |
| R11 | Vừa | MD-14, MD-17 bị thiếu dấu phải chốt trước; số lỗi không khớp | Mục 0, 8.1, 8.3 | Sửa dấu, số lượng, câu chữ |
| R12 | Vừa | Test phải đổi nhiều hơn đã ghi; bot chưa biết lần dấu chân | `game/tests/test_rua.gd:347`, `:533`, `:824`, `:1046-1058` | Thêm 7.3b; dạy bot trong `.3` |
| R13 | Nhẹ | Chưa trả lời "chọn hướng đi của cự thú" | `docs/B43_ITEMIZATION_DESIGN_PLAN.md:75` | Thêm vào 4.3, kèm lý do |

## Reviewer đã kiểm và thấy đúng

Lịch 28 ngày; cách chia 7/14, 8 con đòi chuồng 4–5, 6 trong 7 bậc con phải tìm nhanh hơn; lỗi mất chiến thắng cuối; lỗi nhân Ngọc; giữ `VERSION` 3; lối an toàn vùng 2–4 không có rương; đủ nơi gọi `mounts()`; tắt app sau khi bắt thú không mất dấu; đủ khung đề bài; không trái quyết định đã chốt.

## Reviewer không kiểm được

- Không tái hiện lỗi nào bằng chạy game; hiệu năng, đường đi trên bố cục mới, thời gian một lượt săn dấu chưa có số.
- Tỉ lệ bắt được và cách chia hai lối là giả định.
- Báo cáo F đọc trọn; A, D, E tra theo từ khoá; B, C gần như không đọc. Chưa kiểm số lần lặp bố cục, số sự kiện, số DPS của B3.2 và việc symlink asset.
- Dê Núi: chưa rà hết đòn làm chậm của mọi loại quái.

## Lead bổ sung

Khi rà lại, Lead thấy một rủi ro nữa đã có trong số đo B4 (trước B3.2): vùng 4 có lượt bot thua hơn 20 đêm. Đã thêm vào mục 9 và tiêu chí của `.7`.
