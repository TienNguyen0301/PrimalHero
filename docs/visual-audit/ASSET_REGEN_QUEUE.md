# ASSET REGEN QUEUE

Danh sách asset cần ChatGPT tạo lại, xếp theo mức. **Chưa tạo lại cái nào; chờ nghiệm thu.** Ảnh hiện tại là file gốc và render đúng như trong game, không chỉnh sửa.

Luật chung cho mọi hình mới:
- Cùng bộ với hình đang có: khối mềm tô tay, sáng từ trên trái, viền nâu sẫm mảnh, chất liệu xương, đá, da, gỗ, điểm nhấn ngọc xanh. Không chữ trong hình.
- Icon phải đọc được ở 64×64. Nộp PNG RGBA 1024×1024 nền trong suốt, chừa mép 6–8%.
- Model nộp tờ turnaround 3×2 ô, sáu góc đúng thứ tự: trước, 3/4 trước, bên, 3/4 sau, sau, trên. Cùng tỷ lệ, cùng ánh sáng, nền trơn, không bóng đổ. Góc quan trọng nhất là **từ trên**, vì camera trận nhìn từ trên xuống.
- Giữ nguyên Asset ID làm tên file, ví dụ `TN-da_chay.png`.

Hai việc nên làm trước khi vẽ: sửa lửa chậu than và vật liệu đá bằng mã (AS-01, VC-01), để tờ mẫu mới so đúng với game.

Tổng: **35 asset**. Theo nhóm: Công trình 10, Thẻ nét 7, Trang bị 6, Icon giao diện 4, Trùm 3, Gói cửa hàng 1, Quái tinh anh 1, Quái 1, Đạn 1, Asset mới 1

## P1

### BL-kitchen-1 · Bếp lửa cấp 1
- **Lý do:** AS-01 (P1): Lửa chậu than là khối vàng cứng; Bếp lửa không ra bếp
- **Công dụng thật:** Xuống đất: mỗi giây hồi 1 máu
- **Cần làm:** model 3D
- **Hình mới phải thể hiện:** Ưu tiên cấp 1; các cấp sau thêm dần, nếu làm đủ bộ thì: C1 vòng đá và xiên thịt; C2 thêm nồi treo; C3 giá phơi cá, thịt; C4 lò đất nướng; C5 bếp lớn có mái khói nhỏ và bàn ăn. Lửa cam, có khói
- **Thông số:** turnaround 1536×1024 lưới 3×2, xuất .glb · tỷ lệ 3:2 (tờ turnaround) · nền trơn trung tính · góc nhìn chéo từ trên như camera trong làng · .glb kèm tờ PNG
- **Turnaround sáu góc:** sáu góc (trước, 3/4 trước, bên, 3/4 sau, sau, trên)
- **Hình hiện tại:** <img src="reference-assets/BL-kitchen-1_goc.png" width="150"> <img src="reference-assets/BL-kitchen-1_nha_kitchen_1_g.png" width="150">

## P2

### TN-da_chay · Đà chạy
- **Lý do:** AS-03 (P2): 7 hình icon bị dùng chung cho Thẻ nét và Thẻ số (và cả chỉ số, nhiệm vụ)
- **Công dụng thật:** Chạy liền 2 giây: phát kế to và đau gấp đôi. Thẻ đổi cách đánh, mang tối đa 3
- **Cần làm:** icon 2D
- **Hình mới phải thể hiện:** Róc (hero tóc nâu, khăn xanh ngọc, KHÔNG vẽ người que) chạy có vệt gió, trước mặt một viên đá to gấp đôi đang bay
- **Thông số:** 1024×1024, xuất 192×192 · tỷ lệ 1:1 · nền trong suốt · góc nhìn chéo 45°, cùng hướng sáng và viền với bộ icon hiện tại · PNG RGBA
- **Turnaround sáu góc:** không
- **Hình hiện tại:** <img src="reference-assets/TN-da_chay_goc.png" width="150">

### TN-dung_vung · Đứng vững
- **Lý do:** AS-03 (P2): 7 hình icon bị dùng chung cho Thẻ nét và Thẻ số (và cả chỉ số, nhiệm vụ)
- **Công dụng thật:** Đứng yên 1 giây: đỡ một đòn (hồi 8 giây). Thẻ đổi cách đánh, mang tối đa 3
- **Cần làm:** icon 2D
- **Hình mới phải thể hiện:** Hai bàn chân cắm chặt xuống đá, vòng chắn tròn mỏng đỡ một móng vuốt
- **Thông số:** 1024×1024, xuất 192×192 · tỷ lệ 1:1 · nền trong suốt · góc nhìn chéo 45°, cùng hướng sáng và viền với bộ icon hiện tại · PNG RGBA
- **Turnaround sáu góc:** không
- **Hình hiện tại:** <img src="reference-assets/TN-dung_vung_goc.png" width="150">

