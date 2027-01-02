# ASSET AUDIT

Baseline `51c6609` (nhánh `b4x/tien_trinh`). Mức: **P0** gây hiểu sai chức năng, cản trở chơi · **P1** sai công dụng/mô tả hoặc lỗi hình rõ · **P2** thẩm mỹ thấp, thiếu đồng nhất · **P3** cải thiện được, chưa gấp. Mỗi mục ghi loại lỗi (UI, dữ liệu, model, icon/texture, animation, VFX, thẩm mỹ), nguồn trong mã và kết quả kiểm chéo. Mã gốc A–E là mã của người soát từng mảng, F là người kiểm chéo.

**Phạm vi:** 630 mã asset trong `ASSET_MANIFEST.csv`; toàn bộ 288 model đều dựng được. Bảng xem ở `contact-sheets/`: icon cạnh model, góc gameplay và 3/4, các cấp xếp cạnh nhau.

**Đang tốt, đừng vẽ lại:** icon vũ khí khớp model (trừ dây ná/cung), trang bị bậc 3–8, 20/21 thú cưỡi khớp icon, Vua Sừng Đá, Tượng Tim, Tháp đồng, Lò rèn, tranh gặp cự thú và model Ma Mút.

**Không mặc định phải vẽ lại:** phần lớn mục dưới đây sửa bằng dữ liệu, ánh sáng hoặc kết xuất lại từ model có sẵn. Cái thật sự cần hình mới nằm ở `ASSET_REGEN_QUEUE.md`.

## Đã nêu rồi bỏ sau kiểm chéo
| Mã gốc | Từng nêu | Vì sao bỏ |
|---|---|---|
| B-05 | Nỏ Thần Điện gắn cả ngôi đền mái ngói: lạc thời tiền sử, che dáng nỏ | Mở cs/vu-khi-xbow: khối đền đúng tên món 'Nỏ Thần Điện', là ý tưởng đã duyệt; chê lạc thời là sở thích. |
| B-15 | Mai khiên đá và Mai gai trên cự thú đơn giản hơn nhiều so với icon | Mở S/con (mammoth, pangolin) và cs/do-cu-thu: gai và phiến lặp quanh vành đọc được trên cự thú; chưa thấy lỗi trong trận. |
| B-16 | Icon cũ không còn được gọi nên dọn | Icon không được gọi thì người chơi không thấy, không phải lỗi hình. Chỉ nên ghi chú dọn dẹp cho chủ dự án. |
| C-06 | Công Cổ trong game mất bộ đuôi xoè so với icon | Mở thucuoi/cuoi_peacock: ở góc máy trong trận đuôi công xoè quạt thấy rõ phía sau; chỉ khuất khi nhìn thẳng trước trong studio. |
| C-13 | Thú chân ngắn khi chạy trông như trượt: chân khuất dưới thân | Chỉ có khung tĩnh, mã đã thêm nhún; chưa đủ chứng cứ. |

## Tổng hợp
30 finding: P0 0, P1 1, P2 15, P3 14

| Mã | Mức | Loại | Vấn đề | Vẽ lại? |
|---|---|---|---|---|
| AS-01 | P1 | Lỗi model | Lửa chậu than là khối vàng cứng; Bếp lửa không ra bếp | Có (1) |
| AS-02 | P2 | Lỗi icon/texture | Icon công trình là icon chỉ số dùng chung, trùng nhau và không giống công trình ngoài làng | Không |
| AS-03 | P2 | Lỗi icon/texture | 7 hình icon bị dùng chung cho Thẻ nét và Thẻ số (và cả chỉ số, nhiệm vụ) | Có (7) |
| AS-04 | P2 | Lỗi icon/texture | Icon Ná và Cung không có dây | Không |
| AS-05 | P2 | Lỗi icon/texture | Ảnh 3 skin bán Ngọc bị cắt khung, thiếu viền, lệch hẳn 5 skin còn lại | Không |
| AS-06 | P2 | Lỗi icon/texture | Gói tân thủ vẽ tinh thể xanh (hình tiền cũ) trong khi tặng Ngọc Rùa | Có (1) |
| AS-07 | P2 | Lỗi icon/texture | Bốn icon mồi, thạch anh, hơi nước, nước là ảnh khối thô, khác hẳn bộ vẽ tay | Có (4) |
| AS-08 | P2 | Lỗi model | Heo Đá Già (sau khi vỡ giáp) và Trâu lửa vẫn là thú cưỡi còn yên | Có (2) |
| AS-09 | P2 | Lỗi animation | Ba trùm sau (Thạch Vương, Gùm, Hoả Gầm) dùng một động tác đánh cho mọi chiêu, cử động rất nhẹ | Có (3) |
| AS-10 | P2 | Lỗi animation | Hoả Gầm luôn quay lưng về camera trong trận, nhìn như cái đèn lồng | Không |
| AS-11 | P2 | Lỗi model | Bàn chế tạo, Lán gỗ và Kho cùng một mái rạ, từ trên khó phân biệt | Có (7) |
| AS-12 | P2 | Lỗi dữ liệu/mô tả | Chuồng thú nhốt quái địch (bọ pha lê, dơi) và lấn sang hình Đài pha lê | Không |
| AS-13 | P2 | Lỗi dữ liệu/mô tả | Cấp 5 của nhiều nhà đặt thêm bản sao Đài pha lê và các đạo cụ chung | Không |
| AS-14 | P2 | Lỗi model | Lều dân trùng model với Lều trưởng | Có (1) |
| AS-15 | P2 | Lỗi model | Hàng rào cấp 5 nhìn như thùng xanh cắm pha lê, đứt phong cách với cấp 1–4 | Có (1) |
| AS-16 | P2 | Lỗi model | Mũi tên Cung Phượng Tro trông như cây đuốc, "Mưa tên" đọc thành mưa đuốc | Có (1) |
| AS-17 | P3 | Lỗi icon/texture | Bậc 4 'Sừng Sét' trông như dung nham, gần giống hệt bậc 6 'Nham Thạch' | Không |
| AS-18 | P3 | Đề xuất thẩm mỹ | Nỏ Thần Lửa vẽ 5 mũi tên, Nỏ Gỗ vẽ 2 mũi, nhưng mỗi phát chỉ bắn 1 | Không |
| AS-19 | P3 | Đề xuất thẩm mỹ | Skin chỉ là đổi màu; skin mua 'Sát thủ đêm' gần trùng 'Vua bộ lạc' được tặng | Không |
| AS-20 | P3 | Lỗi model | Model trang bị bậc 1–2 phẳng, ít chi tiết; áo bậc 1 trông như lông vũ/lá thay vì lông thú | Có (6) |
| AS-21 | P3 | Lỗi dữ liệu/mô tả | 'Địa chấn' thực ra là giảm hồi chiêu; 'Phá đòn' ghi mỗi nơi một kiểu | Không |
| AS-22 | P3 | Lỗi dữ liệu/mô tả | Ná/Cung bậc 5 giật lan nhưng không nói; mô tả nỏ lặp 'hất văng' | Không |
| AS-23 | P3 | Đề xuất thẩm mỹ | Quái tinh anh và quái con chỉ là quái thường phóng to hoặc thu nhỏ | Không |
| AS-24 | P3 | Lỗi animation | 21 thú cưỡi chỉ có đứng và chạy: húc, mổ, quật đuôi, giậm đất đều không thấy con thú làm gì | Không |
| AS-25 | P3 | Lỗi VFX | Khả năng hồi máu, khiên đỡ đòn, chạy tăng tốc của thú không có dấu hiệu duy trì | Không |
| AS-26 | P3 | Lỗi dữ liệu/mô tả | Lái buôn: tranh là ông già râu bạc, ngoài làng săn lại là dân làng trẻ cầm cuốc | Không |
| AS-27 | P3 | Lỗi animation | Cự thú gọi và ăn gần như đứng yên, rõ nhất Tê Tê Pha Lê | Không |
| AS-28 | P3 | Đề xuất thẩm mỹ | Nhiều nhà giữ nguyên một dáng qua các cấp | Không |
| AS-29 | P3 | Lỗi VFX | Hàng rào bị phá thì biến mất, nhà hỏng chỉ nghiêng và xám | Không |
| AS-30 | P3 | Lỗi icon/texture | Icon "đang cháy" trên đầu quái là hình bếp lửa có đá kê | Không |

