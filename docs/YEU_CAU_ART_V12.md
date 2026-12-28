# Yêu cầu vẽ V1.2: trang bị 4 ô, bậc 3 tới bậc 8 (28/12/2026)
Người dùng đã duyệt vẽ 20 món (bậc 4–8). **Tự thêm:** bậc 3 cũng vẽ lại, vì hình đang mượn (vương miện lửa, giáp tím, ghệt cánh vàng, vòng mặt trời) không hợp bộ Pha Lê. Tổng 24 món. Bậc 1 và 2 giữ hình V0.4.

Gửi trong đoạn chat ChatGPT của dự án, làm hai đợt:
1. Bốn tờ hình chính, mỗi ô một tờ, lưu ở `concepts/v12/sheets/` (`hat.png`, `armor.png`, `boots.png`, `charm.png`).
2. Soát xong mới vẽ 24 tờ 6 góc để dựng 3D, lưu ở `concepts/v12/model/<mã>_turnaround.png`, bố cục y như `concepts/v04/model/gr_hat_3_turnaround.png`.

## Luật chung
- Phong cách y như 12 món trang bị V0.4: khối dày bo tròn, vật liệu vẽ tay, hoa văn xoắn ốc vuông, ánh sáng từ trên trái.
- Tờ hình chính 1536×1024, nền trong suốt thật, lưới 3 cột × 2 hàng, đọc trái sang phải, trên xuống dưới là bậc 3 tới bậc 8. Mỗi món cách mép ô ít nhất 32 px. Không chữ, khung, bóng đổ, quầng sáng.
- Bậc sau to hơn, cầu kỳ hơn, dáng khác hẳn bậc trước: game nhìn từ trên cao nên bóng đen cũng phải phân biệt được. Chi tiết to và ít, không vụn, không sợi mảnh.
- Màu và chất liệu theo bộ, khớp vũ khí V1.0: 3 pha lê băng xanh lam · 4 sừng đen tím, vân sét vàng · 5 gỗ cháy, than hồng, lông vũ lửa cam · 6 bazan nứt dung nham đỏ · 7 đồng cổ xanh, ngọc lục · 8 vàng, ngà, một phần thân cự thú.

## hat: Mũ (`gr_hat_3` … `gr_hat_8`)
Để hở mặt và tai, bên dưới rỗng để đội lên đầu, đối xứng hai bên.

3. **Mũ Pha Lê**: vòng băng da nạm cụm pha lê xanh lam dựng như vương miện, cụm giữa cao nhất
4. **Mũ Sừng Sét**: mũ trùm tím đen, hai sừng dài cong lên chẻ nhánh hình tia sét, viên đá vàng giữa trán
5. **Mũ Than Lửa**: vòng gỗ cháy, mào lông vũ lửa cam dựng dọc giữa đầu từ trán ra sau
6. **Mũ Nham Thạch**: mũ bazan dày, đỉnh là miệng núi lửa nhỏ, dung nham chảy theo khe xuống hai má
7. **Mũ Ngọc Cổ**: mũ tế thần bằng đồng cổ xanh, vành lông vũ đồng xoè quạt phía sau, ba viên ngọc lục trên trán
8. **Mũ Cự Thú**: đầu Ba Sừng bằng vàng và ngà úp lên đầu, ba sừng ngà, diềm cổ vàng xoè phía sau

## armor: Giáp (`gr_armor_3` … `gr_armor_8`)
Áo giáp ngực không tay, không vẽ người. Tờ 6 góc thì mặc trên hình nộm xám như V0.4.

3. **Giáp Pha Lê**: áo da, tấm ngực pha lê xanh lam, hai vai là cụm pha lê
4. **Giáp Sừng Sét**: tấm giáp sừng tím đen xếp lớp, mỗi vai một sừng cong ra ngoài, vân sét vàng trước ngực
5. **Giáp Than Lửa**: vỏ cây cháy, khe đỏ than hồng, hai vai phủ lông vũ lửa
6. **Giáp Nham Thạch**: khối bazan ghép, lõi dung nham tròn giữa ngực, hai vai như hai tảng đá nứt đỏ
7. **Giáp Ngọc Cổ**: giáp đồng cổ xanh, mặt nạ thần trước ngực, ngọc lục, vai tầng như mái đền
8. **Giáp Cự Thú**: mai rùa vàng làm tấm ngực và lưng, vai là hai mảnh ngà cong, viền vàng

## boots: Giày (`gr_boots_3` … `gr_boots_8`)
Một đôi, ghệt cao tới giữa ống chân, hai chiếc giống nhau.

3. **Giày Pha Lê**: ghệt da, ống chân ốp pha lê xanh lam, mũi giày bọc băng
4. **Giày Sừng Sét**: ghệt tím đen, cựa sừng cong sau gót, vân sét vàng dọc ống
5. **Giày Than Lửa**: ghệt gỗ cháy, cánh lông vũ lửa ở mắt cá
6. **Giày Nham Thạch**: ghệt đá bazan to bè, đế nứt dung nham đỏ
7. **Giày Ngọc Cổ**: ghệt đồng cổ xanh, ngọc lục giữa ống, viền bậc thang như đền
8. **Giày Cự Thú**: bàn chân cự thú bằng vàng, ba móng ngà, vảy vàng quanh ống

## charm: Bùa (`gr_charm_3` … `gr_charm_8`)
Vòng đeo cổ khép kín, nhìn thẳng mặt, mặt bùa to nằm giữa phía dưới, dày khối, không sợi mảnh.

3. **Bùa Pha Lê**: mặt bùa bông tuyết pha lê sáu cánh dày
4. **Bùa Sừng Sét**: hai sừng nhỏ ôm viên đá sét vàng
5. **Bùa Than Lửa**: cục than hồng trong khung gỗ cháy, ba lông vũ lửa rủ xuống
6. **Bùa Nham Thạch**: phiến bazan tròn, tâm là giọt dung nham đỏ
7. **Bùa Ngọc Cổ**: đĩa đồng cổ xanh hình mặt trời, ngọc lục lớn ở tâm
8. **Bùa Cự Thú**: đầu rùa vàng ngậm viên ngọc, hai ngà cong hai bên
