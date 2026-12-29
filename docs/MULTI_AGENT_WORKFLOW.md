# Quy trình phát triển Multi-Agent

Ghi ngày 29/12/2026 theo yêu cầu của chủ dự án. **Trạng thái: quy trình đã ghi nhận, chưa chạy agent nào.** Áp dụng từ B4.3.1, sau khi B3.2 được nghiệm thu và chủ dự án cho phép. Phạm vi nội dung B4.3: [B43_ITEMIZATION_DESIGN_PLAN.md](B43_ITEMIZATION_DESIGN_PLAN.md).

## 1. Môi trường thực tế (kiểm ngày 29/12/2026)

| Khả năng | Có? | Ghi chú |
|---|---|---|
| Subagent chạy nền song song, trả báo cáo về phiên chính | Có công cụ | Chưa thử trong dự án này ở giai đoạn B3.2 |
| Agent chỉ đọc (không có quyền ghi) | Có | Không tự ghi được tài liệu; Lead ghi hộ từ báo cáo trả về |
| Agent có quyền ghi | Có | Phạm vi file chỉ ràng buộc bằng lời giao việc, Lead phải kiểm diff |
| Cách ly bằng git worktree | Có công cụ, **cần chuẩn bị** | Xem mục 5 |

Báo cáo phải ghi đúng agent đã chạy thật. Không có công cụ thì ghi là làm tuần tự.

**Cần chủ dự án chốt trước B4.3.1:** model cho từng agent. Quy định chung hiện tại là ưu tiên Sonnet, mỗi nhiệm vụ tối đa một lượt `architect` và một lượt `advanced-reviewer` (Opus). Nếu giữ quy định đó: A–E dùng Sonnet, F dùng lượt `advanced-reviewer`.

## 2. Lead Agent

Phiên Claude chính. Chịu trách nhiệm kiến trúc, dependency, chia việc, phạm vi, Git, kiểm kết quả từng agent, tích hợp, regression, báo cáo cuối; bảo đảm không agent nào đổi thiết kế đã duyệt. **Chỉ Lead** commit tích hợp và push lên `checkpoint/game-source`.

## 3. Agent chuyên môn cho B4.3.1

Baseline SHA của mọi agent: commit B3.2 được nghiệm thu (điền khi bắt đầu). Mọi agent được đọc toàn bộ source, dữ liệu, tài liệu trong repo; **chỉ được ghi đúng một file của mình**.

| | Nhiệm vụ | File được ghi | Phụ thuộc | Trạng thái |
|---|---|---|---|---|
| A. World & Map | Kiểm kê map ngày, độ lặp giữa các ngày, kích thước, địa hình, vật cản, mật độ, di cư, map bán ngẫu nhiên, seed, tìm đường, tính hợp lý, tận dụng asset | `docs/b43/WORLD_MAP_ANALYSIS.md` | – | Chưa bắt đầu |
| B. Gameplay & Farming | Thời gian farm, di chuyển, đánh, thu thập; nhịp sáng/ngày/hoàng hôn/đêm; mật độ quái, tài nguyên; nhiệm vụ ngày; sự kiện; động lực khám phá; khác biệt vùng; nguy cơ nhàm chán | `docs/b43/FARMING_AND_GAMEPLAY_ANALYSIS.md` | – (đối chiếu A) | Chưa bắt đầu |
| C. Itemization | Vũ khí, trang bị hero và cự thú, độ hiếm, thuộc tính phụ, bộ, biến thể, nguồn rơi, chế tạo, mảnh, món trùng, sưu tầm, tương thích tiến hoá | `docs/b43/ITEMIZATION_ANALYSIS.md` | – | Chưa bắt đầu |
| D. Mount & Beast | 21 thú cưỡi, 6 cự thú: điều kiện nhận, săn bắt, thuần hoá, độ hiếm, kỹ năng, bộ sưu tập, vai trò ban ngày và di cư, tận dụng model, animation, icon | `docs/b43/MOUNT_AND_BEAST_ANALYSIS.md` | – (đối chiếu A, C) | Chưa bắt đầu |
| E. Economy & Progression | Nguồn và nơi tiêu, tốc độ mạnh lên, 45 ngày, ba nhóm người chơi, thời gian đạt trần, giá trị thưởng, chơi lại, thương mại hoá, lạm phát, vấn đề đã ghi ở B4.1, B4.2 | `docs/b43/ECONOMY_AND_PROGRESSION_ANALYSIS.md` | Kiểm kê nguồn nhận của C, D | Chưa bắt đầu |
| F. QA, Architecture & Exploit | Review độc lập A–E, dependency, save/load, bản lưu cũ, farm vô hạn, reroll map/rương/thưởng, hiệu năng mobile, chi phí, rủi ro regression, tiêu chí nghiệm thu, kiểm thử tự động | `docs/b43/QA_AND_RISK_ANALYSIS.md` | A–E xong | Chưa bắt đầu |

