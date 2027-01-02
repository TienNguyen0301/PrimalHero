# UI/UX AUDIT

Baseline `51c6609` (nhánh `b4x/tien_trinh`). Mức: **P0** gây hiểu sai chức năng, cản trở chơi · **P1** sai công dụng/mô tả hoặc lỗi hình rõ · **P2** thẩm mỹ thấp, thiếu đồng nhất · **P3** cải thiện được, chưa gấp. Mỗi mục ghi loại lỗi (UI, dữ liệu, model, icon/texture, animation, VFX, thẩm mỹ), nguồn trong mã và kết quả kiểm chéo. Mã gốc A–E là mã của người soát từng mảng, F là người kiểm chéo.

**Phạm vi:** HUD làng, săn, đêm; năm tab và mọi thẻ con; popup (lên cấp, mở vũ khí, mở nhà, thẻ nét, kết quả đêm, gặp cự thú, tổ trứng, sắp nhà, thợ săn, lái buôn, xác nhận, hội thoại); trạng thái thiếu đồ, chữ dài, số lớn, cấp tối đa; ngày 1, 3, 9, 14, 25, 40, 45 và sau 45; tỷ lệ 9:16, 9:20, 3:4 và máy nhỏ 360×640. Ảnh ở `screenshots/ui/`, `screenshots/ti-le-man-hinh/`.

**Đang tốt, giữ nguyên:** khung đá gỗ của popup, thanh tab, bản đồ 45 ngày, bảng kết quả đêm, thẻ kỹ năng có hình to, số gọn 15k/15m.

**Chưa kiểm được:** chạm thật trên điện thoại, độ trễ bấm, chữ dưới nắng. Hai tin bị cắt chữ (UI-13) chụp từ cảnh dựng thử với lịch cũ, nên độ chắc là vừa.

## Tổng hợp
23 finding: P0 0, P1 2, P2 11, P3 10

| Mã | Mức | Loại | Vấn đề | Vẽ lại? |
|---|---|---|---|---|
| UI-01 | P1 | Lỗi UI, sửa source | Đồ cự thú ghi "Chế được" cả khi thiếu nguyên liệu | Không |
| UI-02 | P1 | Lỗi UI, sửa source | Lựa chọn "Giữ lại / Thả đi" chỉ có icon và phần trăm, không hiểu được gì, mất gì | Không |
| UI-03 | P2 | Lỗi UI, sửa source | Màn Làng: thẻ đủ nguyên liệu sáng như nút nhưng chạm không có gì | Không |
| UI-04 | P2 | Đề xuất thẩm mỹ | Cảnh "Vũ khí mới" dùng hình người que và quả cầu đỏ có sừng, trông như bản thử | Không |
| UI-05 | P2 | Lỗi UI, sửa source | Đêm đầu: bong bóng "Cả hai phía!" đè lên thanh máu Lều, che số máu | Không |
| UI-06 | P2 | Lỗi UI, sửa source | Nhiều chữ dưới mức đọc được trên điện thoại (23–24 đơn vị) | Không |
| UI-07 | P2 | Lỗi UI, sửa source | Cổng Đá: ba hình "Cách đánh" gần như giống nhau, điều kiện sao quá bé | Không |
| UI-08 | P2 | Lỗi UI, sửa source | Cửa hàng bán "1 Lõi Thú" ghi "Chưa tới mốc mở" nhưng nút mua vẫn sáng | Không |
| UI-09 | P2 | Lỗi UI, sửa source | Tin báo bằng hình đổi 'Vỏ Sò' và 'Ngọc' ra icon tiền cũ (xu vàng, tinh thể xanh) | Không |
| UI-10 | P2 | Lỗi UI, sửa source | Làng cấp cao chật: mái, đạo cụ và nhãn 'Cấp 5' đè nhau | Không |
| UI-11 | P2 | Lỗi UI, sửa source | Số sát thương, dấu "!" và icon trạng thái chồng lên nhau, đọc không ra | Không |
| UI-12 | P2 | Lỗi UI, sửa source | Hai ô 'gỗ 60 / đá 60' hiện trong popup không liên quan | Không |
| UI-13 | P2 | Lỗi UI, sửa source | Thông báo dài bị cắt ở mép màn hoặc tràn khỏi khung | Không |
| UI-14 | P3 | Đề xuất thẩm mỹ | Màn "Sắp chỗ nhà" là một hình tròn phẳng và ba vạch, trông như sơ đồ thử | Không |
| UI-15 | P3 | Lỗi UI, sửa source | Màn Nhân vật: phần trên chiếm nửa màn, danh sách vũ khí chỉ thấy 2 hàng | Không |
| UI-16 | P3 | Lỗi dữ liệu/mô tả | Đồ cự thú dùng chữ "Mai" (mai rùa) cho Ma Mút, Rồng, Hươu… | Không |
| UI-17 | P3 | Lỗi UI, sửa source | Cài đặt: lựa chọn "Cao" chưa chọn dùng nút xám, trông như bị khoá | Không |
| UI-18 | P3 | Lỗi UI, sửa source | Dấu tích đè lên chữ "Cấp" của ô vũ khí đang chọn | Không |
| UI-19 | P3 | Lỗi UI, sửa source | Món chưa có bị làm tối quá, chỉ thấy bóng đen | Không |
| UI-20 | P3 | Lỗi UI, sửa source | Ba thẻ "Đà chạy / Đứng vững / Nổ xác" không có tiêu đề hay trạng thái | Không |
| UI-21 | P3 | Lỗi UI, sửa source | HUD có dấu + ở Ngọc dù đang tắt bán Ngọc | Không |
| UI-22 | P3 | Lỗi UI, sửa source | Rương pha lê viền vàng "đang được" dù không đủ Ngọc | Không |
| UI-23 | P3 | Lỗi UI, sửa source | Màn Nhân vật gọi 'Áo', 'Vòng cổ' còn dữ liệu gọi 'Giáp', 'Bùa' | Không |

