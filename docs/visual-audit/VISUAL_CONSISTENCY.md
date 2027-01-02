# VISUAL CONSISTENCY

Baseline `51c6609` (nhánh `b4x/tien_trinh`). Mức: **P0** gây hiểu sai chức năng, cản trở chơi · **P1** sai công dụng/mô tả hoặc lỗi hình rõ · **P2** thẩm mỹ thấp, thiếu đồng nhất · **P3** cải thiện được, chưa gấp. Mỗi mục ghi loại lỗi (UI, dữ liệu, model, icon/texture, animation, VFX, thẩm mỹ), nguồn trong mã và kết quả kiểm chéo. Mã gốc A–E là mã của người soát từng mảng, F là người kiểm chéo.

Chuẩn để so: art bible của kho VFX và quyết định ngày 02/01/2027 về VFX chiến đấu 3D mịn ba tầng. Đợt này **không** mở lại R&D VFX; các mục VFX dưới đây là chỗ mới thấy, lệch chuẩn đã duyệt hoặc che mất trận đấu.

## Bảng chấm chung
| Khía cạnh | Mức | Nhận xét | Ảnh |
|---|---|---|---|
| VFX đòn thường và va chạm | tốt | Đá, băng, sét, lửa ở Ná/Cung/Nỏ có hình chính rõ, ba tầng, không che hero. | [1](screenshots/chung/E_vk_sling.jpg) [2](screenshots/chung/E_vk_xbow.jpg) |
| Đọc nguyên tố theo bậc | tạm | Băng và lửa rõ; sét mất ở đòn vùng; Ống thổi một màu xanh. | [1](screenshots/chung/E_z_t4.jpg) [2](screenshots/chung/E_vk_blow.jpg) |
| Kỹ năng đúng mô tả | tạm | Sáu kỹ năng đúng ý chính (sỏi to, mưa, xuyên, lao cắm, vòng xoáy, hơi độc); vướng chớp trắng, sao phẳng, vòng kẻ, đạn giống đuốc. | [1](screenshots/chung/E_kn_sling.jpg) [2](screenshots/chung/E_kn_rang.jpg) |
| Độ đọc khi đông (số, icon, khói) | kém | Số chồng nhau, cả đàn chớp trắng, khói che trùm. | [1](screenshots/chung/E_z_jav.jpg) [2](screenshots/chung/trum_45_05_nga.jpg) |
| Vật liệu 3D nhân vật, nhà, quái | tốt | Cùng kiểu khối mềm tô tay, bóng tiếp đất đều; ngoại lệ đá khai thác và lửa chậu than (đã có VC-01, AS-01). | [1](screenshots/chung/E_cong.jpg) [2](screenshots/chung/E_hud.jpg) |
| Khung UI, icon so với 3D | tốt | Khung xương/đá và icon vẽ bóng khối cùng một bộ; lệch riêng lẻ đã có ở A, B, C. | [1](screenshots/chung/E_hud.jpg) |
| Độ bão hoà, ánh sáng ngày và đêm | tạm | Ban ngày ấm, dễ đọc; đêm và làng cấp cao dồn tím/xanh (VC-05), mỗi vùng săn phủ một màu toàn màn. | [1](screenshots/chung/E_hud.jpg) [2](screenshots/chung/E_trum_27.jpg) |
| Nền đất và sương | tạm | Cổng Đá có chiều sâu tốt; đất săn phẳng, ít vật (VC-03), sương đầu game đọc như nước (VC-06). | [1](screenshots/chung/E_san2.jpg) [2](screenshots/chung/E_cong.jpg) |
| Lửa: vẽ tay, khối vàng, 3D mịn | tạm | Ba kiểu lửa cùng tồn tại; lửa trại vẽ tay và lửa chiến đấu tốt, lửa chậu than cứng và lạc. | [1](screenshots/chung/E_hud.jpg) [2](screenshots/chung/E_trum_40.jpg) |
| Động tác hero khớp VFX | tạm | Chưa chấm được: ảnh kỹ năng gọi thẳng hiệu ứng, bỏ qua động tác tung chiêu (player.gd:133-139). | [1](screenshots/chung/E_z_hero.jpg) |

