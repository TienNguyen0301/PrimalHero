# Ca hỏng

Thêm ca mới: triệu chứng, nguyên nhân, cách kiểm, cách sửa, phạm vi, ngày. Chỉ đưa vào phần A khi **đã thật sự gặp**.

## A. Đã gặp thật (01/01/2027)
| # | Triệu chứng | Nguyên nhân | Cách kiểm | Cách sửa | Phạm vi |
|---|---|---|---|---|---|
| F1 | Khói đen từng cục, viền nâu quanh lửa, mép trong suốt tối | đổi màu linear (`dau_ra`, pow 2.4) trong shader unshaded | `do_mau`; đo điểm ảnh một ô màu biết trước | `ALBEDO = mau * a`, không đổi gì | CHUNG unshaded |
| F2 | Lửa thành cột đặc, mép gợn đều kiểu cây thông | miền vuông, nguồn vòng tròn, vorticity .22, chiếu Cycles cộng cả bề dày | xem riêng kênh nhiệt đã ngưỡng | Techniques mục 1 | RIÊNG lửa mô phỏng |
| F3 | Ngọn lửa ra đầu nấm | nhiên liệu dao động quá sâu | dải khung | giữ 0,55-1,15, không tắt hẳn | RIÊNG lửa |
| F4 | Lửa ra hình cục | lưới 72 | so 72 và 124 | lưới cao >= 124 | RIÊNG mô phỏng |
| F5 | Đáy lửa phẳng như cắt | nguồn cháy phẳng đáy | phóng gốc lửa | bo chân khi chiếu | CHUNG cho nguồn phát |
| F6 | Màu hạt MultiMesh sai | `srgb_to_linear` cho màu instance vào shader unshaded | đo điểm ảnh | đưa thẳng sRGB; vật liệu StandardMaterial cũ thì kiểm cờ sRGB của nó | CHUNG |
| F7 | Flipbook nhỏ thì lấp lánh, hoặc nhoè/vỡ sau khi mở lại | nhập headless tắt mipmap, `detect_3d` tự đổi nén | đọc file `.import` | đặt mipmap và nén tường minh, kiểm lại sau khi chạy 3D | CHUNG |
| F8 | Viền lệch màu, bóng đôi khi trộn khung | mix alpha thẳng | phát chậm, phóng mép | nhân alpha từng mẫu rồi mix | CHUNG flipbook |
| F9 | Dữ liệu nhét vào NORMAL bị sai | Godot chuẩn hoá NORMAL | in/hiện giá trị | dùng UV2/COLOR/CUSTOM | CHUNG mesh |
| F10 | Shader viết trong chuỗi mã bị dịch lại nhiều lần | mỗi nơi tạo một `Shader` | đếm chỗ `Shader.new` | nạp một lần dùng chung (`FxFire.code`) | CHUNG |
| F11 | Ảnh asset 0 byte, game không hiện | lệnh sinh ảnh bị ngắt giữa chừng | `find game/assets -size 0` sau mỗi lượt bake | ghi ra file tạm rồi đổi tên; bake lại | CHUNG |
| F12 | Bụi, khói thành đống sỏi hoặc bắp rang | mỗi quả cầu tự đổ bóng riêng | dải 8 khung trên màu nền | hoà pháp tuyến cả khối (2 cỡ nhoè), thêm cầu con bám quanh | CHUNG khối cuộn |
| F13 | Viền sáng cam bao ngoài cụm khói nổ | kẽ tối ở mép ngoài bị tính là kẽ trong | nhìn mép ngoài khung giữa | chỉ tính kẽ nơi độ phủ quanh đó > 86% | RIÊNG nổ |
| F14 | Flipbook vẽ tay thấy bóng đôi | trộn đều hai khung khác dáng | chụp giữa hai khung | giữ nguyên khung, chỉ hoà 25-45% cuối | CHUNG flipbook vẽ |
| F15 | Bụi che mất cầu lửa, nổ không đọc ra | mọi tấm cùng thứ tự vẽ | dải khung 1-3 | bụi dưới, khói giữa, lửa trên (`render_priority` 1, 2, 3) | CHUNG nổ |
| F16 | Vết cháy mờ nhoè, lạc phong cách | quầng mềm cạnh hình mép sạch | đặt cạnh nhau | hai mảng mép sạch theo nhiễu | CHUNG vết đất |
| F17 | Lửa thành dung nham | mọi dải màu từ một trường nhiễu | xem viền các dải có song song không | mỗi dải một hình riêng, hoặc vẽ tay | CHUNG lửa shader |
| F18 | Hiệu ứng có trong phòng thử nhưng mất trong game | đặt `top_level` lúc đã vào cây thì Godot giữ vị trí toàn cục cũ; kho gắn dưới nút lệch gốc nên lệch gấp đôi | gắn kho dưới một nút không ở gốc | sau `top_level = true` đặt `global_transform = IDENTITY` | CHUNG kho hạt |
| F19 | Đòn to che kín cả đàn quái | phóng to một cụm bụi theo bán kính đòn | dải khung với 3 quái đứng trong vùng | bán kính > 1,6 m: vành 8 cụm nhỏ toả ra, giữa để trống | CHUNG đòn vùng |
| F20 | Củi, đá cạnh lửa trắng bệch | đèn điểm đặt ngay trên vật, cộng nhiều đèn | chụp ban ngày trong làng thật | giảm phần đèn điểm trong shader vật đó, bỏ đèn trùng | RIÊNG vật sát đèn |
| F21 | Chiến đấu trông như hoạt hình 2D rẻ tiền | dùng flipbook khối đặc, vòng tròn, mép sắc | đặt cạnh video tham khảo | chuyển sang 3D mịn (`VFX_COMBAT_3D_MIN.md`) | CHUNG chiến đấu |
| F22 | Hạt mịn nhưng nhỏ, mờ, không có lực | chỉ có tầng ba, không có hình chính | tắt từng tầng | thêm một hình chính cỡ r và nền tối; không phóng đều hạt | CHUNG |
| F23 | Khung cao trào chỉ thấy bụi, không thấy vật | vật nặng bị ẩn ngay lúc chạm, bụi sinh cùng khung | xem khung trúng | giữ vật, bẹp rồi nảy; bụi trễ 80 ms và chỉ ở mép | CHUNG va chạm nặng |
| F24 | Vòng trắng dày báo phạm vi, xấu, lấn hết mọi thứ | vẽ vòng đặc kiểu giao diện lên thế giới | nhìn một giây: mắt dính vào vòng | `FxFine.zone`: mép mảnh đứt nhịp, hút vào tâm | CHUNG vùng báo của ta |
| F25 | Quái, đá quanh điểm nổ trắng bệch | đèn 4,0, tầm gấp đôi vùng đánh | chụp cả đàn | năng lượng ≤ 0,6, tầm ≤ r | CHUNG đèn hiệu ứng |
| F26 | Vàng ngả xanh, lõi nhạt trên cỏ | cộng sáng lên nền xanh | đo điểm ảnh | quầng phủ màu cam, chỉ lõi cộng | CHUNG ban ngày |
| F27 | Lửa tàn thành đỏ tươi, giống báo nguy của địch | cuối dải nhiệt là đỏ bão hoà | xem nửa sau tuổi thọ | cuối dải về nâu cam | CHUNG năng lượng |
| F28 | Loé sáng lơ lửng cao hơn điểm chạm | kéo loé về phía máy quay theo trục nhìn sai, hình chiếu bị dời | so tâm loé với vật | dời dọc đúng đường từ mắt tới điểm, bù cỡ | CHUNG hình quay mặt |
| F29 | Đuôi lửa mờ khi vật còn cao, chỉ rõ lúc đã chạm | độ mờ tính theo quãng rơi, đuôi ngắn bị vật che | dải khung lúc rơi | đuôi dài hơn vật ngay từ đầu, rộng hơn vật | RIÊNG vật rơi |
| F30 | Một đường thẳng cắt ngang vòng tròn | `atan` nhảy từ π về -π làm mip sai | phóng to cạnh trái | `textureLod(...)` | CHUNG shader góc |
| F31 | Dải năng lượng co lại thành móc nhỏ bay lửng cuối cú đánh | đầu dải chạm hết đường đi rồi đứng yên, đuôi dồn vào | xem 10 khung sau đỉnh ở cỡ thật | mờ theo vị trí trên đường (0,72-0,99), tắt từ 42% tuổi, góc quét ≤ 0,9 rad, đời ≤ 0,36 s | CHUNG dải |
| F32 | Node hiệu ứng đặt hoặc phóng trong `_process` không hiện | nội suy vật lý còn bật | tắt thử trên một node | `physics_interpolation_mode = OFF` cho node tự đặt mỗi khung | CHUNG |
| F33 | Hiệu ứng treo lại khi mục tiêu chết | đối tượng đã giải phóng làm `foe != null` thành sai | giết mục tiêu giữa đòn | giữ cờ riêng, kiểm `is_instance_valid` | CHUNG bám mục tiêu |
| F34 | Cụm bụi thiết kế kỹ nhưng vào trận như chấm | cỡ ô dưới khoảng 2 m (75 px) | đo px ở 540 rộng | tính px trước khi vẽ: 1 m ≈ 38 px | CHUNG |
| F35 | Vật nặng trông trong suốt, như bóng ma lúc nằm trên đất | mặt được nắng trùng màu và độ sáng với nền | phóng khung, so giá trị xám vật và nền | nhân màu vật 0,7, thêm viền nóng; đừng tìm lỗi alpha | CHUNG vật 3D trên đất |
| F36 | Rơi nhẹ như bóng bay | đỉnh thấp (4,4 m), tăng tốc yếu, không biến dạng | đếm quãng đi của 8 khung cuối | đỉnh 6 m, luỹ thừa 3, kéo dài dọc, đuôi dài; giờ chạm giữ nguyên | CHUNG vật rơi |
| F37 | Trên web màn chờ phủ mãi, máy bàn thì bình thường | cảnh mới mở qua `WaitScreen` mà không gọi `WaitScreen.close()` | mở đúng bản web | gọi close sau 3 khung | CHUNG cảnh thử |
| F38 | Cú nện sáng rực mà vẫn nhẹ | loé kéo về phía máy (`day` 0,75) nên che mất vật nặng đúng lúc chạm | xem 6 khung đầu: có thấy khối vật không | cho loé ra sau vật, vật tối đi 50%, vật thành bóng đen trên quầng sáng | CHUNG vật nặng chạm đất |
| F39 | Chấm lần hai điểm chỉ nhích 0,5-1 | sửa thông số (ngắn hơn, bớt 30%) mà không đổi bố cục | so cùng khung trước và sau ở cỡ nhỏ, khó thấy khác là chưa sửa | đổi thứ tự che và tỷ lệ khối trước, tinh chỉnh số sau | CHUNG vòng sửa |
| F40 | Vòng trắng dày rách mép hiện dưới chân quái, dưới mọi cú chạm đất | `vfx.ring` dùng chung còn mép cứng, lõi pha trắng | chơi thật trên web rồi nhìn, không chỉ xem phòng thử | `solid` 0,25 trong shader RING: dải bụi mềm đi theo nhiễu, không pha trắng, mờ dần | CHUNG vòng dưới đất (B4X) |
| F41 | Cây cảnh che kín người chơi | cây gộp MultiMesh nên không mờ riêng từng cây | đứng ngay sau cây (`b4x_goc` tham số `cay`) | cây có chặn đường thì dựng rời và vào danh sách mờ; chỉ cây viền mới gộp | CHUNG cảnh |
| F42 | Vành khiên xám dày đứt đoạn quanh lợn giáp đá | `FxLayer.armor_ring` vẽ ký hiệu trong khi mô hình đã có phiến đá | xem video chơi, không chỉ xem từng đòn | bỏ vành ở bản ba tầng: phiến đá trên mình là đủ | CHUNG: đừng vẽ ký hiệu cho thứ đã thấy trên mô hình |
| F43 | Chốt chuẩn mới mà chơi vẫn thấy hình cũ | chỉ một kỹ năng được chuyển; đòn thường, sao loé, bụi, mảnh vụn dùng chung đi đường khác | chụp mọi đòn người chơi dùng trong 3 ngày đầu, xếp cạnh nhau | đổi cả hàm dùng chung (`vfx.flash/sparks/burst/smack`, `chips`, `puff`, `dust`, `poof`), không chỉ từng đòn | CHUNG |
| F44 | Đánh vào giáp không thấy gì | toé đặt ở tâm con vật nên chìm trong thân | nhìn khung đầu sau khi trúng | đặt ở mặt thân phía người đánh, cao hơn lưng | CHUNG |
| F45 | Một cây lao trúng ba con thành ba vụ nổ và ba cây lao | hiệu ứng gọi theo từng mục tiêu | cho ba con đứng sát nhau | `_giua()`: chỉ con gần tâm nhận hình chính và lao găm | CHUNG đòn vùng |
| F46 | Số sát thương bị hiệu ứng che | số vẽ ở `render_priority` 1, hiệu ứng tới 5 | nhìn khung 5-8 sau khi trúng | số ở 6 | CHUNG |
| F47 | Phòng thử đẹp mà trong trận không thấy cú trúng | đòn phủ 0,4% màn, sống 0,16 s; con thú chạy, nền cam | quay máy tự chơi, tách 15 khung liên tiếp quanh cú trúng | đòn thường bán kính 0,86 m, vành 0,26 s, loé 0,12 s; thử trên con thú thật (`con=wild_boar`) | CHUNG |
| F48 | Vành toé thành bánh vòng | miệng vành chĩa thẳng vào máy cúi 57 độ | nhìn khung giữa đời vành | nghiêng gần nằm ngang (`UP * 0.15 - d`), thêm bụi lấp lòng | CHUNG |
| F49 | Sóng đất của đòn thường thành vòng kẻ hoặc đĩa màu | `min_song` có đường mép; làm mềm mà giữ đậm thì ra đĩa ô liu trên cỏ | nhìn trên nền cỏ xanh | `FxFine.haze()`: bỏ mép (`mem` 1), sức còn 0,42. `shock()` có mép chỉ dành cho kỹ năng | CHUNG |
| F50 | Vụ nổ lúc đủ lúc chỉ còn vành lửa nhỏ | mốc "vụ vừa rồi" để `static`, lượt nạp trước shader và cảnh mới cùng ở giây 0 | chụp đòn này đầu tiên trong một lượt chạy | mốc thuộc về từng cảnh: biến của `FxFine` (`no_cuoi`), không `static` | CHUNG |
| F51 | Băng, độc ngả vàng cam ở lõi | dải nhiệt của shader chỉ viết cho lửa | xem khung 3-8 của đòn màu lạnh | hàm `lanh()` chọn dải theo màu vào | CHUNG |
| F52 | Quái đóng băng trông như nhựa xanh | nhân màu thân quá gắt (0,45/0,85/1,6) | nhìn cỡ thật | phủ sương nhẹ (0,74/0,98/1,24), để gai băng 3D nói "đóng băng" | RIÊNG: trạng thái |
| F53 | Vùng khí như rêu, vùng nứt như vụn | nhiễu tần số quá cao, không có mặt sáng mặt tối | nhìn trên nền cỏ và đất | hạ tần số, dò nhiễu hai lần lệch nhau để có chiều nắng | RIÊNG: vùng đọng |
| F54 | Vòng vàng hay vòng trắng dày dưới mục tiêu (chủ dự án chê 31/12/2026 và 02/01/2027) | dùng đĩa vành để chỉ chỗ hay báo phạm vi | nhìn ảnh: có đường kẻ khép kín nào không | vết nứt hắt sáng (`min_dau`), đốm sáng mềm (`min_dom`), bụi và sỏi nhảy; vùng báo đòn tô loang, không mép | CHUNG, 02/01/2027 |
| F55 | Tia sáng chiếu hụt mục tiêu dù đứng gần đúng | tia quay đúng theo người, lệch vài độ là trượt | cho máy chơi đi theo mũi tên | tự ngậm khi lệch dưới 0,3 rad (`LightVault._assist`) | RIÊNG: tia lái bằng chỗ đứng |

