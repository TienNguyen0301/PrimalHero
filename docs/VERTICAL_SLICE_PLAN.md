# Vertical Slice — Chương 1 "Viên đá đầu tiên"

31/12/2026 · **Chờ duyệt, chưa làm gì.** Thuộc [Master Game Design V2](MASTER_GAME_DESIGN_V2.md). Kịch bản chi tiết từng giây: [b4x/02 §7](b4x/02_CAMPAIGN_45_NGAY.md). Kỹ thuật: [b4x/08](b4x/08_KY_THUAT_QA.md).

## 1. Slice phải chứng minh điều gì
Bảy ngày liên tiếp ở Rừng Sỏi, chơi từ bản lưu mới, khoảng 22–30 phút (ƯỚC TÍNH), kết ở **sáng ngày 8** khi cửa Hang Pha Lê hiện ra.

| Yêu cầu của đề bài | Slice trả lời bằng |
|---|---|
| Nhịp hợp lý | trận đầu đời dàn dựng, mỗi ngày một đỉnh, một ngày không đồng hồ |
| Phiêu lưu liên kết | cái bóng sừng đi qua cả bảy ngày |
| Bản đồ khác biệt | 4 hình địa hình mới (bậc, đầm cầu, hẻm rượt, tổ); hai ngày bãi có nét riêng: cỏ cao giấu quái (ngày 1), vòng đá lớn quanh lồng (ngày 4) |
| Lựa chọn có ý nghĩa | thẻ nét · cầm Ná hay Lao ở ô chính · lối yên hay lối có rương · đón con non hay lấy trụ đá |
| Combat, VFX, UI, thưởng đạt chất lượng | Ná và Lao làm trọn, HUD mọc dần, cảnh nhận món |
| Cao trào muốn chơi tiếp | nhặt đá thì ánh trên lưng lũ nhỏ tắt; trùm đòi lại; "viên đá đó vốn là của ai?" |

**Vì sao vùng 1, không phải hang:** đây là chỗ người chơi bỏ game sớm nhất, không cần dựng sẵn bản lưu, và làm xong dùng thẳng được cho game thật.

## 1b. Điều chỉnh khi duyệt (31/12/2026)
Chủ dự án duyệt triển khai slice. Chỗ nào phần sau khác bảng này thì theo bảng này.

| Điều chỉnh | Áp vào slice |
|---|---|
| Mục đích hành trình hiện từ ngày 1 | Thoại mở đầu, rồi bản đồ hành trình: đang ở đâu, vì sao đi, nơi kế có gì và thứ gì chờ. Mở lại sau mỗi đêm |
| Chương 2 chỉ là điểm đến | Cửa Hang Pha Lê mờ sương trên bản đồ, không làm nội dung ngày 8 trở đi |
| Cự thú có lúc đi, dừng, đổi hướng | Ngày 1 đi chậm dần, ngày 2 dừng vì đá chắn, ngày 3 rẽ theo bờ suối |
| Công trình giải một vấn đề của chuyến đi | Ngày 2: tường đá bịt lối → Bàn → Lao. Ngày 3: quái tới hai phía → Rào. Ngày 5: hẻm đá lở → Máy bắn đá. Công trình chưa tới lúc cần thì chưa bày ra |
| Một lựa chọn có hậu quả nhiều ngày | Ngày 6: con non hay trụ đá (mốc B). Mốc A có bản nhỏ: phá tường hay đi vòng, hạ cầu hay lội |
| **Không tự trao thưởng của việc chưa làm** | Bỏ bước nào thì hôm sau vẫn đi tiếp, chỉ không có lợi ích của bước đó. Thay cho câu "sáng sau tự xong" trước đây |
| Dài hơn 45 ngày sau này | Hành trình, chương, nơi dừng khai trong `data/journey.json`; thêm hành trình không sửa mã |
| **Không duyệt** tăng máu quái theo sức hero toàn game | Slice chỉ thử số cố định cho từng ngày của chương 1 |