**Chưa chấm được:** nhịp động tác của hero so với VFX, vì ảnh kỹ năng gọi thẳng hiệu ứng; chuyển động và độ mượt, vì chỉ có khung tĩnh; nhà hỏng giữa trận.

## Tổng hợp
18 finding: P0 0, P1 1, P2 11, P3 6

| Mã | Mức | Loại | Vấn đề | Vẽ lại? |
|---|---|---|---|---|
| VC-01 | P1 | Lỗi icon/texture | Tảng đá khai thác trong rừng săn nhìn như khối kính mờ, khác hẳn icon đá | Không |
| VC-02 | P2 | Lỗi icon/texture | Icon và khung xem cự thú xám lạnh hơn model và tranh gặp mặt | Không |
| VC-03 | P2 | Đề xuất thẩm mỹ | Đất săn là mảng phẳng rộng, vệt ô vuông và vạch lặp, ít vật | Không |
| VC-04 | P2 | Lỗi icon/texture | Vách và bậc đất là dải sọc kéo dài, nhìn như tấm ván hoặc lốp | Có (1) |
| VC-05 | P2 | Đề xuất thẩm mỹ | Đêm và làng cấp cao: tím và xanh đậm át hết | Không |
| VC-06 | P2 | Lỗi VFX | Sương lạnh ngày đầu đọc như nước ngập làng | Không |
| VC-07 | P2 | Lỗi VFX | Bậc 4 "Giật lan 3 con": Lao, Ống thổi đánh đàn đứng sát thì không thấy sét nào | Không |
| VC-08 | P2 | Lỗi VFX | Ống thổi 8 bậc gần như cùng một đám khói xanh, không đọc ra nguyên tố | Không |
| VC-09 | P2 | Lỗi VFX | Chớp hình sao phẳng, to, mép cứng che đầu hero và quái | Không |
| VC-10 | P2 | Lỗi VFX | Vẫn còn vòng kẻ khép kín: đĩa băng hai viền trắng, bong bóng độc viền trắng, vòng cam mưa tên | Không |
| VC-11 | P2 | Lỗi VFX | Kỹ năng đánh liên tục làm cả đàn quái chớp trắng toát, mất hình | Không |
| VC-12 | P2 | Lỗi VFX | Đêm trùm: đám khói xám trắng to phủ kín trùm | Không |
| VC-13 | P3 | Lỗi model | Cổng pha lê nhìn từ trên giống chồng thùng, che người | Không |
| VC-14 | P3 | Lỗi VFX | Trận ở tổ lửa: hero chìm trong đám lửa, mảnh vụn, số | Không |
| VC-15 | P3 | Lỗi VFX | Cây/bụi làm mờ quanh hero hiện thành ô lưới chấm | Không |
| VC-16 | P3 | Lỗi VFX | "Đất nóng" bậc 6 trông như cái hố đất | Không |
| VC-17 | P3 | Lỗi VFX | Vùng báo đòn của trùm ban đêm mờ hoặc lẫn màu lửa của ta | Không |
| VC-18 | P3 | Đề xuất thẩm mỹ | Cảnh sáng ngày 2–4 có dải màu phẳng cạnh cứng ở đầu màn | Không |

## Chi tiết

### VC-01 · P1 · Tảng đá khai thác trong rừng săn nhìn như khối kính mờ, khác hẳn icon đá
- **Loại:** Lỗi icon/texture · **Chắc chắn:** cao · **Kiểm chéo:** F sửa nội dung; Mở chung/D_rock và harvest.gd:28-40: đá trong trận như kính mờ; model gốc đẹp, lỗi do tô sáng LIT/viền nắng. Chỉ sửa mã. (mã gốc D-10)
- **Thấy gì:** Đá khai thác trông nhạt, trong mờ, thấy cả đường mặt bên trong, vài chấm vàng; giống băng hay nhựa hơn đá. Icon nổi trên đầu lại là đống đá nâu có hoa văn, nhìn như hai vật khác nhau.
- **Asset:** `EV3-env_chop_rock`
- **Màn:** 25_2o_b, 30_3xong, 41_3dat
- **Ảnh chứng:** [D_rock.jpg](screenshots/chung/D_rock.jpg) [25_2o_b.jpg](screenshots/tran/dat-san/25_2o_b.jpg) [moi-truong.jpg](contact-sheets/moi-truong.jpg)
- **Nguồn:** `game/scripts/turtle/harvest.gd:28-36`
- **Đề xuất:** Giảm LIT và viền nắng cho đá (harvest.gd) để đá đặc, đậm như model gốc. Không vẽ lại.

