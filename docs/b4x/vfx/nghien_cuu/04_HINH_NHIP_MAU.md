# Hình, nhịp, màu: bộ quy tắc cho hiệu ứng CHƯA từng làm (01/01/2027)

Bổ sung 01, BANG_CHUAN_VFX, STYLE_GUIDE_VFX; không lặp phần lửa/bụi/nổ ở đó.
Ký hiệu: **[Sn]** = đọc được ở nguồn (mục 8; đọc qua bản tóm tắt của công cụ tải trang, mức "bài viết/diễn đàn", chưa phải chuẩn đo). **[Đ]** = suy luận/con số của tôi, PHẢI thử trong game.
**(CHUNG)** = áp cho mọi hiệu ứng; **(RIÊNG x)** = chỉ loại x. Khung = 1/60 s. H = chiều cao hero.

## 0. Bốn câu hỏi trước khi vẽ (CHUNG) [Đ]
1. Người chơi cần biết gì: ai làm gì, tốt hay xấu, ở đâu, khi nào, rộng tới đâu? Hình chính trả lời câu này [S1][S2].
2. Chất gì: rắn / hạt rời / lỏng / khí / điện / tinh thần. Quyết định CÁCH VỠ và RƠI.
3. Lực đi hướng nào: toả, xuống, lên, xuyên tới, xoáy vào. Quyết định trục silhouette.
4. Cảm xúc: nguy / mạnh / lành / thân. Quyết định độ nhọn và tốc độ.
Thứ tự làm: khối xám phát đúng nhịp → duyệt nhịp → mới vẽ hình, màu [S3] (khối xám đã thấy được lực).

## 1. Chọn hình (nếu... thì... vì...)
| Nếu bản chất là | Hình chính | Vỡ / tan thành | Đừng | Phạm vi, nguồn |
|---|---|---|---|---|
| Gây sát thương, nguy | nhọn, gai, nêm, lệch trục | mảnh sắc | tròn đều | CHUNG [S9] (nguồn thiết kế nhân vật/level, áp sang VFX là suy luận) |
| Che chở, lành, thân | tròn, cong kín, giọt | đốm tròn nhỏ dần, bay lên | gai, chớp gắt | CHUNG [S9] |
| Rắn (búa đập đá) | đa giác mặt phẳng, 3 cỡ: 1-2 tảng, 4-6 cục, vụn; khe nứt toả từ điểm đập | tảng rơi, nảy 1 lần, nằm lại | đá tan/mờ giữa không | RIÊNG rắn [Đ][S13] |
| Lỏng (thác, tung nước) | dải liền + vương miện + giọt đuôi nhọn; giọt nhanh thì dài, giọt đứng thì tròn [S10] | đứt thành giọt/bọt, càng xa tâm càng nhỏ [S5] | mép gai, mảnh góc cạnh | RIÊNG lỏng |
| Thác liên tục | tách 5 lớp: dải đổ, tung chân, bọt trắng, vành bọt, mù [S11] | mù thưa dần | một tấm cuộn UV | RIÊNG thác; "tách lớp theo bộ phận vật lý" thì CHUNG |
| Điện (sét) | đường gãy khúc, thân to → nhánh → tơ; lõi hẹp sáng trong quầng [S12] | đứt đoạn, nhánh tắt trước thân [S12] | cho tia "bay" từ từ tới đích [S6] | RIÊNG điện |
| Tinh thần (hồi máu, thuần) | đường cong đi LÊN hoặc khép vòng quanh đối tượng; lá, giọt, tim/sừng cách điệu | tan thành đốm bay lên | hình nổ toả ra | RIÊNG phép lành [Đ] |
| Xuyên tới (lao xuyên, lướt) | nêm/lưỡi dài dẫn đầu sắc, đuôi xé; vật nhanh cần nhoè/smear nếu không trông như rớt khung [S2] | đuôi đứt từ phía sau | quầng tròn quanh thân | RIÊNG lao |
| Nặng giậm đất (cự thú) | vành thấp rộng ≥3:1 từ đúng bàn chân, rỗng giữa; vài tảng thật + bụi mịn đi sau [S13] | bụi lắng, đá rơi lại | cột khói cao | RIÊNG bước chân; "cần vật nặng rơi lại mới ra cỡ lớn" CHUNG |

