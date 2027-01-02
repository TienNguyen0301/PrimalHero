# Agent D — Chiều sâu vũ khí, trang bị, kỹ năng, di vật, thú (02/01/2027)

Đọc mã ở `ph_b4x/bay/game` (đang có người sửa, số dòng có thể xê dịch). Không chạy Godot. Nhãn: **FACT** đọc trong mã/dữ liệu, **ĐỀ XUẤT**, **ƯỚC TÍNH**. Mọi con số hiệu ứng là số thử đầu, phải đo.

## 0. Kết luận

1. Cái người chơi "chọn" được hiện nay ít hơn vẻ ngoài: thẻ nét đưa ra theo thứ tự cố định; trang bị 1 món/ô; cự thú đến theo thứ tự; 14 con thú "dấu chân" đang tự về vì công tắc tắt.
2. **Bỏ** tinh thông dạng thanh kinh nghiệm. **Bỏ** mốc hành vi cộng dồn bậc 2/4/7 (b4x/04 §2, MD §8.1): trái ràng buộc "phép bậc không cộng dồn". Thay bằng **biến thể vũ khí** (chọn 1 trong 2).
3. **Gộp** di vật vào thẻ nét thành "thẻ cổ" (có được, có mất). Không dựng hệ thứ ba.
4. Thú: mỗi con một "liên kết" mở bằng một việc làm được, không thêm cấp.
5. Prototype đúng một thứ: **biến thể Ná và Lao** (4 mục).

Mỗi lớp trả lời một câu hỏi:

| Lớp | Câu hỏi | Số mang | Đổi ở đâu |
|---|---|---|---|
| Vũ khí | Tôi đánh bằng gì | 1 chính + 2 phụ | làng |
| Biến thể | Món này bắt tôi **chạy thế nào** | 1 mỗi loại | làng |
| Thẻ nét | **Lúc nào** tôi được thưởng | 3 ô | làng |
| Thẻ cổ (di vật) | Tôi **chịu mất gì** để được gì | tối đa 1 trong 3 ô | làng |
| Liên kết thú | Đi săn **di chuyển** được thêm kiểu gì | theo con đang cưỡi | làng |
| Trang bị | Tôi to số đến đâu | 4 ô | không phải build, giữ nguyên |

## 1. Audit

| Hệ | Người chơi chọn được gì | Có từ ngày (lịch B4X) | Chưa khai thác / chỉ cộng số | Dẫn |
|---|---|---|---|---|
| Vũ khí 6 loại × 8 bậc | món chính, 2 phụ | Ná 1, Lao 2, Cung 8, Boomerang ~11, Ống thổi 16, Nỏ 28 | chỉ Ná (đang chạy) và Lao (đứng) có thế đánh; 4 loại còn lại chạy như nhau. Cấp 1–10 thuần số | `weapons.json` fam_rule.unlock; `stance.gd:13`; `progress.gd:117` |
| Kỹ năng 6 | chỉ chọn nâng cái nào (1 điểm/đêm giữ được, tối đa 5) | đi theo vũ khí chính, Sỏi có từ ngày 1 | nâng = +25% sát thương, -6% hồi: thuần số. Không đổi được dạng | `skills.json`; `progress.gd:86,90,359`; `combat_controller.gd:136,148` |
| Thẻ nét | 8 thẻ, mang 3 | ngày 1; 3 ngày đầu lần nào cũng nét, sau đó cách một cấp | `choices()` lấy 3 thẻ **đầu tiên chưa có** theo `order`: không ngẫu nhiên, học hết 8 là xong. Còn 10/18 thẻ. Chỉ Phá đòn gắn vũ khí | `traits.gd:4,12`; `trait_screen.gd:9`; `traits.json` |
| Thẻ số (9 loại) | chọn 1/3 | cấp chẵn | thuần số | `progression.json` upgrades; `progress.gd:141` |
| Trang bị 4 ô × 8 bậc | mặc/tháo | rơi từ quái, rương | **1 dòng món mỗi ô**: "mặc tốt nhất" luôn đúng. Thuần số | `gear.json` rua; `progress.gd:343` |
| Thú cưỡi 21 con | cưỡi con nào | cần Chuồng (mở sau trùm ngày 7; MD §6 đặt ngày 10) | cấp thú dùng chung; cú húc ít trúng vì súng hạ trước (Y_TUONG_THU_CUOI §6); `poi.on.trail=false` nên 14 con đủ điều kiện là tự về, **không có khoảnh khắc thuần thú**; 14 perk đã viết nhưng phần lớn chỉ thêm sát thương húc | `mounts.json`; `poi.json`; `tribe.gd:510-514`; `progress.gd:64,636`; `mount_perk.gd:82` |
| Dấu chân, mạch, rương, đầu đàn lớn | chọn lối | đang **tắt cả 4** | mã sẵn (`HuntPoi`), dùng được cho săn tinh anh và thử thách của Agent C | `hunt_poi.gd:28-66`; `poi.json` |
| Đồ cự thú 8 món, 4 ô | **có chọn thật**: mai gai/mai khiên, mũ sừng/vương miện | ngày 3 đến 26 | chỉ tác dụng ban đêm; đây là hệ build tốt nhất đang có, giữ nguyên | `tgear.json` |
| Cự thú 6 | không chọn, dọn theo thứ tự trùm | sau mỗi trùm | khác nhau ở phép đêm; không cho quay lại con cũ | `beast.gd:17`; `beasts.json` |
| Người đi săn 5 | chọn mỗi sáng | ngày 11 | khác nhẹ: +15% món hợp; Mèo/Vèo nhanh hơn, Gầm thêm máu. Có đánh đổi hay: đi săn thì bỏ việc ở công trình | `turtle.json` heroes; `unlocks.json` swap; `tribe.gd:448,580` |