## 1c. Điều chỉnh 01/01/2027: chơi là hiểu, không cần đọc

Chủ dự án dừng mốc A vì quá nhiều chữ (25 câu thoại dừng game trong ba ngày) và duyệt hướng **Gameplay First / Visual Storytelling**. Chỗ nào trong tài liệu này khác với mục 1c thì theo mục 1c.

- Bỏ qua mọi thoại, không đọc chữ, tắt tiếng vẫn phải hiểu và chơi được. Nhiều nhất **3 khoảnh khắc dừng game** trong ba ngày, bỏ qua được ngay, không mở lúc đánh hay đang giữ cần.
- Mỗi cơ chế: thấy vấn đề → thử → nhận công cụ → dùng → kết quả đổi trước mắt.
- Mỗi ngày nhiều nhất 6 bước và một khoảnh khắc đáng nhớ; có khoảng trống để tự khám phá, không lấp bằng quái hay farm.
- Lời đầy đủ chỉ còn trong nhật ký ở bản đồ hành trình.
- Chế độ thử không chữ: `?khongchu=1`, không tiếng: `?khongtieng=1`.
- **Ngày 4–7 khoá lại** tới khi ba ngày đầu chứng minh được bằng người chơi thật chưa biết game.
- Bản đối chứng: nhánh `b4x/doi_chung` (b1e32a8). Hợp đồng chia việc: `docs/b4x/HOP_DONG_KHONG_CHU.md` trong cây lead.

Phần Lead tự thêm, chưa có trong tài liệu gốc: người làng bị vây (ngày 1), mảnh đá ấm (ngày 1), đá lở sau khi nhặt sừng và một hốc bí mật (ngày 2). Tất cả chỉ là hình và nhịp chơi, không cộng chỉ số hay tài nguyên.

**Lead tự chơi trên web, không chữ không tiếng (01/01/2027), đã sửa:** mũi tên quay ngược khi lách góc; hai mũi tên cùng lúc khi còn quanh rùa; hụt ba lần thì đá tự vỡ không lý do, nay con lợn gồng rồi lao vào đá; bản đồ sáng giới thiệu nơi ngày mai thay vì hôm nay; nút xem quảng cáo "+20s" hiện từ ngày 2, nay ẩn suốt ba ngày; hình bong bóng khó hiểu báo nơi ngày 4; xong việc thì mũi tên kéo người chơi chạy ra chạy vào làng, nay chỉ tới chuông.

### Phải sửa trước khi mở ngày 4 (review bản lưu và lịch, 01/01/2027)
Bản lưu cũ an toàn, bản thử ba ngày không dính lỗi nào dưới đây.
1. `tribe.gd` `OLD_DAY`: ngày 6 tính năng đã mở bị đóng lại một ngày.
2. `story.gd` `open()`: ngày chưa khai trong story.json chỉ dựng được Bàn và Rào.
3. `turtle_world.gd` `_morning_talk`: ngày 5 báo trùm sớm, ngày 7 không ai báo.
4. Trước khi sang vùng 2: `journey_screen.gd` tra vùng theo lịch cũ; vùng 4 còn 13 ngày nhưng dữ liệu trùm ở ngày 15; `shift()` nhảy số khi kẹt trùm vùng 1.

## 2. Bảy ngày

