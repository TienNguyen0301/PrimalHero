# Ý tưởng bộ vũ khí: 6 loại × 8 bậc
Lập ngày 28/12/2026, **đã làm vào game cùng ngày** (chưa đưa lên bản thử). Số thật nằm ở `tools/vu_khi.py`, hình ở `concepts/v10`, ảnh chụp trong game ở `concepts/v10/xem`. Mục có dấu ★ là tôi tự thêm, ngoài lời bạn dặn.

Bạn đã chốt: chia theo loại vũ khí, đủ 8 bậc như XP Hero, tiến hoá thay cho ghép, ô chính và ô phụ lắp lẫn nhau, kỹ năng theo vũ khí chứ không theo hero.

Đổi ngày 28/12/2026: bỏ hệ sao (10 cấp 1 sao, tối đa 3 sao) theo góp ý, chuyển sang **10 cấp lên 1 bậc**.

## 1. Cơ chế nâng bậc
**Mỗi bậc có 10 cấp. Đủ cấp 10 thì tiến hoá lên bậc sau, về cấp 1.** Cả đời một món là 8 bậc × 10 cấp = 80 cấp. Trên ô đồ ghi "Bậc 3 · Cấp 4/10".

| Bước | Điều kiện | Được gì |
|---|---|---|
| Cấp 1 → 9 | Vỏ Sò | Mỗi cấp +2,5% sát thương ★ |
| Tới cấp 5 | Tự có | Hoa văn sáng lên, đạn có vệt màu ★ (hiệu ứng trong game, không cần hình mới) |
| Cấp 9 → 10 | Vỏ Sò | Nút Nâng cấp đổi thành nút **Tiến hoá** |
| Tiến hoá | Lõi Thú, và đã hạ trùm mở bậc đó ★ | Hình mới, hiệu ứng mới, +10% so với món cấp 10 cũ ★ |

- **Không bao giờ yếu đi:** món cấp 1 bậc sau mạnh hơn món cấp 10 bậc trước 10%.
- **Không mất gì khi tiến hoá:** cấp kỹ năng giữ nguyên, tiến hoá luôn thành công, không có may rủi.
- **Chặn bằng trùm ★:** chưa hạ trùm thì món dừng ở cấp 10. Nút vẫn bấm được và báo "Hạ Bọ chúa để lên bậc 3".
- **Lõi Thú ★:** trùm cho đủ để tiến hoá ngay một món. Hai món phụ thì gom thêm từ đầu đàn, rương, hoặc nhặt trùng vũ khí.
- Mỗi loại người chơi chỉ có **một món**, món đó lớn dần từ bậc 1 tới bậc 8.
- Loại nhặt được muộn thì vào thẳng bậc thấp hơn bậc đang mở một bậc, khỏi nuôi lại từ đầu ★.

## 2. Tám bậc
Tám bậc mở theo 8 mốc trùm của 45 ngày. Cùng bậc thì cả 6 loại cùng chất liệu, nhìn là biết một bộ.

| Bậc | Tên bộ | Màu khung | Mở khi ★ | Chất liệu | Hiệu ứng đòn đánh ★ |
|---|---|---|---|---|---|
| 1 | Gỗ Đá | Xám | Từ đầu | Gỗ thô, đá cuội, dây thừng | Không |
| 2 | Xương | Lục | Hạ Vua Sừng Đá, ngày 5 | Xương thú, răng nanh, da | Hất văng nhẹ |
| 3 | Pha Lê | Lam | Hạ Bọ chúa, ngày 9 | Pha lê băng xanh trong | Làm chậm |
| 4 | Sừng Sét | Tím | Hạ Thạch Vương, ngày 13 | Sừng đen tím, tia sét vàng | Giật lan 3 con |
| 5 | Than Lửa | Cam | Trùm giữa vùng 3, ngày 19 | Gỗ cháy, than hồng, lông vũ lửa | Đốt cháy |
| 6 | Nham Thạch | Đỏ | Hạ Gùm, ngày 25 | Bazan nứt, dung nham chảy | Nổ rộng, để lại đất nóng |
| 7 | Ngọc Cổ | Xanh ngọc | Trùm giữa vùng 4, ngày 33 | Đồng xanh cổ, ngọc lục, mặt nạ thần | Bắn kèm một viên ngọc tự tìm quái |
| 8 | Cự Thú | Hồng vàng | Hạ Hoả Gầm, ngày 40 | Vàng, ngà, một phần thân cự thú | Cứ 6 phát, hồn cự thú lao ra một lần |

