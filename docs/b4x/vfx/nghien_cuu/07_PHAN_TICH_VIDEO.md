# 07. Phân tích video tham khảo (chỉ rút nguyên lý)

Trạng thái: **nghiên cứu, chưa kiểm chứng trong game**. Không sao chép hình, nhân vật, thương hiệu.
Nguồn: video chủ dự án gửi, 780x1688, 60 fps. Giây = thời gian tuyệt đối; F = số khung 60 fps (F = giây x 60).
Màu lấy từ điểm ảnh video đã nén (sai số vài đơn vị). L = độ sáng 0-255 trung bình vùng chơi (y 150-1150). Rung đo bằng tương quan pha.
**[THẤY]** = có trong khung hình. **[SUY]** = cách dựng tôi đoán, video không chứng minh được.
Ảnh minh chứng ở `/tmp/claude-1000/s/522718998840/scratchpad/vid/b/` (tạm): hit_d, beam_c, pillar, mark, dan, tan (.jpg).

## 1. Đoạn 4-12 s: bóng tối, loạt đạn, đánh dấu, nổ, tan

### 1a. Quầng bóng tối, dịch chuyển, tan vào khói
| [THẤY] | [SUY] / dựng trong Godot |
|---|---|
| 4.0-5.3: quầng là **mảng đen cạnh nhọn kiểu lưỡi lửa**, viền mảnh sáng #C6E0DF-#9FB2B6, thân #060510-#141828; đổi hình khoảng mỗi 5 khung; vài đốm sáng nhỏ bay lên; vệt nứt đen dưới chân | Flipbook mảnh cắt cạnh cứng + viền sáng theo ngưỡng alpha (alpha scissor, viền = dải ngay trên ngưỡng). Vết đất là quad riêng |
| 5.30 (F318) cắt cảnh 1 khung sang cận cảnh, L 98 -> 29. Nền tối xanh đen, nhân vật đọc nhờ viền | Đổi camera + environment |
| 6.0-6.3 (F360-380): khói mềm #0D0E1A phủ từ chân lên đầu, nuốt nhân vật trong ~24 khung; viền sáng còn lại cuối cùng | Khói billboard mềm + nhân vật dissolve bằng noise theo trục Y |
| 6.4-7.0: khói phủ sân, tan dần, địch lộ ra dạng bóng tối | Vài quad khói lớn cuộn UV |
| Afterimage: **không thấy** bản sao mờ của nhân vật trong khung đã xem | Không kết luận được |

### 1b. Loạt đạn (7.33-9.45)
| [THẤY] | [SUY] |
|---|---|
| Lớp: (1) chớp đầu nòng hình sao trắng 2-4 khung, (2) thoi đạn dài, nhọn hai đầu, trắng lõi #FCFEFD, (3) quầng xám mờ, (4) đích nhuộm cam ~6 khung, (5) số 248 hiện sau trúng ~5 khung | Đạn = quad kéo dài theo vận tốc, additive; nhuộm đích = instance uniform `flash` |
| Đạn đi hết nửa sân trong ~5 khung (F440-445), vệt đuôi còn 2-3 khung | Không cần vật lý; tween thẳng |
| Nền L 49 -> 63, p95 220: nền tối cố định nên đạn trắng đọc rất rõ dù nhiều | |
| Mật độ tăng dần: 1 tia ở F440, hàng chục ở F520-560, tắt gọn trong ~8 khung (F563-570) | Tăng tốc độ sinh theo thời gian, cắt nguồn một lần |
| Bộ đếm đổi màu theo ngưỡng trắng, xanh, tím, vàng, đỏ; vòng nhỏ nở ra mỗi lần đổi màu | Label + tween scale |