### TN-no_xac · Nổ xác
- **Lý do:** AS-03 (P2): 7 hình icon bị dùng chung cho Thẻ nét và Thẻ số (và cả chỉ số, nhiệm vụ)
- **Công dụng thật:** Quái gục thì nổ, làm đau con bên cạnh. Thẻ đổi cách đánh, mang tối đa 3
- **Cần làm:** icon 2D
- **Hình mới phải thể hiện:** Con quái nhỏ gục (mắt X) phụt nổ mảnh sang hai con bên cạnh
- **Thông số:** 1024×1024, xuất 192×192 · tỷ lệ 1:1 · nền trong suốt · góc nhìn chéo 45°, cùng hướng sáng và viền với bộ icon hiện tại · PNG RGBA
- **Turnaround sáu góc:** không
- **Hình hiện tại:** <img src="reference-assets/TN-no_xac_goc.png" width="150">

### TN-choang_lan · Choáng lan
- **Lý do:** AS-03 (P2): 7 hình icon bị dùng chung cho Thẻ nét và Thẻ số (và cả chỉ số, nhiệm vụ)
- **Công dụng thật:** Con đang choáng mà gục: con bên cạnh choáng. Thẻ đổi cách đánh, mang tối đa 3
- **Cần làm:** icon 2D
- **Hình mới phải thể hiện:** Vòng sao choáng lan từ đầu một con quái sang đầu con kế bên
- **Thông số:** 1024×1024, xuất 192×192 · tỷ lệ 1:1 · nền trong suốt · góc nhìn chéo 45°, cùng hướng sáng và viền với bộ icon hiện tại · PNG RGBA
- **Turnaround sáu góc:** không
- **Hình hiện tại:** <img src="reference-assets/TN-choang_lan_goc.png" width="150">

### TN-ne_sat · Né sát
- **Lý do:** AS-03 (P2): 7 hình icon bị dùng chung cho Thẻ nét và Thẻ số (và cả chỉ số, nhiệm vụ)
- **Công dụng thật:** Né vùng đỏ sát giờ: kỹ năng hồi nhanh 3 giây. Thẻ đổi cách đánh, mang tối đa 3
- **Cần làm:** icon 2D
- **Hình mới phải thể hiện:** Róc lách khỏi mép một vòng tròn đỏ dưới đất
- **Thông số:** 1024×1024, xuất 192×192 · tỷ lệ 1:1 · nền trong suốt · góc nhìn chéo 45°, cùng hướng sáng và viền với bộ icon hiện tại · PNG RGBA
- **Turnaround sáu góc:** không
- **Hình hiện tại:** <img src="reference-assets/TN-ne_sat_goc.png" width="150">

### TN-vet_do · Vét đồ
- **Lý do:** AS-03 (P2): 7 hình icon bị dùng chung cho Thẻ nét và Thẻ số (và cả chỉ số, nhiệm vụ)
- **Công dụng thật:** Nhặt đồ thì kỹ năng hồi nhanh hơn. Thẻ đổi cách đánh, mang tối đa 3
- **Cần làm:** icon 2D
- **Hình mới phải thể hiện:** Bàn tay chộp chiếc túi đồ, mũi tên vòng hồi chiêu quanh túi
- **Thông số:** 1024×1024, xuất 192×192 · tỷ lệ 1:1 · nền trong suốt · góc nhìn chéo 45°, cùng hướng sáng và viền với bộ icon hiện tại · PNG RGBA
- **Turnaround sáu góc:** không
- **Hình hiện tại:** <img src="reference-assets/TN-vet_do_goc.png" width="150">

### TN-pha_don · Phá đòn
- **Lý do:** AS-03 (P2): 7 hình icon bị dùng chung cho Thẻ nét và Thẻ số (và cả chỉ số, nhiệm vụ)
- **Công dụng thật:** Đòn nổ trúng quái đang gồng thì huỷ đòn. Thẻ đổi cách đánh, mang tối đa 3
- **Cần làm:** icon 2D
- **Hình mới phải thể hiện:** Con heo đang gồng (vầng đỏ) bị một mũi lao/đá chặn ngang, vầng đỏ nứt vỡ
- **Thông số:** 1024×1024, xuất 192×192 · tỷ lệ 1:1 · nền trong suốt · góc nhìn chéo 45°, cùng hướng sáng và viền với bộ icon hiện tại · PNG RGBA
- **Turnaround sáu góc:** không
- **Hình hiện tại:** <img src="reference-assets/TN-pha_don_goc.png" width="150">

### PK-starter · Gói tân thủ
- **Lý do:** AS-06 (P2): Gói tân thủ vẽ tinh thể xanh (hình tiền cũ) trong khi tặng Ngọc Rùa
- **Công dụng thật:** 80 Ngọc Rùa · 300 Vỏ Sò · 1 trang bị +9 cấp · mua 1 lần
- **Cần làm:** icon 2D
- **Hình mới phải thể hiện:** Giữ ba lô da và vỏ sò vàng; thay tinh thể xanh bằng 2–3 viên Ngọc Rùa lục giác xanh lá lõi hồng (như IC-tgem); thêm một mảnh giáp nhỏ thò ra vì gói có trang bị
- **Thông số:** 1024×1024, xuất 192×192 · tỷ lệ 1:1 · nền trong suốt · góc nhìn chéo 45°, cùng hướng sáng và viền với bộ icon hiện tại · PNG RGBA
- **Turnaround sáu góc:** không
- **Hình hiện tại:** <img src="reference-assets/PK-starter_goc.png" width="150">

