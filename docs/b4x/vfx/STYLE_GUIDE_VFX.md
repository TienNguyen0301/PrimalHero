> Bản hợp nhất và bản đang dùng: [kho/VFX_ART_BIBLE.md](kho/VFX_ART_BIBLE.md) và cả thư mục `kho/`. Nếu trái nhau (nhất là công thức màu/alpha) thì theo kho.

# VFX Style Guide của PrimalHero (Beastback)

Bản 1, 01/01/2027. Căn cứ: ba bản nghiên cứu trong `nghien_cuu/`, kiểm kê `KIEM_KE_VFX.md`. Các con số là tiêu chuẩn khởi điểm, chỉnh theo hình thật chứ không theo giấy.

## 1. Một câu
Vật chất thời tiền sử: đá, gỗ, xương, đất, lửa. Hiệu ứng là **vật thật bị tác động** (đá vỡ, đất bắn, gỗ toác, lửa bén), không phải ký hiệu đồ hoạ (sao, vòng, vạch kẻ, nón).

## 2. Năm luật
1. **Nhìn ra chất liệu.** Tắt tiếng vẫn biết vừa trúng đá, gỗ, đất, giáp hay thịt.
2. **Một đòn một hình chính.** Hình chính đọc được trong 2 khung; các thứ khác chỉ phụ hoạ.
3. **Có trọng lượng.** Vật nặng lấy đà lâu, bay cong, chạm thì khựng, bụi thấp và nặng. Vật nhẹ nảy, tắt nhanh.
4. **Tan, không mờ.** Khói, bụi, lửa đứt thành mảng rồi biến mất; cấm giảm độ đục đều cả hình.
5. **Không che gameplay.** Vùng nguy hiểm > hero > quái > đòn của ta > đồ rơi > trang trí.

## 3. Cấm
- Đốm tròn mờ (radial gradient) làm lửa, khói, than, bụi.
- Nón, hộp, cầu trơn một màu làm đạn, mảnh vỡ, vệt bay. Viền đen quanh hiệu ứng.
- Ngôi sao phẳng, vòng đồng tâm, vạch kẻ thẳng làm hình chính của cú trúng.
- Tăng glow, tăng số hạt hay rung máy để che hình xấu.
- Cùng một chùm bụi cho mọi vũ khí.
- Hiệu ứng dùng giờ máy (`Time.get_ticks_msec`) cho chuyển động, hay thả hạt theo mỗi khung vẽ.

## 4. Màu
| Nhóm | Màu |
|---|---|
| Lửa (lõi ra mép) | `#FFF1B8` `#FFC23D` `#FF7A1E` `#C2361A`; than nguội `#5A1A10` |
| Bụi đất | `#D8B98C`, tối `#8A6640` |
| Đá | `#A39A8E`, mặt vỡ sáng `#D2C2AB`, tối `#6F675F` |
| Gỗ | `#A8763F`, ruột gỗ `#E0B878` |
| Xương, ngà | `#EFE2C0` |
| Linh lực bộ lạc (chỉ kỹ năng, đòn cường hoá) | ngọc `#37D0C2` |
| Nguy hiểm của địch | đỏ, **không** dùng cho đòn của ta |

Lõi trắng chỉ tồn tại tối đa 4 khung. Độ bão hoà cao nhất nằm ở lúc chạm, dư âm luôn xỉn hơn nền.

## 5. Phân cấp (khung = 1/60 giây)
| Cấp | Phủ màn tối đa | Khựng | Rung | Khác biệt nhận ra ngay |
|---|---|---|---|---|
| Đòn thường | 2% (Lao 4%) | 0–2 (Lao 5) | không (Lao rất nhẹ) | mảnh theo chất liệu |
| Cường hoá | 5% | 5 | nhẹ | bụi đất bật theo hướng đòn, mảnh to |
| Chí mạng | 5% | 4 | nhẹ | vết toác sáng ngắn ở điểm chạm, tiếng riêng |
| Kỹ năng chủ động | 15% | 7 | vừa | đất nứt, khối đá bật lên |
| Diện rộng | 15%, vòng mảnh 30% | 7 | vừa | rìa vùng nhìn ra đúng bán kính thật |
| Trùm | 20%, báo trước bằng đất rung, bụi | 9 | mạnh, ngắn | đỏ báo nguy, luôn có khoảng né |

## 6. Năm giai đoạn bắt buộc của kỹ năng
Lấy đà (bóng điểm rơi, sỏi vụn rung) → giải phóng → bay (bóng to dần) → tác động (đỉnh trong 1/4 đầu tuổi thọ) → dư âm (bụi tan 0,5 giây, vết nứt mờ 1,5 giây).

## 7. Bản sắc hai vũ khí mẫu
| | Ná | Lao |
|---|---|---|
| Cảm giác | giòn, nảy, liền tay | nặng, xuyên, dứt khoát |
| Đạn | viên đá thật xoay, vệt khí mảnh 0,6–0,8 m | cây lao thật chúc theo cung, hai vệt gió mảnh ở đuôi |
| Trúng | sỏi nảy ngược lên, dăm đá, quái bẹp rồi bật | cắm ngập, dăm văng ra sau lưng, cán rung, quái bị đẩy |
| Trượt | sỏi nảy trên đất, chụm bụi nhỏ | cắm đất nghiêng, đất toác nhỏ |
| Tiếng | "tách" + "cắc" dưới 120 ms | vút trầm + "phập" + gỗ rung 300 ms |
| Dư âm | tắt trong 10 khung | 40–50 khung |

## 8. Lửa
Bốn dải màu mép mềm, lõi nằm thấp, gốc đặc, ngọn đứt mảng; hai lưỡi phụ hai bên; ngả theo gió chung (`FxFire.wind`). Tàn 2x5 px, sống 0,6–1,4 giây, mỗi hạt một đường. Khói chồng thành cột, mỏng dần, tan bằng xói mòn. Đèn nhấp nháy ±10%, cùng nhịp ngọn lửa (`FxFire.flicker()`). Lửa là nguồn ấm duy nhất trong cảnh đêm.

## 9. Kỹ thuật (Compatibility, web, Redmi Note 8)
- Dùng `FxFire`, `FxSheet`, `FxRock`, `FxImpact`, `FxSound`. Không đẻ node theo từng đòn; dùng lại ô cố định.
- Alpha nhân trước: `ALBEDO = màu * a; ALPHA = a`. Không đổi linear (đã đo 01/01/2027; công thức pow cũ gây viền nâu, khói đen).
- Shader mới phải thêm vào `scripts/world/warm.gd`, kể cả bản `use_custom_data`.
- Ngân sách thêm so với bản 1.5: tối đa 10 lượt vẽ, 150 hạt ảnh chuỗi, diện tích trong suốt dưới 2 lần màn hình, ảnh VFX dưới 48 MiB bộ nhớ.
- Hình chạm, khựng, tiếng phát trong **cùng khung** với lúc trừ máu. Chuyển động tính theo `dt`.
- Mọi hiệu ứng mới tắt được bằng công tắc B4x; bản lưu cũ chạy như 1.5.

## 10. Nghiệm thu một hiệu ứng
Xem chuyển động trong gameplay, khổ 360x640 thật: (1) tắt tiếng vẫn hiểu; (2) xem chậm từng khung không thấy hình học thô; (3) 12 quái vẫn thấy hero; (4) lặp 10 lần không thấy giống hệt; (5) hợp nền sáng lẫn đêm.