## Chi tiết

### AS-01 · P1 · Lửa chậu than là khối vàng cứng; Bếp lửa không ra bếp
- **Loại:** Lỗi model · **Chắc chắn:** cao · **Kiểm chéo:** F sửa nội dung; Mở d45_00_hud_lang, cong-trinh-2, zones.gd:205-227: lửa khối vàng như cục quặng, dùng ở bếp, lửa làng, cổng, đường ra. Phần lửa sửa bằng mã với lửa vẽ tay đã duyệt. (mã gốc D-02)
- **Thấy gì:** Bếp lửa là chậu than dùng chung, lửa là vài khối vàng cứng, trong làng nhìn như chậu quặng vàng; ban đêm chậu thành màu xanh đậm. Cả 5 cấp cùng model. Cùng chậu này còn được đặt làm đồ trang trí cạnh nhà khác. Cấp 2 thêm một nhà Kho thu nhỏ cạnh bếp, dễ tưởng là Kho.
- **Asset:** `BL-kitchen-1`, `BL-kitchen-2`, `BL-kitchen-3`, `BL-kitchen-4`, `BL-kitchen-5`
- **Màn:** d25_00_hud_lang, d45_30_hud_max, 34_9dem
- **Ảnh chứng:** [cong-trinh-2.jpg](contact-sheets/cong-trinh-2.jpg) [D_max.jpg](screenshots/chung/D_max.jpg) [D_fn.jpg](screenshots/chung/D_fn.jpg)
- **Nguồn:** `game/data/buildings.json (items.kitchen.models, add cấp 2 env_storage_hut)`, `game/data/buildings.json (items.home/forge/bronze.add env_brazier)`
- **Đề xuất:** Thay khối vàng của env_brazier bằng lửa vẽ tay đã duyệt cho mọi chỗ (mã). Riêng Bếp thêm nồi trên giá; bỏ Kho thu nhỏ ở cấp 2.

<img src="contact-sheets/cong-trinh-2.jpg" width="420">

### AS-02 · P2 · Icon công trình là icon chỉ số dùng chung, trùng nhau và không giống công trình ngoài làng
- **Loại:** Lỗi icon/texture · **Chắc chắn:** cao · **Kiểm chéo:** F sửa nội dung; Mở cong-trinh-1/2 và d09_02_village: icon chỉ số dùng cho nhà, Hàng rào=Lò gạch, Chòi=Tháp đồng. Đã có model nên kết xuất icon từ model là đủ. (mã gốc A-05)
- **Thấy gì:** Màn Làng, Giao việc, Sắp chỗ nhà dùng icon chung: Hàng rào và Lò gạch cùng hình khiên (cũng là Giáp); Chòi ném đá và Tháp đồng cùng hình hồng tâm (cũng là Chí mạng, nhiệm vụ hạ quái); Bếp lửa là trái tim (Máu), Đài pha lê là tia sét, Lò rèn là ngọn lửa (thẻ Nổ xác). Không nhận ra nhà ngoài làng.
- **Asset:** `BL-bench-1`, `BL-store-1`, `BL-tower-1`, `BL-fence-1`, `BL-home-1`, `BL-pen-1`, `BL-lumber-1`, `BL-quarry-1`, `BL-kitchen-1`, `BL-spire-1`, `BL-forge-1`, `BL-brick-1`, `BL-bronze-1`, `BL-heart-1`
- **Màn:** d09_02_village, d09_02_village_b, d14_13_sap_nha, d09_03_villager
- **Ảnh chứng:** [d09_02_village.jpg](screenshots/ui/d09/d09_02_village.jpg) [d09_02_village_b.jpg](screenshots/ui/d09/d09_02_village_b.jpg) [d14_13_sap_nha.jpg](screenshots/ui/d14/d14_13_sap_nha.jpg)
- **Nguồn:** `data/buildings.json (trường icon)`, `scripts/turtle/village_screen.gd:10`, `scripts/turtle/lay_screen.gd:42`
- **Đề xuất:** Kết xuất icon cho 14 công trình từ model trong làng rồi đổi trường icon trong buildings.json. Làm sau khi tách dáng mái (AS-11, AS-14) để icon không trùng.

<img src="screenshots/ui/d09/d09_02_village.jpg" width="420">

### AS-03 · P2 · 7 hình icon bị dùng chung cho Thẻ nét và Thẻ số (và cả chỉ số, nhiệm vụ)
- **Loại:** Lỗi icon/texture · **Chắc chắn:** cao · **Kiểm chéo:** F sửa (mức ban đầu P1); Mở cs/icon-ky-nang-the: 7 cặp thẻ nét và thẻ số dùng y một hình. Thẻ có tên đi kèm nên không tới P1. (mã gốc B-01)
- **Thấy gì:** Cùng một hình mang nhiều nghĩa khác hẳn nhau. Tia sét: 'Bắn nhanh' và 'Choáng lan'. Giày: 'Chân gió', 'Đà chạy', còn là đường 'An toàn', mục tiêu 'đi tới'. Khiên: 'Giáp xương', 'Đứng vững', chỉ số Giáp, Hàng rào. Lửa: 'Nổ rộng', 'Nổ xác', Núi Lửa. Tâm ngắm: 'Mắt tinh' (chí mạng), 'Né sát', nhiệm vụ 'Hạ # quái', mốc trên bản đồ. Chân thú: 'Tay nhặt', 'Vét đồ', 'Quái đã hạ', cứu thú. Đá vỡ: 'Tay khỏe', 'Phá đòn', chỉ số Sát thương, 'Hạ liền # quái'. Người chơi không phân biệt được nét đổi cách đánh với thẻ cộng số.
- **Asset:** `TN-da_chay`, `TN-dung_vung`, `TN-no_xac`, `TN-choang_lan`, `TN-ne_sat`, `TN-vet_do`, `TN-pha_don`, `TS-dmg`, `TS-rate`, `TS-speed`, `TS-crit`, `TS-armor`, `TS-area`, `TS-magnet`
- **Màn:** d14_01_hero_wp, d14_14_len_cap, d45_07_tasks
- **Ảnh chứng:** [icon-ky-nang-the.jpg](contact-sheets/icon-ky-nang-the.jpg) [B_a.jpg](screenshots/chung/B_a.jpg) [B_c.jpg](screenshots/chung/B_c.jpg)
- **Nguồn:** `data/traits.json:5`, `data/traits.json:6`, `data/traits.json:7`, `data/traits.json:8`, `data/traits.json:9`, `data/traits.json:10`, `data/traits.json:11`, `data/progression.json:5`, `data/progression.json:6`, `data/progression.json:8`, `data/progression.json:9`, `data/progression.json:10`, `data/progression.json:11`, `data/progression.json:13`, `data/shop.json:257`, `data/shop.json:294`, `scripts/ui/kit_screen.gd:32`, `scripts/ui/kit_screen.gd:185`, `scripts/ui/profile_screen.gd:56`, `scripts/ui/profile_screen.gd:57`, `scripts/turtle/route_screen.gd:18`, `scripts/turtle/route_screen.gd:46`, `scripts/turtle/night_screen.gd:12`, `scripts/turtle/turtle_hud.gd:426`, `scripts/turtle/journey_screen.gd:62`, `scripts/ui/map_screen.gd:19`
- **Đề xuất:** Giữ 7 icon cũ cho Thẻ số/chỉ số. Vẽ 7 icon riêng cho Thẻ nét (TN-giu_leu đã riêng, giữ), khung khác hẳn (ví dụ huy hiệu tròn viền xương) để nhận ra là 'nét đánh', rồi đổi trường icon trong traits.json.