<img src="screenshots/chung/D_rock.jpg" width="420">

### VC-02 · P2 · Icon và khung xem cự thú xám lạnh hơn model và tranh gặp mặt
- **Loại:** Lỗi icon/texture · **Chắc chắn:** cao · **Kiểm chéo:** F sửa nội dung; Mở model_beast cạnh icons2: icon tối và xám hơn; khung xem ở màn Cự thú là 3D sống (turtle_screen.gd _beast) nên phải chỉnh đèn, không phải do icon. Gộp A-06.; gộp A-06 (mã gốc C-08)
- **Thấy gì:** Icon Ma Mút, Tê Tê, Rồng Sấm tối, xám; khung 3D ở màn Cự thú cũng ám xám. Tranh gặp mặt ấm và rực nên người chơi tưởng con khác.
- **Asset:** `BE-mammoth`, `BE-pangolin`, `BE-dragon`, `BE-triceratops`, `BE-deer`
- **Màn:** d14_05_beast, d48_05_beast, d14_12_gap_cu_thu, d09_12_gap_cu_thu, d09_05_beast
- **Ảnh chứng:** [C_be.jpg](screenshots/chung/C_be.jpg) [C_turtle.jpg](screenshots/chung/C_turtle.jpg) [C_gap.jpg](screenshots/chung/C_gap.jpg) [d09_12_gap_cu_thu.jpg](screenshots/ui/d09/d09_12_gap_cu_thu.jpg) [d14_05_beast.jpg](screenshots/ui/d14/d14_05_beast.jpg)
- **Nguồn:** `assets/ui/icons2/beast_mammoth.png`
- **Đề xuất:** Chỉnh ánh sáng khung xem 3D ấm hơn; kết xuất lại 5 icon từ model cùng ánh sáng. Không vẽ lại tranh, không sửa model.

<img src="screenshots/chung/C_be.jpg" width="420">

### VC-03 · P2 · Đất săn là mảng phẳng rộng, vệt ô vuông và vạch lặp, ít vật
- **Loại:** Đề xuất thẩm mỹ · **Chắc chắn:** vừa · **Kiểm chéo:** F sửa nội dung; Mở d09–d45_00_hud_san: đất một màu, đốm vuông lặp. Sửa shader và rải đạo cụ có sẵn. Gộp D-12.; gộp D-12 (mã gốc D-11)
- **Thấy gì:** Nhiều khung hình gần như chỉ có một màu đất, đốm hình chữ thập/ô vuông và vạch mưa lặp đều; không đá, cỏ, vết nứt nhỏ nên trông như chưa làm xong, nhất là Đồng Tro, Tim Núi Lửa, Hang.
- **Màn:** 25_2o, 18_2troi, 12_1xuong, 34_1xuong, 14_1xuong, 38_1xuong
- **Ảnh chứng:** [D_z1.jpg](screenshots/chung/D_z1.jpg) [D_san_xuong.jpg](screenshots/chung/D_san_xuong.jpg) [D_z2.jpg](screenshots/chung/D_z2.jpg) [D_mid1.jpg](screenshots/chung/D_mid1.jpg) [D_hudsan.jpg](screenshots/chung/D_hudsan.jpg)
- **Nguồn:** `game/assets/shaders/rua_ground.gdshader`, `game/data/turtle.json (themes)`
- **Đề xuất:** Làm mềm đốm nền trong rua_ground.gdshader; rải dày cỏ, sỏi, xương, thân cháy, tinh thể (model env có sẵn) theo từng vùng.

<img src="screenshots/chung/D_z1.jpg" width="420">