### IC-bait · bait
- **Lý do:** AS-07 (P2): Bốn icon mồi, thạch anh, hơi nước, nước là ảnh khối thô, khác hẳn bộ vẽ tay
- **Công dụng thật:** Mồi nhử Heo Đá trong chuyến Cổng Đá
- **Cần làm:** icon 2D
- **Hình mới phải thể hiện:** Đùi thịt sống buộc dây trên bó lá, vài quả cam, đế đá nhỏ
- **Thông số:** 1024×1024, xuất 192×192 · tỷ lệ 1:1 · nền trong suốt · góc nhìn chéo 3/4 như bộ icon · PNG RGBA
- **Turnaround sáu góc:** không
- **Hình hiện tại:** <img src="reference-assets/IC-bait_goc.png" width="150">

### IC-quartz · quartz
- **Lý do:** AS-07 (P2): Bốn icon mồi, thạch anh, hơi nước, nước là ảnh khối thô, khác hẳn bộ vẽ tay
- **Công dụng thật:** Thạch anh, thứ phải lấy trong chuyến Hầm Pha Lê
- **Cần làm:** icon 2D
- **Hình mới phải thể hiện:** Cụm thạch anh tím 3 trụ to, viền rõ, quấn dây xương ở gốc
- **Thông số:** 1024×1024, xuất 192×192 · tỷ lệ 1:1 · nền trong suốt · góc nhìn chéo 3/4 như bộ icon · PNG RGBA
- **Turnaround sáu góc:** không
- **Hình hiện tại:** <img src="reference-assets/IC-quartz_goc.png" width="150">

### IC-steam · steam
- **Lý do:** AS-07 (P2): Bốn icon mồi, thạch anh, hơi nước, nước là ảnh khối thô, khác hẳn bộ vẽ tay
- **Công dụng thật:** Chỉ dẫn "Nhử qua hơi" khi đánh trùm và hơi nước nóng (bỏng, chậm)
- **Cần làm:** icon 2D
- **Hình mới phải thể hiện:** Khe đá nứt phun cột hơi trắng to, dễ thấy là hơi nước
- **Thông số:** 1024×1024, xuất 192×192 · tỷ lệ 1:1 · nền trong suốt · góc nhìn chéo 3/4 như bộ icon · PNG RGBA
- **Turnaround sáu góc:** không
- **Hình hiện tại:** <img src="reference-assets/IC-steam_goc.png" width="150">

### IC-water · water
- **Lý do:** AS-07 (P2): Bốn icon mồi, thạch anh, hơi nước, nước là ảnh khối thô, khác hẳn bộ vẽ tay
- **Công dụng thật:** Chỉ dẫn "Lấy nước", "Dội nước" khi đánh trùm lửa
- **Cần làm:** icon 2D
- **Hình mới phải thể hiện:** Vò đất nung đầy nước xanh, một giọt nước to bắn lên
- **Thông số:** 1024×1024, xuất 192×192 · tỷ lệ 1:1 · nền trong suốt · góc nhìn chéo 3/4 như bộ icon · PNG RGBA
- **Turnaround sáu góc:** không
- **Hình hiện tại:** <img src="reference-assets/IC-water_goc.png" width="150">

### EN-old_boar · Heo Đá Già
- **Lý do:** AS-08 (P2): Heo Đá Già (sau khi vỡ giáp) và Trâu lửa vẫn là thú cưỡi còn yên
- **Công dụng thật:** Trùm chuyến Săn Heo Đá ở Cổng Đá: dụ nó húc đá để vỡ giáp, rồi đuổi. Máu 3600, to hơn thú cưỡi 1,75 lần
- **Cần làm:** model 3D
- **Hình mới phải thể hiện:** Heo đá rất già, to: lông xám bạc, lưng và trán phủ mảng đá rêu, một ngà gãy, sẹo qua mắt, KHÔNG yên, không cờ, không trang sức. Nhìn từ trên vẫn khác hẳn Lợn Gai cam. Động tác cần: idle, walk, run, attack (cào đất rồi húc), hit, death.
- **Thông số:** turnaround 1536×1024 lưới 3×2, xuất .glb · tỷ lệ 3:2 · nền trơn một màu · góc nhìn sáu góc; kiểm ở góc camera gameplay từ trên xuống · PNG turnaround + .glb
- **Turnaround sáu góc:** sáu góc (trước, 3/4 trước, bên, 3/4 sau, sau, trên)
- **Hình hiện tại:** <img src="reference-assets/EN-old_boar_mount_boar_g.png" width="150"> <img src="reference-assets/EN-old_boar_mount_boar_q.png" width="150"> <img src="reference-assets/EN-old_boar_mount_boar_f.png" width="150"> <img src="reference-assets/EN-old_boar_mount_boar_s.png" width="150"> <img src="reference-assets/EN-old_boar_mount_boar_b.png" width="150">

