# Nguyên lý VFX cho PrimalHero (nghiên cứu 01/01/2027)

Ký hiệu: **[N]** = nguyên lý đọc được từ nguồn; **[Đ]** = đề xuất/con số của tôi, cần thử trong game. px tính trên màn 540x960 (viewport dự án 1080x1920 thì nhân đôi).

## 0. Nguồn và mức độ đã xem
- R1 VFX Apprentice, "10 Design Tips from the League of Legends VFX Style Guide": https://www.vfxapprentice.com/blog/10-league-of-legends-vfx-design-tips (đọc chữ; video nhúng chưa xem).
- R2 Tóm tắt Riot VFX Style Guide: https://gdad.wiki/wiki/sources/source-lol-vfx-style-guide. PDF gốc của Riot **chưa đọc** (link chính thức chuyển hướng, bản sao quá lớn), nên không có số trang.
- V1 "Use Fire Properties to Make Stylized Fire VFX": https://www.vfxapprentice.com/blog/everything-know-about-fire-fx
- V2 "How to Draw Stylized Fire and Flames": https://www.vfxapprentice.com/blog/how-to-draw-stylized-fire-flames
- V3 "What are Flipbooks...": https://www.vfxapprentice.com/blog/what-are-flipbooks-in-games
- F1 Zelda camp fire breakdown: https://realtimevfx.com/t/stylized-zelda-camp-fire-breakdown/9613 (chỉ có mô tả tổng quan)
- F2 Góp ý lửa môi trường: https://realtimevfx.com/t/environmental-fire-vfx-looking-for-feedback/27614
- F3 Góp ý vụ nổ: https://realtimevfx.com/t/looking-for-feedback-on-explosion-vfx/29528
- F4 Đạn đá: https://realtimevfx.com/t/earth-projectile/7204
- F5 Kết thúc trail khi trúng: https://realtimevfx.com/t/how-to-properly-end-a-trail-when-a-projectile-hits/23571
- G1 Gabriel Aguiar Prod, "GODOT VFX - Stylized Fire" (03/10/2023, 22 phút): https://www.youtube.com/watch?v=R3xMwfrlTI8. **Video chưa xem**; mốc lấy từ trang liệt kê https://www.gamesinprogress.com/indie-game-developers/gabriel-aguiar-prod/godot-vfx-stylized-fire-effect-tutorial : 01:20 ngọn lửa tĩnh, 03:51 shader, 07:20 billboard, 08:26 tan lửa, 13:00 hạt lửa, 15:52 khói, 18:00 hạt bay.
- S1 UV méo (Divine Fire): https://simonschreibt.de/gat/divine-fire/
- D1 Godot, renderer: https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html

## 1. Ràng buộc kỹ thuật của dự án
- `project.godot` dùng `gl_compatibility`. [N, D1] Không có particle trails, không HDR (RGBA8); có glow, depth texture, decal; tối đa 8 omni light mỗi mesh (mặc định). Trail phải tự dựng bằng mesh dải.
- Flipbook và sub-emitter trên Compatibility: D1 không nói rõ, phải thử (sub-emitter theo nguồn phụ là không có).
- Code hiện tại: `world.gd` đặt `CAM_PITCH = 42` (đề bài nói ~57) nên cần chốt góc khi vẽ billboard. Tàn lửa (`vfx.gd ember()`) là hộp 0.1 m bay thẳng lên 0.5 s rồi teo: đúng kiểu "đốm giả". Đèn lửa (`turtle_world.gd`) nhấp nháy bằng 2 sóng sin.

## 2. Lửa stylized
**Hình khối** [N, V2]: gốc dày, thuôn dần lên ngọn; dựng dáng bằng đường chữ S (theo gió), khoét bằng cung chữ C, thêm móc nhọn; cỡ móc/cung không đều, không đối xứng, ít chi tiết bên trong. Lửa khác vụ nổ (nổ phình kiểu nấm).
- [Đ] Đọc ở 60-80 px: 1 khối chính + 2 lưỡi phụ + 1-2 mảnh lửa đứt ra bay lên rồi tan. Mảnh đứt là thứ phân biệt lửa với "bong bóng sáng".

**Lớp màu** [N]: nhiều lớp khác cỡ, độ đục, hành vi (V1); tránh trắng 100% và đen 100% (R1).
- [Đ] Lõi `#FFF1B8`, vàng `#FFC23D`, cam `#FF7A1E`, đỏ mép `#C2361A`, khói `#4A3F3C`. Lõi nhỏ (~25% diện tích), nằm thấp sát củi. Ranh giới mảng cứng (cel), không gradient mềm.

**Chuyển động** [N]: nhấp nháy ngẫu nhiên, khí nóng cuộn lên (V1); gió mạnh yếu làm ngả qua lại (V2); xoay sprite ngẫu nhiên trông sai, cần cuộn hướng lên (F3-nhóm góp ý realtimevfx); quá nhanh cũng bị chê, lửa nhỏ nên điềm tĩnh (F2).