### VC-04 · P2 · Vách và bậc đất là dải sọc kéo dài, nhìn như tấm ván hoặc lốp
- **Loại:** Lỗi icon/texture · **Chắc chắn:** vừa · **Kiểm chéo:** F giữ nguyên; Mở chung/D_z2 và heo/14_05duoi: vách là dải sọc như ván. terrain.gd; cần một texture vách lát lặp. (mã gốc D-13)
- **Thấy gì:** Vách hai bên lối đi là các dải sọc song song đều, không đá, không mặt gãy; lặp ở Khe Dơi, dốc than, Giếng Đá, Hầm.
- **Màn:** 9_2nghe, 18_3chay, 25_2xong
- **Ảnh chứng:** [D_z2.jpg](screenshots/chung/D_z2.jpg) [D_z5.jpg](screenshots/chung/D_z5.jpg) [D_z4.jpg](screenshots/chung/D_z4.jpg)
- **Nguồn:** `game/scripts/b4x/terrain.gd`
- **Đề xuất:** Texture vách có khối đá xếp lớp lệch, mép trên gồ ghề; xen đá tảng phá đường thẳng.

<img src="screenshots/chung/D_z2.jpg" width="420">

### VC-05 · P2 · Đêm và làng cấp cao: tím và xanh đậm át hết
- **Loại:** Đề xuất thẩm mỹ · **Chắc chắn:** cao · **Kiểm chéo:** F sửa nội dung; Mở h2 đêm và chung/C_gum: đêm tím xanh, Gùm chìm vào rào và vảy. Chỉnh đèn bằng mã. Gộp C-09.; gộp C-09 (mã gốc D-14)
- **Thấy gì:** Đêm, đá và vật tối ngả xanh navy đặc (chuồng, lò, rào thành mảng tối khó nhận). Cộng pha lê, cây pha lê tím rải khắp và trùm đêm tím, màn hình chuyển thành một khối tím, mắt khó tách quái với công trình.
- **Asset:** `EV3-env_crystal_tree`, `EV3-env_quartz`, `EN-gum_night`
- **Màn:** 41_9dem, 44_9dem, trum_15, trum_40, trum_27
- **Ảnh chứng:** [D_san_dem.jpg](screenshots/chung/D_san_dem.jpg) [D_t1.jpg](screenshots/chung/D_t1.jpg) [D_fn.jpg](screenshots/chung/D_fn.jpg) [C_gum.jpg](screenshots/chung/C_gum.jpg) [C_ava.jpg](screenshots/chung/C_ava.jpg)
- **Nguồn:** `game/scripts/turtle/day_cycle.gd`, `game/data/buildings.json (add env_quartz/env_crystal_tree)`
- **Đề xuất:** Nâng ánh sáng phụ ban đêm, bớt xanh; viền sáng riêng cho trùm; bớt pha lê tím trong làng.

<img src="screenshots/chung/D_san_dem.jpg" width="420">

### VC-06 · P2 · Sương lạnh ngày đầu đọc như nước ngập làng
- **Loại:** Lỗi VFX · **Chắc chắn:** vừa · **Kiểm chéo:** F giữ nguyên; Mở chung/D_w: sương giá ngày 1–4 trông như nước ngập. Sửa shader. (mã gốc D-15)
- **Thấy gì:** Ngày 1–3 viền làng và nhà phủ mảng trắng xanh có gân loé giống mặt nước, làm mờ nhà và mép lưng rùa. Mã cho biết đây là sương bám trên Cụ Rùa.
- **Màn:** d01_00_hud_lang, 3_0lang, 3_9dem
- **Ảnh chứng:** [D_w.jpg](screenshots/chung/D_w.jpg)
- **Nguồn:** `game/scripts/b4x/beast_mood.gd:106`, `game/assets/shaders/frost.gdshader`
- **Đề xuất:** Đổi sang tinh thể băng/hạt sương trắng đặc ở mép mai, không phủ lên nền làng; thêm bông tuyết hoặc hơi lạnh để đọc ra là lạnh.

<img src="screenshots/chung/D_w.jpg" width="420">