### 1c. Đánh dấu rồi kích nổ (9.90-12.0)
| Pha | Giây / F | [THẤY] | [SUY] |
|---|---|---|---|
| Lắng | 9.50-9.90 / 570-594 | diff khung ~0.5: gần đứng yên, địch bốc khói đen | khoảng nghỉ cố ý |
| Đánh dấu | 9.92-10.17 / 595-610 | ký hiệu mặt nạ nhọn sáng #E8FBEA/#DDEBDA trên **từng** địch, sáng nền dưới chân, L 32 -> 48 | billboard + quad sáng đất |
| Hút vào | 10.20-10.32 / 612-619 | mảnh đen mảnh bay **hội tụ** vào đích (~8 khung) | MultiMesh mảnh, vận tốc hướng tâm |
| Trúng | 10.33 / 620 | mặt nạ phóng to ~1.3 lần + số 161 trong 1 khung; L đỉnh 61 tại 10.40 (F624) | scale punch |
| Nổ | 10.38-10.50 / 623-630 | quả sáng trắng, tia kim, rồi gai đen viền sáng trùm sân; vòng xanh trắng #CADDD9 quét xuống rồi ra ngoài tới ~11.4 | gai = mesh/quad nhiều bản; vòng = quad ring nở scale, mờ dần |
| Tan | 11.0-12.0 / 660-720 | khối đen **co nhỏ, rách dần** và bay lên, viền sáng giữ đến cuối, còn lại vệt sáng hình cỏ trên đất rồi tắt; L 33 -> 53 | dissolve theo noise: tăng ngưỡng, viền sáng tại mép ngưỡng (không fade alpha) |

Phản ứng mục tiêu: nhuộm màu, ký hiệu, số. **Không thấy** đẩy lùi hay khựng rõ ràng.

## 2. Đoạn 16-24 s: trạng thái, telegraph, cột lửa

### 2a. Trạng thái trên người địch (16.0-17.6)
| [THẤY] | [SUY] |
|---|---|
| Lửa: tua vàng cam #F4B649/#FEBC3D bám **nửa dưới** thân, thân địch vẫn tối ở giữa nên silhouette còn; độc: phủ xanh lá toàn thân + bong bóng; số tầng là icon nhỏ trên đầu | Quad lửa sau + trước chân, thấp; độc = nhuộm vật liệu |
| Quầng lửa cam quanh nhân vật #F6AE6D, hạt than trôi lên, đổi hình ~5 khung, sáng lan lên mặt đất | flipbook + quad sáng đất additive |

### 2b. Đại chiêu (17.65-23.2), thuộc loại điện ảnh
| Pha | Giây / F | [THẤY] |
|---|---|---|
| Cắt cảnh | 17.67 / 1060 | 1 khung, L 110 -> 42; camera thấp, trời tối tím #0B0724-#201A3C |
| Lấy đà | 17.7-18.5 | gần đứng yên, chỉ tư thế + lửa nền |
| Tích | 18.5-19.0 / 1110-1140 | chớp tại tay #FDE5CA + tia lửa nhỏ; **đường ngắm mảnh 2-4 px** dựng thẳng lên trời |
| Trời đáp | 19.0-19.75 / 1140-1185 | mây chuyển đỏ #8F3737/#5C1826, vòng lỗ mở trong ~20 khung, tâm vàng, cột sáng mờ rọi xuống |
| Telegraph | 19.83-20.17 / 1190-1210 | về góc cao; **vòng tròn đỏ trên đất** + đường mảnh; vòng thu/mờ dần, mất ở ~20.25 |
| Nín | 20.25-20.63 / 1215-1237 | ~23 khung gần bất động (diff 0.7-1.0), L 43: tối nhất trước cú đánh |
| Giáng | 20.633 / 1238 | **cột đầy đủ trong 1 khung**, đáy phình; L 44 -> 77, vùng cực sáng 0 -> 5% |
| Sóng méo | 20.65-20.73 / 1239-1244 | cầu khúc xạ có tách màu nở ra trong ~5-6 khung |
| Nứt, tường lửa | 20.83-21.8 | nứt đất phát sáng lan từ tâm, vòng sáng ở mép vùng, lửa hai bên cao hết màn; số 40/42 ~21.3 |
| Tan | 21.85-22.3 | tường lửa biến trước, cột thon còn sợi chỉ, rồi tắt |
| Dư chấn | 22.3-23.0+ | vết nứt nguội: vàng -> cam -> đỏ sẫm; còn tới lượt sau |
| Hồi sáng | 22.5-23.2 | L 43 -> 94 trong ~40 khung; UI trở lại 22.6 |