Phân cấp (CHUNG) [S1][S2]: phần chính giá trị cao, đục, mép rõ, MỘT tiêu điểm; phần phụ tối hơn, mờ hơn, đơn giản hơn. Vùng AoE vẽ trên mặt đất đúng bằng hitbox vì máy quay cúi [S2].
Biến dạng (CHUNG) [S7]: cỡ, độ dày, hướng không đều, tránh đối xứng. Tỉ lệ dùng ngay: to:vừa:nhỏ = 1:3:8 mảnh [Đ].

## 2. Nhịp
Ba phần bắt buộc: lấy đà → đỉnh → tan [S2][S3][S4]. Quy tắc:
- (CHUNG) Đường cong không tuyến tính [S2]: nở `ease-out` (TRANS_EXPO/QUART), rơi `ease-in`, trôi khói `ease-out` [Đ].
- (CHUNG) Tan ngắn, nhạt, ít tương phản; đừng để lại lâu gây nhiễu [S2][S4].
- (CHUNG) Lấy đà đi NGƯỢC đỉnh: co trước khi nở, tối trước khi sáng, hút vào trước khi toả [Đ]. Đòn do người chơi tự động ra liên tục thì lấy đà ≤6 khung để không trễ [Đ].
- (CHUNG) Khung gây sát thương/hồi máu = khung đỉnh [S3].
- (CHUNG) Nhịp đều = nền (thác, lửa trại, đồ nhặt); nhịp dồn = sự kiện [S3].
- (RIÊNG phép lành) chậm hơn nhịp tim, dưới ~60 nhịp/phút tức mỗi xung ≥60 khung; đòn tấn công nhanh hơn [S3] (kinh nghiệm của tác giả, không phải chuẩn).
- Hitstop: các nguồn lệch nhau (nhẹ 2-4, nặng 8-12 khung; có game 8/12/16) [S14][S15]. Dự án theo STYLE_GUIDE mục 5.

### 2.1 Bảng mẫu (khung 60 fps, đỉnh ở khung 0; âm = lấy đà) [Đ], cấu trúc theo [S2][S3][S4]
| Loại | Lấy đà | Đỉnh | Nở/biến đổi | Tan | Tổng | Mẫu dùng cho |
|---|---|---|---|---|---|---|
| Va chạm nhẹ | 0 (vũ khí tự lấy đà) | 0-2 chớp | 3-8 mảnh bắn | 9-18 | ~0,3 s | đá ná, cào |
| Va chạm nặng | -12..-1 bóng/sỏi rung | 0-3 chớp + khựng 5-7 | 4-15 đất nứt, tảng bật | 16-60; vết nứt tới 90 | 1-1,5 s | búa đập đá, cự thú giậm, sét chạm đất |
| Nổ | -8..-1 co, sáng dần | 0-2 | 3-8 đạt 80% cỡ | 9-66 lửa→khói→tro | ~1,1 s | bom |
| Phép lành | -18..-1 đốm hút vào chân | 0-6 sáng êm, không chớp trắng | 7-42 dải cuộn lên | 43-75 đốm bay lên | ~1,5 s | hồi máu, lên cấp |
| Liên tục | 12-30 khung khởi động | không có | lặp ≥64 khung; 2-3 lớp chu kỳ lệch (vd 37, 53, 71) | tắt 20-40: ngừng sinh, phần cũ tự tan | vô hạn | lửa, thác, khói |
| Tín hiệu thuần hoá | chờ: xung mỗi 72 khung | thành công: 0-8 vòng khép vào thú | 9-45 biểu tượng nổi lên đầu thú | 46-70 | tiến độ + ~1,2 s | thuần hoá |