"Chờ lâu mới có kỹ năng hay": kỹ năng có ngay, nhưng **dạng** kỹ năng/đòn mới gắn với vũ khí, nên Nỏ tới ngày 28. Người chơi Ná từ ngày 3 đến 40 không có cách đánh mới nào ngoài thẻ.

## 2. (a) Biến thể vũ khí

**Luật**
- Mỗi loại 2 biến thể, dùng tối đa 1; "Gốc" luôn chọn lại được. Đổi miễn phí ở làng, không đổi giữa trận.
- Chỉ chạy khi món ở ô chính (giống luật thế đánh).
- Không gắn với bậc, không cộng dồn; phép bậc giữ nguyên.
- Không có XP tinh thông. "Tinh thông" = làm được **một việc** bằng loại đó thì mở biến thể.

**Cách nhận:** biến thể A mở bằng việc làm trong ngày săn thường (đếm trong một chuyến); biến thể B mở ở **thử thách bộ lạc** của Agent C (sân 60 giây, chơi lại được, chỉ thưởng lần đầu). Chưa có thử thách thì B cũng dùng việc làm.

| Mã | Tên | Hiệu ứng đo được | Đổi cách chạy | Việc mở |
|---|---|---|---|---|
| N1 | Sỏi đôi | chạy ≥1 s: 2 viên vào 2 con, mỗi viên 55%; đứng: nhịp -15% | không bao giờ dừng, chạy vòng quanh đàn | hạ 20 con lúc đang chạy |
| N2 | Sỏi nạp | đang chạy không bắn, nạp 1 viên/0,6 s (tối đa 4); dừng thì xả hết trong 0,4 s | chạy rồi phanh | hạ 3 con trong 1 giây |
| L1 | Lao chông | ném nặng cắm lại 3 s, quái đi qua mất 30% đòn lao (1 lần/con); đòn thường -15% | ném xong chạy vòng cho đàn dẫm qua | 3 lần một lao nặng trúng ≥3 con |
| L2 | Lao phanh | chạy ≥1 s rồi dừng: ném nặng ngay, không chờ 0,6 s, nhưng chỉ ×1,5 | giật cần liên tục | 10 lần ném nặng trúng |
| C1 | Tên xâu | mỗi con xuyên qua +25%; con đầu -15% | kéo quái thành hàng rồi quay lại | một tên trúng 2 con, 15 lần |
| C2 | Tên xoè | 3 tên xoè mỗi tên 45%, không xuyên | đứng giữa vòng vây | hạ 10 con trong vòng 3 m |
| X1 | Tên ép | hất vào vách/đá: choáng 1 s, +30%; không đập gì: -10% | đi vòng để vật cản ở sau lưng quái | ép 10 con vào đá |
| X2 | Nỏ sát | trong 3 m ×1,3; ngoài 3 m ×0,8 | lao vào rồi rút | hạ 15 con trong 3 m |
| B1 | Về nặng | lượt đi 60%, lượt về 160% | đi ngang lái đường về qua đàn | lượt về trúng 30 lần |
| B2 | Quỹ quanh | không bay đi: quay quanh hero 1,2 s, bán kính 2,5 m | chạy xuyên mép đàn | hạ 10 con trong 2,5 m |
| O1 | Vệt độc | đang chạy rắc mây độc mỗi 1,2 s (2 s); phi tiêu -25% | chạy vòng, dắt đàn qua vệt | 5 con chết vì độc khi đang chạy |
| O2 | Độc dồn | cùng một con: tầng độc lên nhanh gấp đôi; không lây | bám một con, né mấy con khác | 5 đầu đàn dính đủ tầng |