## Chi tiết

### UI-01 · P1 · Đồ cự thú ghi "Chế được" cả khi thiếu nguyên liệu
- **Loại:** Lỗi UI, sửa source · **Chắc chắn:** cao · **Kiểm chéo:** F giữ nguyên; Mở d09_05/d40_05_beast_gear và turtle_screen.gd: _gears ghi 'Chế được' theo tg_open, không xét đủ nguyên liệu (can). (mã gốc A-02)
- **Thấy gì:** Mọi món đã tới mốc đều ghi "Chế được", kể cả món không đủ gỗ/đá. Khác biệt duy nhất là mũi tên xanh nhỏ ở góc: d09 có 5 ô "Chế được" nhưng chỉ 3 ô có mũi tên; d40 có 8 ô thì 3 ô có mũi tên.
- **Màn:** d09_05_beast_gear, d40_05_beast_gear
- **Ảnh chứng:** [d09_05_beast_gear.jpg](screenshots/ui/d09/d09_05_beast_gear.jpg) [d40_05_beast_gear.jpg](screenshots/ui/d40/d40_05_beast_gear.jpg)
- **Nguồn:** `scripts/turtle/turtle_screen.gd:79-80`
- **Đề xuất:** Chỉ ghi "Chế được" khi can = true; còn lại hiện giá thiếu (icon gỗ/đá màu đỏ) hoặc chữ "Thiếu".

<img src="screenshots/ui/d09/d09_05_beast_gear.jpg" width="420">

### UI-02 · P1 · Lựa chọn "Giữ lại / Thả đi" chỉ có icon và phần trăm, không hiểu được gì, mất gì
- **Loại:** Lỗi UI, sửa source · **Chắc chắn:** cao · **Kiểm chéo:** F giữ nguyên; Mở d09_13_gum, d09_13_to_trung và nest_screen.gd (_hinh): chỉ icon và phần trăm, lựa chọn giữ tới hết game. (mã gốc A-04)
- **Thấy gì:** Thẻ Gùm: "Giữ lại" hiện khiên, trăng đỏ, dấu chân, "+12%" màu đỏ; "Thả đi" hiện "-10%" xanh. Không đoán ra khiên là "Gùm đánh cùng" còn "+12%" là "đêm thêm quái". Đây là lựa chọn giữ tới hết game nhưng câu cảnh báo cũng đã bị bỏ ở bản hình.
- **Màn:** d09_13_gum, d09_13_to_trung
- **Ảnh chứng:** [d09_13_gum.jpg](screenshots/ui/d09/d09_13_gum.jpg) [d09_13_to_trung.jpg](screenshots/ui/d09/d09_13_to_trung.jpg)
- **Nguồn:** `scripts/turtle/nest_screen.gd:8`, `scripts/turtle/nest_screen.gd:15-21`
- **Đề xuất:** Tách hai dòng: dòng được (icon + "Gùm đánh cùng") và dòng mất (icon đàn quái + "+12% quái đêm"). Giữ ít chữ nhưng mỗi icon phải có 2–3 chữ.

<img src="screenshots/ui/d09/d09_13_gum.jpg" width="420">