Ghép riêng [Đ]:
- **Sét**: -20..-7 vệt đất sáng yếu + tia dò mờ mảnh; 0-2 tia chính hiện TRỌN một lần; 3-4 tắt; 5-7 đánh lại (hình nhánh khác, mảnh hơn); 12-14 lần ba yếu; 8-40 tia lẻ bò đất, vết cháy. Tổng thân 0,3-0,4 s [S16]; có dò mờ trước và đánh lại là theo hiện tượng thật [S17] (RIÊNG điện). Chớp không quá 3 lần/giây ở cả màn (an toàn nhạy sáng) [Đ].
- **Thuần hoá** đọc bằng hình, không cần chữ: đang thuần = cung tròn đầy dần dưới chân thú; bị gián đoạn = cung đứt, rơi mảnh, xám; xong = vòng khép + thú nhún + biểu tượng. Không dùng đỏ [Đ].
- **Lao xuyên**: -6..-1 hero co, bụi sau gót; 0-6 thân kéo dài + 3 bóng mờ bậc thang; khung xuyên khựng 3-5 + vết cắt theo hướng đi; đuôi tan 7-24.
- **Bước cự thú**: chạm chân 0; 0-2 đất lún tối; 1-14 vành bụi nở 80%; 2-30 sỏi bay cong rơi lại; 15-55 bụi lắng. Không chớp sáng (không phải đòn đánh).

## 3. Màu, sáng tối, bão hoà
| Giai đoạn | Giá trị (V) | Bão hoà | Độ đục | Ghi chú |
|---|---|---|---|---|
| Lấy đà | thấp → vừa | vừa | 40-70% | được tối hơn nền để "hút mắt" [Đ] |
| Đỉnh | cao nhất, ≤95% | cao nhất | 90-100% | lõi gần trắng ≤4 khung (STYLE_GUIDE) |
| Biến đổi | giảm về vừa | cao ở MÉP, lõi nhạt | 70-90% | mép tối đậm hơn lõi sáng [S8] |
| Tan | gần giá trị nền | thấp | mất diện tích, không mờ đều | [S4] |

- (CHUNG) Tránh V 0% và 100% vì lẫn với UI/môi trường; VFX có dải rộng hơn nhân vật, môi trường [S2].
- (CHUNG) Tăng cấp đòn = tăng cỡ + bão hoà + độ đục + dải giá trị + chuyển động, không chỉ tăng hạt [S2].
- (CHUNG) Màu tương đồng làm chính; màu bù chỉ làm chấm phụ [S2].
- (CHUNG) Chuyển sắc theo nhiệt [Đ]: sáng lên thì ngả vàng, tối đi thì ngả đỏ/tím/xanh; đừng chỉ pha đen.

Bảng chất liệu mới (lõi / thân / mép) [Đ], cần thử trên nền đất và đêm:
| Nước | `#F2FBFF` / `#6EC6D8` / `#2F7C99` |
|---|---|
| Sét | `#FFFBE8` / `#BFE4FF` / `#5B7CFF` |
| Hồi máu | `#F4FFD0` / `#8FDB5A` / `#2F8F4E` |
| Thuần hoá | `#FFF6D8` / `#F2B84B` (ấm, thân thiện); ngọc `#37D0C2` nếu là linh lực bộ lạc |

### 3.1 Kiểu hoà trộn
| Nếu | Dùng | Vì |
|---|---|---|
| Hình chính phải đọc được trên cỏ/cát ban ngày | mix hoặc alpha nhân trước | cộng sáng mất màu trên nền sáng [S8] |
| Điểm loé, lõi sét, đốm linh lực | `blend_add`, diện nhỏ, ngắn | chỉ để "thắp" [S8] |
| Lửa + khói chung một ảnh | `blend_premul_alpha` | vừa phát sáng vừa che [S18]; nhớ công thức sRGB ở STYLE_GUIDE mục 9 |
| Đá, gỗ, giọt to, mảnh nặng | mesh đục hoặc alpha scissor | có trọng lượng, rẻ, không phải sắp lớp [Đ] |
| Nền quá sáng làm mất hiệu ứng | viền/lớp đệm tối hơn dưới lõi sáng, hoặc biến thể ngày/đêm | [S8] |

Compatibility không HDR: "phát sáng" phải dựng bằng tương phản (viền tối quanh lõi, quầng ấm trên đất), không trông vào glow [Đ].