**Chống trội:** mỗi biến thể có một giá; DPS một mục tiêu và đàn 5 con đo bằng `tests/do_dem.gd` phải trong ±10% so với Gốc **ở thế chạy đúng của nó**; không biến thể nào hơn Gốc ở cả hai phép đo; kỹ năng, nội tại, phép bậc không đổi.

**Nối mã:** `weapons.json` fam thêm `variants`; đọc ở `stance.gd` (kind/take), `combat_controller.gd:45,113` (nhịp, số viên, nạp), `projectile.gd:162,247` (xuyên, lượt về, đập vách); đếm việc ở `projectile.gd:247` và `enemy.gd` lúc gục; chọn ở thẻ vũ khí `kit_screen.gd:187` (`_info`, đặt cạnh khối kỹ năng).
**Lưu:** `rua.variant = {"sling": "N1"}`, `rua.deeds = {"N1": true}` (thêm mẫu kiểu ở `save_store.gd:235`; thiếu khoá = Gốc; schema vẫn 3). Bộ đếm chỉ giữ trong chuyến, không lưu dở.
**Asset:** 12 icon nhỏ (ChatGPT), vệt độc và chông dùng hiệu ứng/model sẵn; theo skill `primalhero-vfx`.
**Giá (ƯỚC TÍNH):** khung 5 h + mỗi biến thể 1,5–2,5 h + đo 4 h = 30–35 h đủ 12; 12 h cho 4.

## 3. (b) Di vật = thẻ cổ

**Luật**
- Nằm chung `traits.json` với `"old": true`, chiếm một trong 3 ô; **tối đa 1 thẻ cổ**. Viền khác màu, hai icon "được / mất".
- Không xuất hiện ở lượt lên cấp. Chỉ lấy ở **di tích ngắn** (Agent C): rương cuối đưa 2 thẻ, chọn 1. Di tích chơi lại được nhưng hết thẻ thì cho thưởng thường (không thêm tiền tệ).
- Đây cũng là chỗ sửa `choices()`: sau thẻ thứ 3, nên đưa 3 thẻ xáo theo hạt giống của bản lưu thay vì theo thứ tự.

| # | Tên | Được | Mất | Đổi cách chạy |
|---|---|---|---|---|
| 1 | Trống trận | ≥4 quái trong 4 m: kỹ năng hồi nhanh 35% | ít hơn thì chậm 20% | gom đàn quanh mình |
| 2 | Mặt nạ đá | đứng yên: giáp +30 | đang chạy: giáp 0 | đứng chịu, đi đúng lúc |
| 3 | Vuốt cổ | quái trong 3 m +30% | xa hơn -15% | áp sát |
| 4 | Mắt cú | quái xa hơn 5 m +30% | gần hơn 3 m -15% | giữ khoảng cách |
| 5 | Tim than | đòn đầu vào con còn đầy máu +50% | các đòn sau -10% | đổi mục tiêu liên tục |
| 6 | Xương rỗng | chạy nhanh +15% | máu tối đa -25% | né tất cả |
| 7 | Vỏ ốc gọi | kỹ năng +40% | không tự tung, phải chạm nút sẵn có | tự canh thời điểm |
| 8 | Chuỗi răng | mỗi con hạ trong 2 s: nhịp +5%, tối đa +30% | trúng đòn mất hết | chạy từ đàn này sang đàn kia |
| 9 | Đá phản | trúng đòn: hất quái trong 2,5 m (hồi 6 s) | nhịp -10% | dám đi xuyên vòng vây |
| 10 | Đèn lều | ban đêm đứng gần lều ×1,3 | ban ngày -10% | giữ một chỗ về đêm |

**Chống trội:** ngân sách mỗi thẻ: phần được có điều kiện, phần mất luôn đo được; không cái nào đụng kinh tế (gỗ, đá, Vỏ Sò, rơi đồ). Vỏ ốc gọi không đề xuất cho người bật ưa tự động: ghi rõ bằng icon ngón tay.
**Nối mã:** `traits.gd` (`damage_mult`, lọc `old` khỏi `choices`, chặn 2 thẻ cổ trong `wear`/`take`), `combat_controller.gd:136,179-193`, `kit_screen.gd:54-79`.
**Lưu:** không khoá mới, dùng `rua.traits`; `save_store.gd:247` đã lọc id lạ.
**Asset:** 10 icon; di tích do Agent C. **Giá:** 12–16 h (không tính di tích).
**Nói thẳng:** nếu Agent C không làm di tích thì **bỏ thẻ cổ**, chỉ làm 10 thẻ nét còn lại. Di vật không có nơi lấy riêng thì chỉ là thẻ nét đổi tên.

