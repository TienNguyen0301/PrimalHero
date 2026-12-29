# B4.3.2.4 — Kế hoạch: mục tiêu và thưởng theo loại

Lập trên commit `aafd84a`, 29/12/2026, agent Planning (Sonnet, chỉ đọc); Lead đã đối chiếu các khẳng định chính với source và sửa một chỗ (`_loot`). **Đã triển khai ngày 29/12/2026: [báo cáo](B432_IMPLEMENTATION_REPORT.md) mục 15; chỗ nào khác nhau thì theo báo cáo.** Phần dưới giữ nguyên lúc lập kế hoạch. Nhãn: **FACT** đọc từ code, dữ liệu hoặc tính từ dữ liệu · **ESTIMATE** ước tính · **HYPOTHESIS** cần kiểm chứng · **ĐỀ XUẤT** chờ chủ dự án.

## 0. Cần xem trước

1. **Dê Núi (MD-32) đã ở trong code dù MD-32 vẫn PENDING** (FACT). `git log -S'mine_more'` và `git blame` cho một commit: `618bab4` (`.1`). Code: `tribe.gd` `mine_more()`, `turtle_world.gd:822`, `mounts.json` `goat.perk {k: haul, n: 1, cap: 10}`; report mục 2.1 ghi "MD-32"; Master mục 12.1 vẫn PENDING. Danh sách duyệt của `.1` (Master mục 10) không có MD-32. Chủ dự án cần chọn: duyệt bù, hoặc gỡ.
2. Bảng 45 ngày khớp source, nhưng **quy tắc 46+ không chạy được như viết** (mục 1.3).
3. Id lối `safe`/`danger` đang gắn cứng với độ khó, rương và hệ số đồ; bảng luân phiên đòi tách chúng (mục 4.2).
4. **Cửa hàng đã bán nhiều cấp trang bị hơn một lối R** (mục 2.3); MD-30 chỉ chặn rương gỗ.
5. Với `trail=false`, mọi ô D phải đổi loại, có chuỗi 6–7 ngày liền cùng loại (mục 1.4).

## 1. Bảng luân phiên

### 1.1 45 ngày (FACT khung và tên từ `layouts.json`; loại theo GAMEPLAY_DEPTH 3.3)

D dấu chân, M mạch, R rương, A đầu đàn. Mã khung: chữ = khung, số = biến thể, `'` = lật. Khoá theo `Tribe.script_day()`. Kẹt một ngày kịch bản thì `HuntMap.code` đổi biến thể (`hunt_map.gd`, biến `late`). Ngày 1 và 3 giữ bố cục viết tay.