<img src="contact-sheets/icon-ky-nang-the.jpg" width="420">

### AS-04 · P2 · Icon Ná và Cung không có dây
- **Loại:** Lỗi icon/texture · **Chắc chắn:** cao · **Kiểm chéo:** F sửa nội dung; Mở cs/vu-khi-sling, bow: 16 icon không có dây, trong khi icon nỏ có dây. Dây là nét đơn giản nối hai đầu, ghép bằng script hoặc kết xuất lại có dây từ held.gd. (mã gốc B-04)
- **Thấy gì:** Cả 8 icon ná không có dây chun/túi đá, 8 icon cung không có dây cung: nhìn như cành chạc và thanh cong. Trong trận thì mã tự gắn dây và đạn, nên icon lệch với vật cầm trên tay. Ô icon nhỏ (thẻ, ô chọn, nút hồi chiêu) càng khó nhận ra loại vũ khí.
- **Asset:** `WP-sling-1`, `WP-sling-2`, `WP-sling-3`, `WP-sling-4`, `WP-sling-5`, `WP-sling-6`, `WP-sling-7`, `WP-sling-8`, `WP-bow-1`, `WP-bow-2`, `WP-bow-3`, `WP-bow-4`, `WP-bow-5`, `WP-bow-6`, `WP-bow-7`, `WP-bow-8`
- **Màn:** d14_10_the_wp_sling, d45_08_evolve
- **Ảnh chứng:** [vu-khi-sling.jpg](contact-sheets/vu-khi-sling.jpg) [vu-khi-bow.jpg](contact-sheets/vu-khi-bow.jpg) [B_zoom_sling.jpg](screenshots/chung/B_zoom_sling.jpg) [B_a.jpg](screenshots/chung/B_a.jpg)
- **Nguồn:** `scripts/actors/held.gd:117`, `scripts/actors/held.gd:18`
- **Đề xuất:** Ghép thêm dây (và túi đá với ná) vào 16 icon có sẵn, không vẽ lại thân.

<img src="contact-sheets/vu-khi-sling.jpg" width="420">

### AS-05 · P2 · Ảnh 3 skin bán Ngọc bị cắt khung, thiếu viền, lệch hẳn 5 skin còn lại
- **Loại:** Lỗi icon/texture · **Chắc chắn:** cao · **Kiểm chéo:** F giữ nguyên; Mở cs/skin và d14_06_shop_decor: 3 ảnh skin mua bị cụt vai, dồn đáy, không viền. Kết xuất lại từ model cùng cách với 5 ảnh kia là đủ. (mã gốc B-06)
- **Thấy gì:** Sát thủ đêm, Hoa anh đào, Chiến tướng ngọc: nhân vật nhỏ hơn, dồn xuống đáy, cụt vai bên phải, không có viền đen. Năm skin kia canh giữa, có viền. Đúng ba món phải trả tiền lại trông kém nhất, thấy rõ ở Cửa hàng và popup mua.
- **Asset:** `SN-night`, `SN-sakura`, `SN-jade`
- **Màn:** d14_06_shop_decor, d14_10_the_skin_jade, d14_01_hero_skin
- **Ảnh chứng:** [B_skin.jpg](screenshots/chung/B_skin.jpg) [skin.jpg](contact-sheets/skin.jpg) [B_b.jpg](screenshots/chung/B_b.jpg)
- **Nguồn:** `scripts/ui/kit_screen.gd:183`, `data/skins.json:33`
- **Đề xuất:** Kết xuất lại skin_/ava_skin_ night, sakura, jade từ model, cùng máy ảnh và viền như 5 skin đầu.

<img src="screenshots/chung/B_skin.jpg" width="420">

### AS-06 · P2 · Gói tân thủ vẽ tinh thể xanh (hình tiền cũ) trong khi tặng Ngọc Rùa
- **Loại:** Lỗi icon/texture · **Chắc chắn:** cao · **Kiểm chéo:** F giữ nguyên; Mở cs/icon-cua-hang-su-kien và shop.json: gói tặng Ngọc Rùa nhưng vẽ tinh thể xanh. (mã gốc B-08)
- **Thấy gì:** Gói cho 80 Ngọc Rùa + 300 Vỏ Sò, nhưng icon vẽ vỏ sò và tinh thể xanh ngọc. Ngọc Rùa ở mọi nơi khác (thanh tiền, túi/hũ/rương ngọc) là viên lục giác xanh lá lõi hồng. Tinh thể xanh còn là hình của XP và Đá Tim. Gói đang tắt bán (sell=false) nên chưa ảnh hưởng người chơi; phải sửa trước khi mở bán.
- **Asset:** `PK-starter`, `IC-gem`
- **Màn:** d14_07_offer, d14_06_shop_pack
- **Ảnh chứng:** [icon-cua-hang-su-kien.jpg](contact-sheets/icon-cua-hang-su-kien.jpg) [icon-giao-dien.jpg](contact-sheets/icon-giao-dien.jpg)
- **Nguồn:** `data/shop.json:205`, `scripts/services/data_db.gd:37`, `scripts/services/data_db.gd:32`
- **Đề xuất:** Vẽ lại icon gói với đúng Ngọc Rùa.

<img src="contact-sheets/icon-cua-hang-su-kien.jpg" width="420">

### AS-07 · P2 · Bốn icon mồi, thạch anh, hơi nước, nước là ảnh khối thô, khác hẳn bộ vẽ tay
- **Loại:** Lỗi icon/texture · **Chắc chắn:** cao · **Kiểm chéo:** F giữ nguyên; Mở cs/icon-giao-dien: bait, quartz, steam, water là khối render thô, lệch cả bộ. (mã gốc B-10)
- **Thấy gì:** IC-bait, IC-quartz, IC-steam, IC-water là ảnh render khối phẳng không viền, không đế đá/xương; nhỏ lọt thỏm trong ô. Đặt cạnh các icon khác trông như đồ chưa làm xong. Chúng hiện trong chuyến Cổng Đá và trận trùm.
- **Asset:** `IC-bait`, `IC-quartz`, `IC-steam`, `IC-water`
- **Ảnh chứng:** [icon-giao-dien.jpg](contact-sheets/icon-giao-dien.jpg)
- **Nguồn:** `data/side.json:1396`, `data/side.json:2295`, `scripts/b4x/boss_home.gd:148`, `scripts/b4x/boss_home.gd:153`
- **Đề xuất:** Vẽ lại cùng phong cách bộ icon.

<img src="contact-sheets/icon-giao-dien.jpg" width="420">