Màu cột (thứ bậc): lõi #FEF9F0 (26%) > #FCE8DC > #F9BC9D > #F49463 > ngoài #B33326; nền bao #371F34, L cột 150 so nền 43.
Rung: 20.63 biên ~26 px/780 (3% bề ngang), còn ~3-5 px sau ~10 khung, **rung nền kéo tới ~21.55** (~0.9 s).
[SUY] cột = 2-3 trụ lồng nhau unshaded cuộn noise; nứt = quad Voronoi có ngưỡng nhiệt giảm; méo = screen texture (tránh trên máy yếu); trời = màu environment + quad vòng.

## 3. Đoạn 33-36.5 s: hút năng lượng, tia nhiều lớp, va chạm

| Pha | Giây / F | [THẤY] | [SUY] |
|---|---|---|---|
| Hút | 33.0-33.55 / 1980-2013 | hàng chục **ribbon mảnh cong** vàng cam chảy về mũi súng; lõi sáng tại đầu súng lớn dần, xoáy; đối trọng là khối sáng lạnh #ECFAFB bên trái | ribbon mesh theo đường Bezier, UV cuộn về điểm hút |
| Tối dần | 33.55-33.75 / 2013-2025 | ribbon rút hết; L 42 -> 23, chỉ còn đốm vàng, khối lạnh, vòng ngắm | hạ exposure nền |
| Nín | 33.75-33.95 / 2025-2037 | ~15 khung bất động (diff 0.2-0.5) | |
| Phóng | 33.967 / 2038 | tia dài đầy đủ **trong 1 khung**; L 22 -> 60, vùng cực sáng 2 -> 11%; rung ~13 px, hết sau ~8 khung | mesh kéo dài bật một lần |
| Trúng | 34.067 / 2044 (sau 6 khung) | tia lửa kim toả tại điểm trúng, số 1,493! liên tiếp, mảnh kim loại văng | mảnh = MultiMesh có trọng lực |
| Toàn cảnh | 34.317 / 2059 | cắt 1 khung sang góc rộng, tia thẳng đứng, vòng sáng đồng tâm trên đất | |
| Phụ | 34.5-35.0 / 2070-2100 | mảnh vỡ tung, cửa kính vỡ, đốm vàng | |
| Tan | 35.0-35.3 / 2100-2118 | tia co từ **đuôi lên đầu**, để lại vệt rách cam ngoằn ngoèo trên trời; lửa đất còn lại | |
| Dư | 35.3-36.4 | diff giảm dần về ~0.5; đốm than tắt thưa | |
| Nổ trễ | 36.417 / 2185 | khối lạnh phát nổ: flash + tách màu + mờ toả, số phóng to; 6 khung sau mới mọc gai trắng cạnh cứng | |

Lớp tia: lõi trắng #FEF6ED (đặc, thẳng) / thân kem #FCF4E8 / tua rìa vàng #EED5A2 răng cưa có **mảng rỗng tối** / chớp sao ở gốc / quầng. Nền L 22 -> chênh sáng lõi khoảng 230 đơn vị.
Điểm phát: đầu vũ khí. Điểm trúng: thân boss ngay phía trước. Mục tiêu: **không thấy** khựng hay đẩy lùi rõ; phản ứng là mảnh văng và số.

## 4. Đoạn 40-46 s: đòn thường và làm nổi mục tiêu

| Pha | Giây (phát ở 44.0) / khung tính từ 44.000 | [THẤY] | [SUY] |
|---|---|---|---|
| Chọn đích | ít nhất 43.5-44.10 / F0-6 | đích nhuộm đỏ hồng #F23057 toàn thân + vòng dưới chân + mũi tên trên đầu; các con khác giữ màu tối | instance uniform tô màu + quad vòng |
| Bắn | 44.117 / F7 | cùng 1 khung: chớp nòng, vạch đạn, chớp trúng (bay ~0 khung) | hitscan |
| Số | F9-13 | hiện nhỏ, **phóng quá cỡ ở F11**, co về ở F13 | tween back-out |
| Vạch + chớp nòng | F7-15 (~9 khung) | vạch trắng kem đứt thành 2 đoạn, tia kim quanh nòng, sáng hắt lên đất | |
| Khói đạn | F16-23+ | vạch biến thành **dải khói vàng lượn** rồi vỡ thành cục | flipbook dải khói |
| Vòng trúng | F16-45 | vòng cam/vàng tại đích, vài mảnh | |