| Ngày (kịch bản) | Vùng.ngày | Lối `safe`: khung, loại | Lối `danger`: khung, loại | Tên lối `danger` | Ghi chú |
|---|---|---|---|---|---|
| 1 | 1.1 | viết tay · không | – | – | một lối |
| 2 | 1.2 | C1 · không | – | – | một lối |
| 3 | 1.3 | viết tay · **R** | viết tay · **M** | Lối đá lở (turtle.danger) |  |
| 4 | 1.4 | B2' · không | – | – | cứu Bụp |
| 5 | 1.5 | C2' · không | – | – | Đá Tim; trùm Vua Sừng Đá |
| 6 | 2.1 | A1 · không | – | – | vào Hang Pha Lê |
| 7 | 2.2 | B1 · **D** | F1' · **R** | Khe dơi |  |
| 8 | 2.3 | A1' · **D** | F1 · **M** | Ngách đá sáng |  |
| 9 | 2.4 | B1' · không | – | – | cứu Mèo |
| 10 | 2.5 | A2 · **R** | F2' · **A** | Rừng pha lê |  |
| 11 | 2.6 | A2' · **D** | B2 · **A** | Hầm thợ mỏ |  |
| 12 | 2.7 | B2' · **D** | F2 · **M** | Hang sâu |  |
| 13 | 2.8 | A1 · không | – | – | trùm Thạch Vương |
| 14 | 3.1 | C1 · không | – | – | vào Đồng Tro |
| 15 | 3.2 | F1' · **R** | A1' · **M** | Bãi than |  |
| 16 | 3.3 | F1 · **D** | C1' · **R** | Sườn khuất |  |
| 17 | 3.4 | C2 · **D** | A2 · **M** | Đường vòng |  |
| 18 | 3.5 | F2' · **R** | C2' · **A** | Khe gió nóng |  |
| 19 | 3.6 | A2' · không | – | – | cứu Vèo |
| 20 | 3.7 | F2 · **D** | C1 · **A** | Rừng cháy sâu |  |
| 21 | 3.8 | F1' · **D** | A1 · **M** | Trảng tro |  |
| 22 | 3.9 | C1' · **R** | A1' · **M** | Gỗ sót |  |
| 23 | 3.10 | F1 · **D** | C2 · **R** | Bãi lợn |  |
| 24 | 3.11 | C2' · **D** | A2 · **M** | Lối sau |  |
| 25 | 3.12 | F2' · không | – | – | trùm Gùm |
| 26 | 4.1 | B1 · không | – | – | vào Núi Lửa |
| 27 | 4.2 | C1 · **R** | F2 · **A** | Bờ đá |  |
| 28 | 4.3 | B1' · **D** | F1' · **A** | Vòng xa |  |
| 29 | 4.4 | B2 · **D** | C1' · **M** | Rừng khô |  |
| 30 | 4.5 | B2' · **R** | F1 · **M** | Mỏ đá đen |  |
| 31 | 4.6 | C2 · **D** | F2' · **R** | Mép chảo |  |
| 32 | 4.7 | C2' · **D** | B1 · **M** | Lối tắt |  |
| 33 | 4.8 | F2 · không | – | – | cứu Gầm |
| 34 | 4.9 | C1 · **R** | B1' · **A** | Gỗ cháy |  |
| 35 | 4.10 | B2 · **D** | F1' · **A** | Bãi xương |  |
| 36 | 4.11 | C1' · **D** | F1 · **M** | Mạch sâu |  |
| 37 | 4.12 | C2 · **R** | B2' · **M** | Đường cũ |  |
| 38 | 4.13 | F2' · **D** | B1 · **R** | Khu rừng sót |  |
| 39 | 4.14 | F2 · **D** | C2' · **M** | Lối hẹp |  |
| 40 | 4.15 | B1' · không | – | – | trùm Hoả Gầm |
| 41 | 5.1 | A2' · **D** | C1 · **R** | Bờ rừng | mở hai lối (open5) |
| 42 | 5.2 | F1' · **D** | A1 · **R** | Đồi hoa | mở hai lối (open5) |
| 43 | 5.3 | C1' · không | – | – | đêm vây 1 |
| 44 | 5.4 | A1' · không | – | – | đêm vây 2 |
| 45 | 5.5 | F1 · không | – | – | đêm vây 3, trùm |

### 1.2 Đối chiếu với source (FACT)

| Mục | Kết quả |
|---|---|
| Ngày hai lối theo `Tribe.needs_route()` + `LENS` + `SAVED` + `open5` | 29 ngày: 3; 7, 8, 10, 11, 12; 15–18, 20–24; 27–32, 34–39; 41, 42. **Khớp** tài liệu và `test_b43_tuyen.gd:36` (`hai == 29`) |
| Số ngày mỗi vùng | 5, 8, 12, 15, 5. Khớp |
| Đếm D/M/R/A | 20 / 14 / 16 / 8. Khớp |
| Không loại nào quá 2 ngày chọn đường liền (3–39) | Đạt. Ngoại lệ cố ý: D liền 4 ở 38, 39, 41, 42 |
| Theo vùng (D/R/A/M) | V1 0/1/0/1 · V2 4/2/2/2 · V3 6/5/2/5 · V4 8/6/4/6 · V5 2/2/0/0 |
| **Lệch:** cột "Dơi / Phá Rào" của bảng gốc | đã hoãn B4.5 (MD-27), bỏ khỏi `.4` |
| **Lệch:** sự kiện | `unlocks.json` mở từ ngày **18**; MD-10 (PENDING) đề từ ngày 10 |
| **Lệch:** chưa cứu Mèo, Vèo, Gầm | `captive()` còn thì các ngày sau của vùng chỉ một lối: ô bảng bị bỏ qua, D/R/A/M thực tế ít hơn |
| **Lệch:** "M, A đặt 30–45 m; D, R 65–75 m" | mỗi biến thể chỉ có một điểm neo `goal`, đo được 59–87 m (report 9.2). Muốn hai nhịp phải thêm neo vào `layouts.json` |
| **Lệch:** danh sách file `.4` ở Master mục 10 | thiếu `hunt_poi.gd`, `hunt_map.gd`, `progress.gd`, `turtle_world.gd`, `turtle_hud.gd`, `turtle_guide.gd` |