Bậc 8 mỗi loại mang hồn của một cự thú trong game ★: Ná là Cụ Rùa, Cung là Hươu Thần, Nỏ là Ba Sừng, Lao là Ma Mút, Ống thổi là Rồng Sấm, Boomerang là Tê Tê.

## 3. Đổi ngoại hình
Mỗi bậc một hình riêng, đổi hẳn dáng chứ không chỉ đổi màu: 48 món là 48 hình. Trong một bậc, từ cấp 5 món sáng lên bằng hiệu ứng.

## 4. Bốn mươi tám món

### Ná: bắn nhanh, từng con một
| Bậc | Tên | Dáng chính | Bộ phận nổi bật | Điểm nhấn |
|---|---|---|---|---|
| 1 | Ná Gỗ | Chạc cây, dây da, sỏi | Chạc thứ ba | Lá non mọc trên chạc, sỏi bay quanh |
| 2 | Ná Hàm Thú | Hàm dưới của thú làm chạc | Hai răng nanh chĩa ra | Mắt sọ sáng xanh |
| 3 | Ná Băng Nhũ | Hai nhánh nhũ băng | Gai pha lê dọc chạc | Bông tuyết xoay giữa chạc |
| 4 | Ná Sừng Đôi | Cặp sừng cong ôm viên đá sét | Sừng dài chẻ đôi | Tia sét nối hai đầu sừng |
| 5 | Ná Than Hồng | Chạc cây cháy dở, dây xích nhỏ | Cánh lông vũ lửa | Dây ná thành dải lửa |
| 6 | Ná Miệng Núi | Chạc bazan, giữa là miệng núi lửa | Hai cột đá phun | Dung nham chảy ngược lên đầu chạc |
| 7 | Ná Mặt Nạ | Mặt nạ thần bằng đồng, hai tay giơ dây | Vương miện lông vũ đồng | Ba viên ngọc quay quanh |
| 8 | Ná Cụ Rùa | Đầu và hai chân trước của rùa làm chạc | Mai rùa thành khiên nhỏ | Hồn Cụ Rùa sau lưng, đạn là mai xoay |

### Cung: nhanh, xa, xuyên quái
| Bậc | Tên | Dáng chính | Bộ phận nổi bật | Điểm nhấn |
|---|---|---|---|---|
| 1 | Cung Cành Cây | Cành cong, dây thừng | Cành phụ có lá | Dây leo nở hoa |
| 2 | Cung Xương Sườn | Hai xương sườn ghép | Gai xương ngoài cánh | Đốt sống bay thành vòng |
| 3 | Cung Băng | Cánh cung pha lê | Cánh thứ hai chồng ngoài | Tên băng tự hiện, sương rơi |
| 4 | Cung Sừng Sét | Sừng đen bọc vàng | Mũi sừng chẻ nhánh | Dây cung thành tia sét |
| 5 | Cung Phượng Tro | Cánh cung hình đôi cánh than | Lông đuôi dài | Đôi cánh cháy rực |
| 6 | Cung Lưỡi Dung Nham | Hai lưỡi bazan cong | Răng cưa nóng đỏ | Dung nham chảy giữa hai lưỡi |
| 7 | Cung Trăng Ngọc | Vành trăng khuyết đồng khảm ngọc | Vành trăng nhỏ lồng trong | Hai vành trăng tự xoay |
| 8 | Cung Hươu Thần | Cặp gạc hươu vàng | Gạc toả nhánh, đâm chồi | Hồn Hươu Thần, tên là nhành cây sáng |