**Flipbook và shader méo UV khác nhau:**
| | Flipbook (V3) | Méo UV + xói mòn (S1) |
|---|---|---|
| Bản chất | Khung vẽ sẵn, phát theo thứ tự | Một hình tĩnh, noise cuộn làm méo UV |
| Mạnh | Dáng đẹp, có chủ ý, đứt mảnh được | Không lặp, rẻ bộ nhớ, đổi gió dễ |
| Yếu | Lộ vòng lặp, cần vẽ; stylized hiếm quá 4x4 | Dễ thành "thạch rung", dáng yếu |
- [Đ] Chọn lai: mặt nạ ngọn lửa vẽ tay (ảnh xám) + shader: noise cuộn lên 0.9 UV/s (dáng) và 1.7 UV/s (chi tiết), độ méo 0 ở gốc tăng tới 0.10 ở ngọn, rồi `step` thành 3-4 mảng màu. Hoặc flipbook 4x4, ô 128 px, 12-14 fps, mỗi đống lửa lệch pha.

**Tàn lửa** [N]: nhỏ, sinh từ trong lửa, không quá to (góp ý realtimevfx: https://realtimevfx.com/t/fireball-looking-for-feedback/17737, đọc qua trích đoạn tìm kiếm); tốc độ, tuổi thọ ngẫu nhiên, toả hình nón, đừng xoáy curl quá tay (F3).
**Khói** [N]: bốc lên, ảnh xám tô màu trong material; khói quá sáng, mép quá cứng bị chê (cùng thread trên).
**Ánh sáng** [N, V1]: lửa phải hắt sáng ấm lên xung quanh, đó là một nửa cảm giác "thật". [Đ] Không dùng glow thay hình.

**Lỗi làm lửa trông giả** [N+Đ]: đốm tròn cộng sáng chồng nhau; cỡ và nhịp đều; đối xứng; không có gốc (lửa lơ lửng); mọi thứ mờ mềm hoặc trắng xoá; tàn lửa bay thẳng cùng tốc độ; không có củi/than/vệt sáng trên đất; xoay sprite thay vì cuộn lên.

## 3. Va chạm: hình, giá trị, thời gian
- [N, R1/R2] Mỗi hiệu ứng có phần chính (mang tín hiệu gameplay: giá trị cao, đục, bóng rõ, một tiêu điểm) và phần phụ (tối hơn, nhạt, đơn giản). Môi trường bão hoà thấp, VFX được cao hơn. Một màu chủ đạo, màu bù chỉ chấm nhỏ. Vẽ tay, trộn nét cứng và mềm, không noise lắt nhắt, không ảnh chụp.
- [N, R1] Ba pha: báo trước ngắn; đỉnh sáng và bão hoà trong 1/4 đầu tuổi thọ; tan/xói mòn có nhịp. Không dùng đường cong tuyến tính. Cỡ hiệu ứng theo tầm quan trọng.
- [N, F3] Chớp đầu chỉ 1-2 khung; khói/mảnh phải nối ngay sau chớp; mảnh đá nhỏ sắc nét; bắn theo vài chùm nón chếch ~45 độ, không phun đều hình cầu.

[Đ] Bảng vật liệu (chớp 0.05 s chung, khác ở phần sau):
| Vật liệu | Hình chính | Màu | Mảnh | Tổng thời gian |
|---|---|---|---|---|
| Đá | sao góc cạnh, 3-4 gai | `#FFF0D0` → `#9A938A` | 5 cục đá nảy 1 lần + tia lửa 3 | 0.35 s, bụi 0.7 s |
| Gỗ | nêm dài theo hướng đánh | `#FFE3A6` → `#A86A32` | 6 dăm thuôn xoay + 2 lá | 0.4 s |
| Đất | vành bụi dẹt, thấp | `#C9A576` → `#7A5A3C` | 4 cục đất rơi nhanh | 0.25 s, mù 0.9 s |
| Giáp/mai | vệt cắt mảnh, chữ thập lệch | `#FFF6D8` → `#7FC4D6` | 6 tia kéo dài, không bụi | 0.18 s |
| Sinh vật | vết bẹt tròn-nhọn theo lực | `#FFF1E0` → `#E8563A` | 4 giọt/lông, quái co giãn + chớp trắng 0.06 s | 0.25 s |

## 4. Khói, bụi
- [N, F3] Vài cụm to cho dáng, rồi mới chi tiết nhỏ; chồng sprite quá nhiều làm mất bóng. Khối dày sáng trên, tối dưới. Khói xám bay lên, bụi nâu nặng hơn: bám đất, trôi ra ngoài có lực cản, lắng xuống. Bụi vòng xuất hiện từ ~50% cỡ, hiện nhanh, tan chậm.
- [N, F4] Bụi phồng như khói là sai; để lại lớp lan trên đất, tuổi thọ lệch nhau.
- [N, V3] Tan bằng xói mòn alpha (ngưỡng ăn dần theo tuổi, qua ảnh noise/threshold), không giảm alpha đều; phần mỏng mất trước nên sinh lỗ rồi mảnh vụn.
- [Đ] `ALPHA_SCISSOR` hoặc `step(life, noise*mask)`, 2-3 tông phẳng, đổ sáng giả theo UV.y. Thử `discard` trên máy yếu trước khi dùng cho lớp lớn.

## 5. Vệt bay: đá và lao
- [N] Đầu đạn sáng, sắc nhất; phía sau tối, tần số thấp (R1). Vật nặng cần gia tốc, mảnh nhỏ rớt theo, teo trước khi mất, chạm đất có nảy (F4). Trúng đích: ngừng sinh trail, để phần còn lại tự tan (F5). Hạt nhanh không có vệt nhoè sẽ trông như giật khung (R2).
- [Đ] **Đá** = khối đặc, không phải tia sáng: đá xoay 2-3 vòng/s, vệt khí ngắn 30 px rộng bằng nửa viên đá, alpha 0.35, 3 vụn đất rơi theo, bóng đổ tròn dưới đất (báo độ cao). Nổ khi chạm: đá vỡ 4 mảnh + bụi.
- [Đ] **Lao** = mũi nhọn xuyên: dải mesh 80 px, rộng 6 px thuôn về 0 (nướng độ thuôn trong ảnh), màu `#E9DCC0`, đậm ở đầu; lấy đà 0.12 s có lao kéo ra sau; trúng thì cắm lại rung 0.25 s, dăm bay xuôi hướng ném.

## 6. Mười điều đừng làm
1. Đừng dựng lửa bằng quad tròn mềm cộng sáng chồng nhau.
2. Đừng để tàn lửa là hộp/chấm cùng cỡ bay thẳng (`ember()` hiện tại).
3. Đừng dùng vòng tròn làm hiệu ứng chính; vòng chỉ để báo bán kính AoE thật.
4. Đừng dùng đường kẻ đều nét làm trail; phải thuôn, đậm đầu.
5. Đừng dùng hình nón phẳng cho đòn quét; dùng lưỡi liềm có mép dẫn sắc, đuôi xói mòn.
6. Đừng mờ alpha tuyến tính; dùng xói mòn + ease-out.
7. Đừng cho đòn thường to và sáng bằng kỹ năng.
8. Đừng dùng trắng tinh mảng lớn; trông cháy trên RGBA8.
9. Đừng che quái và vòng cảnh báo bằng khói/bụi; bụi lâu phải thấp, nhạt.
10. Đừng trông chờ GPU trails, sub-emitter, HDR bloom trên Compatibility.

## 7. Mười đề xuất có con số [Đ]
1. **Lửa trại**: cao 56 px, rộng 42 px; 3 mặt billboard (ngoài/giữa/lõi) lệch pha, 4 màu mục 2; dáng đổi mỗi ~0.08 s.
2. **Đuốc**: cao 26 px, 2 lớp, ngả 10-20 độ ngược hướng di chuyển/theo gió; 1 mảnh lửa đứt mỗi 0.4-0.7 s.
3. **Tàn lửa**: trại 6-10 hạt sống, đuốc 2-3; 2x5 px kéo theo vận tốc; lên 35-90 px/s, lắc ngang ±8 px; sống 0.6-1.4 s; `#FFC23D` → `#C2361A`.
4. **Khói lửa trại**: tối đa 5 cụm, sinh 0.45 s/cụm, từ 14 → 40 px, sống 2.2 s, alpha đầu 0.35, xói mòn từ 40% tuổi.
5. **Ánh sáng**: giữ 1 omni mỗi lửa, energy ±12% bằng noise (tần 3-8 Hz) thay 2 sin, đổi vị trí ±0.05 m; thêm quầng đất bán kính 70 px `#FF9A3C` alpha 0.18 nhấp cùng nhịp.
6. **Đòn thường**: chớp 0.04 s cỡ 24 px, mảnh bay đến 0.25 s, quái co 0.9/1.1 trong 0.08 s; dưới 8 hạt.
7. **Đòn mạnh/chí mạng**: lấy đà 0.12 s, hitstop 0.06 s, chớp 44 px, tổng 0.45 s; tối đa 18 hạt.
8. **Kỹ năng hero**: báo 0.25 s (đá nhỏ nhấc khỏi đất, vết nứt), bung trong 0.1 s, tan 0.5 s, vết đất còn 1.2 s.
9. **Boss**: báo 0.7-0.9 s bằng vùng đỏ đặc dần đúng bán kính; bụi va chạm toả ra 0.3 s, phủ alpha không quá 0.5.
10. **Ngân sách**: tối đa ~150 hạt sống toàn màn, không quá 3 lớp trong suốt chồng tại một điểm, atlas VFX chung 1024 px; ảnh xám tô màu bằng shader.