### 1.3 Ngày 46+

FACT: sau khi thắng cả năm vùng, `script_day()` trả **45 cố định** (vòng cộng `LENS`), nên "chu kỳ chạy tiếp theo ngày kịch bản" sẽ lặp một ô mãi. `HuntMap` đã xoay bằng `posmod(day, 8)`.

ĐỀ XUẤT: khi `stage() == 6`, lấy `CY[posmod(day - 47, 6)]`, `CY = (DR, DM, RA, DA, DM, RM)`. Ngày 46 ra RM, nên chuỗi D của 38–42 không kéo thành 5 (đã tính: nếu dùng `day % 6` thì D liền 5). Vùng tự do trước khi vào Hang Pha Lê (chỉ xảy ra khi lỡ cứu Bụp) dùng cùng công thức.

### 1.4 Dự phòng và phép kiểm

Thứ tự áp, tính một lần buổi sáng: **(1) D trước, (2) R sau.**

- D không còn con (`trail_today() == ""`: tắt, hết thú, thiếu chuồng) → M; lối kia đã là M thì R.
- R mà bốn ô đều chờ tiến hoá → M; lối kia đã là M thì giữ R, hai lượt đổi thành Vỏ Sò.
- D không bao giờ thành A. A không có dự phòng.

Đã tính (FACT trên bảng; mô phỏng chuồng là ESTIMATE, nhịp cấp 1/2/3 ở ngày 9/12/25 lấy từ README mô hình):

| Trường hợp | D | M | R | A | Chuỗi liền dài nhất |
|---|---|---|---|---|---|
| Bảng gốc | 20 | 14 | 16 | 8 | D 4 (ngoại lệ) |
| `trail=false` | 0 | 25 | 25 | 8 | **M 7, R 6** |
| Người luôn chọn D, không trượt | 14 (đủ 14 con) | 18 | 18 | 8 | M 4, R 4 |

Trường hợp cuối: D rơi về loại khác ở ngày 7, 8 (chưa chuồng), 23, 24 (hết con bậc 1–3), 41, 42 (đã đủ). Tier thú: 2 con bậc 1, 4 con bậc 2–3, 8 con bậc 4+; từ ngày 25 có 10 ngày D cho 8 con, **chỉ dư 2 lượt trượt**.

Test `test_b43_rot`: bảng 45 ngày đúng từng ô; 29 ngày; đếm 20/14/16/8; 3–39 không quá 2 liền; hai lối luôn khác loại sau mọi dự phòng; không ca nào D thành A; quét 46–75; gọi hai lần giống nhau và không đụng số ngẫu nhiên chung; tải lại sau mua rương không đổi `rua.today`.

## 2. Mục tiêu theo loại

### 2.1 Thưởng hiện nay của lối `danger` (FACT)

| Phần | Số thật | Dẫn |
|---|---|---|
| Máu quái | ≥ ×1,35 lối an toàn (thêm quái) | `tribe.gd` `_harder`, `turtle.json` `risk.foe` |
| Đồ mọc | ×1,5 tổng `loot_n` | `risk.loot` |
| Rương | 12 gỗ, 12 đá | `turtle.json` `chest` |
| | 1 lượt trang bị (+1..+3; kỳ vọng 1,8 cấp từ ngày 11) | `turtle_world.gd` `_loot(p, 1)`, `progress.gd` `loot_gear` |
| | 1 vũ khí mới, hết vũ khí mới thì **1 Lõi** | `loot_weapon` |
| | 20 Vỏ Sò, thêm 8 từ việc ngày "Mở rương" | `shop.json` `earn.chest`, `earn.goal` |
| Vùng tự do | **cả hai lối đều có rương** | `free_def` |