### UI-03 · P2 · Màn Làng: thẻ đủ nguyên liệu sáng như nút nhưng chạm không có gì
- **Loại:** Lỗi UI, sửa source · **Chắc chắn:** vừa · **Kiểm chéo:** F sửa (mức ban đầu P1); Mở d09_02_village và village_screen.gd/screen.gd:180: thẻ đúng là bỏ qua chạm. Nhưng ngoài làng đã có ô mũi tên vàng để đứng vào, nên không chặn chơi. (mã gốc A-01)
- **Thấy gì:** Thẻ công trình đủ gỗ/đá được viền vàng, trông như bấm để nâng, nhưng thẻ bỏ qua chạm và không nói phải ra ô trên lưng. Ngoài làng có ô mũi tên vàng nên người chơi vẫn tự tìm được.
- **Màn:** d09_02_village, d40_02_village
- **Ảnh chứng:** [d09_02_village.jpg](screenshots/ui/d09/d09_02_village.jpg) [d14_02_village.jpg](screenshots/ui/d14/d14_02_village.jpg)
- **Nguồn:** `scripts/turtle/village_screen.gd:10`, `scripts/ui/screen.gd:179-181`
- **Đề xuất:** Chạm thẻ thì đóng màn và chỉ mũi tên tới ô công trình (hoặc hiện hình 'đứng vào ô'). Thiếu đồ thì báo thiếu bao nhiêu.

<img src="screenshots/ui/d09/d09_02_village.jpg" width="420">

### UI-04 · P2 · Cảnh "Vũ khí mới" dùng hình người que và quả cầu đỏ có sừng, trông như bản thử
- **Loại:** Đề xuất thẩm mỹ · **Chắc chắn:** cao · **Kiểm chéo:** F sửa (mức ban đầu P1); Mở d14_14_mo_vu_khi: đúng là người que. Không cần vẽ tranh mới vì thẻ lên cấp đã có cảnh 3D xem trước (trait_screen.gd) để dùng lại. (mã gốc A-03)
- **Thấy gì:** Ở khoảnh khắc thưởng lớn (nhận Lao), hai thẻ chọn cách cầm chính vẽ người que trắng và quái là hình tròn đỏ, lệch hẳn phong cách dựng khối vẽ tay của cả game.
- **Màn:** d14_14_mo_vu_khi
- **Ảnh chứng:** [d14_14_mo_vu_khi.jpg](screenshots/ui/d14/d14_14_mo_vu_khi.jpg)
- **Nguồn:** `scripts/b4x/unlock_screen.gd:35-41`, `scripts/ui/stick_art.gd:1`
- **Đề xuất:** Thay StickArt bằng cảnh 3D xem trước như thẻ lên cấp, dùng model Róc và quái thật.

<img src="screenshots/ui/d14/d14_14_mo_vu_khi.jpg" width="420">

### UI-05 · P2 · Đêm đầu: bong bóng "Cả hai phía!" đè lên thanh máu Lều, che số máu
- **Loại:** Lỗi UI, sửa source · **Chắc chắn:** cao · **Kiểm chéo:** F giữ nguyên; Mở d03_00_hud_dem: bong bóng và bảng 'Chặn ở đây!' che chữ máu Lều. (mã gốc A-07)
- **Thấy gì:** Bong bóng hội thoại che chữ "Lều 500" (chỉ còn đọc được "Lều" và "00"), thêm bảng "Chặn ở đây!" ngay trên: ba lớp chồng nhau đúng lúc cần nhìn máu lều.
- **Màn:** d03_00_hud_dem
- **Ảnh chứng:** [d03_00_hud_dem.jpg](screenshots/ui/d03/d03_00_hud_dem.jpg)
- **Nguồn:** `scripts/b4x/bubble.gd:72-77`, `scripts/turtle/turtle_hud.gd:424`
- **Đề xuất:** Đưa khung thanh Lều vào vùng cấm của bong bóng (dùng toạ độ thật của thanh), hoặc hoãn bong bóng khi bảng mục tiêu đang to.

<img src="screenshots/ui/d03/d03_00_hud_dem.jpg" width="420">

### UI-06 · P2 · Nhiều chữ dưới mức đọc được trên điện thoại (23–24 đơn vị)
- **Loại:** Lỗi UI, sửa source · **Chắc chắn:** vừa · **Kiểm chéo:** F giữ nguyên; Mở d09_01_hero_wp, d14_13_sap_nha và bản r360: chữ chỉ số và tên nhà rất nhỏ; kit_screen/lay_screen dùng cỡ 23–24. (mã gốc A-08)
- **Thấy gì:** Dải chỉ số màn Nhân vật ghi tên bằng cỡ 23 ("Sát thương", "Tốc đánh"); màn Sắp chỗ nhà tên nhà và "Đầu/Đuôi" cỡ 24. Trên máy 6 inch gần như không đọc được.
- **Màn:** d09_01_hero_wp, d14_13_sap_nha
- **Ảnh chứng:** [d09_01_hero_wp.jpg](screenshots/ui/d09/d09_01_hero_wp.jpg) [d14_13_sap_nha.jpg](screenshots/ui/d14/d14_13_sap_nha.jpg)
- **Nguồn:** `scripts/ui/kit_screen.gd:36`, `scripts/turtle/lay_screen.gd:44`
- **Đề xuất:** Tối thiểu cỡ 28–30. Dải chỉ số chia hai hàng 3 ô; màn sắp nhà tăng chữ và ô.