### EN-trau_lua · Trâu lửa
- **Lý do:** AS-08 (P2): Heo Đá Già (sau khi vỡ giáp) và Trâu lửa vẫn là thú cưỡi còn yên
- **Công dụng thật:** Quái hoang húc thẳng, người chơi nhử cho nó húc lấp đường. Máu 100
- **Cần làm:** model 3D
- **Hình mới phải thể hiện:** Trâu rừng lửa hoang: thân đá bazan nứt đỏ, bờm than cháy, sừng to chĩa trước, đuôi lửa nhỏ, mắt đỏ, KHÔNG yên, không cờ. Động tác cần: idle, walk, run, attack (cào đất rồi húc), hit, death.
- **Thông số:** turnaround 1536×1024 lưới 3×2, xuất .glb · tỷ lệ 3:2 · nền trơn một màu · góc nhìn sáu góc; kiểm ở góc camera gameplay từ trên xuống · PNG turnaround + .glb
- **Turnaround sáu góc:** sáu góc (trước, 3/4 trước, bên, 3/4 sau, sau, trên)
- **Hình hiện tại:** <img src="reference-assets/EN-trau_lua_mount_lavabuffalo_g.png" width="150"> <img src="reference-assets/EN-trau_lua_mount_lavabuffalo_q.png" width="150"> <img src="reference-assets/EN-trau_lua_mount_lavabuffalo_f.png" width="150"> <img src="reference-assets/EN-trau_lua_mount_lavabuffalo_s.png" width="150"> <img src="reference-assets/EN-trau_lua_mount_lavabuffalo_b.png" width="150">

### EN-thach_night · Thạch Vương
- **Lý do:** AS-09 (P2): Ba trùm sau (Thạch Vương, Gùm, Hoả Gầm) dùng một động tác đánh cho mọi chiêu, cử động rất nhẹ
- **Công dụng thật:** Trùm đêm 15. Chiêu: quét, dập, lao, gọi gai. Máu 8200
- **Cần làm:** dải hoạt ảnh
- **Hình mới phải thể hiện:** sweep: vung đuôi chuỳ một vòng; stomp: chồm lên đập hai tay; charge: cúi gai pha lê, chạy rõ chân; gọi gai: gầm, pha lê loé.
- **Thông số:** clip trong .glb hiện có · tỷ lệ - · nền - · góc nhìn góc camera gameplay · .glb
- **Turnaround sáu góc:** không
- **Hình hiện tại:** <img src="reference-assets/EN-thach_night_boss_thach_vuong_g.png" width="150"> <img src="reference-assets/EN-thach_night_boss_thach_vuong_q.png" width="150"> <img src="reference-assets/EN-thach_night_boss_thach_vuong_f.png" width="150"> <img src="reference-assets/EN-thach_night_boss_thach_vuong_s.png" width="150"> <img src="reference-assets/EN-thach_night_boss_thach_vuong_b.png" width="150">

### EN-gum_night · Gùm
- **Lý do:** AS-09 (P2): Ba trùm sau (Thạch Vương, Gùm, Hoả Gầm) dùng một động tác đánh cho mọi chiêu, cử động rất nhẹ
- **Công dụng thật:** Trùm đêm 27. Chiêu: quét, dập, lao, gọi gai. Máu 15500
- **Cần làm:** dải hoạt ảnh
- **Hình mới phải thể hiện:** sweep: vung đầu ngà ngang; stomp: đứng hai chân sau rồi đổ người; charge: cào đất, cúi ngà, phi; gọi gai: dúi ngà xuống đất.
- **Thông số:** clip trong .glb hiện có · tỷ lệ - · nền - · góc nhìn góc camera gameplay · .glb
- **Turnaround sáu góc:** không
- **Hình hiện tại:** <img src="reference-assets/EN-gum_night_boss_gum_g.png" width="150"> <img src="reference-assets/EN-gum_night_boss_gum_q.png" width="150"> <img src="reference-assets/EN-gum_night_boss_gum_f.png" width="150"> <img src="reference-assets/EN-gum_night_boss_gum_s.png" width="150"> <img src="reference-assets/EN-gum_night_boss_gum_b.png" width="150">

### EN-hoa_gam_night · Hoả Gầm
- **Lý do:** AS-09 (P2): Ba trùm sau (Thạch Vương, Gùm, Hoả Gầm) dùng một động tác đánh cho mọi chiêu, cử động rất nhẹ
- **Công dụng thật:** Trùm đêm 40; cùng model cho Hoả Gầm Tàn Lửa, trùm cuối đêm 45. Chiêu: quét, dập, lao, gọi gai. Máu 27000
- **Cần làm:** dải hoạt ảnh
- **Hình mới phải thể hiện:** sweep: xoay mai gai; stomp: nhảy dập; charge: cuộn đầu, gai dựng, lao; gọi gai: gai lưng xoè và phụt lửa (dùng chung cho Hoả Gầm Tàn Lửa).
- **Thông số:** clip trong .glb hiện có · tỷ lệ - · nền - · góc nhìn góc camera gameplay · .glb
- **Turnaround sáu góc:** không
- **Hình hiện tại:** <img src="reference-assets/EN-hoa_gam_night_boss_hoa_gam_g.png" width="150"> <img src="reference-assets/EN-hoa_gam_night_boss_hoa_gam_q.png" width="150"> <img src="reference-assets/EN-hoa_gam_night_boss_hoa_gam_f.png" width="150"> <img src="reference-assets/EN-hoa_gam_night_boss_hoa_gam_s.png" width="150"> <img src="reference-assets/EN-hoa_gam_night_boss_hoa_gam_b.png" width="150">