### AS-08 · P2 · Heo Đá Già (sau khi vỡ giáp) và Trâu lửa vẫn là thú cưỡi còn yên
- **Loại:** Lỗi model · **Chắc chắn:** cao · **Kiểm chéo:** F sửa (mức ban đầu P1); Mở cs/quai-trum-1/3 và heo/14_05duoi: Heo Đá Già có giáp đá trên lưng lúc đầu, vỡ giáp mới lộ yên; to hơn và có mũi tên chỉ. Trâu lửa còn nguyên yên. (mã gốc C-01)
- **Thấy gì:** Hai con quái dùng model thú cưỡi. Heo Đá Già lúc đầu phủ giáp đá nên còn phân biệt được, vỡ giáp thì lộ yên và cờ giống con người chơi đang cưỡi. Trâu lửa còn nguyên yên.
- **Asset:** `EN-old_boar`, `EN-trau_lua`, `MT-boar`, `MT-lavabuffalo`
- **Màn:** heo/14_05duoi, d37 Khe Trâu Lửa
- **Ảnh chứng:** [C_heo3.jpg](screenshots/chung/C_heo3.jpg) [quai-trum-1.jpg](contact-sheets/quai-trum-1.jpg) [quai-trum-3.jpg](contact-sheets/quai-trum-3.jpg)
- **Nguồn:** `data/enemies.json:40`, `data/enemies.json:655`, `scripts/ai/enemy.gd:144`, `scripts/side/hunt_boar.gd:37`, `data/story_4.json:3736`, `scripts/actors/mounts.gd:8`
- **Đề xuất:** Làm biến thể không yên, không cờ và đổi màu đậm (chung khung xương, một việc cho cả hai).

<img src="screenshots/chung/C_heo3.jpg" width="420">

### AS-09 · P2 · Ba trùm sau (Thạch Vương, Gùm, Hoả Gầm) dùng một động tác đánh cho mọi chiêu, cử động rất nhẹ
- **Loại:** Lỗi animation · **Chắc chắn:** cao · **Kiểm chéo:** F giữ nguyên; enemies.json clips: sweep/stomp/spikes đều trỏ 'Attack', recover trỏ 'Stagger'; boss_thach/gum/hoa_gam.glb chỉ có 6 clip, Vua Sừng Đá có đủ. (mã gốc C-03)
- **Thấy gì:** Quét, giậm đất, gai trồi đều phát cùng clip "Attack"; trúng đòn và hồi sức cùng dùng "Stagger". 6 khung Charge, Walk của Gùm và Hoả Gầm gần như giống hệt nhau; Attack chỉ nhấc đầu nhẹ. Người chơi không đoán được chiêu qua thân trùm, chỉ dựa vào vùng báo dưới đất. Vua Sừng Đá có quét, giậm, húc khác hẳn nhau nên ba trùm sau thua trùm đầu.
- **Asset:** `EN-thach_night`, `EN-gum_night`, `EN-hoa_gam_night`, `EN-hoa_gam_last`
- **Màn:** trum_15, trum_27, trum_40, trum_45
- **Ảnh chứng:** [hoat-anh-quai-1.jpg](contact-sheets/hoat-anh-quai-1.jpg) [hoat-anh-quai-2.jpg](contact-sheets/hoat-anh-quai-2.jpg) [C_boss_atk.jpg](screenshots/chung/C_boss_atk.jpg)
- **Nguồn:** `data/enemies.json:283`, `data/enemies.json:449`, `data/enemies.json:517`, `scripts/ai/boss.gd:55`, `scripts/ai/boss.gd:63`
- **Đề xuất:** Thêm clip riêng cho sweep (quay cả thân hoặc vung đầu, đuôi), stomp (chồm hai chân trước rồi đập), charge (cúi sừng, chạy thấy chân), gọi gai; biên độ bằng Vua Sừng Đá. Không cần vẽ lại model.

<img src="contact-sheets/hoat-anh-quai-1.jpg" width="420">

### AS-10 · P2 · Hoả Gầm luôn quay lưng về camera trong trận, nhìn như cái đèn lồng
- **Loại:** Lỗi animation · **Chắc chắn:** cao · **Kiểm chéo:** C và F đề nghị dựng lại model vì không thấy đầu đuôi; chủ phiên mở lại render studio, model có đủ đầu, ngà, đuôi, lỗi nằm ở hướng quay trong trận nên bỏ phiếu dựng lại (mã gốc C-11)
- **Thấy gì:** Trong mọi khung đêm 40 và 45, Hoả Gầm đi về phía Lều nên quay lưng lại người chơi: chỉ thấy vòm sọc cam, không thấy mặt và ngà. Model tự nó đẹp, có đủ đầu, ngà và đuôi (xem ảnh studio).
- **Asset:** `EN-hoa_gam_night`, `EN-hoa_gam_last`
- **Màn:** trum_40, trum_45
- **Ảnh chứng:** [C_trum.jpg](screenshots/chung/C_trum.jpg) [model_boss_boss_hoa_gam_g.jpg](screenshots/chung/model_boss_boss_hoa_gam_g.jpg) [07_nga.jpg](screenshots/tran/trum-45/07_nga.jpg)
- **Nguồn:** `data/enemies.json:517`
- **Đề xuất:** Không dựng lại model. Cho nó xoay mặt về Róc khi gồng chiêu, khi choáng và lúc mới vào sân. Nếu vẫn khó đọc mới nâng đầu cao hơn mép mai.

<img src="screenshots/chung/C_trum.jpg" width="420">

### AS-11 · P2 · Bàn chế tạo, Lán gỗ và Kho cùng một mái rạ, từ trên khó phân biệt
- **Loại:** Lỗi model · **Chắc chắn:** cao · **Kiểm chéo:** F sửa (mức ban đầu P1); Mở cs/cong-trinh-1 và con/mammoth_1: Bàn, Kho, Lán gỗ cùng mái rạ. Có nhãn tên nên không tới P1; Chòi có chân cao, đủ khác. (mã gốc D-01)
- **Thấy gì:** Bàn chế tạo cấp 2–5, Kho, Lán gỗ và Chòi cấp 2–5 đều chỉ thấy mái rạ cùng màu. Mái che mất bàn và đe của Bàn chế tạo; Lán gỗ không thấy gỗ, cưa hay rìu; Kho không thấy hàng hoá (trong khi icon là thùng). Trong làng các mái chồng thành một khối, chỉ phân biệt được nhờ chữ tên.
- **Asset:** `BL-bench-2`, `BL-bench-3`, `BL-bench-4`, `BL-bench-5`, `BL-store-1`, `BL-store-2`, `BL-store-3`, `BL-store-4`, `BL-store-5`, `BL-lumber-1`, `BL-lumber-2`, `BL-lumber-3`, `BL-lumber-4`, `BL-lumber-5`, `BL-tower-2`, `BL-tower-3`, `BL-tower-4`, `BL-tower-5`
- **Màn:** d09_00_hud_lang, d14_00_hud_lang, d45_30_hud_max
- **Ảnh chứng:** [cong-trinh-1.jpg](contact-sheets/cong-trinh-1.jpg) [D_lang1.jpg](screenshots/chung/D_lang1.jpg) [D_max.jpg](screenshots/chung/D_max.jpg)
- **Nguồn:** `game/data/buildings.json (items.bench/store/lumber/tower.models)`
- **Đề xuất:** Bàn chế tạo: bỏ hoặc thu mái, để lộ đe và giá vũ khí. Lán gỗ: đống gỗ tròn to, gốc cắm rìu, mái nhỏ. Giữ Kho và Chòi.

<img src="contact-sheets/cong-trinh-1.jpg" width="420">

### AS-12 · P2 · Chuồng thú nhốt quái địch (bọ pha lê, dơi) và lấn sang hình Đài pha lê
- **Loại:** Lỗi dữ liệu/mô tả · **Chắc chắn:** cao · **Kiểm chéo:** F sửa (mức ban đầu P1); buildings.json pen.add có enemy_crystal_beetle, enemy_cave_bat. Quái đêm vào từ cổng nên ít nhầm; đổi gán là xong. (mã gốc D-03)
- **Thấy gì:** Cấp 4 thêm bọ pha lê, cấp 5 thêm dơi hang, đều là model quái địch. Ban đêm khi quái tấn công làng, người chơi dễ tưởng quái đã lọt vào. Thú bên trong dồn đống, không nhận ra con nào.
- **Asset:** `BL-pen-4`, `BL-pen-5`
- **Màn:** d45_30_hud_max, 34_9dem
- **Ảnh chứng:** [D_fn.jpg](screenshots/chung/D_fn.jpg) [cong-trinh-1.jpg](contact-sheets/cong-trinh-1.jpg)
- **Nguồn:** `game/data/buildings.json (items.pen.add: enemy_crystal_beetle, enemy_cave_bat)`
- **Đề xuất:** Đổi sang thú nuôi/thú cưỡi (pet_*, mount_*) và giảm số con cho còn thấy từng con.