<img src="screenshots/ui/d09/d09_01_hero_wp.jpg" width="420">

### UI-07 · P2 · Cổng Đá: ba hình "Cách đánh" gần như giống nhau, điều kiện sao quá bé
- **Loại:** Lỗi UI, sửa source · **Chắc chắn:** vừa · **Kiểm chéo:** F giữ nguyên; Mở d09_09_cong_da: ba hình cách đánh gần như nhau, icon điều kiện sao rất bé. Sửa bằng mã. (mã gốc A-10)
- **Thấy gì:** "Sỏi thường" và "Sỏi nạp" là cùng một cảnh đứng yên, "Sỏi đôi" chỉ thêm một con heo: không biết khác gì. Ba ngôi sao có icon điều kiện nhỏ khoảng 20–30 điểm ảnh, mờ, không nhận ra.
- **Màn:** d09_09_cong_da
- **Ảnh chứng:** [d09_09_cong_da.jpg](screenshots/ui/d09/d09_09_cong_da.jpg)
- **Nguồn:** `scripts/side/side_screen.gd:15`, `scripts/side/side_screen.gd:27`, `scripts/side/side_screen.gd:42`
- **Đề xuất:** Hình xem trước phải thấy đường đạn/tác dụng (2 viên, viên to đang nạp) hoặc chạy động; thêm một dòng ngắn dưới tên. Icon điều kiện to ít nhất 48 đơn vị, không làm mờ quá.

<img src="screenshots/ui/d09/d09_09_cong_da.jpg" width="420">

### UI-08 · P2 · Cửa hàng bán "1 Lõi Thú" ghi "Chưa tới mốc mở" nhưng nút mua vẫn sáng
- **Loại:** Lỗi UI, sửa source · **Chắc chắn:** cao · **Kiểm chéo:** F giữ nguyên; Mở d09_06_shop_day và shop_screen.gd: '1 Lõi Thú · Chưa tới mốc mở' trong khi nút mua sáng. (mã gốc A-15)
- **Thấy gì:** Dòng dưới tên hàng đọc như "món này chưa mở", trong khi vẫn mua được giá 80 Vỏ Sò. Người chơi không biết Lõi Thú dùng làm gì.
- **Màn:** d09_06_shop_day
- **Ảnh chứng:** [d09_06_shop_day.jpg](screenshots/ui/d09/d09_06_shop_day.jpg)
- **Nguồn:** `scripts/turtle/shop_screen.gd:49`
- **Đề xuất:** Đổi dòng phụ thành công dụng: "Để tiến hoá vũ khí".

<img src="screenshots/ui/d09/d09_06_shop_day.jpg" width="420">

### UI-09 · P2 · Tin báo bằng hình đổi 'Vỏ Sò' và 'Ngọc' ra icon tiền cũ (xu vàng, tinh thể xanh)
- **Loại:** Lỗi UI, sửa source · **Chắc chắn:** vừa · **Kiểm chéo:** F giữ nguyên; Đọc turtle_hud.gd:63 và data_db.gd:37: bảng hình gắn cứng coin/gem thay vì shell/tgem. Chưa có ảnh tin này. (mã gốc B-09)
- **Thấy gì:** Bảng quy đổi chữ → hình gắn cứng Vỏ Sò = coin, Ngọc = gem. Chế độ đang chơi dùng shell và tgem. Khi tin hiện bằng hình (giai đoạn đầu, HudGate.young) sẽ ra xu vàng/tinh thể, có thể đứng cạnh vỏ sò trong cùng một tin. Suy từ mã, không có ảnh chụp tin này.
- **Asset:** `IC-coin`, `IC-gem`, `IC-shell`, `IC-tgem`
- **Ảnh chứng:** [icon-giao-dien.jpg](contact-sheets/icon-giao-dien.jpg)
- **Nguồn:** `scripts/turtle/turtle_hud.gd:63`, `scripts/turtle/turtle_hud.gd:43`, `scripts/turtle/turtle_hud.gd:65`, `scripts/services/data_db.gd:37`
- **Đề xuất:** Trong pictures() lấy Data.RES_ICON['gold'] và Data.RES_ICON['gem'] thay chữ cố định.