Lợn đầu đàn giữa ngày (mọi lối, từ ngày 2, không khi còn lồng) đã cho 7 gỗ, 5 đá, 10 Vỏ Sò, 1 lượt trang bị và 1 vũ khí/Lõi (`on_enemy_died` → `_loot(.., 1)` với `wp = true`). Lõi "của lối" là phần thêm trên nguồn này.

Đồ mọc sẵn trên 28 ngày hai lối của vùng 2–5 (FACT, tính từ JSON, gồm 24 mỏ nhỏ, không tính sự kiện): lối an toàn **7.245**, lối nguy hiểm **11.183**, chênh 3.938; thêm rương tối đa 24 × 29 = 696. Đây là lượng mọc, không phải lượng nhặt được. Theo vùng, trung bình một ngày an toàn/nguy hiểm: V2 217/352, V3 253/375, V4 276/430, V5 283/448.

### 2.2 Đề xuất

| | D dấu chân | M mạch | R rương | A đầu đàn lớn |
|---|---|---|---|---|
| Thưởng (tài liệu) | 1 thú + 12 gỗ 12 đá (MD-25); Lõi mốc 4, 8, 12 | gỗ **hoặc** đá ×2,0, loại kia ×0,8 | 2 lượt trang bị vào ô ghi trước, 20 Vỏ Sò | +2 Lõi |
| Máu quái | ×1,0 + bầy canh | ×1,0 | ×1,35 | ×1,35 |
| Đồ mọc | ×1,0 | theo loại | ×1,0 | ×1,0 |
| So lối `danger` nay | mất ×1,5, rương; được thú | gỗ: tổng xấp xỉ lối nguy hiểm (V3 khoảng 380 so 399, ESTIMATE vì chia 24 mỏ nhỏ nửa gỗ nửa đá); đá: kém hơn (khoảng 327) | đồ mọc −32…−38%, không 12/12, không Lõi; thêm 1 lượt đồ | đồ mọc −32…−38%, không rương; thêm 1 Lõi |
| Đặt ở đâu | lồng ở neo mục tiêu, 3 vết 35–70 m | mỏ sẵn có; không cần điểm | `spots.goal`, hàm đặt rương đang có | ổ cố định ở neo cụm cuối |
| Ai canh | cụm cuối có sẵn (như `.3`) | quái thường | quái thêm | chính nó + quái thêm |
| Hoàn thành | tự về lưng đúng giờ (`on_board(false)`) | việc ngày "gom N gỗ/đá"; không cần tín hiệu riêng | mở rương | hạ nó |
| Node thêm (ESTIMATE) | 0 ngoài `.3` | 0–3 (dấu chỉ) | 0 (rương đã nằm trong đỉnh 585) | 3–8 (vòng, dấu chỉ; quái không tính) |

Tổng ESTIMATE ≤ 11 node, trần 30. Đỉnh: 585 + 40 (trần `.3`) + 30 = 655 < 700.

Lưu ý khi làm:

