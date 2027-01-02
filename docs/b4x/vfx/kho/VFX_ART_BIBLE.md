# VFX Art Bible (hợp nhất STYLE_GUIDE_VFX và BANG_CHUAN_VFX)

Trạng thái cả file: **ĐANG THỬ** (chuẩn khởi điểm, chủ dự án chưa duyệt). **Chiến đấu theo [Combat 3D mịn](VFX_COMBAT_3D_MIN.md); trái nhau thì file đó thắng.** Khi trái `../STYLE_GUIDE_VFX.md` về kỹ thuật màu/alpha thì theo `VFX_TECHNIQUES.md` mục 0. Khung = 1/60 s, H = chiều cao hero, px tính ở 540x960.
Liên quan: [Playbook](VFX_CREATION_PLAYBOOK.md) · [Checklist](VFX_QUALITY_CHECKLIST.md) · [Realtime](VFX_REALTIME_RULES.md)

## 1. Một câu
Tiền sử: đá, gỗ, xương, đất, lửa. Hiệu ứng là **vật thật bị tác động**, không phải ký hiệu đồ hoạ.

## 2. Luật [CHUNG]
1. Nhìn ra chất liệu: tắt tiếng vẫn biết trúng đá, gỗ, đất, giáp hay thịt.
2. Một đòn một hình chính cỡ bán kính tác dụng, đọc được trong 2 khung; rồi vài hình vừa (1/3), rồi chi tiết mịn (1/20). Hạt mịn một mình không phải hiệu ứng.
3. Có trọng lượng: nặng lấy đà lâu, chạm thì khựng, bụi thấp; nhẹ nảy, tắt nhanh.
4. Tan bằng rách, xói, co, đứt mảng. Cấm giảm độ đục đều cả hình.
5. Thứ tự nổi: vùng nguy hiểm > hero > quái > đòn ta > đồ rơi > trang trí.

Cấm: một đốm tròn gradient trơn làm lửa/khói/bụi (gradient có nhiễu, có tan thì được); nón, hộp, cầu trơn làm đạn/mảnh/vệt; viền đen quanh hiệu ứng; sao phẳng, vòng kẻ dày, vòng đồng tâm, vạch kẻ làm hình chính cú trúng hoặc làm vùng báo của kỹ năng ta; tăng glow/số hạt/rung để che hình xấu; một chùm bụi dùng cho mọi vũ khí.
Vòng ở hồi máu/thuần hoá là tín hiệu trạng thái, không phải hình cú trúng: **cần chủ dự án đồng ý trước**.

## 3. Câu hỏi chọn hình
Trả lời trước khi vẽ: (a) người chơi cần biết gì: ai làm, tốt/xấu, ở đâu, khi nào, rộng tới đâu; (b) chất gì; (c) lực đi hướng nào; (d) cảm xúc gì.

| Câu hỏi | Nếu | Thì |
|---|---|---|
| Tốt hay nguy? | gây hại | nhọn, gai, nêm, lệch trục |
| | che chở, lành | tròn, cong kín, đi lên, không chớp gắt |
| Chất? | rắn | khối góc cạnh 3 cỡ (to:vừa:vụn khoảng 1:3:8), rơi, nảy 1 lần, nằm lại |
| | hạt rời (đất, tro) | cụm lệch cỡ, nặng, bám đất, lắng |
| | lỏng | dải liền + giọt; đứt thành giọt, không mảnh góc cạnh |
| | khí (khói, lửa) | cụm to cho dáng, có lỗ, mép đứt thành mảng |
| | điện | đường gãy thân to đến nhánh tơ, hiện trọn, không "bay chậm" |
| | tinh thần | đường cong đi lên hoặc khép quanh đối tượng |
| Lực? | toả / xuống / lên / xuyên / hút vào | quyết định trục silhouette; xuyên: nêm dài dẫn đầu, đuôi xé |
| Có vùng tác dụng? | có | rìa vẽ trên đất đúng hitbox (không rộng quá 10%) |
| Lặp hay một lần? | lặp (môi trường) | nhịp đều, xem mục 6 "Liên tục" |
| | sự kiện | nhịp dồn, lấy đà, đỉnh, tan |

Nguồn: `../nghien_cuu/04_HINH_NHIP_MAU.md` (LÝ THUYẾT, có link).