### VC-07 · P2 · Bậc 4 "Giật lan 3 con": Lao, Ống thổi đánh đàn đứng sát thì không thấy sét nào
- **Loại:** Lỗi VFX · **Chắc chắn:** cao · **Kiểm chéo:** F giữ nguyên; Mở z_t4: Ná/Cung/Nỏ có sét, Lao/Ống thổi không; projectile.gd:206 chỉ nhảy sang con chưa trúng. Chỉ khi đàn đứng sát. (mã gốc E-01)
- **Thấy gì:** Ná, Cung, Nỏ bậc 4 có tia sét rõ. Lao và Ống thổi bậc 4 chỉ ra bụi be hoặc khói xanh, y như bậc thường (Boomerang chỉ có vài vạch mảnh). Mã: sét chỉ nhảy sang con CHƯA trúng; đòn vùng đã trúng hết cả đám nên không còn con để nhảy. Người chơi mua bậc sét mà không thấy sét, cũng không được thêm sát thương lan.
- **Asset:** `WP-spear-4`, `WP-blow-4`
- **Ảnh chứng:** [E_z_t4.jpg](screenshots/chung/E_z_t4.jpg) [vk_96_spear_4_b.jpg](screenshots/chung/vk_96_spear_4_b.jpg) [vk_96_blow_4_c.jpg](screenshots/chung/vk_96_blow_4_c.jpg) [vk_96_sling_4_b.jpg](screenshots/chung/vk_96_sling_4_b.jpg)
- **Nguồn:** `scripts/combat/projectile.gd:206`, `scripts/combat/projectile.gd:303`
- **Đề xuất:** Với đòn vùng: cho sét giật cả con đã trúng (ít nhất phần hình, dùng FxElem.set_ sẵn có nối con giữa ra 3 con). Có cộng sát thương lan hay không là quyết định cân bằng, cần chủ dự án chốt.

<img src="screenshots/chung/E_z_t4.jpg" width="420">

### VC-08 · P2 · Ống thổi 8 bậc gần như cùng một đám khói xanh, không đọc ra nguyên tố
- **Loại:** Lỗi VFX · **Chắc chắn:** vừa · **Kiểm chéo:** F giữ nguyên; Mở z_blow: mọi bậc vẫn là khói xanh; thêm lớp nguyên tố có sẵn. (mã gốc E-02)
- **Thấy gì:** Bậc 1, 4, 7, 8 giống hệt nhau: khói xanh non và cả đàn quái bị nhuộm xanh. Bậc 3 (băng) chỉ đổi màu thân quái sang xanh dương, bậc 5 và 6 (lửa) nhuộm nâu hồng và có icon cháy, nhưng hình chính vẫn là khói xanh. Khói đặc, sáng nhất màn, phủ giữa đàn; đất nóng bậc 6 bị khói che.
- **Asset:** `WP-blow-3`, `WP-blow-4`, `WP-blow-5`, `WP-blow-6`, `WP-blow-7`, `WP-blow-8`
- **Ảnh chứng:** [E_z_blow.jpg](screenshots/chung/E_z_blow.jpg) [E_vk_blow.jpg](screenshots/chung/E_vk_blow.jpg)
- **Nguồn:** `data/weapons.json:1026`, `data/weapons.json:1048`, `scripts/combat/projectile.gd:197`
- **Đề xuất:** Giữ hiệu ứng đã duyệt làm nền; ở bậc 3–6 thêm hình nguyên tố sẵn có (FxElem.bang, sét, lửa) tại điểm trúng, bớt độ sáng và độ đục của khói, bớt độ nhuộm xanh trên thân quái.

<img src="screenshots/chung/E_z_blow.jpg" width="420">

### VC-09 · P2 · Chớp hình sao phẳng, to, mép cứng che đầu hero và quái
- **Loại:** Lỗi VFX · **Chắc chắn:** vừa · **Kiểm chéo:** F giữ nguyên; Mở z_hero: sao 8 cánh phẳng viền cam đè đầu hero. (mã gốc E-03)
- **Thấy gì:** Kỹ năng Loạt tên xuyên: ngôi sao 8 cánh trắng viền cam to gần bằng hero, đè lên đầu hero nhiều khung liền mỗi lượt bắn. Cú Sỏi khổng lồ cũng rải sao phẳng lên từng con. Chuẩn chiến đấu đã chốt cấm "sao phẳng" (VFX_COMBAT_3D_MIN mục 1), nên đây là chỗ còn sót chứ không phải mở lại hướng đã duyệt.
- **Ảnh chứng:** [E_z_hero.jpg](screenshots/chung/E_z_hero.jpg) [kn_97_xbow_5_3.jpg](screenshots/chung/kn_97_xbow_5_3.jpg) [E_z_boul.jpg](screenshots/chung/E_z_boul.jpg)
- **Nguồn:** `scripts/combat/skill_fx.gd:138`, `scripts/combat/skill_fx.gd:222`
- **Đề xuất:** Tìm đúng lớp sinh sao (loé ở miệng bắn hoặc điểm trúng), thay bằng loé mềm; dời loé miệng bắn ra trước hero, cỡ còn khoảng một nửa.

