# 01. Nghiên cứu giữ chân, nội dung và hướng thiết kế (Agent 1)

31/12/2026. Chỉ nghiên cứu, chưa sửa game. Mã tính từ `~/lam_viec/ph_b432/goi_sach/game/`.

## 0. Năm kết luận
1. Vòng ngày–đêm không nhàm vì dài hay ngắn. Nó nhàm vì **ngày nào cũng cùng một câu hỏi, cùng một khung bản đồ, cùng loại mục tiêu**, và phần thưởng không dẫn sang việc kế.
2. Đoạn rỗng nặng nhất là **ngày 26–40**: 15 ngày không có loại quái mới, 13 ngày chỉ "hạ / gom", truyện chỉ nói ở 4 ngày.
3. Chọn hướng **A "Đường của Cụ Rùa"**: mỗi chặng là một chuyến phiêu lưu có đầu mối nhiều ngày, mỗi ngày một chuyện nhìn thấy được.
4. Mượn từ roguelite: thẻ lên cấp đổi cách đánh. Mượn từ làng sống: dân làng là người phát đầu mối và đổi theo việc người chơi làm.
5. Slice: **ngày 1–6** (chặng Rừng Sỏi trọn vẹn, thêm sáng tới hang làm móc câu).

## 1. Bài học từ nguồn

"Đã đọc" = đọc trang hoặc PDF. "Đoạn trích" = chỉ thấy kết quả tìm kiếm.