## 4. (c) Liên kết thú đồng hành

**Luật**
- Mỗi con một liên kết: làm một việc khi đang cưỡi con đó thì mở, vĩnh viễn. Không thanh thân mật, không thức ăn, không cấp mới (cấp vẫn dùng chung).
- Chỉ chạy khi cưỡi con đó. Đếm trong chuyến, đạt là nhận ngay.
- Thuần thú: **đề xuất bật lại `poi.on.trail`** và gắn "săn thú tinh anh" vào dấu chân (đã có ba vết, lồng, bầy canh). Việc này đổi tiến trình (thú không còn tự về) nên **cần chủ dự án duyệt**; thú đã có giữ nguyên (`_herd_in`).

| Thú (bậc) | Việc mở | Liên kết | Đổi cách chạy | Sớm nhất |
|---|---|---|---|---|
| Lợn Gai (1) | húc 20 lần | húc làm vỡ giáp đá | lao thẳng vào con giáp thay vì dụ vào vách | ~8–10 |
| Đà Điểu Lá (1) | cưỡi chạy liền 10 s, 3 lần | chạy ≥2 s thì đi xuyên quái thường, không bị kẹt | cắt ngang đàn | ~10 |
| Thằn Lằn Gió (2) | né sát 5 vùng đỏ | né sát xong: +20% tốc 2 s | chủ động sát mép vùng đỏ | ~10–12 |
| Linh Cẩu Xương (2) | 10 cú húc đầu | con bị húc thành mục tiêu ưu tiên 3 s | chọn con cần bắn bằng cách đâm vào | ~10–12 |
| Chim Mỏ Sọ (2) | mổ 30 lần khi đứng | đứng ≥1 s: chim đỡ đạn ném phía trước | đứng được trước khỉ | ~12 |
| Gấu Băng (3) | làm chậm 30 con | húc con đang chậm: đứng hình 1 s (hồi 6 s) | đâm con bị chậm | ~11 |
| Tê Giác Con (4) | húc 5 con vào vật cản | chạy thẳng 2 s: húc không khựng | vạch đường thẳng | ~16 |
| Linh Dương Sấm (4) | sét giật 30 lần | đầy đà rồi bẻ lái gắt: phóng sét quanh mình | chạy zíc zắc | ~16 |
| Cáo Than (5) | vệt lửa đốt 20 con | vệt khép thành vòng: quái trong vòng bốc cháy | chạy khoanh đàn | ~21 |
| Nghê Ngọc (7) | đỡ hộ 10 đòn | lá chắn vỡ thì hất quái trong 3 m | cố ý ăn đòn để mở đường | ~33 |

**Chống trội:** chỉ thêm kiểu di chuyển hoặc khống chế, không nhân sát thương; con bậc thấp có liên kết mạnh về cơ động để còn lý do cưỡi.
**Nối mã:** `mounts.json` thêm `bond`; `mount_perk.gd:33,82`; đọc `player`/`Telegraph` như thẻ Né sát; chữ và nút ở `kit_screen.gd:190`. **Lưu:** `rua.bond = {"boar": true}`.
**Asset:** không model mới; 10 icon. **Giá:** khung 4 h + 1–2 h mỗi con = 16–22 h.
**Rủi ro:** liên kết dựa vào húc chỉ đáng nếu người chơi chịu đâm vào quái, ngược thói đứng xa bắn. Phải chơi thử.

## 5. Chấm (1 thấp, 5 cao; "chi phí" và "ảnh hưởng xấu": 5 là tệ nhất)

| Nhóm | Hấp dẫn | Giữ chân | Chi phí | Tái dùng asset | Ảnh hưởng xấu | Phán |
|---|---|---|---|---|---|---|
| Biến thể vũ khí | 5 | 4 | 3 | 5 | 3 (phải đo) | MUST |
| Tinh thông dạng XP | 2 | 2 | 3 | 5 | 3 (thêm cày) | BỎ |
| Thẻ cổ (gộp) | 4 | 4 | 2 | 5 | 2 | SHOULD, phụ thuộc di tích |
| Liên kết thú | 3 | 4 | 3 | 5 | 2 | SHOULD |
| 10 thẻ nét còn lại | 3 | 3 | 2 | 5 | 2 | SHOULD |
| Dòng trang bị mới | 2 | 2 | 5 | 2 | 3 | BỎ |
| Đổi cự thú tuỳ ý | 3 | 2 | 4 | 5 | 4 (đụng bố trí làng) | COULD |