<img src="screenshots/chung/E_z_hero.jpg" width="420">

### VC-10 · P2 · Vẫn còn vòng kẻ khép kín: đĩa băng hai viền trắng, bong bóng độc viền trắng, vòng cam mưa tên
- **Loại:** Lỗi VFX · **Chắc chắn:** vừa · **Kiểm chéo:** F giữ nguyên; Mở z_disc, z_hero: đĩa băng hai viền trắng và bong bóng viền trắng. (mã gốc E-04)
- **Thấy gì:** Sau đòn băng của Lao và Boomerang xuất hiện một đĩa xanh trong suốt có hai đường viền trắng mảnh, phủ nửa đàn và che trước mặt hero, trông như khiên/bong bóng. Kỹ năng Ba hơi độc có bong bóng xanh viền trắng tròn ngay đầu hero. Vùng Mưa tên là một vòng cam liền nét. Chủ dự án đã chê vòng kẻ nhiều lần (F54).
- **Asset:** `WP-spear-3`, `WP-rang-3`
- **Ảnh chứng:** [E_z_disc.jpg](screenshots/chung/E_z_disc.jpg) [vk_96_spear_4_a.jpg](screenshots/chung/vk_96_spear_4_a.jpg) [vk_96_rang_4_a.jpg](screenshots/chung/vk_96_rang_4_a.jpg) [E_z_hero.jpg](screenshots/chung/E_z_hero.jpg) [E_z_rain2.jpg](screenshots/chung/E_z_rain2.jpg)
- **Nguồn:** `scripts/b4x/fx_elem.gd:32`, `scripts/combat/skill_fx.gd:289`, `scripts/combat/skill_fx.gd:54`
- **Đề xuất:** Bật từng lớp trong phòng thử để tìm lớp vẽ đường viền (chưa xác định được từ mã), thay bằng mép loang mềm hoặc đứt mảng.

<img src="screenshots/chung/E_z_disc.jpg" width="420">

### VC-11 · P2 · Kỹ năng đánh liên tục làm cả đàn quái chớp trắng toát, mất hình
- **Loại:** Lỗi VFX · **Chắc chắn:** cao · **Kiểm chéo:** F giữ nguyên; Mở z_rain: cả đàn thành bóng trắng phẳng. (mã gốc E-05)
- **Thấy gì:** Mưa tên, Vòng xoáy boomerang, Rừng lao, Sỏi khổng lồ: nhiều khung cả đàn thành bóng trắng kem phẳng, không còn thấy vảy, đầu, đuôi; nhấp nháy lặp lại suốt kỹ năng, trông như thiếu texture và mỏi mắt. Mã chớp trúng đòn đặt mạnh 0,55 cho mọi lần trúng.
- **Ảnh chứng:** [E_z_rain.jpg](screenshots/chung/E_z_rain.jpg) [E_kn_rang.jpg](screenshots/chung/E_kn_rang.jpg) [kn_97_sling_5_6.jpg](screenshots/chung/kn_97_sling_5_6.jpg) [kn_97_bow_5_22.jpg](screenshots/chung/kn_97_bow_5_22.jpg)
- **Nguồn:** `scripts/ai/enemy.gd:250`, `scripts/ai/enemy.gd:254`, `scripts/ai/enemy.gd:450`
- **Đề xuất:** Giảm còn khoảng 0,3 và không chớp lại trong 0,25 giây cho sát thương nhịp liên tục; chỉ đòn đầu và chí mạng chớp mạnh.

<img src="screenshots/chung/E_z_rain.jpg" width="420">