<img src="screenshots/chung/D_fn.jpg" width="420">

### AS-13 · P2 · Cấp 5 của nhiều nhà đặt thêm bản sao Đài pha lê và các đạo cụ chung
- **Loại:** Lỗi dữ liệu/mô tả · **Chắc chắn:** cao · **Kiểm chéo:** F sửa (mức ban đầu P1); buildings.json: home/pen/lumber/quarry cấp 5 thêm env_ley_pillar (model Đài pha lê); lò rèn/gạch/đồng dùng monolith. Sửa dữ liệu, không vẽ. (mã gốc D-04)
- **Thấy gì:** Lều dân, Chuồng, Lán gỗ, Mỏ đá cấp 5 đều thêm env_ley_pillar, chính là model của Đài pha lê. Làng cấp cao có nhiều 'đài giả'. Nâng cấp chủ yếu là rải thêm thạch anh tím, cây pha lê, bia đá, chậu than giống nhau nên các nhà càng giống nhau, dáng nhà không đổi.
- **Asset:** `BL-home-5`, `BL-pen-5`, `BL-lumber-4`, `BL-lumber-5`, `BL-quarry-4`, `BL-quarry-5`, `BL-forge-5`, `BL-brick-5`, `BL-bronze-4`, `BL-bronze-5`
- **Màn:** d45_30_hud_max, d48_00_hud_lang
- **Ảnh chứng:** [cong-trinh-1.jpg](contact-sheets/cong-trinh-1.jpg) [cong-trinh-2.jpg](contact-sheets/cong-trinh-2.jpg) [D_max.jpg](screenshots/chung/D_max.jpg)
- **Nguồn:** `game/data/buildings.json (items.*.add)`, `game/scripts/turtle/zones.gd:17-23`
- **Đề xuất:** Bỏ env_ley_pillar khỏi các nhà khác; đạo cụ thêm theo đúng nghề bằng model env có sẵn.

<img src="contact-sheets/cong-trinh-1.jpg" width="420">

### AS-14 · P2 · Lều dân trùng model với Lều trưởng
- **Loại:** Lỗi model · **Chắc chắn:** cao · **Kiểm chéo:** F sửa (mức ban đầu P1); buildings.json home dùng env_chief_tent cả 5 cấp; có nhãn tên nên không chặn chơi. (mã gốc D-06)
- **Thấy gì:** Lều dân là Lều trưởng thu nhỏ (cùng env_chief_tent, kể cả lều phụ cấp 3–4). Trong làng hai thứ giống hệt, chỉ khác cỡ và chữ tên, không đoán được đâu là chỗ nói chuyện với trưởng làng, đâu là nhà cho dân.
- **Asset:** `BL-home-1`, `BL-home-2`, `BL-home-3`, `BL-home-4`, `BL-home-5`
- **Màn:** d14_00_hud_lang, d40_00_hud_lang
- **Ảnh chứng:** [D_lang2.jpg](screenshots/chung/D_lang2.jpg) [cong-trinh-1.jpg](contact-sheets/cong-trinh-1.jpg)
- **Nguồn:** `game/data/buildings.json (items.home.models)`, `game/scripts/turtle/zones.gd:221`
- **Đề xuất:** Làm lều dân riêng: lều da thú thấp, cửa mở, đồ sinh hoạt, không sừng không cờ.

<img src="screenshots/chung/D_lang2.jpg" width="420">

### AS-15 · P2 · Hàng rào cấp 5 nhìn như thùng xanh cắm pha lê, đứt phong cách với cấp 1–4
- **Loại:** Lỗi model · **Chắc chắn:** cao · **Kiểm chéo:** F sửa (mức ban đầu P1); Mở cong-trinh-1 và h2 (d40/d45 đêm): rào cấp 5 thành khối hộp xanh, đứt kiểu với cọc gỗ 1–4. (mã gốc D-07)
- **Thấy gì:** Cấp 1–4 là cọc gỗ, cấp 5 thành khối gạch hộp. Trong trận (nhất là đêm) nó ngả xanh đậm, pha lê tím đều tăm tắp, nhìn như bồn hoa hoặc thùng, không giống tường chắn có gai đâm lại như mô tả.
- **Asset:** `BL-fence-5`
- **Màn:** 25_9dem, 34_9dem, d40_00_hud_dem
- **Ảnh chứng:** [D_fn.jpg](screenshots/chung/D_fn.jpg) [D_san_dem.jpg](screenshots/chung/D_san_dem.jpg) [cong-trinh-1.jpg](contact-sheets/cong-trinh-1.jpg)
- **Nguồn:** `game/data/buildings.json (items.fence: 'gai đâm lại')`
- **Đề xuất:** Giữ khung cọc gỗ, thêm chân đá và gai xương/đá chĩa ra ngoài phía quái; pha lê chỉ điểm vài chỗ.

<img src="screenshots/chung/D_fn.jpg" width="420">

### AS-16 · P2 · Mũi tên Cung Phượng Tro trông như cây đuốc, "Mưa tên" đọc thành mưa đuốc
- **Loại:** Lỗi model · **Chắc chắn:** cao · **Kiểm chéo:** F giữ nguyên; Mở pr, z_rain2: đạn Cung Phượng Tro có lửa hai đầu, đọc thành đuốc. (mã gốc E-08)
- **Thấy gì:** Đạn bậc 5 có thân to ngắn, đầu là cụm lửa lớn, đuôi cũng là cụm lửa: không có mũi nhọn, không có lông đuôi. Khi kỹ năng Mưa tên phóng to và bắn hàng loạt, người chơi thấy đuốc/ly lửa bay chứ không phải tên.
- **Asset:** `PR-bow-5`
- **Ảnh chứng:** [E_pr.jpg](screenshots/chung/E_pr.jpg) [E_z_rain2.jpg](screenshots/chung/E_z_rain2.jpg) [kn_97_bow_5_3.jpg](screenshots/chung/kn_97_bow_5_3.jpg)
- **Nguồn:** `data/weapons.json (fam.bow.tiers[4].shot)`, `scripts/combat/skill_fx.gd:52`
- **Đề xuất:** Vẽ lại đạn: thân mảnh dài, mũi nhọn rõ, lông đuôi; lửa chỉ ôm đầu mũi.

<img src="screenshots/chung/E_pr.jpg" width="420">

### AS-17 · P3 · Bậc 4 'Sừng Sét' trông như dung nham, gần giống hệt bậc 6 'Nham Thạch'
- **Loại:** Lỗi icon/texture · **Chắc chắn:** vừa · **Kiểm chéo:** F sửa (mức ban đầu P2); Mở cs/vu-khi-sling, bow, dan-theo-bac: bậc 4 có vệt sét vàng và khung bậc khác bậc 6; 'gần giống hệt' là nói quá. Đổi màu vệt bằng chỉnh texture là đủ. (mã gốc B-02)
- **Thấy gì:** Ná, Cung, Boomerang bậc 4 và bậc 6 cùng thân nâu tím, vết nứt cam, đai vàng. Người chơi thấy 'lửa' chứ không thấy 'sét', trong khi dữ liệu là giật lan sét, vệt tím #c9a6ff, màu bộ tím. Đạn bậc 4 (tên, tên nỏ, phi tiêu) cũng đầu nâu vết cam như bậc 5–6. Không đổi ý tưởng món, chỉ đổi màu vết nứt và điểm nhận dạng.
- **Asset:** `WP-sling-4`, `WP-bow-4`, `WP-rang-4`, `WP-spear-4`, `PR-bow-4`, `PR-xbow-4`, `PR-blow-4`, `PR-sling-4`
- **Ảnh chứng:** [B_t46.jpg](screenshots/chung/B_t46.jpg) [dan-theo-bac.jpg](contact-sheets/dan-theo-bac.jpg) [vu-khi-sling.jpg](contact-sheets/vu-khi-sling.jpg)
- **Nguồn:** `data/weapons.json:456`, `data/weapons.json:460`, `data/weapons.json:1112`
- **Đề xuất:** Chỉnh màu vệt nứt bậc 4 sang vàng nhạt–tím bằng sửa màu texture/icon có sẵn, không đổi dáng.