- **R không được gọi `_loot(p, n)` trần**: mặc định `wp = true` là kèm vũ khí hoặc Lõi. Dùng `_loot(p, n, false)` (làng hoang đang làm vậy) hoặc gọi `loot_gear` hai lượt vào ô đã ghi; `loot_gear`/`give_gear` cần nhận tham số ô.
- `gear_pick()` xáo bằng số ngẫu nhiên chung: cần bản chọn thuần theo ngày. Ô đã đầy lúc mở (mua trong ngày) thì chọn lại ô còn chỗ, hết thì Vỏ Sò.
- **A không dùng kind `stone_rhino`, `raptor_chief`, `basalt_king`, `beetle_queen` trần**: `on_enemy_died` cho chúng `_loot(.., 2)` (có trang bị). Đánh dấu riêng trên con đầu đàn lối và rẽ nhánh trước `match`. Model: quái có sẵn của vùng, phóng to; không model mới, không đụng `combat/`.
- **M cần hệ số riêng từng loại**: nay chỉ có một `mult` (`zones.gd` `hunt`, `tribe.gd` `loot_n`). Sự kiện tro vẫn nhân ×1,5 chồng lên.
- M chọn gỗ hay đá theo kho **lúc chốt ảnh chụp sáng** (sau quà quái con), bằng nhau thì gỗ. Log bot: kho sáng 0–55 gỗ cả chiến dịch, đá 329–609 ở ngày 36 (Kinh tế 1.3), nên M gần như luôn là gỗ (HYPOTHESIS với người chơi thật).

### 2.3 Đối chiếu cửa hàng (FACT)

| Nguồn | Cho | Giá |
|---|---|---|
| Lối R (đề xuất) | ~3,6 cấp từ ngày 11 (2 × 1,8) | một ngày chọn |
| Rương gỗ, 1 mỗi ngày | kỳ vọng 3,8 cấp | 30 Vỏ Sò |
| Món đổi hằng ngày `gear2` (từ ngày 4, **ngày nào cũng có**) | **5 cấp**, một ô ngẫu nhiên | 0,7 × 5 × giá nâng: bậc 1 14, bậc 3 28, bậc 4 53 Vỏ Sò |
| `gear3` (khoảng nửa số ngày) | 9 cấp | 10 Ngọc |
| Nâng trực tiếp `level_item` | không giới hạn | giá nâng theo bậc |
| `weapon` (khoảng nửa số ngày) | vũ khí hoặc 1 Lõi | 80 Vỏ Sò |

Lập luận của MD-30 ("R gần như nhân đôi số cấp hôm đó") không tính `gear2`, `gear3`. quy theo giá `gear2`, 3,6 cấp của R đáng khoảng 10–60 Vỏ Sò tuỳ bậc, cộng 20 Vỏ Sò kèm theo; A đáng 2 Lõi ≈ 160 Vỏ Sò. ĐỀ XUẤT: giữ số trong `poi.json` để chỉnh ở B5, **đừng sửa cửa hàng trong `.4`**; chủ dự án quyết có cần tăng R không.

## 3. Quyết định cần chốt

| MD | Câu hỏi | Đề xuất | Căn cứ trong source | Nếu không duyệt | Chặn `.4`? |
|---|---|---|---|---|---|
| **04** | Luân phiên theo bảng hay thú an toàn / rương dữ cố định? | theo bảng mục 1 | `.3` tạm đặt dấu ở lối `safe` **mọi** ngày hai lối (29 ngày); bảng giảm còn 20 | không có `plan_day` để viết | **Chặn** |
| **28** | Bỏ "lối dữ được nhiều hơn"? | thưởng theo loại | `_harder`; mất phần chênh 3.938 đồ mọc trên 28 ngày (mục 2.1), M bù một phần. Tài liệu ước −26…−28% cho người quen đi lối dữ | `.4` không còn nội dung chính | **Chặn** |
| **29** | Số thưởng A/R/M và hết thú? | như mục 2.2 | 2.1, 2.3 | không biết cài số nào | **Chặn** |
| **11** | R ghi trước ô? biến thể để B4.6? | có; có | `gear_pick` đang ngẫu nhiên | R thành "rương đồ bất kỳ", thẻ không ghi ô | Chặn phần R |
| **10** | Sự kiện từ ngày 10? | có thể để sau | `unlocks.json` event = 18; đổi phải sửa `test_rua.gd` quanh `:835` | giữ ngày 18 | Không |
| **36** | Lái buôn, làng hoang chỉ một lối? ngày cố định vùng 4? | một lối, chọn và lưu trong `event` lúc `roll_event`; bỏ phần ngày cố định | `_with_event` áp cả hai lối; `test_rua.gd:840-841` đòi cả hai | sự kiện vẫn đắp hai lối, loại mục tiêu vẫn khác nhau | Không |
| **33** | Mẻ cuối chuông? | **không làm trong `.4`** (SHOULD, cần người chơi thử) | chưa có code; đụng `tick` hoàng hôn | không mất gì | Không |
| 05 | Bản đồ bán ngẫu nhiên, khác loại thưởng, neo từng loại? | ghi nhận phần đã làm; thêm neo chỉ khi muốn hai nhịp khoảng cách | `.2` đã làm khung, bảng vẫn ghi PENDING | dùng một neo `goal` | Không |
| 32 | Dê Núi +1 món, trần 10/ngày? | duyệt bù (lý do: perk cũ vô tác dụng) | mục 0.1. Bật `trail` thì Dê có từ Chuồng 1 nên tác dụng sớm hơn | phải gỡ và quyết perk khác | Không, nhưng nên chốt trước khi bật `trail` |