### VC-12 · P2 · Đêm trùm: đám khói xám trắng to phủ kín trùm
- **Loại:** Lỗi VFX · **Chắc chắn:** cao · **Kiểm chéo:** F giữ nguyên; Mở trum_40/05-06, trum_45/05-06: khói trắng che gần hết trùm. (mã gốc E-09)
- **Thấy gì:** Đêm 40 và 45, sau cú nổ lửa là một đám khói/bụi xám trắng rộng hơn thân trùm, che gần hết Hoả Gầm trong ít nhất hai khung chụp liền nhau; không thấy trùm đang làm gì, quay hướng nào. Màu trắng sữa cũng lạc với bụi đất nâu ở nơi khác.
- **Asset:** `EN-hoa_gam_night`, `EN-hoa_gam_last`
- **Ảnh chứng:** [trum_40_05_nga.jpg](screenshots/chung/trum_40_05_nga.jpg) [trum_40_06_nga.jpg](screenshots/chung/trum_40_06_nga.jpg) [trum_45_05_nga.jpg](screenshots/chung/trum_45_05_nga.jpg) [trum_45_06_nga.jpg](screenshots/chung/trum_45_06_nga.jpg)
- **Nguồn:** `scripts/b4x/fx_strike.gd`, `scripts/b4x/fx_fine.gd`
- **Đề xuất:** Bụi chỉ ở mép (luật đã có: giữa vùng để trống, đục tối đa 0,35), nhuộm màu đất, đời ngắn hơn khi trúng trùm cỡ lớn.

<img src="screenshots/chung/trum_40_05_nga.jpg" width="420">

### VC-13 · P3 · Cổng pha lê nhìn từ trên giống chồng thùng, che người
- **Loại:** Lỗi model · **Chắc chắn:** vừa · **Kiểm chéo:** F giữ nguyên; Mở chung/D_z2: cổng pha lê như chồng thùng che hero. Làm mờ khi che hoặc xoay bằng mã. (mã gốc D-16)
- **Thấy gì:** Ở chặng đi cùng Mèo, vật lớn nhìn như vài thùng gỗ/đá xếp chồng, không rõ là cổng, hero bị lẫn vào.
- **Asset:** `EV3-env_crystal_arch`
- **Màn:** 12_2dua
- **Ảnh chứng:** [D_z2.jpg](screenshots/chung/D_z2.jpg)
- **Nguồn:** `game/scripts/turtle/zones.gd`
- **Đề xuất:** Kiểm lại vật và góc đặt; nếu là cổng thì xoay để thấy lỗ vòm, hoặc làm mờ khi che hero.

<img src="screenshots/chung/D_z2.jpg" width="420">

### VC-14 · P3 · Trận ở tổ lửa: hero chìm trong đám lửa, mảnh vụn, số
- **Loại:** Lỗi VFX · **Chắc chắn:** vừa · **Kiểm chéo:** F giữ nguyên; Mở san/25_2o, 30_2o: hero lẫn trong đám lửa cam. (mã gốc E-10)
- **Thấy gì:** Ngày 25 và 30, quanh hero là lửa, mảnh vỡ, đồ rơi, quái cam và số cùng một dải màu cam nâu; không tìm ra hero trong một cái nhìn.
- **Ảnh chứng:** [25_2o.jpg](screenshots/tran/dat-san/25_2o.jpg) [30_2o.jpg](screenshots/tran/dat-san/30_2o.jpg)
- **Nguồn:** `docs/b4x/vfx/kho/VFX_COMBAT_3D_MIN.md mục 3`
- **Đề xuất:** Thêm viền sáng hoặc vầng tối mềm quanh hero khi có nhiều hiệu ứng; đồ rơi bay vào người thì nhỏ và mờ hơn.

<img src="screenshots/tran/dat-san/25_2o.jpg" width="420">

### VC-15 · P3 · Cây/bụi làm mờ quanh hero hiện thành ô lưới chấm
- **Loại:** Lỗi VFX · **Chắc chắn:** vừa · **Kiểm chéo:** F giữ nguyên; Mở san/44_4da: mảng lưới chấm quanh hero do tán cây mờ kiểu chấm. (mã gốc E-11)
- **Thấy gì:** Ngày 44, quanh hero có một mảng xanh lấm tấm đều như lưới (kiểu trong suốt bằng chấm), mép vuông, trông như lỗi hiển thị và che nửa người.
- **Ảnh chứng:** [E_z_sq.jpg](screenshots/chung/E_z_sq.jpg) [44_4da.jpg](screenshots/tran/dat-san/44_4da.jpg)
- **Nguồn:** `scripts/turtle/harvest.gd:30`
- **Đề xuất:** Kiểm cách làm mờ tán cây; dùng alpha mờ đều hoặc chấm mịn hơn.