| Ngày | Chuyện | Địa hình | Điều mới người chơi làm | Mang về → đêm đó | Mở | Tối đó mong gì |
|---|---|---|---|---|---|---|
| 1 | Bụi cỏ rung | Bãi | né; dụ lợn đâm đá | gỗ; quái lên từ phía bụi cỏ | thẻ nét | tiếng rung đất là gì? |
| 2 | Vết móng ở mỏ đá | Bậc | nhận Lao **vào ô chính**, thử đứng ném nặng; phá tường nứt; tối về tự chọn Ná hay Lao | đá thành đống cạnh cổng đông, quái qua đó bị chậm | Bàn + Lao | con gì móng to thế? |
| 3 | Đàn lợn chắn suối | Đầm cầu | dụ lợn giáp đá húc đổ gỗ thành cầu | cầu đã hạ thì bớt một hướng quái | Chọn đường | bóng sừng nhìn mình; ai kêu cứu? |
| 4 | Cái lồng | Bãi (Trảng Tê Giác) | dụ tê giác húc đá, mở lồng | Bụp đứng chòi ném đá | Dân làng | con sừng to ở đâu? |
| 5 | Đá lở sau lưng | Hẻm rượt | chạy hay dừng 3 giây lấy đá tảng | Máy bắn đá bắn lần đầu | Máy bắn đá | nó biết mình tới rồi |
| 6° | Đồi có đầu | Bậc, không đồng hồ | ba sân, mỗi sân phá tường hay đi vòng; **đón con non hay lấy trụ đá** | con non trên lưng, hoặc cọc đá thứ hai | – | mai gặp nó |
| 7 | Ổ ấm | Tổ | lấy Đá Tim | **trùm**: mọi thứ mang về cả tuần đều vào trận | – | lũ nhỏ sẽ ra sao? |
| 8 sáng | Trao đá | – | – | Ma Mút, Cung | hết slice | trong hang có gì? |

**Con húc phải kịp húc.** Hero tự bắn không ngừng được, nên con dùng để dạy (ngày 1), mở cầu (3), canh lồng (4) có giáp đá: đòn thường chỉ làm mẻ, đâm vật cứng giáp mới vỡ, kỹ năng không tự tung vào nó khi giáp còn. Hụt ba lần thì gỗ tự đổ, lồng tự lỏng. Đây là thứ **thử đầu tiên**.

**Mỗi ngày một đạo diễn.** Tốp quái kéo tới và lợn đầu đàn do chuyện hôm đó quyết định, không tự chen vào.

**Đêm có vai cho người chơi.** Tổng quái giữ như cũ. Từ đêm 2, đứng yên cả đêm phải thấy trả giá; đạt bằng hướng và thứ tự đợt. Đêm thường dài khoảng 50 giây.

**Lựa chọn ngày 6 ngang nhau, bên nào cũng phải tự tay làm:** con non kêu thì chạy tới đứng cạnh, trùm quay lại nhìn và khựng 3 giây; cọc thứ hai thì phải dụ nó húc thêm một lần.

Đêm trùm Vua Sừng Đá: đứng trước cọc đá, chờ vệt đỏ, né; nó húc cọc, choáng 3 giây, ăn đòn nặng hơn. Không dùng cọc vẫn thắng được. Vệt đỏ dính vào cọc khi cú húc sẽ trúng. Nó không chết: vỡ giáp, nhìn viên đá rồi lùi đi (dựng tạm bằng động tác đi sẵn có, chưa chắc đủ hay).

**Không kẹt:** bỏ lỡ bước nào thì sáng sau vẫn sang ngày mới, nhưng không được lợi ích của bước đó. Đích nào cũng có ít nhất hai đường tới. Lấy Đá Tim luôn đủ để gặp trùm.

## 3. Phạm vi

| | Nội dung | Điểm công |
|---|---|---|
| **BẮT BUỘC** | | **133** |
| Nền | lịch theo bản lưu, hàm "ngày cân bằng", khung chuỗi việc, công tắc, dữ liệu 7 ngày 7 đêm | 18 |
| Thế giới | địa hình bậc, đầm cầu, hẻm, tổ; lần dấu, cứu lồng, đá lở; lựa chọn ngày 6; đêm đọc việc đã làm; ngày không đồng hồ; chuyện điều khiển tốp quái | 33 |
| Cao trào | trùm nhận ra cọc (làm mới), lũ nhỏ tắt ánh, trùm lùi đi, trao đá, thoại | 12 |
| Đánh | trận đầu đời, kỹ năng biết chờ, hành vi Ná/Lao, 8 thẻ nét và chỗ đổi thẻ ở làng (bản đơn giản), con húc giáp đá và choáng khi đâm vật | 21 |
| Cảm giác | phòng thử VFX, lớp chung, Ná + Sỏi khổng lồ, Lao + Rừng lao, hạ trùm, tiếng theo chất | 22 |
| Giao diện | hàng đợi thông báo, HUD mọc dần, dải chấm chương, cảnh nhận món (hạng vừa, lớn), tổng kết đêm có "ngày mai" | 18 |
| Kiểm | hồi quy, bản lưu cũ, không kẹt, đo web | 9 |
| **NÊN CÓ** | thẻ chọn đường bằng tranh, vùng chạm, bia hình, Bản đồ theo lịch mới, máu quái ngày 4–7 theo số đo, cảnh xây xong | 16 |
| **KHÔNG** | khuôn vòng khoá, xác cự thú, dung nham; Cung, Boomerang; tiến hoá; ngày 8 trở đi; quái thường "chạy đi" thay vì chết | – |