## 4. Màu, sáng [CHUNG]
| Nhóm | Màu |
|---|---|
| Lửa lõi ra mép | `#FFF1B8` `#FFC23D` `#FF7A1E` `#C2361A`; than nguội `#5A1A10` |
| Bụi đất | `#D8B98C`, tối `#8A6640` |
| Đá | `#A39A8E`, mặt vỡ `#D2C2AB`, tối `#6F675F` |
| Gỗ / ruột gỗ | `#A8763F` / `#E0B878` |
| Xương, ngà | `#EFE2C0` |
| Linh lực (chỉ kỹ năng, đòn cường hoá) | ngọc `#37D0C2` |
| Đỏ nguy hiểm | chỉ của địch |

- Môi trường vẽ tay: 3-4 bậc giá trị. Chiến đấu: chuyển màu mịn theo nhiệt. Lõi gần trắng nhỏ, tối đa 4 khung; bão hoà cao nhất ở đỉnh, dư âm xỉn hơn nền. Tránh V 0% và 100%.
- Sáng lên ngả vàng, tối đi ngả đỏ/tím/xanh, đừng chỉ pha đen.
- Không HDR: "phát sáng" bằng tương phản (nền tối mềm quanh lõi, quầng cam **phủ** chứ không cộng). Cộng sáng chỉ cho lõi nhỏ, ngắn: trên cỏ ban ngày nó làm vàng ngả xanh. Ban đêm màu ngà ngả xám, phải bù sáng.
- Chất chưa có trong bảng: tự chọn 3 màu lõi/thân/mép, thử trên nền đất ngày và đêm, ghi vào phiếu thiết kế; không tự thêm vào bảng này khi chưa được duyệt.
- Nguồn sáng (lửa, sét, nổ) phải chiếu lên đất và vật quanh nó, cùng nhịp.

## 5. Phân bậc
| Cấp | Phủ màn đỉnh | Khựng | Rung | Khác biệt nhận ra ngay |
|---|---|---|---|---|
| Đòn thường | 2% (Lao 4%) | 0-2 (Lao 5) | không (Lao rất nhẹ) | mảnh theo chất liệu |
| Cường hoá | 5% | 5 | nhẹ | bụi bật theo hướng đòn, mảnh to |
| Chí mạng | 5% | 4 | nhẹ | vết toác sáng ngắn, tiếng riêng |
| Kỹ năng | 15% | 7 | vừa | đất nứt, khối đá bật |
| Diện rộng | 15%, vòng mảnh 30% | 7 | vừa | rìa đúng bán kính thật |
| Trùm | 20%, có báo trước | 9 | mạnh, ngắn | đỏ báo nguy, luôn có khoảng né |

Lên bậc bằng **hình và nhịp** trước, cỡ và sáng sau. Một đòn một đỉnh sáng.

## 6. Nhịp [CHUNG]
- Lấy đà đi ngược đỉnh (co trước nở, tối trước sáng, hút trước toả). Đòn tự động liên tục: lấy đà hình không làm trễ gameplay.
- Đỉnh trong 1/4 đầu tuổi thọ; khung gây tác dụng = khung đỉnh. Đường cong không tuyến tính: nở ease-out, rơi ease-in.
- Liên tục: khởi động 12-30 khung, lặp dài >= 64 khung hoặc 2-3 lớp chu kỳ lệch nhau (vd 37, 53, 71), tắt bằng ngừng sinh và để phần cũ tự tan.
- Chớp toàn màn không quá 3 lần/giây.

## 7. Bảng chuẩn ba hiệu ứng nền [RIÊNG]
Chi tiết đạt/chưa đạt và ảnh tham chiếu: `../BANG_CHUAN_VFX.md` mục 1-4. Chủ dự án chọn 01/01/2027: lửa trại **vẽ tay**; chiến đấu **3D mịn**. Hai dòng bụi và nổ dưới đây chỉ là yêu cầu về dáng, phong cách theo file chiến đấu.
- Lửa trại: cao 0,8-1,1 H, cao/rộng 1,3-1,8, >= 6 củi, 3-4 dải màu, lõi thấp.
- Bụi va chạm: rộng/cao >= 2, rỗng giữa, đáy bám đất, sỏi bay cong rồi rơi.
- Nổ: 5 pha chớp, cầu lửa, lửa lẫn khói, khói, tro; tan bằng thủng từ trong.

## 8. Hai vũ khí mẫu [RIÊNG]
Ná: giòn, nảy, sỏi thật xoay, vệt 0,6-0,8 m, dăm nảy ngược. Lao: nặng, xuyên, cắm ngập, dăm văng sau lưng, cán rung. Chi tiết khung: `../nghien_cuu/02_GAME_FEEL.md` mục 6.
