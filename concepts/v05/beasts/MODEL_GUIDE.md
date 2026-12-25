# BEASTBACK — Bộ Lạc Cự Thú | Concept 3D V0.5

Nguồn định hướng: mind map beastback.gmind (25/12/2026), quy tắc chuyển làng và số ô của 6 cự thú; art V0.4 đã duyệt. Đây là ảnh concept để dựng asset, không phải mesh/GLB hay bản chiếu kỹ thuật từ model.

## Bộ file

Mỗi thư mục có 3 tờ PNG, quy cách 1536 × 1024, nền xám nhạt:
- `turnaround.png`: FRONT, RIGHT, BACK, LEFT, TOP, 3/4 toàn thân; RIGHT nhìn nghiêng đầu sang trái, LEFT nhìn nghiêng đầu sang phải, TOP đầu xuống dưới.
- `anatomy.png`: 3 góc đầu/cổ, chân trước, chân sau, đuôi (chi tiết mô-đun).
- `platform.png`: mặt sàn xây dựng, 3/4 sàn, góc BOTTOM toàn thân, thân không có sàn và 2 chi tiết chức năng riêng theo cự thú. BARE TORSO là tham chiếu phân tách thân/sàn; các khớp cắt và mối nối cần được chuẩn hóa khi dựng thực tế.

| ID | Tên | Ô đất gốc | Hình thái / đặc trưng |
|---|---|---:|---|
| turtle | Cụ Rùa | 6 | Mai tròn, phòng thủ từ 2–3 hướng, đi chậm; tái sử dụng head/leg V0.4 nếu tương thích. |
| mammoth | Ma Mút Đá | 8 | Lưng cao, bướu rộng, vòi đón người từ đất, rùng mình làm quái leo rơi xuống. |
| pangolin | Tê Tê Pha Lê | 10 | Đường phố lưng dài hẹp, hai đầu tiếp cận, đuôi làm dốc, vảy pha lê dựng tường. |
| triceratops | Ba Sừng Lửa | 12 | Lưng rộng, diềm cổ chắn trước, sườn nứt dung nham; có chỗ lò rèn. |
| dragon | Rồng Sấm | 14 | Lưng dài hai tầng (vai/lưng), cổ hạ xuống đón người, gai hút sét. |
| deer | Hươu Thần | 16 | Gạc dạng cành cây có sàn phụ, rễ tự vá rào/lều. |

## Quy tắc số ô chuẩn (không đếm từ hình minh họa)

Số ô gốc lấy từ mind map. Các cách chia hàng/cột dưới đây là đề xuất bố trí để triển khai slot, chưa phải layout gameplay đã duyệt. Sàn được giữ trống để công trình là prefab riêng, không bake nhà vào mesh. Chỉ tạo socket trong phần mặt đi được, mép đá không phải ô đất. Mỗi ô dùng cùng đơn vị logic; thay đổi kích thước thực tế theo camera/lối đi.

- Turtle: 6 (2×3).
- Mammoth: 8 (2×4).
- Pangolin: 10 (1×10).
- Triceratops: 12 (3×4).
- Dragon: 14 (vai 2×2 + lưng 2×5; cầu/thang nối không chiếm ô).
- Deer: 16 (lưng 2×5 + gạc trái 3 + gạc phải 3).

Các đường phân ô trên concept là minh họa: số ô, kích thước, độ hở lối đi và vị trí socket phải dùng bảng trên, không dùng ảnh để đo chính xác. Ưu tiên silhouette và tỉ lệ chung từ turnaround, chi tiết từ anatomy/platform; các khác biệt nhỏ giữa góc nhìn cần được hiệu chỉnh trong blockout trước khi sculpt.

## Tách mesh & rig đề xuất

- Root: `beast_root`, forward +Z, up +Y, pivot mặt đất giữa thân. Dùng cùng quy ước trục ở cả 6 bộ; đổi trục theo engine khi xuất.
- `body_core` (thân/bụng), `head`, `neck`, `leg_fl/fr/hl/hr`, `tail`, `armor_shell_or_scales`, `village_deck`, `deck_rim`, `decor`, `special_module`. Thể hiện phần khớp mềm và mặt tiếp xúc khi sculpt, không để đường cắt lộ khi lắp.
- Cụ Rùa: shell, giáp chân, từng phiến giáp mai, gai viền; tham chiếu ưu tiên `../../v04/model/turtle_head_turnaround.png` và `../../v04/model/turtle_leg_turnaround.png`; không dùng vòng chân trong mẫu gốc.
- Ma Mút: vòi tách các đoạn rig, ngà trái/phải, tai và tấm giáp bướu.
- Tê Tê: các dãy vảy tách phần dựng tường, đuôi nhiều khớp và mặt dốc đi được.
- Ba Sừng: tách ba sừng, diềm cổ, phiến đá nóng; khe dung nham dùng emissive tiết chế, không bake lửa.
- Rồng Sấm: cổ nhiều khớp, hai sàn, cầu nối, gai tinh thể, đuôi. Không có cánh.
- Hươu Thần: gạc trái/phải, 6 sàn gạc có socket riêng, rễ phòng thủ là mesh riêng; thân có bốn chân móng chẻ.
- Rig đi bộ: bốn chân, head turn, tail sway, idle/breathe; sàn/làng parent vào bone ổn định, tránh công trình nhún quá mức.
- Gameplay: `BuildSlot_01...`, `BoardingSocket`, `AttackAnchor`, `DefenseAnchor`, `ChiefTentAnchor` là empty transform do dev/modeler đặt theo thiết kế. Lối lên của Cụ Rùa và Hươu Thần chưa được quy định chi tiết trong mind map; cần chốt sau blockout.
- LOD/collider/UV/material texture, kích thước tương đối thật, rig, animation chưa được triển khai trong đợt concept này.

## Màu và chất liệu

Đá xám nâu vát cạnh, xương ngà kem, da/gỗ nâu, dây thừng, xanh ngọc #1F7F78 và ngọc thoi, xoáy vuông. Cự thú thân thiện có mắt hổ phách; chỉ đưa màu nguyên tố vào tinh thể/đường nứt, không phát sáng toàn thân. Không gắn vũ khí, nhân vật hay nhà vĩnh viễn vào model cự thú.