### Nỏ: chậm, nặng, hất văng cả đám
| Bậc | Tên | Dáng chính | Bộ phận nổi bật | Điểm nhấn |
|---|---|---|---|---|
| 1 | Nỏ Gỗ | Khúc gỗ, cánh tre | Bệ tì vai | Hai mũi tên nạp sẵn |
| 2 | Nỏ Xương | Cánh xương đùi, thân gỗ | Sọ thú ở đầu nỏ | Hàm sọ há ra khi bắn |
| 3 | Nỏ Pha Lê | Cánh băng, rãnh trong suốt | Cụm pha lê sau báng | Mũi tên băng khổng lồ |
| 4 | Nỏ Trống Sấm | Trống da gắn hai sừng | Trống thứ hai | Mặt trống đánh ra vòng sét |
| 5 | Nỏ Thần Lửa | Ba rãnh tên, lõi than | Năm rãnh xoè quạt | Cả chùm tên bốc lửa |
| 6 | Nỏ Núi Lửa | Thân bazan, cánh nứt đỏ | Ống khói hai bên | Phun khói và tàn lửa |
| 7 | Nỏ Thần Điện | Đền đồng thu nhỏ, cột ngọc | Tầng đền thứ hai | Cửa đền mở, ánh ngọc rọi ra |
| 8 | Nỏ Ba Sừng | Diềm cổ Ba Sừng làm cánh | Ba sừng vàng ở đầu nỏ | Hồn Ba Sừng húc theo mũi tên |

### Lao: chậm, cắm xuống gây sát thương vùng
| Bậc | Tên | Dáng chính | Bộ phận nổi bật | Điểm nhấn |
|---|---|---|---|---|
| 1 | Lao Đá | Gậy buộc mũi đá | Mũi đá hai tầng | Lông chim, đá vụn bay quanh |
| 2 | Lao Nanh | Mũi là nanh lớn | Ba nanh chụm | Khớp xương tự siết |
| 3 | Lao Băng | Mũi pha lê dài | Cánh băng hai bên | Hơi lạnh cuộn quanh cán |
| 4 | Lao Lôi | Cán sừng xoắn, mũi hình tia sét | Hai mũi phụ | Cả cây thành tia sét |
| 5 | Lao Lửa | Mũi than hồng buộc thừng | Đuôi lông vũ lửa | Mũi lao thành ngọn đuốc |
| 6 | Lao Địa Tâm | Mũi bazan như mũi khoan | Vòng đá quanh mũi | Vòng đá xoay, nhỏ dung nham |
| 7 | Lao Tế Thần | Lao đồng, đầu chim thần | Đôi cánh đồng | Đầu chim mở mắt ngọc |
| 8 | Lao Ma Mút | Một chiếc ngà cong bọc vàng | Hai ngà ôm nhau | Hồn Ma Mút giẫm xuống chỗ lao cắm |

### Ống thổi: độc lan, giữ chân cả bầy
Loại này luôn có độc, cộng thêm hiệu ứng của bậc.

| Bậc | Tên | Dáng chính | Bộ phận nổi bật | Điểm nhấn |
|---|---|---|---|---|
| 1 | Ống Tre | Ống tre, phi tiêu gai | Túi phi tiêu da | Khói xanh ở miệng ống |
| 2 | Ống Xương Rỗng | Xương rỗng, đầu rắn | Hai nanh rắn | Lưỡi rắn thè, độc nhỏ giọt |
| 3 | Ống Nấm Băng | Ống pha lê, nấm xanh lạnh | Chùm nấm dọc ống | Bào tử tuyết bay quanh |
| 4 | Ống Sét Cóc | Ống sừng, túi hình con cóc tím | Túi cóc phồng đôi | Túi giật điện khi thổi |
| 5 | Ống Khói Lửa | Ống tre cháy xém, nõ điếu | Hai miệng ống | Khói đỏ cuộn thành rắn |
| 6 | Ống Lưu Huỳnh | Ống bazan, miệng phun vàng xanh | Ba lỗ thông hơi | Hơi độc sôi trào |
| 7 | Ống Sáo Cổ | Sáo đồng khảm ngọc | Dãy sáo năm ống | Nốt nhạc ngọc bay ra |
| 8 | Ống Rồng Sấm | Cổ và đầu rồng vàng | Gai lưng rồng | Hồn Rồng Sấm phun hơi thở độc |