<img src="screenshots/chung/B_t46.jpg" width="420">

### AS-18 · P3 · Nỏ Thần Lửa vẽ 5 mũi tên, Nỏ Gỗ vẽ 2 mũi, nhưng mỗi phát chỉ bắn 1
- **Loại:** Đề xuất thẩm mỹ · **Chắc chắn:** vừa · **Kiểm chéo:** F sửa (mức ban đầu P2); Mở cs/vu-khi-xbow: đúng là bậc 5 có 5 mũi. Nhưng đó là ý tưởng món đã duyệt ('nỏ thần'), không nên vẽ lại khi chủ dự án chưa yêu cầu. Nỏ Gỗ 2 mũi không đáng kể. (mã gốc B-03)
- **Thấy gì:** Icon và model WP-xbow-5 có chùm 5 mũi tên lửa xoè quạt, người chơi sẽ tưởng bắn chùm 5. WP-xbow-1 có 2 mũi. Dữ liệu fam xbow bắn một viên (pr_bolt), nội tại chỉ là hất văng, bậc 5 chỉ thêm đốt. Trên tay ở cỡ nhỏ, bậc 5 còn thành một dãy đốm tròn không ra nỏ.
- **Asset:** `WP-xbow-5`, `WP-xbow-1`
- **Màn:** d14_10_the_wp_xbow
- **Ảnh chứng:** [vu-khi-xbow.jpg](contact-sheets/vu-khi-xbow.jpg) [B_zoom_sling.jpg](screenshots/chung/B_zoom_sling.jpg) [dan-theo-bac.jpg](contact-sheets/dan-theo-bac.jpg)
- **Nguồn:** `data/weapons.json:770`, `data/weapons.json:813`
- **Đề xuất:** Hỏi chủ dự án. Nếu muốn khớp cách bắn thì chỉ giảm mũi tên ở Nỏ Thần Lửa.

<img src="contact-sheets/vu-khi-xbow.jpg" width="420">

### AS-19 · P3 · Skin chỉ là đổi màu; skin mua 'Sát thủ đêm' gần trùng 'Vua bộ lạc' được tặng
- **Loại:** Đề xuất thẩm mỹ · **Chắc chắn:** vừa · **Kiểm chéo:** F sửa (mức ban đầu P2); Mở cs/skin: Vua bộ lạc và Sát thủ đêm cùng tím, khác đai; đổi màu bằng texture/mã là đủ. (mã gốc B-07)
- **Thấy gì:** Vua bộ lạc (miễn phí ngày 12) và Sát thủ đêm (60 Ngọc) đều khăn tím tóc đen, chỉ khác đai vàng/xám; ở cỡ trong trận khó thấy khác. 'Vua bộ lạc' không có dấu hiệu vua. 'Chiến tướng ngọc' (120 Ngọc) cũng gần tông xanh của Róc gốc. Người mua không thấy đáng tiền.
- **Asset:** `SN-night`, `SN-gold`, `SN-jade`, `SN-base`
- **Màn:** d14_06_shop_decor
- **Ảnh chứng:** [skin.jpg](contact-sheets/skin.jpg) [B_skin.jpg](screenshots/chung/B_skin.jpg)
- **Nguồn:** `data/skins.json:27`, `data/skins.json:33`, `data/skins.json:45`
- **Đề xuất:** Đổi bảng màu Sát thủ đêm sang đen chàm và Vua bộ lạc sang vàng đỏ; không thêm model.

<img src="contact-sheets/skin.jpg" width="420">

### AS-20 · P3 · Model trang bị bậc 1–2 phẳng, ít chi tiết; áo bậc 1 trông như lông vũ/lá thay vì lông thú
- **Loại:** Lỗi model · **Chắc chắn:** cao · **Kiểm chéo:** F sửa (mức ban đầu P2); Mở cs/trang-bi-hat/body/boots/mac-tron-bo: bậc 1–2 phẳng hơn bậc 3–8 thật, nhưng ở cỡ trong trận khó thấy. (mã gốc B-11)
- **Thấy gì:** Mũ 1–2, Giáp 1–2 (và phần nào Giày 1–2) là khối tô màu phẳng, trong khi bậc 3–8 có hoạ tiết vẽ; icon cùng món lại đầy chi tiết. GR-body-1 icon là áo lông xù, model thành các phiến nhọn xếp lớp. GR-body-2 tên 'Xương Sườn' nhưng model/icon giống dải da gấp, không thấy sườn. Đây là đồ người mới thấy đầu tiên.
- **Asset:** `GR-hat-1`, `GR-hat-2`, `GR-body-1`, `GR-body-2`, `GR-boots-1`, `GR-boots-2`
- **Màn:** d14_01_hero_gear
- **Ảnh chứng:** [trang-bi-body.jpg](contact-sheets/trang-bi-body.jpg) [trang-bi-hat.jpg](contact-sheets/trang-bi-hat.jpg) [trang-bi-boots.jpg](contact-sheets/trang-bi-boots.jpg) [trang-bi-mac-tron-bo.jpg](contact-sheets/trang-bi-mac-tron-bo.jpg)
- **Nguồn:** `data/gear.json:306`
- **Đề xuất:** Vẽ texture cùng độ chi tiết với bậc 3–8; không đổi ý tưởng và dáng lắp.

<img src="contact-sheets/trang-bi-body.jpg" width="420">

### AS-21 · P3 · 'Địa chấn' thực ra là giảm hồi chiêu; 'Phá đòn' ghi mỗi nơi một kiểu
- **Loại:** Lỗi dữ liệu/mô tả · **Chắc chắn:** cao · **Kiểm chéo:** F giữ nguyên; progression.json:12 tên 'Địa chấn' chỉ giảm hồi chiêu; projectile.gd:341 Phá đòn chạy cho mọi đòn nổ. Đổi chữ là đủ, giữ icon. (mã gốc B-12)
- **Thấy gì:** Thẻ số 'Địa chấn' (tên và icon đá xoáy gợi đòn đập đất) chỉ giảm 10% hồi chiêu, tên sót từ kỹ năng cũ 'Dậm đất'. Nét 'Phá đòn' mô tả 'đòn nổ', dòng ngắn ghi 'Lao chặn đòn' kèm ảnh động ném lao, còn mã chạy cho mọi vũ khí có bán kính nổ (nỏ, boomerang, ống…).
- **Asset:** `TS-skill`, `TN-pha_don`
- **Màn:** d14_14_len_cap
- **Ảnh chứng:** [B_b.jpg](screenshots/chung/B_b.jpg) [icon-ky-nang-the.jpg](contact-sheets/icon-ky-nang-the.jpg)
- **Nguồn:** `data/progression.json:12`, `data/progression.json:2`, `data/traits.json:11`, `scripts/b4x/trait_screen.gd:24`, `scripts/combat/projectile.gd:341`
- **Đề xuất:** Đổi tên 'Địa chấn' thành 'Hồi sức'; dòng ngắn Phá đòn thành 'Đòn nổ chặn đòn quái'.