| # | Nguyên lý | Áp vào Beastback | Giới hạn |
|---|---|---|---|
| B1 | **Vòng lặp và "cung".** Vòng dạy hệ thống và chịu được lặp; cung (chuyện, sự kiện) tiêu một lần, chơi lại là chán, chuỗi cung thì tốn sản xuất. [Cook, Loops and arcs](https://lostgarden.com/2012/04/30/loops-and-arcs/) — đã đọc | Giữ vòng ngày–đêm làm khung, đặt lên trên 4 cung chặng, mỗi cung 3–4 manh mối. Đầu tư cung cho ngày 1–6 trước | 45 ngày toàn cung viết tay là quá đắt; cần khuôn sự kiện dùng lại với biến thể |
| B2 | **Nhịp có đỉnh và nghỉ.** Left 4 Dead dâng áp lực, giữ đỉnh 3–5 giây, hạ, rồi nghỉ 30–45 giây. [Booth, GDC 2009](https://cdn.fastly.steamstatic.com/apps/valve/2009/GDC2009_ReplayableCooperativeGameDesign_Left4Dead.pdf) — đã đọc | Một ngày 100 giây có đúng một đỉnh rõ (tổ quái, đầu đàn), còn lại là gom và đoán. Một đêm: 2 đợt, khoảng lặng, đợt chốt | Số giây của game bắn súng co-op, không chép; chỉ lấy hình dạng đường cong |
| B3 | **Chờ đợi mạnh hơn bất ngờ suông.** Báo X để người chơi đoán Y sẽ tới sau một lúc (tiếng, dáng, nhạc). Cùng nguồn B2 — đã đọc | Trước đỉnh ngày: đất rung, chim bay, dấu móng. Đầu chặng: thấy bóng Vua Sừng Đá đằng xa (ngày 2, 4), tới ngày 5 nó mới leo lên | Một tay, màn dọc: tín hiệu phải bằng hình lớn và tiếng thật, không dải chữ |
| B4 | **Ít dịp hiếm, không phải lần nào cũng gặp** thì mới đáng kể lại. Cùng nguồn B2 — đã đọc | Mỗi chặng 2–3 dịp hiếm (thú trắng, hang giấu), chỉ hiện ở một phần lượt chơi | Người chơi một lần có thể không thấy; không đặt thưởng bắt buộc vào đó |
| B5 | **Mỗi vùng một kho mảnh và một sơ đồ riêng** thì mới khác chất, không chỉ khác màu. [Bénard, Dead Cells](https://deepnight.net/tutorial/the-level-design-of-dead-cells-a-hybrid-approach/) — đã đọc | Mỗi chặng một kiểu đường và một luật đất (suối chặn, hang tối, tro lan, đất nứt); 5 ngày đầu 5 khung khác nhau | Không cần sinh ngẫu nhiên; 45 ngày dựng tay được vì bản đồ nhỏ |
| B6 | **Mốc to nhìn từ xa, vật che tầm nhìn, chi tiết nhỏ giữ nhịp**; đặt điểm hút cạnh tranh nhau thay vì một đường thẳng. [Bản dịch CEDEC 2017 của Nintendo](https://gist.github.com/idbrii/e39fe96279aa1670319bfa521d907399) — đã đọc | Mỗi ngày một mốc to thấy trong 2 giây đầu (cây chết khổng lồ, sọ thú, thác). Hai điểm hút trái hướng | Camera 59° nhìn gần: mốc phải cao và có mũi tên hoặc camera lia ngắn lúc đáp đất |
| B7 | **Vũ khí khác nhau khi đổi cách chơi**, cộng phản hồi trúng đòn (khựng khung, hạt, tiếng) và nhịp hoạt ảnh. [Dead Cells, 50 vũ khí](https://www.gamedeveloper.com/design/designing-each-of-the-50-weapons-in-i-dead-cells-i-to-feel-distinctive) — đã đọc; [Nijman, screenshake](https://gamedeveloper.com/design/vlambeer-co-founder-shares-advice-on-building-better-action-games) — đã đọc | 6 loại vũ khí khác ở **tầm, nhịp, hình vùng trúng và chỗ nên đứng**. Hero chỉ kéo để chạy nên "chỗ đứng" là kỹ năng duy nhất của người chơi | Không thêm nút; khựng khung dùng tiết kiệm, quay chậm chỉ cho boss (đã chốt) |
| B8 | **Một lúc một thứ, học bằng làm, khoe phần thưởng trước khi trao**, có mục tiêu ngắn, vừa, dài. [Hodent, onboarding, GDC 2016](https://celiahodent.com/gamers-brain-ux-onboarding/) — đã đọc | Ngày 1 chỉ: chạy, thấy quái, thấy đòn. Ô vũ khí khoá có bóng hình. Sáng ngày 2 không dồn thông báo (ảnh `day/11_mo_da.png`: hai hộp thông báo đè tên nơi đến) | Bài viết cho game lớn; game này ngắn hơn, không được biến thành hướng dẫn dài |
| B9 | **Phần thưởng nên là phương tiện cho mục tiêu kế**; hết mục tiêu có nghĩa thì người chơi rời. [Hodent, retention, GDC 2017](https://celiahodent.com/gamers-brain-part-3-ux-engagement-immersion-retention-gdc17-talk/) — đã đọc | Manh mối, chìa khoá, người cứu mở ra việc mai. "Gom 30 món" không mở gì nên bỏ khỏi dòng mục tiêu chính | Không phải ngày nào cũng cần thưởng mới; ngày nghỉ vẫn được |
| B10 | **Càng gần đích càng gắng; qua đích thì tụt**, rồi mới tăng lại. [Kivetz và cộng sự, 2006](https://business.columbia.edu/sites/default/files-efs/pubfiles/1200/goalgradient.pdf) — đã đọc (phần đầu). Cho sẵn chút tiến độ làm người ta bám hơn: [Nunes & Drèze, 2006](https://ideas.repec.org/a/oup/jconrs/v32y2006i4p504-512.html) — đã đọc tóm tắt | Không bao giờ để mọi thanh đầy cùng lúc: hạ trùm xong thì bản đồ chặng mới đã lộ sẵn 1/4 manh mối. Thanh công trình thấy phần đã góp | Nghiên cứu thẻ tích điểm, không phải game; dùng làm giả thuyết |
| B11 | **Ngưỡng cố định và tăng dần tạo quãng chững** đủ dài để bỏ game; nên có việc khác để làm và đổi yêu cầu từ từ. [Hopson, Behavioral Game Design](https://www.gamedeveloper.com/design/behavioral-game-design) — đã đọc | Đoạn gom cho giá cấp 4–5 cần việc song song (đầu mối, thú). Đồ hiếm rơi từ sự kiện thay đổi chỗ, không từ bộ đếm | Bài năm 2001, gốc hành vi học; không dùng lịch thưởng để giữ người bằng thói quen |
| B12 | **Việc ngoài vòng chính bù cho phần lặp**, gắn với nhân vật, mở thêm thao tác cho vòng cũ. [Dave the Diver, Game Developer](https://www.gamedeveloper.com/design/dave-the-diver) — đã đọc | Một phần ngày là "việc khác" trên cùng điều khiển: hộ tống, lần dấu, lùa thú, giữ lửa, chạy trốn lở đá. Người cứu được mang theo một kiểu ngày | Không làm mini-game có điều khiển riêng: một tay, chi phí cao |
| B13 | **Hai nửa phải nuôi nhau và đều đơn giản**; đội Cult of the Lamb cắt rất nhiều để giữ cân. [Phỏng vấn Massive Monster](https://gamedeveloper.com/design/interview-corralling-the-inherent-cuteness-of-cult-of-the-lamb) — đã đọc | Ngày cho đêm (đem về bẫy, mồi, viện binh nhìn thấy trên lưng); đêm cho ngày (quái rơi manh mối đường mai). Không thêm hệ làng mới | Game của họ dài phiên hơn nhiều |
| B14 | **Ít lựa chọn nhưng có nghĩa**; bản đồ to hơn không tự hay hơn. [Schnepf, Thronefall](https://int-magazine.com/interview/paul-schnepf-of-thronefall/) — đã đọc | Buổi sáng tối đa 2 quyết định: đi đâu, xây cái gì. Không nới bản đồ để tạo khác biệt | Game PC, người chơi chủ động gọi đêm |
| B15 | **Rõ hơn hay**: bỏ ý hay nếu người chơi không hiểu; ảnh động ngắn giải thích tốt hơn chữ. [Into the Breach](https://gamedeveloper.com/design/-i-into-the-breach-i-dev-on-ui-design-sacrifice-cool-ideas-for-the-sake-of-clarity-every-time-) — đã đọc | Thẻ lên cấp và kỹ năng mới có ảnh động 2 giây; icon đêm nay báo đúng mối đe doạ | Game theo lượt, có thời gian đọc; ở đây phải gọn hơn |
| B16 | **Lặp cùng một nơi mới là cái giết**, không phải bản thân việc cày. [Deconstructor of Fun, Archero](https://www.deconstructoroffun.com/blog/2019/8/9/why-archero-banked-25m-but-leaves-25m-hanging-hlx9n) — đã đọc; hệ tiến bộ chỉ tăng sát thương làm cạn mục tiêu dài: [Naavik, Survivor.io](https://naavik.co/deep-dives/survivorio-archeros-footsteps/) — đã đọc | Đúng feedback hiện tại: không thêm giờ farm, đổi **nơi và việc** | Phân tích ngoài, không có số của chính studio |
| B17 | **Chuyện nhớ việc người chơi đã làm** thì chơi lại vẫn có cái mới. [Kasavin về Hades](https://www.gamedeveloper.com/design/roguelikes-and-narrative-design-with-i-hades-i-creative-director-greg-kasavin) — đã đọc | Thua trùm: Cụ Già, Bụp nói khác đi theo lần thua; dân làng nhắc chuyện đêm qua | Hades có lượng thoại khổng lồ; ở đây 1 câu mỗi sáng là đủ |
| B18 | **Ranh giới đạo đức**: ép cày lâu, ép chơi đúng giờ kèm mất mát là mẫu tối. [Zagal, Björk, Lewis, FDG 2013](https://gup.ub.gu.se/file/101018) — đã đọc | Không héo mùa, không chuỗi điểm danh, không đồng hồ thật. Móc câu chỉ là tò mò | Bài khung khái niệm, còn tranh luận |

Nền chung (chỉ thấy đoạn trích): game hấp dẫn khi nuôi cảm giác tự chủ, giỏi lên, gắn bó ([Ryan, Rigby, Przybylski 2006](https://link.springer.com/content/pdf/10.1007%2Fs11031-006-9051-8.pdf)). Dùng làm ba câu kiểm cho mỗi đề xuất.

## 2. Chẩn đoán

### 2.1. Vì sao vòng sáng–ngày–hoàng hôn–đêm thành nhàm

| Triệu chứng | Bằng chứng | Bài |
|---|---|---|
| Ngày không có hình dạng: vào là đánh, xong trước khi kịp nhìn | FACT đề bài mục 2: 3 thằn lằn chết trong chưa tới 1 giây, nhiệm vụ xong giây thứ 8 | B2, B3 |
| Cùng một bản đồ đổi áo | FACT `data/turtle.json` `days[]` (từ dòng 10): `paths` của ngày 1, 2, 3, 5 **giống hệt nhau**; lối nguy hiểm `danger` dùng lại đường ngày 4 | B5, B6 |
| Mục tiêu là đếm số, xong không mở gì | FACT `turtle.json` `lands.*.days[].goals`: gần như chỉ `kill` và `gather`; `free.goals`: hạ 15, gom 40, hạ 4 lợn | B9, B16 |
| Lên cấp không đổi gì | FACT `data/progression.json` `upgrades` (từ dòng 4): 9 thẻ đều cộng số | B7 |
| Đêm không cần người chơi | FACT đề bài: đứng yên cạnh lều vẫn thắng đêm 1; `days` đêm một hướng (`nights.json`) | B2 |
| Hai nửa không trò chuyện | Ngày cho vật liệu, đêm cho thắng. Người chơi không thấy thứ mang về làm gì trong đêm | B13 |
| "Tham hay về" không còn căng | ƯỚC TÍNH trong `b43/GAMEPLAY_DEPTH_BPLUS.md` mục 4: về đúng chuông gần như không trễ | – |

GIẢ THUYẾT: "quá nhanh" = sự kiện trôi trước khi người chơi kịp **đoán** nó. Chữa bằng tín hiệu trước và hậu quả sau, không chữa bằng tăng máu hay giờ.

### 2.2. Điểm dễ bỏ game trong 45 ngày

FACT từ `data/unlocks.json`, `weapons.json` (`fam_rule.unlock`), `tgear.json` (`day`), `turtle.json` (`lands`, `talk`). Chưa tính mốc công trình, tiến hoá, sự kiện ngẫu nhiên (cách nhau 3–5 ngày, 4 loại).

| Ngày | Có gì mới | Đánh giá |
|---|---|---|
| 1–6 | truyện mỗi ngày, Lao, chọn đường, Bụp, trùm, sang hang, Cung, tiến hoá | Dày. Rủi ro là **dồn và trôi**, nhất là 60 giây đầu |
| 7–8 | đêm thường; ngày 8 có skin | Rỗng nhẹ ngay sau cao trào (B10) |
| 9–13 | Mèo, Boomerang, đổi hero, trùm 2, Ống thổi | Ổn về mốc, nhưng quái hang đã quen từ ngày 7 |
| 14–19 | đất tro, quái than, sự kiện (18), cứu Vèo | Ổn |
| **20–24** | ngày 20 đồ gắn cự thú và cự thú Ba Sừng; 21, 23, 24 không gì; 22 một câu thoại | Chững, đúng lúc giá công trình tăng (B11) |
| 25–27 | trùm 3, Nỏ, đất dung nham, quái về phe | Dày |
| **28–32** | không gì; không câu thoại nào | **Điểm bỏ game lớn nhất** (ƯỚC TÍNH) |
| 33 | cứu Gầm | Một điểm sáng |
| **34–39** | không gì; không câu thoại nào | **Rỗng 6 ngày trước trùm lớn** |
| 40 | trùm Hoả Gầm, "Đất Xanh" | Người chơi tưởng hết game |
| 41–45 | đất xanh, 5 ngày chọn tự do, vây 43–45 | Mục tiêu 41–42 loãng; quái không mới |

Thêm: ngoài `stone_rhino` và trùm, từ sau ngày 18 (dơi vào đất tro) không có loại quái ban ngày mới nào cho tới ngày 45 (FACT `lands.3–5.days[].kinds`). Vùng 4 là quái cũ bản mạnh.

Hai điểm bỏ sớm khác (GIẢ THUYẾT): phút 0–2 (không có khoảnh khắc nhớ được); đêm trùm 5 nếu thua mà không hiểu vì sao.

## 3. Ba hướng thiết kế

### A. "Đường của Cụ Rùa" — chặng phiêu lưu có đầu mối
- **Vòng:** sáng nhận một đầu mối (dân làng chỉ tay, bóng trên chân trời) → ngày đi theo nó qua một nơi có mốc riêng, gặp một chuyện → hoàng hôn chạy về, mang theo **một thứ nhìn thấy được** → đêm thứ đó đổi trận → sáng lộ đầu mối kế. 3–4 đầu mối dẫn tới trùm.
- **Khác:** mỗi ngày có tên chuyện và kiểu việc (lần dấu, hộ tống, phá tổ, giữ lửa, lùa thú, thoát lở đá), không phải chỉ tiêu.
- **Dùng lại:** DayCycle, chọn đường, sự kiện, `hunt_poi`, `talk`, `hazard`, model quái, trùm, 6 cự thú.
- **Chi phí:** slice XL; mỗi chặng sau L–XL (GIẢ THUYẾT, chưa đo).
- **Rủi ro:** nội dung tiêu một lần (B1); kịch bản gắn theo ngày phải khoá bằng số ngày kịch bản để bản lưu cũ không lệch.

### B. "Chuyến đi Đá Tim" — roguelite theo chặng
- **Vòng:** mỗi chặng là một chuyến: mỗi sáng chọn nhánh, nhặt **bùa đổi đòn** chỉ sống trong chuyến; thua trùm thì đi lại chuyến với sơ đồ mới, làng giữ nguyên.
- **Khác:** mỗi lượt một bộ đánh; giá trị nằm ở ghép hiệu ứng.
- **Dùng lại:** `skills`, `statuses`, `route_map`, `level_up_screen`.
- **Chi phí:** XL (cần 25–30 hiệu ứng có hình riêng và cân bằng).
- **Rủi ro:** cao. Lùi ngày đụng luật "không bao giờ kẹt" và migration bản lưu; VFX đang bị chê, hướng này nhân đôi lượng VFX cần; lấn mất vai tiến hoá vũ khí.

### C. "Làng Có Người" — làng sống có cảm xúc
- **Vòng:** dân trên lưng rùa có tính, có điều muốn kéo nhiều ngày; ngày đi săn để giúp một người; đêm họ cùng giữ; sáng làng đổi theo (dựng tượng, mở quầy, buồn khi thua).
- **Khác:** lý do quay lại là con người, không phải số.
- **Dùng lại:** 5 hero, `villager_screen`, `ally`, `worker`, công trình.
- **Chi phí:** L–XL (hoạt ảnh sinh hoạt, biểu cảm, nhiều câu thoại).
- **Rủi ro:** camera nhìn cao khó tả cảm xúc; dễ thành chữ và menu; không chữa được "đánh không hấp dẫn".

### So sánh (5 = tốt nhất; điểm chủ quan của Agent 1)

| Tiêu chí | Trọng số | A | B | C |
|---|---|---|---|---|
| Chữa lặp lại và thiếu phiêu lưu | 3 | 5 | 4 | 3 |
| Chữa vũ khí, kỹ năng nhạt | 2 | 3 | 5 | 1 |
| Đúng bản sắc "làng trên lưng rùa đang đi" | 3 | 5 | 2 | 5 |
| Tận dụng thứ đã có | 2 | 4 | 3 | 3 |
| Chi phí (cao điểm = rẻ) | 2 | 3 | 1 | 3 |
| An toàn bản lưu và luật đã chốt | 2 | 4 | 2 | 4 |
| Bền sau 45 ngày | 1 | 2 | 5 | 3 |
| **Tổng có trọng số** | | **60** | **45** | **49** |

### Chọn A
Cụ Rùa **đang đi tới một nơi**: mỗi ngày một nơi khác, có đầu mối, là thứ tự nhiên của game và đúng "mỗi ngày một nơi khác" đã chốt. B chống lại đích đó (đi lại vòng), C giữ người ở nhà.

Mượn từ B (M–L):
- Thẻ lên cấp: mỗi lần ít nhất một thẻ **đổi cách đánh** của loại đang cầm (lao ghim hai con, boomerang để vệt, sỏi nảy về phía hero), đúng hình đạn loại đó. Giúp vui hơn: lựa chọn thấy được trên màn. Thay dần thẻ cộng số, không thêm thẻ vào bảng.
- 2–3 dịp hiếm mỗi chặng (B4).

Mượn từ C (M):
- Mỗi người cứu được là **người phát đầu mối** của một chặng và đổi dáng/chỗ đứng theo việc vừa xảy ra. Giúp có mục tiêu: việc mai do một người nhờ, không phải dòng chữ.

### Gói việc cho slice (chỉ phần nghiên cứu này đề xuất)

| Việc | Giúp gì | Dùng lại | Cỡ | Slice |
|---|---|---|---|---|
| Cảnh chạm trán đầu: quái đang làm gì đó, camera lia ngắn (không quay chậm); kỹ năng chỉ tự tung khi đáng (≥3 con hoặc đầu đàn); chạm nút vẫn tung ngay | Kịp thấy, kịp thích đòn | `skills.json` `use` | M | có |
| 6 ngày, 6 khung đường và mốc lớn | Tò mò, nhớ nơi | `paths`, model env | L | có |
| 6 "chuyện hôm nay" thay mục tiêu đếm số | Có mục tiêu rõ | `goals`, `hunt_poi` | L | có |
| Chuỗi đầu mối chặng 1: bóng Vua Sừng Đá → dấu sừng → Bụp biết chỗ yếu → đêm trùm dùng được | Chờ đợi, cao trào có chuẩn bị | `talk`, `flags` | M | có |
| Thứ mang về hiện trên lưng rùa và đổi đêm | Ngày nối đêm | `tgear`, `ally` | M | có |
| Thẻ đổi cách đánh cho đá, lao | Vui hơn khi lên cấp | `level_up_screen` | L | có |
| Lấp 28–32 và 34–39 | Không bỏ giữa chừng | khuôn của slice | XL | sau duyệt |

Bản lưu: chỉ thêm khoá mới trong `rua` (đầu mối, chuyện đã xem), có mặc định; vẫn cần test migration.

**Bỏ hoặc hoãn:** roguelite lùi ngày; thêm tiền tệ, vũ khí, công trình, thú; mini-game điều khiển riêng; mô phỏng nhu cầu dân làng; PvP, mùa. Bỏ "Hạ N / Gom N" khỏi vai mục tiêu chính (vẫn để trong màn nhiệm vụ phụ). Ngày rỗng không được chữa bằng tăng giá công trình.

## 4. Ba tầng mục tiêu và móc câu

Một phiên 5–10 phút ≈ 2 ngày game (ƯỚC TÍNH, mỗi ngày 3–4 phút gồm cả sáng).

| Tầng | Người chơi muốn gì | Thấy ở đâu | Thưởng |
|---|---|---|---|
| Phiên | Xong chuyện hôm nay, xem nó đổi đêm ra sao | mốc trên bản đồ, vật mang về | một thứ mới trên lưng hoặc một đòn mới |
| Chặng (5–15 ngày) | Đủ đầu mối, hạ trùm, cứu người | màn Bản đồ: 3–4 ô đầu mối, bóng trùm | cự thú mới, vũ khí mới, người mới |
| Hành trình | Đưa làng tới Đất Xanh, biết vì sao quái chạy | đường 45 bước, chân trời đổi dần | kết truyện; sau đó chế độ chơi tiếp |

**Móc câu cuối phiên** (buổi sáng sau đêm, chỗ game đã lưu nên nghỉ không mất gì). Luân phiên, mỗi lần một:
1. Thấy: bóng lạ ở chân trời phía rùa đang đi.
2. Hứa: phần thưởng kế hiện dạng bóng (sừng, trứng, lồng).
3. Hỏi: một người nói nửa chuyện ("tiếng đó không phải của quái").
4. Gần xong: công trình còn thiếu ít, thấy giàn giáo.
5. Chọn: hai lối mai đã lộ hình, chưa phải chọn ngay.

Không dùng: đồng hồ thật, mất đồ khi vắng, điểm danh chuỗi, đếm ngược khuyến mãi, quảng cáo ép (B18). Quảng cáo tự chọn trong kịch bản mục 9 giữ là tự chọn, không chen vào móc câu.

## 5. Đo bằng người chơi thật cho slice

**Người:** 5–8, ưu tiên 5–6 người chưa từng chơi, thêm 1–2 người đã chơi 1.5 để so. Chơi trên PC (ưu tiên đã chốt), một lượt tự do tối đa 40 phút, rồi hỏi lại sau 1–2 ngày. Quay màn hình, người quan sát không gợi ý. Mẫu nhỏ: chỉ bắt lỗi rõ, không kết luận tỉ lệ giữ chân.

**Quan sát:** giây xảy ra khoảnh khắc đầu người chơi nhận xét hoặc cười; có đứng lại nhìn mốc không; có đổi vị trí khi đánh và đêm không; có đọc thẻ lên cấp không; chỗ thở dài, cầm điện thoại, hỏi "giờ làm gì"; sau đêm 2, đêm 5 có tự bấm xuống tiếp không.

**Hỏi (câu mở, không gợi):**
1. Vừa rồi bạn đang cố làm gì? Mai định làm gì?
2. Kể lại một chuyện đã xảy ra.
3. Hai ngày nào giống nhau? Khác nhau chỗ nào?
4. Cầm lao khác cầm đá ở đâu?
5. Lúc nào bạn chán hoặc muốn tắt?
6. Phía trước Cụ Rùa có gì?
7. (Hôm sau) Còn nhớ gì? Có muốn chơi tiếp không, vì sao?

**Ngưỡng đạt đề xuất** (GIẢ THUYẾT, chủ dự án chốt trước khi thử; tính trên 6 người mới, nhiều người hơn thì giữ tỉ lệ):

| Đo | Đạt |
|---|---|
| Nói đúng mục tiêu hiện tại khi bị hỏi bất chợt | ≥5/6 |
| Tự chơi quá ngày 5 sang sáng ngày 6 | ≥4/6 |
| Kể được ≥2 chuyện cụ thể (không phải "đánh quái, chặt cây") | ≥4/6 |
| Nói ra khác biệt đá/lao bằng cách chơi, không bằng số | ≥4/6 |
| Than "lặp", "giống nhau" trong ngày 1–5 | ≤1/6 |
| Hôm sau tự nói muốn chơi tiếp và nêu được thứ muốn thấy | ≥4/6 |
| Kẹt hoặc hỏi "làm gì" quá 20 giây | không quá 1 lần/người |
| FPS trên PC | không tụt dưới 50 khi đánh và đêm trùm |

Không đạt 2 dòng đầu hoặc dòng "kể chuyện": sửa slice, chưa làm chặng 2.

## 6. Chưa chắc
- Chưa xem video GDC nào; các talk dùng slide, bài viết hoặc bản ghi của tác giả.
- Không tìm được bài hậu kiểm gốc nói riêng về lặp của game ngày–đêm kiểu Dome Keeper, Kingdom.
- Chưa tự chơi quá ảnh chụp và số liệu Lead; đánh giá ngày 20–45 dựa trên dữ liệu, chưa ai thử.
- Số ngày người chơi thật đi tới chưa có; điểm bỏ game là dự đoán.
- Chi phí cỡ L/XL chưa được bên kỹ thuật kiểm.

**Xin đổi quyết định:** không có. Lưu ý: kịch bản V0.3 có "nút" cho Cụ Rùa từ ngày 22, trái đề bài "không thêm nút chiến đấu"; tài liệu này không dùng nút đó.