## B. Ca trong tài liệu, CHƯA tự gặp (LÝ THUYẾT hoặc đọc mã)
| Triệu chứng | Nguyên nhân hay gặp | Nguồn |
|---|---|---|
| Vòng lặp nhảy một phát | không hoà chéo đầu-đuôi | `../nghien_cuu/05` mục 2 |
| Lem ô bên khi nhỏ | atlas không gutter + mipmap | `../nghien_cuu/05` mục 5 |
| Rung viền từng khung | gom bậc độc lập từng khung | `../nghien_cuu/05` mục 0 |
| Giật khung lần đầu hiện | shader chưa làm nóng | `../nghien_cuu/03` mục 6 |
| Vệt dài ngắn theo máy | sinh theo khung vẽ | `../nghien_cuu/08` |
| Đuôi đạn đi trước mũi, lao rời thân quái | trộn vị trí vật lý và nội suy | `../nghien_cuu/08` mục 10 (đọc mã) |
| Vùng báo bị khói/vệt đè; hiệu ứng theo sang vùng mới | `render_priority`; không có cửa dọn | như trên |
| Lao trúng nhiều con hoá nhiều cây; Ná hụt không hình không tiếng | hiệu ứng gọi theo từng mục tiêu; thiếu đường "trượt" | `../KIEM_KE_VFX.md` mục 4 (đọc mã) |
| Khói quá tối, cục đặc, che | tối hơn `#45454A`, không lỗ, đục > 45% | `../BANG_CHUAN_VFX.md` |