### BL-bench-2 · Bàn chế tạo cấp 2
- **Lý do:** AS-11 (P2): Bàn chế tạo, Lán gỗ và Kho cùng một mái rạ, từ trên khó phân biệt
- **Công dụng thật:** Vũ khí +25%. Ná, Cung, Nỏ nảy thêm 1 con
- **Cần làm:** model 3D
- **Hình mới phải thể hiện:** [Cấp 2, cùng bộ BL-bench-2..5] Bàn thợ lộ thiên, đe đá, giá vũ khí; mỗi cấp thêm lò nhỏ, búa lớn; mái da chỉ che góc sau
- **Thông số:** turnaround 1536×1024 lưới 3×2, xuất .glb · tỷ lệ 3:2 (tờ turnaround) · nền trơn trung tính · góc nhìn chéo từ trên như camera trong làng · .glb kèm tờ PNG
- **Turnaround sáu góc:** sáu góc (trước, 3/4 trước, bên, 3/4 sau, sau, trên)
- **Hình hiện tại:** <img src="reference-assets/BL-bench-2_goc.png" width="150"> <img src="reference-assets/BL-bench-2_nha_bench_2_g.png" width="150">

### BL-bench-3 · Bàn chế tạo cấp 3
- **Lý do:** AS-11 (P2): Bàn chế tạo, Lán gỗ và Kho cùng một mái rạ, từ trên khó phân biệt
- **Công dụng thật:** Vũ khí +50%. Ná, Cung, Nỏ nảy thêm 2 con
- **Cần làm:** model 3D
- **Hình mới phải thể hiện:** [Cấp 3, cùng bộ BL-bench-2..5] Bàn thợ lộ thiên, đe đá, giá vũ khí; mỗi cấp thêm lò nhỏ, búa lớn; mái da chỉ che góc sau
- **Thông số:** turnaround 1536×1024 lưới 3×2, xuất .glb · tỷ lệ 3:2 (tờ turnaround) · nền trơn trung tính · góc nhìn chéo từ trên như camera trong làng · .glb kèm tờ PNG
- **Turnaround sáu góc:** sáu góc (trước, 3/4 trước, bên, 3/4 sau, sau, trên)
- **Hình hiện tại:** <img src="reference-assets/BL-bench-3_goc.png" width="150"> <img src="reference-assets/BL-bench-3_nha_bench_3_g.png" width="150">

### BL-bench-4 · Bàn chế tạo cấp 4
- **Lý do:** AS-11 (P2): Bàn chế tạo, Lán gỗ và Kho cùng một mái rạ, từ trên khó phân biệt
- **Công dụng thật:** Vũ khí +80%. Ná, Cung, Nỏ nảy thêm 3 con
- **Cần làm:** model 3D
- **Hình mới phải thể hiện:** [Cấp 4, cùng bộ BL-bench-2..5] Bàn thợ lộ thiên, đe đá, giá vũ khí; mỗi cấp thêm lò nhỏ, búa lớn; mái da chỉ che góc sau
- **Thông số:** turnaround 1536×1024 lưới 3×2, xuất .glb · tỷ lệ 3:2 (tờ turnaround) · nền trơn trung tính · góc nhìn chéo từ trên như camera trong làng · .glb kèm tờ PNG
- **Turnaround sáu góc:** sáu góc (trước, 3/4 trước, bên, 3/4 sau, sau, trên)
- **Hình hiện tại:** <img src="reference-assets/BL-bench-4_goc.png" width="150"> <img src="reference-assets/BL-bench-4_nha_bench_4_g.png" width="150">

### BL-bench-5 · Bàn chế tạo cấp 5
- **Lý do:** AS-11 (P2): Bàn chế tạo, Lán gỗ và Kho cùng một mái rạ, từ trên khó phân biệt
- **Công dụng thật:** Vũ khí +120%. Ná, Cung, Nỏ nảy thêm 4 con
- **Cần làm:** model 3D
- **Hình mới phải thể hiện:** [Cấp 5, cùng bộ BL-bench-2..5] Bàn thợ lộ thiên, đe đá, giá vũ khí; mỗi cấp thêm lò nhỏ, búa lớn; mái da chỉ che góc sau
- **Thông số:** turnaround 1536×1024 lưới 3×2, xuất .glb · tỷ lệ 3:2 (tờ turnaround) · nền trơn trung tính · góc nhìn chéo từ trên như camera trong làng · .glb kèm tờ PNG
- **Turnaround sáu góc:** sáu góc (trước, 3/4 trước, bên, 3/4 sau, sau, trên)
- **Hình hiện tại:** <img src="reference-assets/BL-bench-5_goc.png" width="150"> <img src="reference-assets/BL-bench-5_nha_bench_5_g.png" width="150">