### Boomerang: bay vòng, trúng cả lượt đi lẫn lượt về
| Bậc | Tên | Dáng chính | Bộ phận nổi bật | Điểm nhấn |
|---|---|---|---|---|
| 1 | Boomerang Gỗ | Khúc gỗ cong | Hai mép gắn đá mài | Vệt lá bay theo |
| 2 | Boomerang Xương | Xương cong, đầu bọc da | Răng cưa bằng răng thú | Mảnh xương quay theo |
| 3 | Boomerang Băng | Lưỡi pha lê chữ V | Cánh thứ ba | Đĩa tuyết xoay quanh |
| 4 | Boomerang Rìu Sấm | Hai lưỡi rìu sừng ghép lưng | Bốn lưỡi | Quay thành vòng sét |
| 5 | Boomerang Cánh Lửa | Cánh chim lửa gập | Hai cánh xoè | Vòng lửa khép kín |
| 6 | Boomerang Lưỡi Núi | Lưỡi bazan nứt đỏ | Gai đá quanh mép | Văng giọt dung nham |
| 7 | Boomerang Nhật Thực | Vành mặt trời đồng khuyết | Tia nắng quanh vành | Lõi ngọc trôi ở giữa |
| 8 | Boomerang Tê Tê | Tê Tê vàng cuộn cong | Vảy dựng thành lưỡi | Hồn Tê Tê cuộn tròn lăn theo |

## 5. Ô chính và ô phụ
Món nào cũng lắp được cả 3 ô, nhưng mỗi ô phải khác loại.

- **Ô chính:** cầm trên tay, đánh đủ nhịp, dùng kỹ năng chủ động ★.
- **Hai ô phụ:** tự đánh thưa hơn, chỉ góp nội tại ★.

## 6. Kỹ năng theo vũ khí
Mỗi loại có một chủ động và một nội tại. Kỹ năng bắn ra đúng vũ khí hoặc đạn của loại đó, đúng hình của bậc đang cầm, dính hiệu ứng của bậc và mạnh theo cấp vũ khí ★. Không mượn hiệu ứng của loại khác (đổi ngày 28/12/2026).

| Loại | Chủ động | Nội tại ★ |
|---|---|---|
| Ná | Sỏi khổng lồ: bắn thẳng viên sỏi to vào giữa bầy, vỡ thành sỏi nhỏ ghim vào từng con | Phát thứ 5 làm choáng |
| Cung | Mưa tên: bắn một chùm lên trời, tên rơi liên tiếp chỗ đông | Tên xuyên thêm 1 con |
| Nỏ | Loạt tên xuyên: 6 tên nỏ to bắn liền, xuyên cả hàng và đẩy lùi | Hất văng xa hơn |
| Lao | Rừng lao: ném một bó lên trời, 6 cây lao cắm xuống, ghim chân quái | Đau hơn với đầu đàn và trùm |
| Ống thổi | Ba hơi độc: 3 chùm phi tiêu xoè quạt, hơi cuối để lại khói độc | Quái dính độc chết thì lây sang con bên |
| Boomerang | Vòng xoáy boomerang: 3 boomerang bay vòng quanh mình 4,5 giây | Lượt bay về đau hơn |

- Kỹ năng nằm trong thẻ của vũ khí: bấm vào vũ khí là xem và nâng ngay, không có tab Kỹ năng riêng. Ô kỹ năng cạnh hero mở thẻ của vũ khí chính.
- Điểm kỹ năng mỗi đêm dùng để nâng kỹ năng của loại vũ khí, cấp 1–5. Tiến hoá không làm mất cấp kỹ năng.
- Hero chỉ còn chỉ số riêng, thêm 15% sát thương khi ô chính là loại hợp mình ★. Đề xuất: Róc hợp Ná, Bụp hợp Lao, Mèo hợp Boomerang, Vèo hợp Cung, Gầm hợp Nỏ.

## 7. Cân bằng
Đo ngày 28/12/2026: bot chơi vùng 1, vùng 3 và vùng 5. Các ngày ở giữa là ước lượng.

