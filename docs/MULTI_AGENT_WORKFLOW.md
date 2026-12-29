# Quy trình phát triển Multi-Agent

Ghi ngày 29/12/2026 theo yêu cầu của chủ dự án. **Trạng thái: đã chạy lần đầu ở B4.3.1 ngày 29/12/2026** (6 agent phân tích và 1 lượt review); lượt R1 cùng ngày thêm 3 agent và 1 lượt review. Chờ duyệt thiết kế. **Phần viết code (mục 5) chạy lần đầu ở B4.3.2.3** (mục 8). Phạm vi nội dung B4.3: [B43_ITEMIZATION_DESIGN_PLAN.md](B43_ITEMIZATION_DESIGN_PLAN.md).

## 1. Môi trường thực tế (kiểm ngày 29/12/2026)

| Khả năng | Có? | Ghi chú |
|---|---|---|
| Subagent chạy nền song song, trả báo cáo về phiên chính | Có | Đã chạy thật ở B4.3.1: 4 agent song song, rồi 2 agent tuần tự |
| Agent chỉ đọc (không có quyền ghi) | Có | Không tự ghi được tài liệu; Lead ghi hộ từ báo cáo trả về |
| Agent có quyền ghi | Có | Phạm vi file chỉ ràng buộc bằng lời giao việc, Lead phải kiểm diff |
| Cách ly bằng git worktree | Có công cụ, **cần chuẩn bị** | Xem mục 5 |

Báo cáo phải ghi đúng agent đã chạy thật. Không có công cụ thì ghi là làm tuần tự.

### Model (chủ dự án chốt 29/12/2026)

| Vai trò | Model |
|---|---|
| Lead Agent | Opus |
| Agent A, B, C, D, E, F | Sonnet |
| `architect` | Opus |
| `advanced-reviewer` | Opus |
| Kiểm kê đơn giản, đọc và phân loại dữ liệu | Haiku (`quick-explorer`), chỉ khi phù hợp |

- Công cụ giao việc nhận tên nhóm model `sonnet`, `opus`, `haiku`; `architect`, `advanced-reviewer` đang đặt `opus`, `quick-explorer` đặt `haiku`. Dùng tên nhóm, **không tự điền model ID**; kiểm lại danh sách ngay trước khi chạy và ghi model đã chạy thật vào báo cáo.
- Mỗi nhiệm vụ tối đa một lượt `architect` và một lượt `advanced-reviewer`. Ở B4.3.1 ưu tiên dành cho kiến trúc và báo cáo tổng hợp.

## 2. Lead Agent

Phiên Claude chính. Chịu trách nhiệm kiến trúc, dependency, chia việc, phạm vi, Git, kiểm kết quả từng agent, tích hợp, regression, báo cáo cuối; bảo đảm không agent nào đổi thiết kế đã duyệt. **Chỉ Lead** commit tích hợp và push lên `checkpoint/game-source`.

## 3. Agent chuyên môn cho B4.3.1

Baseline SHA của mọi agent: `65bcf4a60535d7fd66f05ba711243eef577dba67`. Mọi agent được đọc toàn bộ source, dữ liệu, tài liệu trong repo; **chỉ được ghi đúng một file của mình**.