<img src="screenshots/chung/B_b.jpg" width="420">

### AS-22 · P3 · Ná/Cung bậc 5 giật lan nhưng không nói; mô tả nỏ lặp 'hất văng'
- **Loại:** Lỗi dữ liệu/mô tả · **Chắc chắn:** cao · **Kiểm chéo:** F giữ nguyên; Dump weapons.json: Ná/Cung bậc 5 có chain=2 mà mô tả chỉ 'Đốt cháy'; mô tả nỏ lặp 'hất văng'. (mã gốc B-13)
- **Thấy gì:** Ná Than Hồng và Cung Phượng Tro có chain=2 mà mô tả chỉ ghi 'Đốt cháy' (bậc 4 ghi 'Giật lan 3 con'). Nỏ: 'hất văng cả đám. Hất văng nhẹ' và nội tại 'Hất văng xa hơn' nói cùng một ý hai ba lần.
- **Asset:** `WP-sling-5`, `WP-bow-5`, `WP-xbow-2`
- **Màn:** d14_10_the_wp_xbow
- **Ảnh chứng:** [B_a.jpg](screenshots/chung/B_a.jpg)
- **Nguồn:** `data/weapons.json:466`, `data/weapons.json:696`, `data/weapons.json:779`
- **Đề xuất:** Thêm 'lan lửa sang 2 con'; Nỏ Xương ghi 'Hất văng mạnh hơn', bỏ câu lặp.

<img src="screenshots/chung/B_a.jpg" width="420">

### AS-23 · P3 · Quái tinh anh và quái con chỉ là quái thường phóng to hoặc thu nhỏ
- **Loại:** Đề xuất thẩm mỹ · **Chắc chắn:** cao · **Kiểm chéo:** F sửa (mức ban đầu P2); Mở cs/quai-trum: tinh anh là bản phóng to, nhưng đã có thanh máu cam. Đổi màu bằng mã là đủ ở mức này. Gộp luôn trùm cuối (C-10).; gộp C-10 (mã gốc C-02)
- **Thấy gì:** Lợn đầu đàn (ngày 2, lợn rừng ×1.85), Bọ chúa (canh Mèo ngày 9–11, bọ pha lê ×2.2), Thằn lằn than đầu đàn (canh Vèo ngày 19–21, ×2.4), Bọ bazan khổng lồ (canh Gầm ngày 33–35, ×2.3) không thêm bộ phận hay màu nào. Khác biệt duy nhất trên màn là cỡ và thanh máu màu cam dài hơn. Thằn lằn con (×1.05 so với ×1.3), Bọ con, Thằn lằn than con cũng là bản thu nhỏ. Tê giác giáp đá là tinh anh duy nhất có model riêng.
- **Asset:** `EN-boar_alpha`, `EN-beetle_queen`, `EN-raptor_chief`, `EN-basalt_king`, `EN-baby_lizard`, `EN-baby_beetle`, `EN-ember_pup`, `EN-hoa_gam_last`, `EN-hoa_gam_night`
- **Màn:** trum_40, trum_45
- **Ảnh chứng:** [quai-trum-2.jpg](contact-sheets/quai-trum-2.jpg) [quai-trum-3.jpg](contact-sheets/quai-trum-3.jpg) [C_trum.jpg](screenshots/chung/C_trum.jpg)
- **Nguồn:** `data/enemies.json:184`, `data/enemies.json:261`, `data/enemies.json:405`, `data/enemies.json:427`, `scripts/turtle/tribe.gd:69`, `scripts/turtle/journey_screen.gd:7`, `scripts/world/enemy_bar.gd:20`
- **Đề xuất:** Tô màu riêng (tint/viền sáng) cho 4 tinh anh và Hoả Gầm Tàn Lửa bằng mã.

<img src="contact-sheets/quai-trum-2.jpg" width="420">

### AS-24 · P3 · 21 thú cưỡi chỉ có đứng và chạy: húc, mổ, quật đuôi, giậm đất đều không thấy con thú làm gì
- **Loại:** Lỗi animation · **Chắc chắn:** vừa · **Kiểm chéo:** F sửa (mức ban đầu P2); mounts chỉ có idle/run, nhưng đòn thú có hiệu ứng riêng. Cho thân chúi, xoay, nhún bằng mã là đủ. (mã gốc C-04)
- **Thấy gì:** Mọi model thú chỉ có idle và run. Khi húc, mổ (Chim Mỏ Sọ), quật đuôi (Giáp Long Lửa), giậm (Ma Mút Con), nhảy vồ (Báo Đốm) thân thú vẫn chạy như thường, chỉ có tia nổ ở quái. Nét riêng của con thú đắt tiền vì vậy gần như không cảm nhận được.
- **Asset:** `MT-skullbird`, `MT-ankylo`, `MT-mammoth`, `MT-jaguar`, `MT-rhino`, `MT-tricera`, `MT-lavabuffalo`, `MT-boar`
- **Ảnh chứng:** [hoat-anh-thu-cuoi-1.jpg](contact-sheets/hoat-anh-thu-cuoi-1.jpg) [thu-cuoi-3.jpg](contact-sheets/thu-cuoi-3.jpg)
- **Nguồn:** `scripts/actors/mounts.gd:8`, `scripts/actors/player.gd:170`, `scripts/turtle/mount_perk.gd:85`
- **Đề xuất:** Trong mã cho thân thú chúi tới khi húc, xoay khi quật đuôi, nảy khi giậm.

<img src="contact-sheets/hoat-anh-thu-cuoi-1.jpg" width="420">

### AS-25 · P3 · Khả năng hồi máu, khiên đỡ đòn, chạy tăng tốc của thú không có dấu hiệu duy trì
- **Loại:** Lỗi VFX · **Chắc chắn:** thấp · **Kiểm chéo:** F giữ nguyên; Chỉ đọc mã, chưa có ảnh trong trận; thêm bằng mã. (mã gốc C-05)
- **Thấy gì:** Hồi máu (Kỳ Nhông, Hươu Thần Con) chỉ cộng số vào thanh máu, không có hạt hay số. Khiên Nghê Ngọc loé một vòng lúc bật rồi không còn gì cho biết đang có khiên. Ngựa Vằn Sét càng chạy càng mạnh nhưng hình không đổi. Đây là kết luận từ đọc mã, chưa có ảnh trong trận của từng con.
- **Asset:** `MT-axolotl`, `MT-deer`, `MT-nghe`, `MT-zebra`
- **Ảnh chứng:** [thu-cuoi-3.jpg](contact-sheets/thu-cuoi-3.jpg)
- **Nguồn:** `scripts/turtle/mount_perk.gd:41`, `scripts/turtle/mount_perk.gd:43`, `scripts/turtle/mount_perk.gd:66`, `scripts/combat/health.gd:48`
- **Đề xuất:** Thêm bằng mã: vài hạt xanh bay lên mỗi nhịp hồi; quầng khiên ngọc mỏng quanh người khi còn khiên; vệt sét ở chân tăng dần theo đà chạy. Giữ phong cách VFX 3D mịn.

<img src="contact-sheets/thu-cuoi-3.jpg" width="420">