Câu hỏi mới, chưa có MD (không tự chốt):

| Câu hỏi | Đề xuất | Chặn? |
|---|---|---|
| `trail=false` trên bản nghiệm thu `.4`: chấp nhận D đổi loại, M 7 ngày và R 6 ngày liền? | chấp nhận; luật "không quá 2" chỉ kiểm khi `trail` bật | Không |
| Tắt một phần công tắc `vein`/`alpha`/`chest` thì sao? | thiếu **bất kỳ** công tắc nào trong ba thì cả ngày dùng luật safe/danger cũ; `trail` độc lập. Tránh 8 tổ hợp | Chặn thiết kế test |
| Chữ "An toàn/Nguy hiểm" | thay bằng một/hai đầu lâu; giữ tên nơi | Không |
| Quy tắc 46+ | mục 1.3 | Không |

## 4. Phụ thuộc file và interface

### 4.1 File, hàm, người giữ

| Thứ tự | File | Đổi | Người giữ |
|---|---|---|---|
| 1 | `tribe.gd` | `plan_day` (bảng + dự phòng); `cave_def`, `free_def`, `_first`/`_route_def`: rương, hệ số, quái thêm theo **loại** thay theo id lối; `_harder` nhận "không tăng đồ"; `loot_n` theo loại vật liệu; `_with_event` (MD-36) | Luật |
| 1 | `data/poi.json` | công tắc, số thưởng, `CY`, bảng ngoại lệ (3, 41, 42) | Luật |
| 2 | `progress.gd` | chọn ô thuần theo ngày; `loot_gear` nhận ô | Luật |
| 2 | `route_screen.gd` | icon loại, bóng thú, ô đồ, "Lõi ×2", gỗ và đá hai số (tính cả 24 mỏ nhỏ: `loot_n` nay không tính), đầu lâu theo `foe_hp` | Luật |
| 2 | `turtle_hud.gd` | dict icon việc ngày ở `:174` **lỗi nếu thêm `goals.type` mới** | Luật |
| 2 | `turtle.json`, `unlocks.json` | thoại `m3` ("Lối dữ có rương và nhiều đồ hơn"), chữ mở "Chọn đường" ("đồ gấp rưỡi") | Luật |
| 2 | `zones.gd` | hệ số gỗ/đá riêng; dựng dấu đầu đàn | Bản đồ |
| 2 | `hunt_poi.gd` | `plan` trả `chest`/`alpha`/`vein`/`trail`; `setup`, `tick`, `targets`, `done` | Bản đồ |
| 2 | `turtle_guide.gd` | mũi tên cho loại mới (`:51` match theo `g.type`) | Bản đồ |
| 2 | `layouts.json`, `hunt_map.gd` | chỉ khi thêm neo theo loại | Bản đồ |
| 3 | `turtle_world.gd` | chuyển `plan_day` xuống sau quà sáng; `_build_hunt` (rương R, ổ A); `_specials` (thưởng rương theo R); `on_enemy_died` (đầu đàn lối) | **Lead** |
| 3 | `save_store.gd`, `tests/test_rua.gd` | làm sạch `rua.today` sai kiểu; kỳ vọng mới | **Lead** |