### BL-lumber-1 · Lán gỗ cấp 1
- **Lý do:** AS-11 (P2): Bàn chế tạo, Lán gỗ và Kho cùng một mái rạ, từ trên khó phân biệt
- **Công dụng thật:** Dân chặt cây, mỗi chuyến 3 gỗ
- **Cần làm:** model 3D
- **Hình mới phải thể hiện:** [Cấp 1, cùng bộ BL-lumber-1..5] Bãi xẻ gỗ: chồng gỗ tròn nhìn thấy đầu vân, rìu cắm gốc, cưa; cấp cao thêm bánh cưa và chồng ván
- **Thông số:** turnaround 1536×1024 lưới 3×2, xuất .glb · tỷ lệ 3:2 (tờ turnaround) · nền trơn trung tính · góc nhìn chéo từ trên như camera trong làng · .glb kèm tờ PNG
- **Turnaround sáu góc:** sáu góc (trước, 3/4 trước, bên, 3/4 sau, sau, trên)
- **Hình hiện tại:** <img src="reference-assets/BL-lumber-1_goc.png" width="150"> <img src="reference-assets/BL-lumber-1_nha_lumber_1_g.png" width="150">

### BL-lumber-2 · Lán gỗ cấp 2
- **Lý do:** AS-11 (P2): Bàn chế tạo, Lán gỗ và Kho cùng một mái rạ, từ trên khó phân biệt
- **Công dụng thật:** Dân chặt cây, mỗi chuyến 4 gỗ
- **Cần làm:** model 3D
- **Hình mới phải thể hiện:** [Cấp 2, cùng bộ BL-lumber-1..5] Bãi xẻ gỗ: chồng gỗ tròn nhìn thấy đầu vân, rìu cắm gốc, cưa; cấp cao thêm bánh cưa và chồng ván
- **Thông số:** turnaround 1536×1024 lưới 3×2, xuất .glb · tỷ lệ 3:2 (tờ turnaround) · nền trơn trung tính · góc nhìn chéo từ trên như camera trong làng · .glb kèm tờ PNG
- **Turnaround sáu góc:** sáu góc (trước, 3/4 trước, bên, 3/4 sau, sau, trên)
- **Hình hiện tại:** <img src="reference-assets/BL-lumber-2_goc.png" width="150"> <img src="reference-assets/BL-lumber-2_nha_lumber_2_g.png" width="150">

### BL-lumber-3 · Lán gỗ cấp 3
- **Lý do:** AS-11 (P2): Bàn chế tạo, Lán gỗ và Kho cùng một mái rạ, từ trên khó phân biệt
- **Công dụng thật:** Dân chặt cây, mỗi chuyến 5 gỗ
- **Cần làm:** model 3D
- **Hình mới phải thể hiện:** [Cấp 3, cùng bộ BL-lumber-1..5] Bãi xẻ gỗ: chồng gỗ tròn nhìn thấy đầu vân, rìu cắm gốc, cưa; cấp cao thêm bánh cưa và chồng ván
- **Thông số:** turnaround 1536×1024 lưới 3×2, xuất .glb · tỷ lệ 3:2 (tờ turnaround) · nền trơn trung tính · góc nhìn chéo từ trên như camera trong làng · .glb kèm tờ PNG
- **Turnaround sáu góc:** sáu góc (trước, 3/4 trước, bên, 3/4 sau, sau, trên)
- **Hình hiện tại:** <img src="reference-assets/BL-lumber-3_goc.png" width="150"> <img src="reference-assets/BL-lumber-3_nha_lumber_3_g.png" width="150">

### BL-home-1 · Lều dân cấp 1
- **Lý do:** AS-14 (P2): Lều dân trùng model với Lều trưởng
- **Công dụng thật:** 1 dân đi khai thác, Róc thêm 40 máu
- **Cần làm:** model 3D
- **Hình mới phải thể hiện:** C1 một lều da thấp; C3 cụm hai lều khác hình và dây phơi; C5 nhà sàn nhỏ mái da có đèn
- **Thông số:** turnaround 1536×1024 lưới 3×2, xuất .glb · tỷ lệ 3:2 (tờ turnaround) · nền trơn trung tính · góc nhìn chéo từ trên như camera trong làng · .glb kèm tờ PNG
- **Turnaround sáu góc:** sáu góc (trước, 3/4 trước, bên, 3/4 sau, sau, trên)
- **Hình hiện tại:** <img src="reference-assets/BL-home-1_goc.png" width="150"> <img src="reference-assets/BL-home-1_nha_home_1_g.png" width="150">