| | Nhiệm vụ | File được ghi | Phụ thuộc | Trạng thái |
|---|---|---|---|---|
| A. World & Map | Kiểm kê map ngày, độ lặp giữa các ngày, kích thước, địa hình, vật cản, mật độ, di cư, map bán ngẫu nhiên, seed, tìm đường, tính hợp lý, tận dụng asset | `docs/b43/WORLD_MAP_ANALYSIS.md` | – | Xong, Sonnet, 5 phút 57 giây |
| B. Gameplay & Farming | Thời gian farm, di chuyển, đánh, thu thập; nhịp sáng/ngày/hoàng hôn/đêm; mật độ quái, tài nguyên; nhiệm vụ ngày; sự kiện; động lực khám phá; khác biệt vùng; nguy cơ nhàm chán | `docs/b43/FARMING_AND_GAMEPLAY_ANALYSIS.md` | – (đối chiếu A) | Xong, Sonnet, 4 phút 27 giây |
| C. Itemization | Vũ khí, trang bị hero và cự thú, độ hiếm, thuộc tính phụ, bộ, biến thể, nguồn rơi, chế tạo, mảnh, món trùng, sưu tầm, tương thích tiến hoá | `docs/b43/ITEMIZATION_ANALYSIS.md` | – | Xong, Sonnet, 4 phút 19 giây |
| D. Mount & Beast | 21 thú cưỡi, 6 cự thú: điều kiện nhận, săn bắt, thuần hoá, độ hiếm, kỹ năng, bộ sưu tập, vai trò ban ngày và di cư, tận dụng model, animation, icon | `docs/b43/MOUNT_AND_BEAST_ANALYSIS.md` | – (đối chiếu A, C) | Xong, Sonnet, 4 phút 22 giây |
| E. Economy & Progression | Nguồn và nơi tiêu, tốc độ mạnh lên, 45 ngày, ba nhóm người chơi, thời gian đạt trần, giá trị thưởng, chơi lại, **Endgame (vị trí trong roadmap, phạm vi Alpha)**, thương mại hoá, lạm phát, vấn đề đã ghi ở B4.1, B4.2 | `docs/b43/ECONOMY_AND_PROGRESSION_ANALYSIS.md` | Kiểm kê nguồn nhận của C, D | Xong, Sonnet, 4 phút 56 giây |
| F. QA, Architecture & Exploit | Review độc lập A–E, dependency, save/load, bản lưu cũ, farm vô hạn, reroll map/rương/thưởng, hiệu năng mobile, chi phí, rủi ro regression, tiêu chí nghiệm thu, kiểm thử tự động | `docs/b43/QA_AND_RISK_ANALYSIS.md` | A–E xong | Xong, Sonnet, 5 phút 34 giây |

Điều kiện nghiệm thu chung: đủ các mục được giao; mỗi kết luận có dẫn chứng source hoặc số liệu, không thì ghi rõ là giả thuyết; diff chỉ có đúng file được ghi; không tự chốt thiết kế, giá, tỉ lệ rơi, chỉ số.

Đợt chạy theo dependency: **đợt 1** A, B, C, D → **đợt 2** E → **đợt 3** F → Lead tổng hợp.

**Kinh nghiệm sau lần chạy đầu:**

- Token và thời gian từng agent: lượt A–F ở Master Design bản `c2605b2` mục 13; lượt R1 ở [Master Design](B43_MASTER_DESIGN_PROPOSAL.md) phụ lục P9.
- Agent `general-purpose` có quyền ghi rộng; giao một bản chụp chỉ đọc và một file đầu ra, xong thì Lead kiểm `git diff`.
- Quyết định cũ của chủ dự án phải nằm trong lời giao việc. Thiếu một dòng (không hiện chữ hướng dẫn) đã làm agent E đề xuất trái.
- Trước khi agent viết code chạy song song: đặt `XDG_DATA_HOME` riêng cho từng agent, vì mọi worktree dùng chung thư mục save `primal-hero`.

### Lượt R1 (phương án B+), 29/12/2026

Baseline `c2605b2`. Ba agent Sonnet chạy song song, chỉ đọc, báo cáo để ngoài repo; Lead tổng hợp, kiểm lại dẫn chứng, viết tài liệu; một lượt `advanced-reviewer` Opus phản biện.

| | Nhiệm vụ | Kết quả nằm ở |
|---|---|---|
| G | Bản đồ, farm, chọn đường, luân phiên | `docs/b43/GAMEPLAY_DEPTH_BPLUS.md` mục 3, 4, 9 |
| H | 21 thú, 6 cự thú, vật phẩm, làng | cùng file, mục 5–8 |
| I | Kinh tế, bản lưu, quảng cáo, phạm vi, giờ | `docs/b43/BPLUS_ECONOMY_AND_RISK.md` |

Kinh nghiệm: cho agent **quyền bác khung của Lead kèm căn cứ** đã loại được bốn lựa chọn giả trước khi viết thiết kế. Lượt phản biện vẫn tìm ra bốn lỗi chặn mà cả ba agent và Lead bỏ sót, đều do **không đối chiếu ý tưởng với log bot và dữ liệu cửa hàng**. Lần sau giao rõ việc đó ngay từ lượt phân tích.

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

