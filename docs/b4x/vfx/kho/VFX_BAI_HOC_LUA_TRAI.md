# Bài học lửa trại: từ bản hỏng tới bản được chọn

Ngày 01/01/2027. **Chủ dự án, nguyên ý:** "Chất lượng lửa trại lần này đã tiến bộ rõ rệt, đúng hướng nghệ thuật tôi mong muốn. Tôi nghiêng về phương án hàng thứ hai." Hàng thứ hai là bản **vẽ tay bằng mã**. Đây là chọn hướng, chưa phải dấu ĐÃ DUYỆT cho bản trong game.

Ảnh: [các bản chưa đạt](../hinh/lua_ban_chua_dat.jpg) (trên trái: shader, trên phải: mesh, dưới trái: hạt, dưới phải: mô phỏng) · [ba phương án cuối](../hinh/lua_ba_phuong_an.jpg) (mô phỏng, **vẽ tay**, lai).

## 1. Các bản đã qua
| Bản | Trông ra sao | Vì sao | Rút ra |
|---|---|---|---|
| Lửa cũ trong game | miếng dán 2D | một tấm phẳng, chỉ phóng co, không gốc, không củi, không hắt sáng | đổi DÁNG giữa các khung mới là chuyển động; phóng co thì không |
| Shader nhiễu cuộn | dung nham, bản đồ địa hình | mục 2 | một trường nhiễu không cho ra dáng |
| Mô phỏng lần 1 | cột đặc mép cây thông | miền vuông, nguồn tròn, xoáy .22, chiếu cộng hết bề dày | mô phỏng đúng vật lý vẫn sai hình |
| Mô phỏng miền mỏng | rất giống lửa thật, nhưng thân đầy, mép vụn | vật lý không biết chừa khoảng trống, không có mép đọc được ở cỡ nhỏ | hợp cảnh to, tả thực; lệch phong cách vật khối của game |
| Hạt GPU | cụm giọt xếp chồng, lõi tròn | mỗi hạt một hình giống nhau, cùng nhịp | hạt hợp phần phụ: tàn, mảnh rời |
| Mesh + nhiễu | bó lá nhọn, giọt đều | cạnh đa giác lộ, lưỡi không uốn | hợp dòng chảy, vệt vũ khí; không hợp dáng đổi liên tục |
| **Vẽ tay bằng mã** | lưỡi chữ S, có khoảng trống, mảnh đứt | mục 3 | được chọn |
| Lai (vẽ tay trước, mô phỏng sau) | hai ngôn ngữ hình chồng nhau | mép sạch cạnh mép vụn | lai PHƯƠNG PHÁP theo bộ phận thì tốt; lai hai PHONG CÁCH trong một bộ phận thì hỏng |

## 2. Vì sao shader ra giả, ra dung nham
1. **Mọi dải màu cắt từ cùng một trường nhiễu** nên viền đỏ, cam, vàng chạy song song như đường đồng mức. Lửa vẽ tay: mỗi dải có dáng riêng, dải trong có số lưỡi và pha khác dải ngoài.
2. **Nhiễu đẳng hướng** sinh vòng khuyên và cục tròn. Lửa có hướng: phình ở gốc, thuôn lên ngọn.
3. **Viền đỏ bão hoà, dày đều** đọc là vỏ nguội của vật đặc. Lửa: mép mảnh ở gốc, dày dần về ngọn, rồi đứt.
4. **Chỉ có trượt**: hoa văn chạy qua bóng đứng yên. Lửa: chính bóng đổi, khoét vào, tách mảnh, nuốt lại.
5. Khói đen cục và viền nâu: công thức đổi linear sai trong shader unshaded (ca F1).

Vụ nổ hỏng theo cùng kiểu: khối đặc có vết nứt sáng đều khắp nên thành cục đá cháy. Nổ đúng: lúc đầu toàn lửa, sau đó khói **phủ dần từ ngoài vào**, lửa chỉ còn trong kẽ vài khung rồi hết.