### BL-fence-5 · Hàng rào cấp 5
- **Lý do:** AS-15 (P2): Hàng rào cấp 5 nhìn như thùng xanh cắm pha lê, đứt phong cách với cấp 1–4
- **Công dụng thật:** 2.600 máu, gai đâm lại
- **Cần làm:** model 3D
- **Hình mới phải thể hiện:** Tường cọc gỗ to bọc chân đá, hàng gai nhọn chĩa ra ngoài, dây buộc, 2 tinh thể nhỏ; mảnh thẳng ghép được
- **Thông số:** turnaround 1536×1024 lưới 3×2, xuất .glb · tỷ lệ 3:2 (tờ turnaround) · nền trơn trung tính · góc nhìn chéo từ trên như camera trong làng · .glb kèm tờ PNG
- **Turnaround sáu góc:** sáu góc (trước, 3/4 trước, bên, 3/4 sau, sau, trên)
- **Hình hiện tại:** <img src="reference-assets/BL-fence-5_goc.png" width="150"> <img src="reference-assets/BL-fence-5_nha_fence_5_g.png" width="150">

### PR-bow-5 · Đạn của Cung Phượng Tro
- **Lý do:** AS-16 (P2): Mũi tên Cung Phượng Tro trông như cây đuốc, "Mưa tên" đọc thành mưa đuốc
- **Công dụng thật:** Vật bay ra khi bắn, hình nhỏ trong trận
- **Cần làm:** model 3D
- **Hình mới phải thể hiện:** Mũi tên thân mảnh (dài gấp 8 lần đường kính), đầu đá lửa nhọn có ngọn lửa nhỏ liếm về sau, đuôi ba lông vũ đỏ cam xẻ rõ; giữ hoa văn thoi và vòng ngọc
- **Thông số:** tờ turnaround 1536×1024 lưới 3×2, xuất .glb · tỷ lệ 3:2 · nền trơn trung tính · góc nhìn chéo từ trên như camera trận · .glb kèm PNG
- **Turnaround sáu góc:** sáu góc (trước, 3/4 trước, bên, 3/4 sau, sau, trên)
- **Hình hiện tại:** <img src="reference-assets/PR-bow-5_pr_arrow_5_g.png" width="150"> <img src="reference-assets/PR-bow-5_pr_arrow_5_q.png" width="150"> <img src="reference-assets/PR-bow-5_pr_arrow_5_f.png" width="150"> <img src="reference-assets/PR-bow-5_pr_arrow_5_b.png" width="150">

### NEW-cliff_texture · Texture vách đá và bậc đất
- **Lý do:** VC-04 (P2): Vách và bậc đất là dải sọc kéo dài, nhìn như tấm ván hoặc lốp
- **Công dụng thật:** Phủ vách cao, bậc đất, mép vùng săn trong terrain.gd
- **Cần làm:** texture
- **Hình mới phải thể hiện:** Vách đá xếp khối vẽ tay, lặp liền mạch, 3 màu (rừng, tro, hang)
- **Thông số:** 1024×512 · tỷ lệ 2:1 · nền đặc · góc nhìn thẳng mặt vách · PNG
- **Turnaround sáu góc:** không
- **Hình hiện tại:** chưa có, [D_z2.jpg](screenshots/chung/D_z2.jpg) [D_z5.jpg](screenshots/chung/D_z5.jpg) [D_z4.jpg](screenshots/chung/D_z4.jpg)

## P3

### GR-hat-1 · Mũ Lông Chim
- **Lý do:** AS-20 (P3): Model trang bị bậc 1–2 phẳng, ít chi tiết; áo bậc 1 trông như lông vũ/lá thay vì lông thú
- **Công dụng thật:** Cộng chí mạng, sát thương
- **Cần làm:** texture
- **Hình mới phải thể hiện:** Dải da có đường khâu, nếp sờn; ba lông chim có gân lông
- **Thông số:** cỡ texture như bậc 3 · tỷ lệ 1:1 · nền trong suốt · góc nhìn theo UV model hiện tại · albedo PNG/JPG
- **Turnaround sáu góc:** không
- **Hình hiện tại:** <img src="reference-assets/GR-hat-1_goc.png" width="150"> <img src="reference-assets/GR-hat-1_gr_hat_1_g.png" width="150"> <img src="reference-assets/GR-hat-1_gr_hat_1_q.png" width="150"> <img src="reference-assets/GR-hat-1_gr_hat_1_f.png" width="150"> <img src="reference-assets/GR-hat-1_gr_hat_1_s.png" width="150"> <img src="reference-assets/GR-hat-1_gr_hat_1_b.png" width="150">

### GR-hat-2 · Mũ Sừng Xương
- **Lý do:** AS-20 (P3): Model trang bị bậc 1–2 phẳng, ít chi tiết; áo bậc 1 trông như lông vũ/lá thay vì lông thú
- **Công dụng thật:** Cộng chí mạng, sát thương
- **Cần làm:** texture
- **Hình mới phải thể hiện:** Mũ da sẫm có mối khâu, sừng xương có vân và đầu ngả nâu
- **Thông số:** cỡ texture như bậc 3 · tỷ lệ 1:1 · nền trong suốt · góc nhìn theo UV model hiện tại · albedo PNG/JPG
- **Turnaround sáu góc:** không
- **Hình hiện tại:** <img src="reference-assets/GR-hat-2_goc.png" width="150"> <img src="reference-assets/GR-hat-2_gr_hat_2_g.png" width="150"> <img src="reference-assets/GR-hat-2_gr_hat_2_q.png" width="150"> <img src="reference-assets/GR-hat-2_gr_hat_2_f.png" width="150"> <img src="reference-assets/GR-hat-2_gr_hat_2_s.png" width="150"> <img src="reference-assets/GR-hat-2_gr_hat_2_b.png" width="150">