<img src="contact-sheets/icon-giao-dien.jpg" width="420">

### UI-10 · P2 · Làng cấp cao chật: mái, đạo cụ và nhãn 'Cấp 5' đè nhau
- **Loại:** Lỗi UI, sửa source · **Chắc chắn:** cao · **Kiểm chéo:** F sửa nội dung; Mở d40/d45/d48_00_hud_lang: nhãn và mái chồng nhau. Gộp A-12.; gộp A-12 (mã gốc D-08)
- **Thấy gì:** Từ ngày 25, nhà, đạo cụ, cây pha lê và nhãn tên chồng lên nhau (Bàn chế tạo, Chòi, Lán gỗ thành một đống; chữ đè chữ). Lưng hẹp (Tê Tê) còn dồn hơn.
- **Màn:** d25_00_hud_lang, d45_30_hud_max, d48_00_hud_lang, d45_00_hud_lang, d40_00_hud_lang
- **Ảnh chứng:** [D_lang2.jpg](screenshots/chung/D_lang2.jpg) [D_max.jpg](screenshots/chung/D_max.jpg) [d45_00_hud_lang.jpg](screenshots/ui/d45/d45_00_hud_lang.jpg) [d40_00_hud_lang.jpg](screenshots/ui/d40/d40_00_hud_lang.jpg)
- **Nguồn:** `game/scripts/turtle/turtle_world.gd:434-445`, `game/data/buildings.json (grow, add)`
- **Đề xuất:** Chỉ hiện nhãn khi hero đứng gần hoặc nhà nâng được; bớt đạo cụ thêm và cây pha lê.

<img src="screenshots/chung/D_lang2.jpg" width="420">

### UI-11 · P2 · Số sát thương, dấu "!" và icon trạng thái chồng lên nhau, đọc không ra
- **Loại:** Lỗi UI, sửa source · **Chắc chắn:** cao · **Kiểm chéo:** F giữ nguyên; Mở z_ico và trum_40/05: số đè nhau, '!' cắt số. (mã gốc E-06)
- **Thấy gì:** Trúng nhiều lần thì các số đè khít lên nhau (74 trên 74, 156 trên 156, "353!" trên "576!"), dấu "!" vàng to cắt ngang con số, thêm icon cháy và thanh máu cùng một chỗ. Đàn đông thì phía trên quái là một mảng chữ che hình trúng đòn.
- **Ảnh chứng:** [E_z_ico.jpg](screenshots/chung/E_z_ico.jpg) [E_z_jav.jpg](screenshots/chung/E_z_jav.jpg) [E_z_rain2.jpg](screenshots/chung/E_z_rain2.jpg) [trum_40_05_nga.jpg](screenshots/chung/trum_40_05_nga.jpg)
- **Nguồn:** `scripts/world/vfx.gd:310`, `scripts/world/vfx.gd:318`, `scripts/world/enemy_bar.gd:23`
- **Đề xuất:** Cộng dồn số của cùng một con trong 0,3 giây (hoặc xếp lệch tầng), dấu "!" đặt cao hơn số hoặc ẩn khi đang hiện số.

<img src="screenshots/chung/E_z_ico.jpg" width="420">

### UI-12 · P2 · Hai ô 'gỗ 60 / đá 60' hiện trong popup không liên quan
- **Loại:** Lỗi UI, sửa source · **Chắc chắn:** cao · **Kiểm chéo:** F và chủ phiên cùng thấy (mã gốc F-01)
- **Thấy gì:** Lên cấp, Gùm xin ở lại, Ổ quái con, Chơi mới?, Lều sập, Giữ được làng, Ai đi săn? đều có hai ô gỗ và đá ngay dưới tiêu đề. Chúng chiếm chỗ, làm người chơi tưởng phải trả gỗ đá.
- **Màn:** d14_14_len_cap, d14_13_gum, d14_15_xac_nhan, d14_11_dem_thang, d14_11_dem_thua
- **Ảnh chứng:** [d14_14_len_cap.jpg](screenshots/ui/d14/d14_14_len_cap.jpg) [d14_13_gum.jpg](screenshots/ui/d14/d14_13_gum.jpg) [d14_15_xac_nhan.jpg](screenshots/ui/d14/d14_15_xac_nhan.jpg) [d14_11_dem_thang.jpg](screenshots/ui/d14/d14_11_dem_thang.jpg) [d14_11_dem_thua.jpg](screenshots/ui/d14/d14_11_dem_thua.jpg)
- **Nguồn:** `scripts/ui/screen.gd:18 (coins = wood, stone)`, `scripts/ui/screen.gd:116-119 (_frame_pop hiện coins khi tab != "none")`, `scripts/ui/level_up_screen.gd:10`, `scripts/turtle/nest_screen.gd:7`, `scripts/ui/confirm_screen.gd:6`, `scripts/turtle/night_screen.gd:68`, `scripts/turtle/hunter_screen.gd:6`
- **Đề xuất:** Các popup này truyền tab = "none" (hoặc đổi mặc định để popup không hiện ví, chỉ bật ở màn có tiêu tiền như Tiến hoá).