| Thẻ nét | Làm gì |
|---|---|
| Đà chạy | chạy liền 2 giây: phát kế to và đau gấp đôi |
| Đứng vững | đứng yên 1 giây: đỡ được một đòn |
| Nổ xác | hạ con nào, con đó nổ ra quanh |
| Choáng lan | con đang choáng mà chết thì con bên choáng theo |
| Phá đòn | đòn nổ trúng lúc quái đang gồng thì huỷ đòn đó (trừ trùm) |
| Né sát | thoát vùng đỏ sát giờ: kỹ năng hồi nhanh hơn |
| Vét đồ | mỗi món nhặt được: kỹ năng hồi nhanh hơn |
| Giữ lều | đánh gần lều ban đêm thì mạnh hơn |

Mang tối đa 3, đổi miễn phí ở làng. So với báo cáo con, bỏ "Đá nảy" (chủ dự án từng chê đá nảy, và Bàn chế tạo đã cho nảy) và "Đánh lưng" (quái luôn quay mặt về hero nên khó dùng). Thẻ lưu trong khoá riêng của `rua`, không trộn vào thẻ cũ.

**So với phần QA đề nghị:** QA cắt về 90 điểm bằng cách bỏ địa hình ngày 2–3, VFX kỹ năng, tổng kết đêm. Lead đưa trở lại, vì đó đúng là thứ người chơi chê và đề bài bắt slice phải chứng minh. Đổi lại, chủ dự án chơi thử **ngay sau ba ngày đầu** (khoảng 40% công sức), để không tốn công làm đẹp một hướng chưa chắc vui.

**Thứ tự cắt nếu phình:** tiếng (chỉ giữ trúng đòn) → cảnh nhận món hạng vừa → địa hình ngày 2 dùng bãi → suối ngày 3 lội được, cầu chỉ là đường nhanh → hẻm ngày 5 còn đá rơi trên bãi. **Không cắt:** chuỗi bóng sừng, lựa chọn ngày 6, khoảnh khắc ngày 7, hành vi Ná/Lao, thẻ nét.

## 4. Ba mốc

| Mốc | Có gì | Ai duyệt |
|---|---|---|
| **A. Ngày 1–3 (đang làm)** | bản đồ hành trình, HUD mọc dần, Bàn gắn với tường đá; trận đầu đời, dấu móng, đàn lợn và cầu; Ná/Lao, thẻ nét, kỹ năng biết chờ; thông báo im khi đang đánh; dấu tạm để nhìn ra "ném nặng", "choáng"; địa hình khối thô, hình cũ | **Chủ dự án chơi 10–15 phút. Dừng chờ duyệt** |
| **B. Trọn 7 ngày, đạt chất lượng** | ngày 4–7, trùm, VFX, tiếng, art, HUD, cảnh nhận món, tổng kết đêm. Làm trọn **Ná** trước, gửi video 10 giây rồi mới làm Lao | Lead nghiệm thu theo mục 7 |
| **C. Thử người chơi** | bản đóng gói riêng | **Chủ dự án quyết: làm chương 2, hay sửa** (mục 8) |