### Vì sao bỏ sao
| | 3 sao rồi mới lên bậc | 10 cấp lên 1 bậc |
|---|---|---|
| Số cấp mỗi món | 240 | **80** |
| Số cấp cho 3 món đang mang | 720 | **240** |
| Vỏ Sò có cho mỗi cấp (cả game kiếm khoảng 9.400, để một nửa cho vũ khí) | khoảng 6 | **khoảng 20** |
| Số hình phải vẽ, chưa kể đạn | 192 | **48** |

### Sức mạnh
- Một bậc mạnh gấp khoảng **1,35 lần** bậc trước. Từ bậc 1 tới bậc 8 là khoảng **8 lần**.
- Vũ khí hiện nay chỉ mạnh lên khoảng 3 lần từ ngày 5 tới ngày 45, và máu quái đang cân theo mức đó. Nếu giữ nguyên máu quái thì cuối game sẽ quá dễ.
- Cách bù: **mỗi lần mở bậc mới, quái và trùm thêm khoảng 15% máu**, tới bậc 8 là khoảng 2,7 lần.
- Nhờ chặn bằng trùm, người cày nhiều cũng chỉ hơn mức chuẩn trong phạm vi một bậc. Người chậm một bậc vẫn đánh được; chậm hai bậc (yếu hơn khoảng 1,8 lần) thì khó, nên cần Lõi Thú và giá bậc thấp rẻ để đuổi kịp.

### Giá mỗi cấp, điểm xuất phát ★
| Bậc | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---|---|---|---|---|---|---|---|
| Bắt đầu từ ngày | 1 | 5 | 9 | 13 | 19 | 25 | 33 | 40 |
| Vỏ Sò mỗi cấp | 8 | 10 | 12 | 20 | 24 | 32 | 34 | 34 |

Giá này để đủ nâng 3 món theo kịp trùm khi dùng khoảng nửa số Vỏ Sò. Sẽ chỉnh lại sau khi bot chạy đủ 45 ngày.

## 8. Vũ khí cũ đi đâu
| Món cũ | Về loại |
|---|---|
| Ná gỗ, Dây bi dầu, Bi dầu cháy | Ná |
| Cung băng, Cung sừng sét, Cung bão tuyết | Cung |
| Nỏ xương, Nỏ thần lửa, Nỏ núi lửa | Nỏ |
| Lao lửa, Lao hơi nước | Lao |
| Ống thổi độc | Ống thổi |
| Boomerang xương, Boomerang độc, Rìu băng, Rìu sấm băng | Boomerang |

- File lưu cũ: lấy món mạnh nhất của từng loại, đổi sang bậc và cấp gần nhất mà không yếu đi. Điểm kỹ năng đã dùng được hoàn lại.
- Màn Ghép vũ khí (làm ngày 26/12) bỏ hẳn, thay bằng Tiến hoá.
- Chế độ Primal Hero cũ giữ nguyên.

## 9. Hình cần ChatGPT vẽ (gửi sau khi duyệt)
| Tờ | Nội dung | Số hình |
|---|---|---|
| 1–3 | Mỗi tờ 2 loại, mỗi loại 8 bậc | 48 |
| 4 | Đạn sỏi, tên cung, tên nỏ, phi tiêu, mỗi thứ 8 bậc | 32 |

- Vẽ tờ Cung và Nỏ trước, bạn chốt kiểu rồi mới vẽ tiếp.
- Nền trong suốt, mỗi món nằm gọn trong ô, xoay chéo cùng một góc, cùng phong cách bộ V0.5 và V0.9.
- 48 model ước khoảng 4 MB (model hiện nay khoảng 75 KB một món).

## 10. Thứ tự làm
1. Luật chơi trong game: loại, bậc, tiến hoá, 3 ô, kỹ năng, đổi file lưu. Món chưa có hình tạm dùng model cũ cùng loại.
2. Hình và model: Cung và Nỏ trước, rồi 4 loại còn lại.
3. Cân bằng: bot chạy đủ 45 ngày, chỉnh giá và máu quái.