## 4. Tự phát hiện lỗi (CHUNG) [Đ], chụp từ Showcase và gameplay 360x640
| Thử | Cách làm | Hỏng khi | Sửa |
|---|---|---|---|
| Bóng đen | tô mọi lớp một màu đen trên nền trắng, xem khung đỉnh | không đoán ra loại hiệu ứng, hướng lực; thành một cục tròn | đổi hình chính, khoét lỗ, kéo dài theo lực |
| Xám | ảnh `convert -colorspace Gray` | hiệu ứng lẫn vào nền, không thấy tiêu điểm | chỉnh V, không chỉnh H |
| 64 px | thu ô cắt quanh hiệu ứng còn 64 px | mất hình chính; thành nhiễu | bỏ chi tiết nhỏ, to hình chính |
| Dừng hình | xuất khung 0, 3, 8, 20, giữa tan | hai khung liền kề pha giống hệt; khung giữa xấu; lộ quad | đổi hình theo thời gian, không chỉ phóng to |
| Không tiếng, không chữ | cho xem 1 lần, hỏi "chuyện gì vừa xảy ra" | trả lời sai tốt/xấu hoặc đối tượng | quay lại mục 0 |
| Dải khung | ghép mọi khung thành contact sheet | diện tích tăng giảm thẳng đều | sửa đường cong |
| Lặp 10 lần / 12 quái | gameplay thật | giống hệt; che hero, vùng báo | xoay/lật/cỡ; giảm phần phụ trước |
| Nền | cát, cỏ, nước, đêm | một nền mất hình | xem 3.1 |

## 5. Mẫu phiếu cho hiệu ứng mới (điền trước khi code)
Gameplay cần báo: / Chất: / Hướng lực: / Cảm xúc: / Hình chính (1) + phụ (≤3): / Dòng mẫu 2.1: / Khung gây tác dụng: / Màu lõi-thân-mép: / Hoà trộn từng lớp: / Để lại gì trên đất:

## 6. Chỗ còn thiếu, đừng coi là đã biết
Không tìm được nguồn cho: số khung từng pha của sét cách điệu; góc/biên độ gãy nhánh; smear và vệt lướt 3D; đường cong màu hồi máu; bước chân sinh vật lớn. Các số đó ở trên đều là [Đ]. PDF gốc Riot vẫn chưa đọc (link chuyển về trang chủ). Video chưa xem.

## 7. Nghệ thuật dự án thắng nguồn ngoài
Khi nguồn ngoài trái STYLE_GUIDE (vật thật, cấm sao/vòng làm hình chính của cú trúng) thì theo STYLE_GUIDE. Vòng ở thuần hoá/hồi máu là tín hiệu trạng thái, không phải hình cú trúng; cần chủ dự án đồng ý [Đ].

## 8. Nguồn
- S1 https://www.vfxapprentice.com/blog/five-artistic-principles-gaming-vfx
- S2 tóm tắt Riot VFX Style Guide https://gdad.wiki/wiki/sources/source-lol-vfx-style-guide
- S3 https://www.vfxapprentice.com/blog/the-soul-of-effects-what-is-timing-in-vfx
- S4 https://80.lv/articles/vfx-staples-shape-color-and-motion/
- S5 https://www.vfxapprentice.com/blog/how-to-draw-stylized-water
- S6, S7 (qua trích đoạn tìm kiếm) https://www.vfxapprentice.com/blog/everything-know-about-water-fx , https://www.vfxapprentice.com/blog/design-elemental-character-fx
- S8 diễn đàn https://realtimevfx.com/t/diving-into-color-tips-tricks-i-use-for-using-color/16220
- S9 (trích đoạn) https://gamedeveloper.com/design/shape-theory-in-level-design
- S10 (trích đoạn, bài nghiên cứu) https://diglib.eg.org/bitstreams/081dfc2d-a1db-4e1b-8c86-2d50a2d822cf/download
- S11 (trích đoạn) https://create.roblox.com/docs/tutorials/use-case-tutorials/vfx/create-waterfalls
- S12 (trích đoạn) https://forums.unrealengine.com/t/mythforge-games-lightning-magic-vfx/2855808
- S13 (trích đoạn, nguồn yếu, không rõ trang gốc) kết quả tìm "footstep dust debris heavy creature"
- S14 https://game.capcom.com/cfn/sfv/column/131545?lang=en
- S15 (trích đoạn) https://gamejuice.pages.dev/articles/hit-stop-frame-trick
- S16 (trích đoạn) https://80.lv/articles/how-to-set-up-lightning-effects-with-unreal-engine-5
- S17 (trích đoạn) https://www.ui-skills.com/skills/mengto/lightning-energy-skill-vfx
- S18 https://en.wikipedia.org/wiki/Alpha_compositing