**Mốc A trả lời ba câu:**
| Câu hỏi | Nếu trượt |
|---|---|
| Ba ngày có thấy là ba chuyện khác nhau không? | sửa chuyện và địa hình, chưa làm ngày 4–7 |
| Dụ con húc và đứng ném nặng: vui hay phiền? | Lao đổi sang thưởng "vừa dừng lại"; việc dụ thành đường phụ |
| Xong ngày 3 có muốn xem ngày 4 không? | dừng, xem lại hướng trước khi tốn thêm công |

## 5. Agent, file, thứ tự
Tối đa 2 agent chạy Godot cùng lúc. Mỗi file nóng chỉ một chủ trong một đợt. Agent con dùng Sonnet; Lead gộp và chạy hồi quy sau mỗi đợt.

| Đợt | Gói, agent | File chính | Nghiệm thu |
|---|---|---|---|
| 0 | **Nền** (Kiến trúc), làm một mình | `tribe`, `progress`, `save_store`, `tasks`, `hunt_map`; file mới `cal`, `story`, `traits`, `juice`, `notice_queue`, `hud_gate`; `data/b4x.json` | tắt công tắc: 121 phần 0 hỏng; vùng 2–5 lịch cũ = lịch mới, gồm cả đồ rơi, thưởng đêm, nhiệm vụ, rương |
| 1 | **Thế giới ngày 1–3** (Level) | `story`, `zones`, `zone_builder`, `hunt_poi`, `turtle_world`, dữ liệu ngày | đích nào cũng tới được; không quái nào kẹt mép nước hay sinh sai đảo; đồ rơi không nằm dưới nước |
| 1 | **Đánh** (Combat) | `traits`, `combat_controller`, `projectile`, `enemy`, `upgrade_choices` | con giáp đá luôn kịp húc ít nhất một lần; mỗi thẻ có test đỏ trước, xanh sau |
| | **■ Mốc A: dừng, chủ dự án chơi** | | |
| 2 | **Thế giới ngày 4–7, trùm, lựa chọn** (Level) | thêm `boss`, `night_boss`, `turtle_talk` | dụ đúng thì trùm trúng cọc từ 9/10 lần; không dùng cọc vẫn thắng; thua rồi thử lại giữ lựa chọn |
| 2 | **Giao diện** (UI) | `hud_gate`, `turtle_hud`, `night_screen`, `unlocks` | không lúc nào hai khối giữa màn; 6 cỡ máy không tràn |
| 3 | **Cảm giác** (VFX) | `juice`, `vfx`, `world`, `warm`, shader, `projectile`, `enemy` | không đụng tốc độ thời gian; vật liệu mới đều trong `warm.gd` |
| 4 | **Ghép art, tiếng, truyện** (Lead + Level) | dữ liệu, asset | quay video từng ngày |
| 5 | **QA**, rồi **1 lượt rà độc lập** | chỉ `tests`, `tools` | mục 7 |

## 6. Cách ly và đường lùi
- Nhánh `b4x/*` từ `d5f526e`, worktree riêng trên SSD. Không push, không gộp `main`, không đụng bản 1.5 đang chạy. Commit trên nhánh riêng chỉ khi chủ dự án cho phép.
- Chạy tay luôn đặt `XDG_DATA_HOME`. **Cây `w` đang trỏ vào thư mục bản lưu thật `primal-hero`**, mở thẳng là ghi đè (FACT `project.godot:8`).
- Bản đóng gói: thư mục lưu `primal-hero-alpha-b4x`, địa chỉ web riêng.
- `data/b4x.json` có bảy công tắc: lịch, chuyện, địa hình, thẻ, cảm giác đòn, thông báo, HUD. Tắt là về hành vi 1.5.
- Bản lưu của slice là bản thử, bỏ được; người chơi được báo trước.