Nền L 60 -> 75 (p95 113 -> 236), về 62 sau ~17 khung. Rung nhẹ ~1-5 px trong ~16 khung. **Không thấy** dừng hình (hitstop) ở bất kỳ khung nào của cả 4 đoạn; nhịp "nặng" đến từ khoảng nín trước cú đánh.
44.6+: ký hiệu viền vàng ngoằn ngoèo trên một địch khác; không đủ rõ để biết là trạng thái gì.

## 5. Bảng nhịp mẫu đo được (khung 60 fps) và đề xuất cho game thời gian thực

| Loại | Đo trong video | Đề xuất Beastback (chưa nghiệm thu) |
|---|---|---|
| Đánh thường | làm nổi đích >=7 / phóng 1 / vạch 9 / khói đuôi 8-10 / tổng ~30 (0.5 s) | lấy đà theo animation 6-8 / trúng 1 / vạch 6 / khói 8; tổng <=24 |
| Đòn nhiều phát | mỗi phát: sao 3, bay 5, nhuộm đích 6, số trễ 5; cắt đuôi 8 | giữ, tối đa ~6 phát cùng lúc |
| Đánh dấu - kích nổ | nghỉ 24 / dấu 15 / hút 8 / bung 1 / đỉnh sáng +4 / tan ~60 | nghỉ bỏ / dấu 12 / hút 8 / tan 30 |
| Tia tích lực | hút 33 / tối 12 / nín 15 / phóng 1 / trúng +6 / phụ 40 / tan 20 | hút 20 / nín 6 / phóng 1 / tan 18 |
| Cột từ trời | tích 30 / trời 45 / vòng đất 20 / nín 23 / giáng 1 / méo 6 / cháy 70 / tan 25 / nguội >60 | vòng đất 36-45 **hiện đến đúng lúc giáng** / giáng 1 / cháy 24 / nguội 60 |
| Rung | thường 1-5 px/16 khung; tia 13 px/8; cột 26 px/10 + nền 55 | 0.5% / 1.5% / 3% bề ngang, có nút tắt |

## 6. Nguyên lý: dùng được đến đâu trong game di chuyển tự do

Game mẫu đứng yên, theo lượt, nên được phép cắt cảnh, làm tối cả màn, khoá điều khiển. Beastback thì không.