### GR-body-1 · Áo Vai Lông
- **Lý do:** AS-20 (P3): Model trang bị bậc 1–2 phẳng, ít chi tiết; áo bậc 1 trông như lông vũ/lá thay vì lông thú
- **Công dụng thật:** Cộng máu, giáp
- **Cần làm:** texture
- **Hình mới phải thể hiện:** Lông thú xù từng lọn mềm (không phải phiến nhọn), dây da chéo có đường khâu
- **Thông số:** cỡ texture như bậc 3 · tỷ lệ 1:1 · nền trong suốt · góc nhìn theo UV model hiện tại · albedo PNG/JPG
- **Turnaround sáu góc:** không
- **Hình hiện tại:** <img src="reference-assets/GR-body-1_goc.png" width="150"> <img src="reference-assets/GR-body-1_gr_armor_1_g.png" width="150"> <img src="reference-assets/GR-body-1_gr_armor_1_q.png" width="150"> <img src="reference-assets/GR-body-1_gr_armor_1_f.png" width="150"> <img src="reference-assets/GR-body-1_gr_armor_1_s.png" width="150"> <img src="reference-assets/GR-body-1_gr_armor_1_b.png" width="150">

### GR-body-2 · Giáp Xương Sườn
- **Lý do:** AS-20 (P3): Model trang bị bậc 1–2 phẳng, ít chi tiết; áo bậc 1 trông như lông vũ/lá thay vì lông thú
- **Công dụng thật:** Cộng máu, giáp
- **Cần làm:** texture
- **Hình mới phải thể hiện:** Các xương sườn cong trắng ngà thấy rõ đầu khớp, buộc dây da, nền da sẫm tương phản
- **Thông số:** cỡ texture như bậc 3 · tỷ lệ 1:1 · nền trong suốt · góc nhìn theo UV model hiện tại · albedo PNG/JPG
- **Turnaround sáu góc:** không
- **Hình hiện tại:** <img src="reference-assets/GR-body-2_goc.png" width="150"> <img src="reference-assets/GR-body-2_gr_armor_2_g.png" width="150"> <img src="reference-assets/GR-body-2_gr_armor_2_q.png" width="150"> <img src="reference-assets/GR-body-2_gr_armor_2_f.png" width="150"> <img src="reference-assets/GR-body-2_gr_armor_2_s.png" width="150"> <img src="reference-assets/GR-body-2_gr_armor_2_b.png" width="150">

### GR-boots-1 · Ghệt Lông Thú
- **Lý do:** AS-20 (P3): Model trang bị bậc 1–2 phẳng, ít chi tiết; áo bậc 1 trông như lông vũ/lá thay vì lông thú
- **Công dụng thật:** Cộng tốc chạy, tầm hút đồ
- **Cần làm:** texture
- **Hình mới phải thể hiện:** Lông thú xù ở cổ ghệt, quai da có đường khâu
- **Thông số:** cỡ texture như bậc 3 · tỷ lệ 1:1 · nền trong suốt · góc nhìn theo UV model hiện tại · albedo PNG/JPG
- **Turnaround sáu góc:** không
- **Hình hiện tại:** <img src="reference-assets/GR-boots-1_goc.png" width="150"> <img src="reference-assets/GR-boots-1_gr_boots_1_g.png" width="150"> <img src="reference-assets/GR-boots-1_gr_boots_1_q.png" width="150"> <img src="reference-assets/GR-boots-1_gr_boots_1_f.png" width="150"> <img src="reference-assets/GR-boots-1_gr_boots_1_s.png" width="150"> <img src="reference-assets/GR-boots-1_gr_boots_1_b.png" width="150">

### GR-boots-2 · Ghệt Ống Xương
- **Lý do:** AS-20 (P3): Model trang bị bậc 1–2 phẳng, ít chi tiết; áo bậc 1 trông như lông vũ/lá thay vì lông thú
- **Công dụng thật:** Cộng tốc chạy, tầm hút đồ
- **Cần làm:** texture
- **Hình mới phải thể hiện:** Ống xương có vân, đầu khớp tròn, dây buộc
- **Thông số:** cỡ texture như bậc 3 · tỷ lệ 1:1 · nền trong suốt · góc nhìn theo UV model hiện tại · albedo PNG/JPG
- **Turnaround sáu góc:** không
- **Hình hiện tại:** <img src="reference-assets/GR-boots-2_goc.png" width="150"> <img src="reference-assets/GR-boots-2_gr_boots_2_g.png" width="150"> <img src="reference-assets/GR-boots-2_gr_boots_2_q.png" width="150"> <img src="reference-assets/GR-boots-2_gr_boots_2_f.png" width="150"> <img src="reference-assets/GR-boots-2_gr_boots_2_s.png" width="150"> <img src="reference-assets/GR-boots-2_gr_boots_2_b.png" width="150">