## 7. Máy kiểm phải đạt
| Mục | Ngưỡng |
|---|---|
| Hồi quy | toàn bộ phần cũ 0 hỏng ở cả hai cấu hình; 0 `SCRIPT ERROR` |
| Bản lưu 1.5 thật | vùng 1 ngày 1–5, đang chuẩn bị trùm, vùng 2, 4, 5, sau ngày 45: chạy y như cũ |
| Bản lưu mới mở nhầm bằng 1.5 rồi mở lại | không mất ví, đồ, thẻ nét, thẻ cũ; vẫn gặp trùm |
| Không kẹt | mỗi ngày × chết, hết giờ, bỏ dở, không chọn, thua đêm, tắt giữa ngày: sáng sau luôn đi tiếp |
| Hiệu năng | frame time p95 không quá 1,1 lần bản 1.5; không khung nào trên 100 ms khi dùng lần đầu một đòn, thẻ, địa hình (đo trên web thật) |
| Địa hình | dưới 700 node, tối đa 20 khối chắn một bản đồ |
| Đêm | từ đêm 2, cho hero đứng yên cả đêm thì lều hoặc rào phải hỏng nặng |
| Nhịp | ngày 1–7 mỗi ngày tối đa một hệ mới (định nghĩa ở Master mục 6); ngày 1 tối đa 3 màn chặn |

Bot chỉ dùng tìm lỗi. **Không** lấy kết quả bot làm bằng chứng game vui.

## 8. Người chơi thật quyết định
**6 người chưa từng chơi**, thêm 1–2 người đã chơi 1.5 để so. Chơi trên PC, ít nhất 2 người trên điện thoại. Không giải thích trước, quay màn hình, tối đa 40 phút, hỏi lại hôm sau.

| Câu hỏi | Đạt khi (tính trên 6 người mới) |
|---|---|
| "Giờ bạn đang cố làm gì?" (hỏi bất chợt) | ≥5 trả lời đúng |
| "Còn muốn chơi tiếp không, để thấy gì?" (hôm sau) | ≥4 muốn, và nêu được thứ muốn thấy |
| "Kể lại chuyện vừa xảy ra." | ≥4 kể được từ 2 chuyện cụ thể |
| "Ngày nào giống ngày nào?" | tối đa 1 người thấy lặp |
| "Cầm lao khác cầm ná chỗ nào?" | ≥4 nói về cách chơi, không nói số |
| "Món vừa nhận hơn chỗ nào? Có mong món sau không?" | ≥4 trả lời được |
| "Lúc nào thấy chán hoặc muốn tắt?" | không điểm nào có từ 3 người cùng nêu |
| Quan sát | ≥4 tự chơi hết ngày 7; không ai lúng túng quá 20 giây hơn một lần |
| FPS, điều khiển trên điện thoại | PC không dưới 50 khi đánh trùm; điện thoại ghi số thật, không đặt điều kiện chặn |

Trượt bất kỳ dòng nào trong năm dòng đầu: sửa slice, chưa làm chương 2. Mẫu nhỏ nên chỉ bắt lỗi rõ, không kết luận tỉ lệ giữ chân.

## 9. Cần từ chủ dự án
**Để bắt đầu mốc A:** duyệt D1–D8 trong Master Design (D9–D11 cần trước khi phát hành, chưa cần cho slice) và phạm vi mục 3; cho phép tạo nhánh, worktree và commit trên nhánh riêng.

**Song song, cho mốc B** (thiếu thì dùng đồ sẵn có, không chặn):
| Nhờ ChatGPT vẽ | Nhờ công cụ tạo tiếng |
|---|---|
| ván cầu lành và gãy · tổ đá · cọc đá tổ tiên · đạn gai của quái · đá choáng nhỏ · 8 hình thẻ nét · vòng hoa văn mai rùa · tranh bóng "ngày mai" · bia "thú ôm viên sáng" · mảnh giáp vỡ của Vua Sừng Đá | trúng vảy, lông thịt, giáp đá · dây ná, sỏi cộc · lao rời tay, lao cắm · tụ lực, đá vỡ · lợn lấy đà, choáng · con non kêu · trùm rống xa · đá lở |

Yêu cầu vẽ và tạo tiếng chi tiết sẽ viết sau khi duyệt.