### AS-26 · P3 · Lái buôn: tranh là ông già râu bạc, ngoài làng săn lại là dân làng trẻ cầm cuốc
- **Loại:** Lỗi dữ liệu/mô tả · **Chắc chắn:** vừa · **Kiểm chéo:** F sửa (mức ban đầu P2); turtle_world.gd:351 dùng npc_villager_b, khác tranh ông già (cs/nhan-vat). Sự kiện hiếm, chưa có ảnh trong trận; thử dùng lại model già có sẵn trước. (mã gốc C-07)
- **Thấy gì:** Màn "Lái buôn" dùng tranh ông già râu bạc đeo bao hàng và lời xưng "cháu". Người đứng ở quầy ngoài đời là npc_villager_b: thanh niên tóc đen cầm cuốc, giống hệt thợ đá trong làng. Người chơi khó nhận ra đó là lái buôn. Kết luận từ mã và model; chưa có ảnh chụp quầy trong trận.
- **Asset:** `NP-npc_villager_b`, `UI-art-trader`
- **Màn:** trader_screen
- **Ảnh chứng:** [tranh-chan-dung.jpg](contact-sheets/tranh-chan-dung.jpg) [nhan-vat.jpg](contact-sheets/nhan-vat.jpg)
- **Nguồn:** `scripts/turtle/turtle_world.gd:351`, `scripts/turtle/trader_screen.gd:24`
- **Đề xuất:** Thay bằng npc_chief_guide đổi màu áo, đặt cạnh quầy hàng; chỉ dựng model mới nếu vẫn lẫn với trưởng làng.

<img src="contact-sheets/tranh-chan-dung.jpg" width="420">

### AS-27 · P3 · Cự thú gọi và ăn gần như đứng yên, rõ nhất Tê Tê Pha Lê
- **Loại:** Lỗi animation · **Chắc chắn:** vừa · **Kiểm chéo:** F giữ nguyên; Dựa trên đo khung của Agent C (cs/hoat-anh-cu-thu); là đề xuất, chưa cần dựng lại gấp. (mã gốc C-12)
- **Thấy gì:** 6 khung "call" và "eat" của Tê Tê gần như trùng nhau (đo phần đổi 1–2%); Ba Sừng gọi, Ma Mút ăn cũng rất nhẹ (khoảng 5%). Đây là lúc kể chuyện (ăn Đá Tim buổi sáng, gọi lúc chuông, tung tường băng) nên người chơi chỉ thấy rung màn hình và vòng tròn.
- **Asset:** `BE-pangolin`, `BE-triceratops`, `BE-mammoth`
- **Ảnh chứng:** [hoat-anh-cu-thu-npc-2.jpg](contact-sheets/hoat-anh-cu-thu-npc-2.jpg) [hoat-anh-cu-thu-npc-1.jpg](contact-sheets/hoat-anh-cu-thu-npc-1.jpg)
- **Nguồn:** `scripts/turtle/turtle.gd:103`, `scripts/turtle/beast_power.gd:49`, `scripts/turtle/turtle_main.gd:174`
- **Đề xuất:** Tăng biên độ: ngẩng cao đầu khi gọi, cúi đầu sát đất khi ăn, Tê Tê dựng vảy.

<img src="contact-sheets/hoat-anh-cu-thu-npc-2.jpg" width="420">

### AS-28 · P3 · Nhiều nhà giữ nguyên một dáng qua các cấp
- **Loại:** Đề xuất thẩm mỹ · **Chắc chắn:** cao · **Kiểm chéo:** F sửa (mức ban đầu P2); buildings.json xác nhận một model cho nhiều cấp, nhưng đã có phóng to và đạo cụ theo cấp. Đề xuất dài hạn, chưa cần dựng lại. (mã gốc D-05)
- **Thấy gì:** Lều dân, Chuồng, Bếp, Đài, Lò rèn, Lò gạch, Tháp đồng, Tượng Tim dùng một model cho cả 5 cấp; Lán gỗ và Mỏ đá cấp 3, 4, 5 cùng model. Ở cỡ trong làng, khác biệt giữa cấp 1 và 3 (phóng nhẹ, thêm vật nhỏ) rất khó thấy.
- **Asset:** `BL-lumber-3`, `BL-lumber-4`, `BL-lumber-5`, `BL-quarry-3`, `BL-quarry-4`, `BL-quarry-5`, `BL-home-1`, `BL-home-2`, `BL-home-3`, `BL-home-4`, `BL-home-5`, `BL-spire-1`, `BL-spire-2`, `BL-spire-3`, `BL-spire-4`, `BL-spire-5`, `BL-forge-1`, `BL-forge-2`, `BL-forge-3`, `BL-forge-4`, `BL-forge-5`, `BL-brick-1`, `BL-brick-2`, `BL-brick-3`, `BL-brick-4`, `BL-brick-5`, `BL-bronze-1`, `BL-bronze-2`, `BL-bronze-3`, `BL-bronze-4`, `BL-bronze-5`, `BL-heart-1`, `BL-heart-2`, `BL-heart-3`, `BL-heart-4`, `BL-heart-5`
- **Màn:** d40_02_village
- **Ảnh chứng:** [cong-trinh-1.jpg](contact-sheets/cong-trinh-1.jpg) [cong-trinh-2.jpg](contact-sheets/cong-trinh-2.jpg)
- **Nguồn:** `game/data/buildings.json (models)`, `game/scripts/turtle/zones.gd:16`
- **Đề xuất:** Ưu tiên ba mốc dáng (cấp 1, 3, 5) đổi chiều cao và bóng hình, thay cho rải đạo cụ.

<img src="contact-sheets/cong-trinh-1.jpg" width="420">

### AS-29 · P3 · Hàng rào bị phá thì biến mất, nhà hỏng chỉ nghiêng và xám
- **Loại:** Lỗi VFX · **Chắc chắn:** vừa · **Kiểm chéo:** F sửa (mức ban đầu P2); turtle_world.gd _build: rào hỏng không dựng gì; nhà hỏng nghiêng xám (d09_20_nha_hong đọc được). Rào gãy có thể làm bằng cách nghiêng model cũ bằng mã. (mã gốc D-09)
- **Thấy gì:** Rào hỏng không dựng gì, không cọc gãy hay đổ nát (đọc mã, chưa có ảnh). Nhà hỏng nhuộm đỏ, nghiêng và có chữ Hỏng nên đọc được, nhưng không khói, không mảnh vỡ.
- **Asset:** `BL-fence-1`, `BL-fence-2`, `BL-fence-3`, `BL-fence-4`, `BL-fence-5`
- **Ảnh chứng:** [cong-trinh-1.jpg](contact-sheets/cong-trinh-1.jpg) [78_hong.jpg](screenshots/tran/lang/78_hong.jpg)
- **Nguồn:** `game/scripts/turtle/turtle_world.gd:515-516`, `game/scripts/turtle/turtle_world.gd:526-528`
- **Đề xuất:** Rào hỏng: giữ model cấp 1 nghiêng, xám bằng mã; nhà hỏng thêm khói.

<img src="contact-sheets/cong-trinh-1.jpg" width="420">

### AS-30 · P3 · Icon "đang cháy" trên đầu quái là hình bếp lửa có đá kê
- **Loại:** Lỗi icon/texture · **Chắc chắn:** cao · **Kiểm chéo:** F giữ nguyên; Mở z_ico: icon cháy là bếp lửa có đá. Cắt riêng ngọn lửa từ fire.png là đủ, không cần vẽ mới. (mã gốc E-07)
- **Thấy gì:** Trạng thái cháy dùng icon fire.png: ngọn lửa trên đống đá và củi. Ở cỡ 20 px trông như mỗi con đội một đống lửa trại, dễ hiểu là vật phẩm hay công trình.
- **Ảnh chứng:** [E_z_ico.jpg](screenshots/chung/E_z_ico.jpg) [E_fireicon.jpg](screenshots/chung/E_fireicon.jpg)
- **Nguồn:** `scripts/world/enemy_bar.gd:22`, `scripts/world/enemy_bar.gd:23`
- **Đề xuất:** Tạo st_burn.png bằng cách cắt phần ngọn lửa của fire.png, thêm viền tối.

<img src="screenshots/chung/E_z_ico.jpg" width="420">