`tasks.gd` (Master mục 10 có nêu) hiện không cần đổi: việc ngày của game (kill, gather, build…) độc lập với mục tiêu lối (FACT).

### 4.2 Interface

```
rua.today = {day, kinds: {safe: "D|M|R|A", danger: ...}, mat: "wood|stone", slot: "<ô>"}
Tribe.plan_day(day) -> Dictionary      # thuần, không gọi số ngẫu nhiên chung
HuntPoi.plan(def, day, route) -> {kind: trail|vein|chest|alpha, id, pos, steps?, guards, icon}
```

- Id lối `safe`/`danger` chỉ còn là "lối 1/lối 2" (bố cục, tên, seed). Độ khó, rương, hệ số đi theo `today.kinds[route]`. Cặp RA cần cả hai lối thêm quái; cặp RM có R ở `safe`.
- `HuntPoi.plan` đọc `rua.today`, không tính lại; `route_screen` và `_build_hunt` ra giống nhau. Lượt chuẩn bị trùm (`def.prep`) không có mục tiêu.
- `def` phải được dựng từ cùng `today.kinds`, vì rương và hệ số nằm trong `day_def`/`route_def`.
- **Chỗ phải sửa thứ tự (FACT):** `turtle_world.gd:498` gọi `plan_day` **trước** quà sáng (`:505` chuồng tha trang bị, `:507` quái con tha gỗ đá), nên ô R và `mat` có thể lỗi thời. Chuyển xuống cạnh `trail_dawn`/trước `commit`, sau quà, và **chỉ tính khi `today.day != day()`** (mở lại game chạy `morning(true)` với đồ đã gồm quà).

### 4.3 Bản lưu và quay về code cũ

- Không tăng `schema_version`. `rua.today` đã tồn tại (đang là `{}`); khoá con mới, bản cũ bỏ qua.
- Code `.1` mở bản `.4`: sáng kế ghi `today = {}` đè lên (`plan_day` cũ trả `{}`); vô hại. Đồ, Lõi đã nhận là trong ví, không mất. Cần chạy `b43_quay_lui` hai chiều.
- `.4` mở bản `.3`: `today` rỗng hoặc khác ngày thì tính mới. Người đang chơi `.3` sẽ thấy dấu chân đổi từ "lối safe mọi ngày" sang theo bảng.
- `today` sai kiểu hoặc thiếu khoá: coi như chưa có, tính lại (bài học F-4323A-01).
- Không thêm điểm ghi giữa ngày: thưởng R, A đi cùng ảnh chụp sáng.

## 5. Test và cổng nghiệm thu

Test mới, viết đỏ trước: `test_b43_rot` (mục 1.4); `test_b43_reward`: tổng gỗ, đá, Lõi, đồ từng loại lối đúng bảng, không lối nào hơn mọi mặt trong 45 ngày, R không cho Lõi, A cho đúng 2 một lần, M đúng loại kho thiếu; về trễ/gục/tắt app trước và sau mốc ghi; tắt công tắc thì `day_def` trùng từng byte với bản trước `.4`.

Test cũ phải đổi kỳ vọng (ghi lý do từng chỗ, không nới):

| Chỗ | Đang đòi | Vì sao đổi |
|---|---|---|
| `test_rua.gd:213-236` | mọi ngày lối dữ máu ≥1,34, đồ 1,4–1,7, có rương | MD-28 |
| `test_rua.gd:120-121` | ngày 3 chọn thẻ thứ hai có rương, bao được 24 | ngày 3 là R (safe) / M (danger), rương không còn 12/12 |
| `test_rua.gd:243-247` | rương tới được ở cả hai lối ngày 6–12 | chỉ lối R có rương |
| `test_rua.gd:835` | sự kiện từ ngày 18 | chỉ khi duyệt MD-10 |
| `test_rua.gd:840-841` | lái buôn, làng hoang ở cả hai lối | chỉ khi duyệt MD-36 |
| `test_b43_map.gd:53` | `def.chest` thì `_special` có rương | giữ được; thêm kiểm ổ A, neo mới |
| `test_b43_tuyen.gd:40-45` | `_tong` so `mult`, `has("chest")` | thêm hệ số gỗ/đá vào dấu vân; kỳ vọng so bật/tắt khung giữ nguyên |
| `test_b43_khai.gd:41-42`, `:92` | số món văng ra bằng số ghi, lối `danger` đặc biệt | hệ số theo loại, không theo id lối |
| `test_rua.gd:155`, `test_b32.gd:24` | đi `danger` để có quái | rà lại, có thể không đổi |
| Test `.3` (dấu chân ở lối `safe` mọi ngày) | | MD-04; thêm ca dự phòng |