<img src="screenshots/chung/E_z_sq.jpg" width="420">

### VC-16 · P3 · "Đất nóng" bậc 6 trông như cái hố đất
- **Loại:** Lỗi VFX · **Chắc chắn:** vừa · **Kiểm chéo:** F giữ nguyên; Mở z_t6: vùng đất nóng như cái hố. (mã gốc E-12)
- **Thấy gì:** Vũng để lại là mảng nâu sẫm phẳng, viền cam, chấm tròn đều: không có than hồng, lửa nhỏ hay khói, nhìn như hố hoặc bùn nên không hiểu là còn đốt quái.
- **Asset:** `WP-spear-6`, `WP-sling-6`, `WP-bow-6`, `WP-xbow-6`
- **Ảnh chứng:** [E_z_t6.jpg](screenshots/chung/E_z_t6.jpg) [vk_96_spear_7_a.jpg](screenshots/chung/vk_96_spear_7_a.jpg)
- **Nguồn:** `scripts/combat/cloud.gd:33`, `data/weapons.json (gas burn)`
- **Đề xuất:** Thêm vết nứt hắt cam nhấp nháy và vài tàn lửa bay lên trong vùng, giữ mép loang.

<img src="screenshots/chung/E_z_t6.jpg" width="420">

### VC-17 · P3 · Vùng báo đòn của trùm ban đêm mờ hoặc lẫn màu lửa của ta
- **Loại:** Lỗi VFX · **Chắc chắn:** thấp · **Kiểm chéo:** F giữ nguyên; Mở trum_27/06, trum_40/02: cung đỏ nhạt trên nền tím; chỉ ảnh tĩnh. (mã gốc E-13)
- **Thấy gì:** Gùm đêm 27: cung đỏ báo đòn rất mảnh, nhạt trên nền tím. Hoả Gầm đêm 40: đường báo là vệt nứt dung nham cam, cùng màu hiệu ứng lửa của người chơi nên khi nổ thì không tách được đâu là vùng nguy hiểm. Mỗi trường hợp mới thấy ở ảnh tĩnh.
- **Asset:** `EN-gum_night`, `EN-hoa_gam_night`
- **Ảnh chứng:** [trum_27_06_nga.jpg](screenshots/chung/trum_27_06_nga.jpg) [trum_40_02_vac.jpg](screenshots/chung/trum_40_02_vac.jpg)
- **Nguồn:** `scripts/world/telegraph.gd`
- **Đề xuất:** Quay chuỗi khung lúc trùm gồng để kiểm; nếu đúng thì giữ đỏ, tăng độ đậm ban đêm và thêm viền tối.

<img src="screenshots/chung/trum_27_06_nga.jpg" width="420">

### VC-18 · P3 · Cảnh sáng ngày 2–4 có dải màu phẳng cạnh cứng ở đầu màn
- **Loại:** Đề xuất thẩm mỹ · **Chắc chắn:** vừa · **Kiểm chéo:** F thấy, chưa rõ nguyên nhân (mã gốc F-03)
- **Thấy gì:** Lúc máy quay lùi xa giới thiệu nơi mới, khoảng 1/8 trên cùng là một dải xanh nhạt phẳng, cắt ngang mặt đất thành đường thẳng, như hết bản đồ.
- **Màn:** san/2_0lang, san/3_0lang, san/3_1xuong
- **Ảnh chứng:** [2_0lang.jpg](screenshots/tran/dat-san/2_0lang.jpg) [3_0lang.jpg](screenshots/tran/dat-san/3_0lang.jpg)
- **Đề xuất:** Kéo dài mặt đất ra xa hơn hoặc cho mép tan vào sương; kiểm lại trên điện thoại.

<img src="screenshots/tran/dat-san/2_0lang.jpg" width="420">