<img src="screenshots/ui/d14/d14_14_len_cap.jpg" width="420">

### UI-13 · P2 · Thông báo dài bị cắt ở mép màn hoặc tràn khỏi khung
- **Loại:** Lỗi UI, sửa source · **Chắc chắn:** vừa · **Kiểm chéo:** F và chủ phiên cùng thấy (mã gốc F-02)
- **Thấy gì:** Khi dọn làng, dòng 'Thiếu ô: … cất tạm, công dụng vẫn giữ' bị cắt giữa chữ ở mép phải. Tin '4 thú cưỡi mới' có dòng phụ rất nhỏ và tràn ra ngoài khung. (Ảnh từ cảnh dựng thử, chỉ chấm hình.) Bản mới có hàng đợi tin nhưng xử lý bằng cách thu chữ tới 22–26 đơn vị, vẫn khó đọc trên điện thoại.
- **Màn:** con/mammoth, con/pangolin, thucuoi
- **Ảnh chứng:** [mammoth_1_toan.jpg](screenshots/tran/cu-thu/mammoth_1_toan.jpg) [pangolin_1_toan.jpg](screenshots/tran/cu-thu/pangolin_1_toan.jpg) [F_toast.jpg](screenshots/chung/F_toast.jpg)
- **Nguồn:** `scripts/b4x/notice_queue.gd:87-90 (banner một dòng, cỡ nhỏ nhất 26)`, `scripts/b4x/notice_queue.gd:99-108 (dòng phụ loot)`, `scripts/turtle/turtle_world.gd:181`
- **Đề xuất:** Cho dòng phụ tự xuống hàng (2 dòng), khung cao theo nội dung; không thu chữ dưới 28.

<img src="screenshots/tran/cu-thu/mammoth_1_toan.jpg" width="420">

### UI-14 · P3 · Màn "Sắp chỗ nhà" là một hình tròn phẳng và ba vạch, trông như sơ đồ thử
- **Loại:** Đề xuất thẩm mỹ · **Chắc chắn:** cao · **Kiểm chéo:** F sửa (mức ban đầu P2); Mở d14_13_sap_nha: đúng là sơ đồ phẳng, nhưng vẫn đọc được và ít khi mở. Có model cự thú, chụp từ trên làm nền là đủ. (mã gốc A-09)
- **Thấy gì:** Lưng cự thú chỉ là đĩa xanh trơn, đường đi là ba vạch nâu chạy ra ngoài mép, không cho biết đây là con nào; khác hẳn chất lượng các màn còn lại.
- **Màn:** d14_13_sap_nha
- **Ảnh chứng:** [d14_13_sap_nha.jpg](screenshots/ui/d14/d14_13_sap_nha.jpg)
- **Nguồn:** `scripts/turtle/lay_screen.gd:32-37`
- **Đề xuất:** Dựng nền bằng ảnh nhìn từ trên của model cự thú đang ở (SubViewport), giữ ô nhà đè lên.

<img src="screenshots/ui/d14/d14_13_sap_nha.jpg" width="420">

### UI-15 · P3 · Màn Nhân vật: phần trên chiếm nửa màn, danh sách vũ khí chỉ thấy 2 hàng
- **Loại:** Lỗi UI, sửa source · **Chắc chắn:** cao · **Kiểm chéo:** F giữ nguyên; Mở d09_01_hero_wp (chỉ thấy trọn 4 ô) và bản 960×1280: chật thật nhưng cuộn được. (mã gốc A-11)
- **Thấy gì:** Khung nhân vật + chỉ số + tab + "Mặc tốt nhất" cao 956 đơn vị, thêm hàng ba thẻ nét: 6 loại vũ khí chỉ thấy 4 ô trọn, Boomerang và Ống thổi bị khuất, phải cuộn trong vùng rất hẹp.
- **Màn:** d09_01_hero_wp
- **Ảnh chứng:** [d09_01_hero_wp.jpg](screenshots/ui/d09/d09_01_hero_wp.jpg) [d40_01_hero_wp.jpg](screenshots/ui/d40/d40_01_hero_wp.jpg)
- **Nguồn:** `scripts/ui/kit_screen.gd:19`
- **Đề xuất:** Thu khung nhân vật khi ở tab Vũ khí hoặc khi cuộn; đưa "Mặc tốt nhất" vào dải chỉ số; ba thẻ nét gộp thành hàng icon nhỏ.