## 3. Kỹ thuật đã cho ra kết quả
**Dáng** (`tools/vfx/ve_tay_lua.py`): mỗi lưỡi lửa là một sống cong chữ S có bề rộng thuôn; sóng phình đi từ gốc lên. Lớp ngoài 5 lưỡi cao thấp khác hẳn nhau (164, 128, 112, 64, 52), lớp vàng 3, lớp kem 3, pha rải không đều. Cộng vết khoét chữ C đi lên theo mép, hai khe chẻ, bốn mảnh đứt hình dấu phẩy.
**Lặp kín**: mọi hàm chỉ phụ thuộc pha `th = i/N` với số sóng nguyên mỗi vòng, nên khung cuối nối khung đầu, không cần hoà chéo.
**Màu**: bốn lớp chồng (mép `#e84a17`, cam `#ff8a18`, vàng `#ffc62f`, kem `#fff7cf`), mỗi lớp lại đổi nhẹ theo độ cao. Kem chỉ ở phần ba dưới. Mép chỉ mềm khoảng một điểm ảnh.
**Flipbook**: 24 khung, lưới 6x4, ô 256, vẽ gấp 4 rồi thu. Vùng trong suốt loang màu cam ra để lọc ảnh không kéo viền tối.
**Shader** (`lua_chuoi`): neo ở gốc, quay mặt về máy, ngả theo gió tăng theo bình phương độ cao, alpha nhân trước với `ALPHA = a * .92` (hơi cộng sáng). Phát 16 khung mỗi giây; **giữ nguyên khung, chỉ hoà ở 45% cuối**, vì trộn đều hai khung vẽ tay sinh bóng đôi.
**Ghép**: hai tấm cùng ảnh, lệch 11 khung, lật ngang, khác cỡ (2,5 và 2,1) và khác nhịp (16 và 13) nên không thấy lặp.
**Vật thật đi kèm**: củi 3D có than thở, vòng đá, quầng ấm trên đất, đèn nháy cùng một hàm với lửa. Bỏ các thứ này thì ngọn lửa đẹp vẫn thành miếng dán.
**Hạt**: chỉ làm tàn lửa (16 hạt tự bay trong shader), không làm thân lửa.

## 4. Nguyên lý dùng lại
**Phần mép sạch, 3-4 bậc màu, mượn bụi/nổ vẽ tay chỉ áp cho môi trường.** Chiến đấu theo `VFX_COMBAT_3D_MIN.md`.

Nhãn: [ĐÃ KIỂM] đã đúng ở lửa và ít nhất một hiệu ứng khác; [SUY] chưa dựng.

| Nguyên lý | Đã thấy đúng ở |
|---|---|
| N1. Thiết kế bóng đen trước; mỗi dải màu một hình riêng | lửa [ĐÃ KIỂM]; nổ (lửa và khói là hai lớp hình) |
| N2. Chuyển động là đổi dáng: sinh, lớn, khoét, đứt, hết | lửa, bụi, nổ [ĐÃ KIỂM] |
| N3. Tan bằng cách **khoét** từ phía khuất nắng, còn lưỡi liềm rồi hết; không mờ đều | bụi, nổ, khói [ĐÃ KIỂM] |
| N4. 3-4 bậc sáng, mép sạch; bóng tính trên **cả khối**, không theo từng cục | bụi, nổ [ĐÃ KIỂM]: bóng theo từng cục thì thành đống sỏi (ca F12) |
| N5. Cỡ phải chênh lệch lớn, pha và nhịp không đều | lửa, bụi, nổ [ĐÃ KIỂM] |
| N6. Gắn vào thế giới: vật 3D thật, đất đổi màu, ánh sáng cùng nhịp | lửa, bụi, nổ [ĐÃ KIỂM] |
| N7. Phương pháp chọn theo **bộ phận**, phong cách giữ **một** | lửa [RIÊNG] |
| N8. Nhanh lúc đầu, chậm dần; phần đẹp nhất chiếm ít khung nhất | bụi, nổ [ĐÃ KIỂM] |

Áp sang từng loại:
- **Khói** [ĐÃ KIỂM]: cụm cầu có cầu con bám quanh, bóng chung, nhiều cụm nối nhau nghiêng theo gió.
- **Bụi** [ĐÃ KIỂM]: vòng thấp nở ra, giữa rỗng trước, rách từng cung chứ không cả vòng cùng lúc.
- **Nổ** [ĐÃ KIỂM]: mục 2 và N1, N3; chớp chỉ 2-3 khung.
- **Nước** [SUY]: lưỡi là sống cong như lửa nhưng hướng rơi; bọt trắng là dải có hình riêng; khoét thành lỗ tròn lúc vỡ.
- **Sét** [SUY]: dáng gãy khúc đổi hẳn mỗi 2-3 khung, không nội suy; lõi, viền, nhánh là ba hình khác nhau.
- **Kỹ năng** [xem Playbook mục 4]: mỗi pha một hình chính; mượn bụi, nổ có sẵn cho pha phụ.

## 5. Quy trình rút ra (áp dụng cho hiệu ứng mới)
1. Viết một câu về bóng đen. 2. Vẽ 8 khung bằng mã trên **đúng màu nền game**, chưa mở engine. 3. Nhìn, sửa dáng tới khi 8 khung đứng riêng vẫn đọc được. 4. Xuất đủ khung, đưa vào phòng thử cùng vật 3D thật. 5. Xem trong làng hoặc trận thật ở cỡ thật. 6. Đo.
Bước 2-3 rẻ nhất (mỗi lượt dưới 20 giây) nên phải sửa nhiều nhất ở đó. Bụi và nổ làm theo cách này cần 3 vòng vẽ và 2 vòng trong engine.
