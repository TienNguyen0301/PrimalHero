> Bản hợp nhất và bản đang dùng: [kho/VFX_ART_BIBLE.md](kho/VFX_ART_BIBLE.md) và cả thư mục `kho/`. Nếu trái nhau (nhất là công thức màu/alpha) thì theo kho.

# Bảng chuẩn trực quan VFX: lửa trại, bụi va chạm, vụ nổ

Ngày 01/01/2027. Game: 3D stylized tiền sử, camera cúi ~57°, màn 540x960. Bổ sung `STYLE_GUIDE_VFX.md` cho ba hiệu ứng nền.

**Cách đọc.** [T] = thấy trong ảnh đã mở. [S] = suy đoán hoặc đề xuất. Mã màu, % độ mềm, tỉ lệ đều **ước bằng mắt** trên ảnh thu nhỏ (sai số lớn), không phải đo pixel. Phần lớn mẫu là ảnh tĩnh lấy qua tìm ảnh: link [ảnh] là file đã xem, link [trang] là trang gốc (đa số chưa mở). GIF chỉ thấy một khung mỗi lần chụp. Không tải, không chép ảnh về. Độ mềm mép = bề rộng dải chuyển alpha / bề rộng hiệu ứng.

## 1. Lửa trại

**L1. Zelda BOTW, lửa trại trong game** ([ảnh](https://www.zeldadungeon.net/wiki/images/3/39/Campfire_-_BotW.png), [trang](https://www.zeldadungeon.net/wiki/index.php?title=File:Campfire_-_BotW.png))
- [T] Ngọn cao/rộng ~1,3; khối lửa hẹp hơn vòng củi (~60%). Lớp: củi toả tia, lõi, thân, quầng, khói xám xanh mỏng phía sau, tàn đỏ, đất được nhuộm cam.
- [T] Mép mềm ~3–6%, có quầng rộng quanh lõi. 3 bậc: lõi gần trắng, vàng cam, đỏ. Màu: `#FFF4C8` `#FFB43A` `#E8431C`, khói `#6F7478`, đất sáng `#C08428`.
- Đắt nhờ: đất quanh lửa sáng rõ, sáng giảm dần theo khoảng cách; củi phía trong đỏ, phía ngoài tối. Hợp góc cúi của ta nhất.

**L2. Zelda TotK, model lửa trại** ([ảnh](http://cdn.wikimg.net/en/zeldawiki/images/2/2b/TotK_Campfire_Model.png), [trang](https://zeldawiki.wiki/wiki/Campfire))
- [T] Cả cột (lửa + khói) cao/rộng ~1,4; khói cao gấp ~2 lần lửa. ~12 thanh củi, đầu trong cháy cam, đầu ngoài nâu. Tàn li ti.
- [T] Khói là dải cuộn lớn, 3 bậc xám `#B0ACA8` `#78767A` `#45454A`, mặt gần lửa sáng hơn, có lỗ thủng nhìn xuyên. Lửa `#FFF8D0` `#FFC050` `#F06020`, mép mềm ~2–4%.
- Đắt nhờ: khói có khối và có lỗ, không phải cục đặc.

**L3. riskRED, vẽ tay** ([ảnh GIF](https://cdna.artstation.com/p/assets/images/images/089/721/218/original/riskred-s2tm-campfire-animation-raw.gif), [trang](https://riskred.artstation.com/projects/8BVW0G))
- [T] Ngọn cao/rộng ~1,4, lưỡi răng cưa cong về một phía, 1–2 mảnh lửa tách rời. 3 mảng phẳng `#FFE93C` `#FFA51E` `#F2731C`; mép cứng ~0,5% cộng quầng nhẹ. Đá quanh lửa có mặt hứng sáng hồng cam.
- Đắt nhờ: silhouette nghiêng, bất đối xứng, ít màu nhưng rõ ở cỡ nhỏ.

**L4. Bruno Afonseca, RTVFX Sketch #48** ([trang](https://realtimevfx.com/t/bruno-afonseca-sketch-48/19028), [GIF](https://realtimevfx.com/uploads/default/original/3X/e/0/e06c6c475ef8086b97f01a31a1573fe431dc8413.gif), [ảnh tham chiếu thật](https://realtimevfx.com/uploads/default/original/3X/0/8/0805f8498eaeba400c0375d07fcc321c4ca8ff50.jpeg))
- [T] Bán thực, ngọn cao/rộng ~1,5–2, đứt mảng, tàn bay thành vệt cao gấp ~2 ngọn; cảnh đêm đỏ sẫm `#3A0A04`.
- Tác giả viết: EmberGen dựng flipbook (4 bộ 24 khung đóng vào RGBA), chuyển động củi/than bằng vertex shader. Khói lấy bộ CC0 của Unity.

**L5. Thêm** (Foxiemoose [ảnh+game](https://www.pinterest.com/pin/stylized-vfx-campfire--163255555225233254/), Alex Vu [ArtStation](https://www.artstation.com/artwork/493LNq)): [T] camera cúi, đá vòng sáng mặt trong, quầng đất ~3 lần đường kính bếp. Khói của cả hai là **cục tròn đen đỏ, đúng lỗi chủ dự án đang chê**, đừng theo phần khói.

## 2. Bụi va chạm

**B1. "Stylized Dust Impact" UE (3 khung)** ([ảnh 1](https://media.fab.com/image_previews/gallery_images/8c12bd29-3105-4d9c-8871-3de3a265a326/45acf2c9-282b-4b95-81a9-0e7fa8aedd4c.jpg), [ảnh 2](https://media.fab.com/image_previews/gallery_images/91b1395f-7aef-4884-a52f-041e615c5662/c1a3a771-582d-4fd7-8295-637854c12af6.jpg), [trang](https://uefreaks.com/unreal-engine-assets/fx/stylized-dust-impact-download/))
- [T] Vương miện toả tròn, rộng/cao ~2,5, rỗng giữa để lộ nhân vật. Lớp: vệt tối trên đất, vòng lưỡi bụi, mảng bay cao, quầng sáng tâm, hạt.
- [T] Mảng phẳng rách, mép cứng ~0,5–1% xen mảng mờ. 3 bậc `#EADCC0` `#B8A084` `#6E5C4A`. Khung sau: lưỡi đứt thành mảnh, xói lỗ, không mờ đều.
- Đắt nhờ: lưỡi nhọn theo hướng lực, khoảng rỗng giữa, đất bị tối đi.

**B2. Phung Tran, Ground Impact** ([ảnh](https://cdna.artstation.com/p/assets/covers/images/053/703/842/large/phung-tran-phung-tran-groundimpact-ss-02.jpg), [trang](https://www.artstation.com/artwork/yJGEKQ))
- [T] Bán thực: vòng bụi mềm rộng/cao ~3,5, mép mềm ~10–15%, đá tảng lật lên quanh hố, vụn nhỏ bay thành chùm, khe nứt phát sáng. Bụi `#B9B2A8` sáng, `#6E665E` tối, trong hơn ở mép.
- Đắt nhờ: ba cỡ vật (tảng, sỏi, bụi) chuyển động khác nhau.

**B3. Joshua Cothern, dust flipbook** ([ảnh](https://cdnb.artstation.com/p/assets/images/images/037/037/467/large/joshua-cothern-t-dustflipbook.jpg), [trang](https://valithor.artstation.com/projects/q9laRn))
- [T] Sheet trắng trên đen, dãy khung: gờ thấp (cao/rộng ~0,25) → cuộn cao nhất (~0,6) → vỡ thành móc, vệt → vài đốm rồi hết. Đáy phẳng bám đất. Đây là mẫu tiến trình rõ nhất.

**B4. "Smoke And Dust 2D FX" và "Smoke Flipbook VFX"** ([ảnh](https://media.fab.com/image_previews/gallery_images/d7c0cbf2-ca13-4af7-85f8-0d5ba3bb6be7/7cb3f860-918e-4f30-9b5f-2d48b392fc56.png), [trang](https://www.fab.com/listings/dde107a9-880c-4f31-a692-1dd2763fa924), [ảnh 2](https://media.fab.com/image_previews/gallery_images/a60c385d-5b05-40de-bc05-94655789f6f9/4f8c9f35-279d-4b2e-bb37-e84ed222f200.jpg))
- [T] Chùm cụm tròn nhiều cỡ, bóng cel 2 bậc (sáng `#D8C8BC` phía trên, tối `#8A7570` phía dưới), có bản viền rỗng khi tan. Mép cứng.

**Đối chiếu:** "Unity Dust Upkick" kiểu lưới điểm ([Flowz3D](https://www.artstation.com/artwork/oJ51aw)) và vòng sáng xanh ([Hyungchul Park](https://www.artstation.com/artwork/QXm3RZ)) trông như phép thuật, không dùng cho đất.

## 3. Vụ nổ

**N1. Sheet hoạt hình 10 khung** ([ảnh](https://static.vecteezy.com/system/resources/previews/039/342/376/non_2x/explosion-cartoon-animation-smoke-and-fire-animation-frame-by-frame-comic-game-asset-of-bomb-blast-effect-game-sprite-of-dynamite-explosion-vector.jpg), [trang](https://www.vecteezy.com/vector-art/39342376-explosion-cartoon-animation-smoke-and-fire-animation-frame-by-frame-comic-game-asset-of-bomb-blast-effect-vector-game-sprite-of-dynamite-explosion))
- [T] Tiến trình: 0% sao nhọn nhỏ → 10% sao + lõi trắng vàng → 30% cụm tròn to → ~45% thủng lỗ giữa → 60% vành cụm đỏ nâu → 80–100% vành đốm rời, tối dần. Cỡ lớn nhất ~3–4 lần khung đầu. Màu `#FFF0C0` `#FF9A48` `#C8401C` `#4A1408`.
- Đắt nhờ: tan bằng **thủng từ trong ra**, không mờ đều.

**N2. "Explosion Sprites" (dải 5 khung)** ([ảnh](https://cdnb.artstation.com/p/assets/images/images/086/278/527/large/thenerdforum-prev1.jpg), [trang](https://www.artstation.com/artwork/DL34oR))
- [T] Trắng vàng → cam + than → đỏ trong khói đen → khói đen còn đốm lửa → mảnh tro. Hạt tàn rải rộng hơn khối. Bất đối xứng, có cụm vệ tinh.

**N3. Vitaliy Lupul, 4 thời điểm, camera cúi** ([ảnh](https://cdnb.artstation.com/p/assets/covers/images/047/604/987/large/vitaliy-lupul-vitaliy-lupul-untitled-1.jpg), [trang](https://www.artstation.com/artwork/X1N9ky))
- [T] Chớp dẹt sát đất (rộng/cao ~2) → vòng cụm lửa + tia → cột khói lõi còn cam → khói xám xanh `#4A4E58` tan. Khói có bóng khối: cụm sáng ở mặt hướng lửa. Đất được chiếu cam ở 2 khung đầu.
- Đắt nhờ: đổi hình theo thời gian (dẹt → tròn → cột) và ánh sáng lên đất tắt cùng lửa.

**N4. Nổ hoạt hình khối** (Colin Jegu [ảnh](https://cdna.artstation.com/p/assets/covers/images/058/844/938/large/colin-jegu-colin-jegu-stylizedexplosion.jpg), [trang](https://www.artstation.com/artwork/9NGGRO); Eugene Gorovyy [trang](https://www.artstation.com/artwork/r9xG66))
- [T] Jegu: nấm cụm tròn cao/rộng ~1,1, trắng kem `#FFF6D8` → vàng `#FFC850`, chân cam nâu `#A84818`, tia văng dài. Gorovyy: khối nâu `#5A2410` có vết nứt lửa `#FFB030`, vành khói xám mỏng, vệt mảnh cong.
- Đắt nhờ: silhouette cụm to nhỏ rõ, mảnh văng kéo dài hình ra ngoài khối chính.

**N5. Quy trình.** Nello Fontani, EmberGen kiểu anime ([80.lv](https://80.lv/articles/making-anime-inspired-stylized-3d-explosions-with-jangafx-s-embergen), chỉ đọc chữ): voxel to, noise/vorticle lớn nhưng yếu, remap density, lượng tử màu thấp, AO mạnh, smoke dilate cho khối đặc.

## 4. Tiêu chí ĐẠT / CHƯA ĐẠT [S]

Xem ở 540x960 trong gameplay thật, cả ngày lẫn đêm. Khung = 1/60 s, H = chiều cao hero.

### Lửa trại
| # | ĐẠT khi | CHƯA ĐẠT khi |
|---|---|---|
| 1 | Ngọn cao 0,8–1,1 H, cao/rộng 1,3–1,8, hẹp hơn vòng củi | Một tấm đều, rộng bằng bếp |
| 2 | ≥6 củi + đá, đầu củi trong có than đỏ nhấp nháy | Lửa nổi trên nền |
| 3 | 3–4 dải màu, lõi thấp (1/3 dưới), trắng <5% diện tích | Một màu cam hoặc cháy trắng |
| 4 | ≥3 lưỡi lửa lệch pha, có mảnh đứt bay lên | Nhìn như một sticker phóng co |
| 5 | Khói cao 1,5–2,5 lần lửa, độ đục ≤45%, có lỗ, không tối hơn `#45454A` | Cục đen đặc |
| 6 | Đất sáng cam bán kính 2–3 H, nhấp nháy ±10% cùng nhịp lửa; hero đứng gần bị hắt sáng | Đất không đổi |
| 7 | 8–20 tàn trên màn, sống 0,6–1,4 s, mỗi hạt một đường | Tàn thẳng hàng, đều nhau |
| 8 | Xem 10 s không nhận ra điểm lặp (≥32 khung, ≥2 lớp lệch tốc) | Thấy giật về khung đầu |

### Bụi va chạm
| # | ĐẠT khi | CHƯA ĐẠT khi |
|---|---|---|
| 1 | Rộng/cao ≥2, đáy bám đất | Quả cầu lơ lửng |
| 2 | Đỉnh kích thước ở 20–30% tuổi thọ, nở nhanh rồi chậm | Nở đều |
| 3 | Rỗng giữa, thấy hero/quái | Che điểm chạm |
| 4 | 2–3 bậc sáng tối, sáng trên tối dưới; màu theo nền đất | Một màu phẳng (mảnh giấy) |
| 5 | Mảng có cụm tròn to nhỏ (≥3 cỡ), không góc thẳng | Đa giác, hình chữ nhật lộ |
| 6 | Tan bằng xói lỗ/đứt mảng | Giảm alpha cả hình |
| 7 | 5–12 sỏi bay cong rồi rơi xuống đất | Sỏi bay thẳng, tắt giữa không |
| 8 | Tổng 0,5–0,8 s; lặp 10 lần có lật/xoay/cỡ khác | Giống hệt nhau |

### Vụ nổ
| # | ĐẠT khi | CHƯA ĐẠT khi |
|---|---|---|
| 1 | Chớp lõi trong khung 0–2, tối đa 4 khung | Không có điểm loé |
| 2 | Đạt ≥80% cỡ trong 6–8 khung | Phình chậm |
| 3 | 5 pha rõ: chớp, cầu lửa, lửa lẫn khói, khói, tro | Một "cục cháy" đổi độ mờ |
| 4 | Rìa ≥6 cụm to nhỏ, bất đối xứng | Tròn đều |
| 5 | Lửa còn trong kẽ khói tới ~60% tuổi thọ | Lửa tắt, khói hiện riêng |
| 6 | Khói 3 bậc xám nâu, mặt hướng lửa sáng ấm; tối nhất ≥ `#2E2420` | Đen đặc |
| 7 | 6–12 mảnh/tia văng ra ngoài khối 1,3–2 lần bán kính | Mọi thứ nằm trong khối |
| 8 | Đất loé sáng rồi tắt trong ~20 khung, để lại vết cháy 1,5 s | Không tương tác đất |

## 5. Ba hướng nghệ thuật [S]

| Hướng | Lửa | Bụi | Nổ | Mẫu gần nhất | Cách làm |
|---|---|---|---|---|---|
| **A. Bán thực mềm** (kiểu Zelda) | 3 dải chuyển mượt, khói dải cuộn có lỗ | Vòng mây mềm, đá ba cỡ | Sim lửa + khói, chiếu sáng nướng sẵn | L1, L2, B2, N3 | Bake Blender/EmberGen. Hợp cảnh đêm nhất; nặng nhất |
| **B. Vẽ tay stylized** | 3 mảng phẳng, lưỡi răng cưa, mảnh đứt | Lưỡi bụi rách toả tròn, vệt tối đất | Sao → cụm → vành thủng | L3, B1, B3, N1 | Sheet vẽ hoặc sim rồi posterize; đọc rõ nhất ở màn nhỏ; tốn công vẽ |
| **C. Khối tròn dày hoạt hình** | Ngọn giọt nước lớp chồng, khói cụm xám nâu sáng | Cụm tròn cel 2 bậc | Nấm cụm, vết nứt lửa, tia | B4, N4 | Sim voxel to + lượng tử màu, hoặc mesh cụm + toon shader; rẻ, hợp model dựng khối. Rủi ro: lại thành "cục" nếu thiếu lỗ và bóng |

Khuyến nghị: dựng mẫu **A và B** cho lửa trước để chủ dự án chọn hướng, rồi theo đó làm bụi và nổ.

## 6. Lỗi thường gặp khi bake flipbook

| Lỗi | Cách tránh | Nguồn |
|---|---|---|
| Viền đen / viền xám khi tan | Blender xuất alpha nhân trước, PNG là straight: đổi đúng một lần; dùng premultiplied khi lọc/mipmap; loang màu ra vùng trong suốt | [Courrèges](https://www.adriancourreges.com/blog/2017/05/09/beware-of-transparent-pixels), [realtimerendering](https://realtimerendering.com/blog/?p=4075), [vfxdoc](https://vfxdoc.readthedocs.io/en/latest/textures/flipbooks/) |
| Mép cứng, alpha cụt | Material phải blend trong suốt, không dùng cắt ngưỡng (masked); kiểm kênh alpha có dải chuyển | [Unreal forum](https://forums.unrealengine.com/t/hard-edge-in-smoke-explosion-flipbook/589509) |
| Bị cắt khung | Khung camera theo khung hình lớn nhất, chừa lề ≥8% [S]; nếu cắt sát thì xoá dần alpha về mép | [vfxdoc](https://vfxdoc.readthedocs.io/en/latest/textures/flipbooks/) |
| Lem sang ô bên, vỡ ở mipmap | Số hàng, cột, cỡ texture là luỹ thừa 2; chèn đệm giữa ô | [vfxdoc](https://vfxdoc.readthedocs.io/en/latest/textures/flipbooks/), [Adobe dilation](https://experienceleague.adobe.com/en/docs/substance-3d-painter/using/technical-support/workflow-issues/export-issues/texture-dilation-or-padding) |
| Nhiễu hạt, hình vụn | Voxel to, noise lớn nhưng yếu; [S] tăng sample/denoise rồi render gấp đôi và thu nhỏ | [80.lv](https://80.lv/articles/making-anime-inspired-stylized-3d-explosions-with-jangafx-s-embergen) |
| Khói quá tối, bẹt | Xuất emissive, alpha, ánh sáng nhiều hướng riêng (TLRB); tô màu khói trong engine; [S] đặt view transform Standard, kiểm màu trên nền đất thật | [Loronso](https://loronsodev.github.io/posts/explosion-fx), [jangafx](https://realtimevfx.com/t/how-to-achieve-a-realistic-game-explosion-with-embergen/27306) |
| Lặp lộ | Sim dài hơn đoạn lặp rồi hoà chéo; [S] chồng 2 lớp khác tốc, lật ngang, pha ngẫu nhiên | [vfxdoc](https://vfxdoc.readthedocs.io/en/latest/textures/flipbooks/), [Sketch #48](https://realtimevfx.com/t/bruno-afonseca-sketch-48/19028) |
| Giật khi ít khung | Nội suy hai khung hoặc motion vector | [Loronso](https://loronsodev.github.io/posts/explosion-fx) |

Nguồn flipbook CC0 để so hoặc lót tạm: [Unity Labs](https://unity.com/blog/engine-platform/free-vfx-image-sequences-flipbooks) (trang ghi CC0; chưa tải, muốn dùng cần chủ dự án đồng ý).

## 7. Thông số dựng ban đầu [S]
| | Lửa | Bụi | Nổ |
|---|---|---|---|
| Sheet | 8x4 (32 khung), ô 256, lặp | 4x4–8x4, ô 256 | 8x8 (48–64 khung), ô 256 |
| Tốc độ | 20–24 fps | 0,5–0,8 s | 0,9–1,2 s, đầu nhanh cuối chậm |
| Lớp | than, lửa chính, 2 lưỡi phụ, khói, tàn, đèn | vệt đất, vòng bụi, sỏi, mảng cao | chớp, cầu lửa, khói, mảnh, tàn, đèn, vết cháy |

Giữ ngân sách trong `STYLE_GUIDE_VFX.md` mục 9 (ảnh VFX dưới 48 MiB, trong suốt dưới 2 lần màn hình).