## 6. Sáu build mẫu

Ngày là ƯỚC TÍNH theo lịch B4X; thẻ cổ tính từ khi di tích mở (giả định ngày 9, sau trùm đầu); thẻ số phụ thuộc cấp.

| Build | Vũ khí + kỹ năng | Biến thể + thẻ + cổ | Thú | Cách chạy | Sớm nhất |
|---|---|---|---|---|---|
| **Gió Cuốn** | Ná + Sỏi khổng lồ | Sỏi đôi + Đà chạy, Né sát, Vét đồ | Thằn Lằn Gió | chạy vòng không dừng, lướt sát vùng đỏ, vét đồ để hồi chiêu | lõi ngày 3; đủ thú ~12 |
| **Thợ Bẫy** | Lao + Rừng lao | Lao chông + Đứng vững, Phá đòn + Mặt nạ đá | Chim Mỏ Sọ | đứng ném, đi một bước cho đàn dẫm chông | lõi ngày 4; đủ ~12 |
| **Đốt Rạp** | Lao + Rừng lao | Lao phanh + Nổ xác, Choáng lan + Chuỗi răng | Lợn Gai | giật phanh liên tục giữa đàn, dây chuyền nổ | lõi ngày 4; đủ ~10 |
| **Xâu Cá** | Cung + Mưa tên | Tên xâu + Đà chạy + Mắt cú | Đà Điểu Lá | chạy xa kéo hàng, quay lại bắn một phát to | ngày 8–10 |
| **Xoáy Lưng** | Boomerang + Vòng xoáy | Về nặng + Né sát, Giữ lều + Đá phản | Linh Cẩu Xương | đi ngang, lái lượt về; đâm để đánh dấu | ngày 11–12 |
| **Khói Giữ Làng** | Ống thổi + Ba hơi độc | Vệt độc + Giữ lều, Nổ xác + Đèn lều | Cáo Than | ngày khoanh vòng lửa và độc; đêm quanh lều | ngày 16; đủ ~21 |

## 7. Prototype trước: biến thể Ná và Lao

**Vì sao:** thấy được từ ngày 3; đổi đúng "cách chạy"; không cần map, model, hoạt động của agent khác; Ná và Lao đã có thế đánh nên chỉ mở rộng `stance.gd`.

**Bản tối thiểu**
1. N1, N2, L1, L2 và "Gốc"; mở bằng việc làm trong chuyến (cột cuối bảng mục 2).
2. Đạt việc: đồ vật bay ra, chữ tên ngắn, một mũi tên tới bàn chế tạo.
3. Ở thẻ vũ khí: ba ô tròn (Gốc, A, B); ô khoá hiện icon việc cần làm và số đếm.
4. Cờ tắt `b4x.on.variant`; bản lưu cũ không có khoá thì y như hôm nay.
5. Ngoài phạm vi: thử thách bộ lạc, thẻ cổ, liên kết thú, 8 biến thể còn lại.

**Đạt khi:** người chơi thử đổi biến thể và kể được mình chạy khác ra sao mà không đọc mô tả; DPS đo trong ±10%; ngày 1–7 không đổi khi giữ "Gốc". Việc mở biến thể chỉ bắt đầu hiện **từ ngày 3**, nhưng vẫn là thêm vào vùng đã nghiệm thu: cần duyệt, nếu không thì mở từ ngày 8.

**Giá:** 12–16 h agent gồm đo và test.

## 8. Cần chủ dự án quyết
1. Bỏ mốc cộng dồn bậc 2/4/7, thay bằng biến thể?
2. Biến thể hiện từ ngày 3 hay 8?
3. Bật lại dấu chân (`poi.on.trail`) cho săn thú tinh anh?
4. Mang 3 thẻ (mã) hay 4 (b4x/04 §3.3)? Đề xuất giữ 3.

**Chưa chắc:** N2 (dừng mới bắn) và L2 có bị thấy phiền với một ngón không; mốc "đứng" của Lao vốn đã là rủi ro (b4x/04 §7); ngày mở chuồng và từng thú mới suy từ dữ liệu, chưa chạy game.