### Cách ly đã thử đạt (B4.3.2.0)

Chép hẳn asset sang từng cây trên SSD, không symlink. Mỗi cây có `.godot`, log riêng; `tools/ph_test.sh` tự đặt thư mục lưu riêng trong `.godot/test_data`. Hai lượt import song song không đổi file nào, kết quả test giống lúc chạy một mình. Script: `do_can_bang/b432/script/cach_ly.sh`. Tối đa 2 Godot cùng lúc.

### Backlog kỹ thuật trước B4.3.2: asset dùng chung cho worktree (không cần nữa, giữ để tham khảo)

`game/` chỉ có trên `checkpoint/game-source` và asset lớn không nằm trong git, nên worktree mới **chưa chạy được Godot**. Chỉ ghi nhận, **chưa triển khai, chưa thử**. Hướng ưu tiên nghiên cứu:

- Một kho asset dùng chung, chỉ đọc; nối vào worktree bằng symbolic link hoặc cách tương đương nếu Godot hỗ trợ an toàn.
- Asset cần sửa thì tách bản riêng, không sửa trong kho chung.
- Mỗi worktree có source, branch, `.godot`, save và log riêng.
- Phải kiểm: đường dẫn `res://`, UID, file `.import`, dependency giữa tài nguyên.
- Không đưa toàn bộ asset lớn lên Git chỉ để chạy Multi-Agent. Không đổi cấu trúc asset khi B3.2 chưa xong.

## 6. Giới hạn tài nguyên (i5-7500 4 nhân, RAM 16 GB)

| Việc | Tối đa cùng lúc |
|---|---|
| Agent phân tích nhẹ | 3–5 |
| Agent viết code | 2–3 |
| Godot headless | 1–2 |
| Regression toàn bộ | 1 |
| Build game | 1 |

**Trước mọi batch đo dài** phải đạt đủ: script biên dịch được; chạy thử ít nhất một lượt; số liệu ra hợp lệ; không có lỗi import hoặc lỗi runtime nghiêm trọng; có timeout và cách phát hiện tiến trình lỗi. (Rút ra từ B3.2: một lượt đo chạy 23 phút không ra số vì script không biên dịch được.) Bản đo phải là snapshot source riêng, đối chiếu mã băm với commit trước khi dùng số.

Giảm khi thiếu RAM, CPU, I/O. Đo hiệu năng và thời gian thì không chạy việc nặng khác. Không nhân bản asset lớn nếu có cách cách ly an toàn hơn.

## 7. Nghiệm thu mỗi giai đoạn triển khai

Baseline SHA; phạm vi đã duyệt; agent thực tế tham gia; file thay đổi; test mới; regression; kết quả trước/sau; vấn đề còn lại; quyết định tự thực hiện; giới hạn kiểm thử; backup và thử khôi phục; commit SHA; link compare GitHub. ChatGPT review độc lập qua GitHub.

## 8. Rút ra từ lần viết code đầu tiên (B4.3.2.3, 29/12/2026)

Bốn agent Sonnet (Gameplay, UI & Rewards, QA, Planning) và một lượt `advanced-reviewer`, ba worktree viết code hoặc test, Lead sửa trong cây chính. Không có xung đột khi ghép.

- **Chốt interface và commit khung trước khi giao việc**, kèm một bản hợp đồng chung: ai giữ file nào, chữ ký hàm, luật cứng, cách chạy Godot, dạng báo cáo.
- **Test của agent phải thử bằng cách cố ý phá code.** Lead phá ba chỗ; một chỗ không bị bắt vì code có hai lớp chặn, phải phá cả hai mới biết test có tác dụng.
- **QA viết test theo hợp đồng, không theo cách cài đặt**, và chạy lại trên code đã ghép. Nhờ vậy tìm ra một lỗi có từ trước.
- **Một hàng đợi Godot chung cho mọi agent**, tối đa 3 tiến trình, bản không cửa sổ (nhiều hơn 1–2 ở mục 6). Máy chạy ổn, tải trung bình 5–8; đo thời gian thật thì vẫn phải chạy riêng.
- **Source chưa chốt thì chưa chạy regression đầy đủ.** Mỗi lần sửa chỉ chạy các phần liên quan.