Điều kiện nghiệm thu chung: đủ các mục được giao; mỗi kết luận có dẫn chứng source hoặc số liệu, không thì ghi rõ là giả thuyết; diff chỉ có đúng file được ghi; không tự chốt thiết kế, giá, tỉ lệ rơi, chỉ số.

Đợt chạy theo dependency: **đợt 1** A, B, C, D → **đợt 2** E → **đợt 3** F → Lead tổng hợp.

## 4. Quy tắc khi phân tích (B4.3.1)

- Cùng một baseline. Chỉ đọc gameplay và dữ liệu; không sửa gameplay, cấu trúc save, dữ liệu cân bằng.
- Không hai agent cùng ghi một file. Không agent nào commit hoặc push.
- Hai việc phụ thuộc nhau thì thống nhất interface trước hoặc chạy tuần tự. Không chia việc chỉ để cho đủ số agent.
- Lead đọc hết báo cáo, bỏ trùng, đối chiếu chỗ mâu thuẫn, kiểm lại số và source, đánh giá tác động chéo, rồi viết `docs/B43_MASTER_DESIGN_PROPOSAL.md`: ba phương án (tối thiểu, trung bình, chuyên sâu), chi phí, thứ tự triển khai, quyết định cần duyệt. Không nối các báo cáo lại thành một.

## 5. Quy tắc khi viết code (từ B4.3.2, sau khi duyệt)

- Mỗi agent một branch, một worktree, cùng baseline. Cache Godot, file save, log tách riêng.
- Không force push, không merge `main`, không sửa ngoài phạm vi, không tự đổi public interface hay cấu trúc save.
- File trung tâm (`progress.gd`, `tribe.gd`, `turtle_world.gd`, dữ liệu dùng chung) có **một owner duy nhất** mỗi đợt. Agent khác cần đổi thì gửi đề xuất cho owner hoặc Lead.
- Lead tích hợp từng thay đổi, đọc diff, chạy test, xử lý xung đột. Agent báo PASS chưa đủ để merge.

**Việc cần chuẩn bị trước:** `game/` chỉ có trên `checkpoint/game-source` và asset không nằm trong git, nên worktree mới **không chạy được Godot ngay**. Cần dùng chung asset ở dạng chỉ đọc (liên kết) và mỗi worktree một `.godot` riêng. Cách này chưa thử.

## 6. Giới hạn tài nguyên (i5-7500 4 nhân, RAM 16 GB)

| Việc | Tối đa cùng lúc |
|---|---|
| Agent phân tích nhẹ | 3–5 |
| Agent viết code | 2–3 |
| Godot headless | 1–2 |
| Regression toàn bộ | 1 |
| Build game | 1 |

Giảm khi thiếu RAM, CPU, I/O. Đo hiệu năng và thời gian thì không chạy việc nặng khác. Không nhân bản asset lớn nếu có cách cách ly an toàn hơn.

## 7. Nghiệm thu mỗi giai đoạn triển khai

Baseline SHA; phạm vi đã duyệt; agent thực tế tham gia; file thay đổi; test mới; regression; kết quả trước/sau; vấn đề còn lại; quyết định tự thực hiện; giới hạn kiểm thử; backup và thử khôi phục; commit SHA; link compare GitHub. ChatGPT review độc lập qua GitHub.