<img src="screenshots/ui/d09/d09_01_hero_wp.jpg" width="420">

### UI-16 · P3 · Đồ cự thú dùng chữ "Mai" (mai rùa) cho Ma Mút, Rồng, Hươu…
- **Loại:** Lỗi dữ liệu/mô tả · **Chắc chắn:** cao · **Kiểm chéo:** F giữ nguyên; Mở d09_05_beast_gear và tgear.json slots: ô 'Mai' hiện cả khi cưỡi voi. Chỉ là chữ. (mã gốc A-13)
- **Thấy gì:** Ô trang bị và món "Mai gai", "Mai khiên đá", mô tả ô "Mai" vẫn hiện khi làng đang ở trên voi hay rồng, là những con không có mai.
- **Màn:** d09_05_beast_gear, d45_05_beast_gear
- **Ảnh chứng:** [d09_05_beast_gear.jpg](screenshots/ui/d09/d09_05_beast_gear.jpg) [d45_05_beast_gear.jpg](screenshots/ui/d45/d45_05_beast_gear.jpg)
- **Nguồn:** `data/tgear.json:7`, `scripts/turtle/turtle_screen.gd:71`
- **Đề xuất:** Đổi tên ô thành "Giáp" (Giáp gai, Giáp khiên đá), hoặc tên ô theo từng cự thú.

<img src="screenshots/ui/d09/d09_05_beast_gear.jpg" width="420">

### UI-17 · P3 · Cài đặt: lựa chọn "Cao" chưa chọn dùng nút xám, trông như bị khoá
- **Loại:** Lỗi UI, sửa source · **Chắc chắn:** cao · **Kiểm chéo:** F giữ nguyên; Mở d09_07_settings: 'Cao' xám giống nút khoá; lỗi nhỏ. (mã gốc A-14)
- **Thấy gì:** Nút xám ở cửa hàng/thẻ nghĩa là thiếu tiền hoặc không dùng được; ở đây lại chỉ là "chưa chọn".
- **Màn:** d09_07_settings
- **Ảnh chứng:** [d09_07_settings.jpg](screenshots/ui/d09/d09_07_settings.jpg) [d09_06_shop_chest.jpg](screenshots/ui/d09/d09_06_shop_chest.jpg)
- **Nguồn:** `scripts/ui/settings_screen.gd:19-20`
- **Đề xuất:** Dùng kiểu phân đoạn: ô đang chọn xanh có dấu tích, ô kia nền tối viền mảnh, chữ sáng.

<img src="screenshots/ui/d09/d09_07_settings.jpg" width="420">

### UI-18 · P3 · Dấu tích đè lên chữ "Cấp" của ô vũ khí đang chọn
- **Loại:** Lỗi UI, sửa source · **Chắc chắn:** cao · **Kiểm chéo:** F giữ nguyên; Mở d09_08_evolve và d45_30_evolve: dấu tích đè chữ 'Cấp'. (mã gốc A-16)
- **Thấy gì:** Ở hàng "Chọn loại vũ khí" trong Tiến hoá, dấu tích xanh che số cấp của ô đang chọn ("Cấp 4" chỉ còn "Cấp").
- **Màn:** d09_08_evolve, d45_30_evolve
- **Ảnh chứng:** [d09_08_evolve.jpg](screenshots/ui/d09/d09_08_evolve.jpg)
- **Nguồn:** `scripts/ui/board.gd:27`
- **Đề xuất:** Đặt dấu tích lên góc trên khi ô nhỏ có chữ cấp.

<img src="screenshots/ui/d09/d09_08_evolve.jpg" width="420">

### UI-19 · P3 · Món chưa có bị làm tối quá, chỉ thấy bóng đen
- **Loại:** Lỗi UI, sửa source · **Chắc chắn:** cao · **Kiểm chéo:** F giữ nguyên; Mở d09_01_hero_mount/skin: món khoá gần đen. (mã gốc A-17)
- **Thấy gì:** Thú cưỡi bậc 4–8, skin khoá, bậc tiến hoá khoá và đồ cự thú khoá gần chìm vào nền, người chơi không thấy thứ mình đang phấn đấu.
- **Màn:** d09_01_hero_mount, d09_01_hero_skin, d09_08_evolve
- **Ảnh chứng:** [d09_01_hero_mount.jpg](screenshots/ui/d09/d09_01_hero_mount.jpg) [d09_01_hero_skin.jpg](screenshots/ui/d09/d09_01_hero_skin.jpg) [d09_08_evolve.jpg](screenshots/ui/d09/d09_08_evolve.jpg)
- **Nguồn:** `scripts/ui/board.gd:19`
- **Đề xuất:** Tăng modulate từ khoảng 0,3 lên 0,55 và giữ ổ khoá.