| # | Nguyên lý | Mức | Cách làm cho thế giới tiền sử |
|---|---|---|---|
| 1 | Làm nổi đích trước đòn (tô màu + vòng chân) | **Dùng thẳng** | đòn tự động: viền/nhuộm đỏ đất + vòng đá vụn; chỉ 1 đích nổi |
| 2 | Trúng tức thì 1 khung, dư âm kéo dài (1 : 9 : 20+) | **Dùng thẳng** | chớp + vụn xương/đá 1 khung; bụi tan chậm |
| 3 | Khoảng nín ngay trước cú mạnh | Đổi cách | không đứng hình thế giới: 6-9 khung riêng hiệu ứng và tay vung lặng lại, hạt ngừng sinh |
| 4 | Hút vào rồi bung ra | Đổi cách | 8-20 khung: than, lá, sỏi bị kéo về rìu/lao; **bám theo hero đang chạy** (tọa độ cục bộ) |
| 5 | Hạ sáng nền để hiệu ứng nổi | Đổi cách | chỉ đại chiêu, nhân albedo môi trường xuống ~0.7 trong <0.5 s; địch, telegraph, hero không tối; không cắt cảnh |
| 6 | Thứ bậc màu 3-4 tầng, lõi gần trắng rất nhỏ, rìa bão hoà, khung tối | **Dùng thẳng** | lửa: #FEF9F0 / #F9BC9D / #F49463 / #B33326; xương: kem/vàng đất/nâu; máu cây: vàng lục/lục/lục đen |
| 7 | Hình cạnh cứng, viền sáng mảnh quanh khối tối | **Dùng thẳng** | khói đen hắc ín, lông quạ, đá nham thạch: đọc được trên nền sáng lẫn tối mà không cần glow |
| 8 | Tan bằng cách rách và co theo ngưỡng noise, viền giữ đến cuối | **Dùng thẳng** | một shader dissolve dùng chung cho khói, lửa, xác |
| 9 | Dư chấn trên đất nguội dần theo dải màu | Đổi cách | vết nứt/cháy là quad (Compatibility không có Decal), giới hạn số lượng, 1-2 s; vết trang trí phải khác hẳn vùng còn gây sát thương |
| 10 | Telegraph đất | Đổi cách | game mẫu chỉ để trang trí và tắt sớm; ta phải giữ đến đúng khung trúng, có vạch đầy dần, bán kính đúng hitbox |
| 11 | Số sát thương phóng quá rồi co; tổng đổi màu theo ngưỡng | Đổi cách | gộp số theo đích, tối đa ~8 số trên màn; đổi màu ngưỡng dùng cho combo |
| 12 | Trạng thái bám nửa dưới thân, chừa silhouette | **Dùng thẳng** | cháy: lửa ngang gối; độc: nhuộm + bọt; choáng: vật quay trên đầu |
| 13 | Rung tỉ lệ sức đòn, tắt nhanh | Đổi cách | đánh tự động liên tục thì đòn thường không rung; chỉ trúng nặng |
| 14 | Đạn nhanh vẽ bằng thoi nhọn kéo dài | Đổi cách | lao/đá **phải có thời gian bay** khớp gameplay; dùng thoi + đuôi ngắn 3-4 khung |
| 15 | Ribbon chảy về điểm tụ báo nguồn lực | Đổi cách | dùng cho nhặt đồ/hút hồn thú; 3-6 sợi, ArrayMesh tự dựng (Compatibility không có trail hạt GPU) |
| 16 | Tia/cột đặc xuyên màn | **Không dùng** | che đường né ở màn dọc cúi 57 độ; thay bằng cọc đá trồi, cột đất ngắn (cao <= 2 thân người), hàng gai chạy dọc đất |
| 17 | Cắt cảnh, cận mặt, thẻ tranh, zoom đổi góc | **Không dùng** | mất điều khiển 3.5-7 s, sống còn thời gian thực không chịu được; cùng lắm zoom FOV 3-5% |
| 18 | Phủ khói/gai kín sân, tách màu, mờ toả, méo màn hình | **Không dùng** | che địch; đọc screen texture đắt trên Android yếu |

Ghi chú Godot 4.7.2 Compatibility [SUY, phải đo]: đạn, mảnh, tia kim = MultiMesh/CPUParticles3D; lửa, khói = flipbook cạnh cứng + alpha scissor; quầng = quad additive, không trông vào glow; nhấp trúng = instance uniform; làm nóng shader trước trận (xem ghi chú giật do dịch shader).

## 7. Lỗi và thứ đáng tránh thấy ngay trong video
- 10.4-11.3: gai đen trùm kín sân, không còn thấy địch nào còn sống.
- 8.9-9.4: hàng chục số "248/249" chồng nhau, cộng đạn và vạch máu, mất thông tin; số giống nhau lặp lại vô ích.
- 20.65-21.8: lõi cột bão hoà trắng nuốt địch giữa sân; tường lửa đỏ chiếm hai bên, đỏ này trùng màu thanh máu và vòng cảnh báo.
- 20.25: telegraph tắt ~0.4 s trước khi giáng.
- 36.42: flash + tách màu che cả boss; nguy cơ khó chịu với người nhạy sáng.
- 5.8-5.9: quầng bóng bị **cắt ngang thẳng** ở chân (lộ mép mặt phẳng/giao đất).
- Khói mềm mờ (6.0-7.0) lệch phong cách so với mảnh cạnh cứng cùng kỹ năng, nhìn như vết bẩn.
- Chuỗi mất điều khiển: 5.3-12.0 (~6.7 s), 17.7-22.6 (~5 s). Xem lần đầu thì đẹp, lặp lại sẽ mệt.