Dòng `:847` (bão tro ×1,5) giữ nguyên nhưng phải xanh với hệ số tách loại.

Cổng: các test trên xanh; regression đầy đủ một lần trên source cuối, 0 `SCRIPT ERROR`; `test_b43_dinh` < 700 cả sáu cự thú; `test_b43_map`, `test_b43_tuyen`; quay lui `.1`; bot bốn kiểu chơi 3 seed, không quảng cáo, không cửa hàng, **báo** số lần thua và kho gỗ, không tự chỉnh số; ảnh thẻ chọn đường ở mọi loại (tràn chữ).

## 6. Chia việc, công sức, rủi ro

Hai luồng sửa source; QA chạy song song, không sửa source.

| Bước | Ai | Việc | ESTIMATE (thời gian agent) |
|---|---|---|---|
| 0 | Lead | chốt MD; viết khung `plan_day`, khoá `today`, móc trong `turtle_world.gd`, hàm chữ ký | 20–30 phút |
| 1a | Luật/UI (worktree 1) | `tribe.gd`, `progress.gd`, `poi.json`, `route_screen.gd`, `turtle_hud.gd`, thoại | 60–100 phút |
| 1b | Bản đồ/POI (worktree 2) | `hunt_poi.gd`, `zones.gd`, `turtle_guide.gd`, neo | 40–70 phút |
| 1c | QA | `test_b43_rot`, `_reward`, bot | 40–60 phút |
| 2 | Lead | tích hợp, `test_rua.gd`, `save_store.gd`, regression, báo cáo | 60–90 phút |

Tổng ESTIMATE 3–5 giờ đồng hồ, độ tin thấp; không gồm chờ duyệt. Cơ sở: B4 cả hệ khoảng 3 giờ 15 (Master mục 14). 1b cần chữ ký `plan_day` của bước 0; phần hệ số gỗ/đá trong `zones.gd` cần `tribe.gd` xong.

| Rủi ro | Mức | Dấu hiệu | Đỡ |
|---|---|---|---|
| Bớt gỗ đá làm vùng 4–5 kẹt | Cao | bot thua nhiều, kho gỗ 0 | số nằm trong `poi.json`; báo, không tự chỉnh |
| Xem trước lệch bản đồ (`def` dựng khác `today`) | Cao | `test_b43_map` đỏ | một nguồn `today.kinds` |
| Tách id lối khỏi độ khó phá ngày 1, 3, vùng tự do (bố cục viết tay, `turtle.danger`) | Vừa | `test_rua` phần đầu | test từng nhánh `_day_def` |
| Đếm trùng Lõi (lợn thường + đầu đàn + mốc thú) | Vừa | Lõi vượt mô hình 120 | test tổng |
| R vô nghĩa so cửa hàng | Vừa | người chơi không chọn R | B5 |
| Chỉ dư 2 lượt trượt để đủ 14 con trước đêm vây | Vừa | bot D thiếu con ở ngày 43 | vẫn săn được từ 46 |

**Thứ tự cắt** khi quá phạm vi: MD-33 → neo riêng theo loại → MD-36 → MD-10 → icon mới (ghép icon có sẵn) → đầu lâu (giữ chữ, bỏ "An toàn/Nguy hiểm"). **Không cắt:** bảng luân phiên, thưởng theo loại, dự phòng D/R, xem trước khớp bản đồ, `trail=false` và công tắc tắt giữ hành vi cũ, test.