<img src="screenshots/ui/d09/d09_01_hero_mount.jpg" width="420">

### UI-20 · P3 · Ba thẻ "Đà chạy / Đứng vững / Nổ xác" không có tiêu đề hay trạng thái
- **Loại:** Lỗi UI, sửa source · **Chắc chắn:** vừa · **Kiểm chéo:** F giữ nguyên; Mở d09_01_hero_wp: ba thẻ nét không có tiêu đề. (mã gốc A-18)
- **Thấy gì:** Nằm giữa tab và danh sách vũ khí, nhìn như ba nút lọc; không biết là thẻ nét đang mang.
- **Màn:** d09_01_hero_wp
- **Ảnh chứng:** [d09_01_hero_wp.jpg](screenshots/ui/d09/d09_01_hero_wp.jpg)
- **Nguồn:** `scripts/ui/kit_screen.gd:53`
- **Đề xuất:** Thêm tiêu đề nhỏ "Thẻ nét" và khung dạng ô gắn.

<img src="screenshots/ui/d09/d09_01_hero_wp.jpg" width="420">

### UI-21 · P3 · HUD có dấu + ở Ngọc dù đang tắt bán Ngọc
- **Loại:** Lỗi UI, sửa source · **Chắc chắn:** cao · **Kiểm chéo:** F sửa nội dung; shop.json:3 sell=false nên screen.gd _plus cố ý bỏ '+' Ngọc ở Cửa hàng. Chỗ sai là HUD (turtle_hud.gd:313) vẫn vẽ '+' Ngọc. (mã gốc A-19)
- **Thấy gì:** Dữ liệu tắt bán gói (sell=false) nên Cửa hàng không có '+' ở Ngọc, nhưng HUD vẫn vẽ, dẫn người chơi tới chỗ không mua được.
- **Màn:** d09_06_shop_chest
- **Ảnh chứng:** [d09_06_shop_chest.jpg](screenshots/ui/d09/d09_06_shop_chest.jpg) [d09_00_hud_lang.jpg](screenshots/ui/d09/d09_00_hud_lang.jpg)
- **Nguồn:** `scripts/ui/screen.gd:72`
- **Đề xuất:** HUD bỏ '+' Ngọc khi Data.shop.sell = false, giống screen.gd:_plus.

<img src="screenshots/ui/d09/d09_06_shop_chest.jpg" width="420">

### UI-22 · P3 · Rương pha lê viền vàng "đang được" dù không đủ Ngọc
- **Loại:** Lỗi UI, sửa source · **Chắc chắn:** cao · **Kiểm chéo:** F giữ nguyên; Mở d09_06_shop_chest: viền vàng trong khi nút xám. (mã gốc A-20)
- **Thấy gì:** Viền vàng ở màn Làng nghĩa là làm được ngay; ở đây thẻ viền vàng nhưng nút xám.
- **Màn:** d09_06_shop_chest
- **Ảnh chứng:** [d09_06_shop_chest.jpg](screenshots/ui/d09/d09_06_shop_chest.jpg)
- **Nguồn:** `scripts/turtle/shop_screen.gd:57`
- **Đề xuất:** Dùng màu bậc (tím) để phân biệt rương quý, viền vàng chỉ khi mua được.

<img src="screenshots/ui/d09/d09_06_shop_chest.jpg" width="420">

### UI-23 · P3 · Màn Nhân vật gọi 'Áo', 'Vòng cổ' còn dữ liệu gọi 'Giáp', 'Bùa'
- **Loại:** Lỗi UI, sửa source · **Chắc chắn:** cao · **Kiểm chéo:** F giữ nguyên; gear.json slots (Giáp, Bùa) khác kit_screen.gd:7 (Áo, Vòng cổ). (mã gốc B-14)
- **Thấy gì:** Ô mặc ghi 'Áo' và 'Vòng cổ'; tên món bên dưới và popup là 'Giáp …', 'Bùa …'. Người chơi phải tự ghép.
- **Asset:** `GR-body-1`, `GR-neck-1`
- **Màn:** d14_01_hero_gear, d14_10_the_gear_hat
- **Ảnh chứng:** [B_a.jpg](screenshots/chung/B_a.jpg)
- **Nguồn:** `scripts/ui/kit_screen.gd:7`, `data/gear.json:306`
- **Đề xuất:** Dùng một bộ tên lấy từ gear.json slots.

<img src="screenshots/chung/B_a.jpg" width="420">
