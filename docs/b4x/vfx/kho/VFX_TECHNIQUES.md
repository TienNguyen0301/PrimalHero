# Kỹ thuật VFX (Godot 4.7.2 Compatibility)

Nhãn: ĐÃ CHẠY (có bằng chứng) · ĐANG THỬ · LÝ THUYẾT (có nguồn) · ĐÃ DUYỆT (hiện **không có mục nào**). Đường dẫn mã tính từ `V = ~/lam_viec/ph_b4x/vfx` (nhánh `b4x/vfx_chung`, chưa gộp vào `game/` chính).
Mục lục: 0 Màu · 1 Lửa, khói · 2 Hạt mềm, bụi · 3 Hit impact · 4 Trail vũ khí · 5 Ribbon năng lượng · 6 Đạn tích lực · 7 Tia nhiều lớp · 8 Nứt, vết đất · 9 Sóng, mảnh vỡ · 10 Tan biến, dư ảnh · 11 Vật liệu trạng thái · 12 Timeline kỹ năng · 13 Dòng liên tục

## 0. Đường màu và alpha [CHUNG, shader unshaded] — ĐÃ CHẠY (chỉ PC)
- Shader `unshaded` ghi thẳng sRGB ra màn: ALBEDO 0,6 hiện 153; uniform/ảnh `source_color`/COLOR 0,6 cũng 153; qua `pow 2.4` còn 81. `EMISSION` bị bỏ qua khi unshaded.
- `blend_premul_alpha`: `ALBEDO = mau * a; ALPHA = a;`. Không đổi linear. Công thức `dau_ra`/`to_lin`/`pow 2.4` trong STYLE_GUIDE mục 9 và `nghien_cuu/03,05` là **sai**.
- Bằng chứng: `V/game/tests/vfx_lab/do_mau.gd`. Chưa đo trên web và Android thật. Shader có nhận sáng (như `bep_cui`) chưa đo: đừng suy ra.
- Trộn hai khung: nhân alpha từng mẫu rồi mới mix. Kết thúc mọi shader mới bằng phép đo nếu màu lạ.

## 1. Lửa và khói [RIÊNG: lửa, khói]
- Dùng: nguồn cháy, khói cột. Không: cỡ dưới 64 px thì đừng mô phỏng.
- Cách: flipbook neo gốc, quay về máy, 2 lớp lệch pha lệch tốc lật ngang (`fx_bonfire.gd`, `lua_chuoi.gdshader`); tàn tự bay (`tan_lua`); khói là lớp riêng, đục <= 45%, có lỗ; quầng đất + đèn cùng hàm nháy.
- Mô phỏng lửa ra dáng (ĐÃ CHẠY, `tools/vfx/lua_mong.py` + `chieu_lua.py` + `to_mau.py`): miền MỎNG 1,7 x 0,46 x 2,8 m; nhiều nguồn nhỏ lệch chỗ, mỗi nguồn đập riêng 2-3 lần/giây, nhiên liệu 0,55-1,15 (sâu hơn ra đầu nấm); vorticity gần 0; nhiễu loạn cỡ 0,55 m trượt theo thời gian; lưới cao 124 (72 ra cục); tách bề dày và vỏ cháy rồi trộn; chiếu bằng numpy (lửa chỉ phát sáng, không cần Cycles), kéo giãn đứng, thu ngang theo độ cao, bo chân. 124 x 84 khung, 2 kịch bản song song khoảng 11 phút (i5-7500).
- Nối lặp (ĐÃ CHẠY): hoà chéo 14 khung cuối vào 14 khung đầu trên bản đồ nhiệt, theo căn bậc hai tổng bình phương, **trước** khi tô màu (tham số `lặp` của `to_mau.py`).
- So sánh trong cùng phòng thử (ĐÃ CHẠY, `tests/vfx_lab/lab.gd`, `pp_*.gd`): shader thuần giống dung nham; vẽ tay 24 khung rõ dáng nhất, hơi cơ học; hạt GPU; mesh có chiều sâu nhưng mảng đứt giống giọt lặp, lõi như đa giác; mô phỏng; lai. **Chủ dự án chọn hướng vẽ tay** (01/01/2027); lý do từng bản hỏng: [Bài học lửa trại](VFX_BAI_HOC_LUA_TRAI.md).
- Asset: `assets/vfx/b4x/` (xem Catalog). Lỗi: Failure F1-F5, F8. Kiểm: Checklist lửa + lặp. Phí: overdraw theo số lớp (<= 3).

## 2. Khối cuộn: bụi, khói, nổ [CHUNG cho khối mềm]
- Dùng: bụi, khói, nổ. Không: vật rắn (dùng mesh), đốm tròn gradient.
- **Trong chiến đấu: dùng `FxFine.dust` (bụi mềm, trong) và `FxFine.burst`**, xem [Combat 3D mịn](VFX_COMBAT_3D_MIN.md). Cách dưới đây cho môi trường và làm đối chứng.
- **Cách vẽ tay bằng mã** (ĐÃ CHẠY trong phòng thử, `tools/vfx/ve_khoi_cau.py <bui|no|khoi> <kiểu> <ra.webp> [cột] [ô] [khung]`):
  1. Kịch bản: mỗi cụm lớn là một cầu 3D có đường bay, cỡ, giờ bắt đầu khoét, nhiệt. Bụi: vòng thấp 30 cụm + 9 cụm giữa tan sớm. Nổ: nửa cầu 42 cụm + lõi.
  2. Mỗi cầu lớn kéo 3-4 cầu con (cỡ .34-.62) bám quanh: bề mặt thành súp lơ.
  3. Chiếu nghiêng theo góc máy game, giữ cầu gần nhất, lấy pháp tuyến; bẻ nhẹ toạ độ bằng nhiễu để hết tròn.
  4. **Hoà pháp tuyến hai cỡ nhoè** rồi mới tính nắng, trừ kẽ, cắt 3-4 bậc mép sạch.
  5. Tan: cầu trống lớn dần ăn từ phía khuất nắng, còn lưỡi liềm rồi hết.
  6. Nổ: nhiệt nhoè qua nhiều cụm, cắt 6 bậc; lửa âm trong kẽ chỉ ở giữa khối.
  7. Mỗi khung chỉ tính trong khung bao từng cầu. 24 khung ô 256 dưới một phút.
- Dựng trong engine: `fx_sheet.gd` (MultiMesh, mỗi loại một lượt vẽ), `hat_chuoi.gdshader`, gọi qua `FxBlast.explode / dust / poof`. Bụi vẽ dưới, khói giữa, lửa trên. Chỉ dùng cho môi trường hoặc đối chứng. Gọi `explode(..., true)`: nhỏ và tan nhanh hơn để không che quái.
- Tả thực thì dùng đường mô phỏng (Mantaflow, Cycles tách kênh, `to_mau.py`): ĐÃ CHẠY tới ảnh, **không dùng** vì khói thành bột nhão, mép vụn, lệch phong cách đã chọn.
- Lỗi: F12-F16. Kiểm: nền ngày và đêm. Trần 72 hạt/loại.

## 3. Hit impact [CHUNG]
- **Đường chính cho chiến đấu: `FxFine.burst` và `FxStrike`**, thêm mảnh theo chất bằng `FxImpact.debris`.
- Dùng: mọi cú trúng. Không: hình giống nhau cho mọi chất.
- Cách: chớp có hướng 2-4 khung + mảnh theo chất (rơi, nảy 1 lần, lún) + phản ứng quái (bẹp, lùi hình, khựng) + tiếng cùng khung. Gọi trong lệnh trừ máu.
- Mã: `fx_impact.gd` (`debris`, `splat`, bảng `MAT` đá/đất/gỗ/xương/giáp), `va.gdshader` — ĐANG THỬ, chưa nối vào đòn. Đường đang chạy trong game: `fx_layer.gd` `hit()` (khối đặc, sao, vạch: kiểm kê chê, cần thay).
- Dự án chưa có trường chất liệu cho quái/vật cản. Kiểm: tắt tiếng đoán được chất. Phí: 3 draw cố định (FxImpact).

## 4. Trail vũ khí bằng mesh [RIÊNG: vung, ném] — LÝ THUYẾT
- Dùng: cung vung, đầu vũ khí nặng. Không: đạn nhỏ bay nhanh (quad kéo giãn đủ).
- Cách: ribbon 8-16 điểm lấy theo **thời gian/quãng đường**, thuôn về 0, mép dẫn sắc, đuôi xói; `ImmediateMesh` hoặc `ArrayMesh`, gộp khi > 3. Mã mẫu chưa chạy: `../nghien_cuu/06_MESH_HAT_ANH_SANG.md` mục 2.2. Không có GPU particle trail.
- Ví dụ: chưa có. Lỗi: xoắn khi song song tia nhìn; dài ngắn theo fps; đuôi vượt mũi. Kiểm: 30 và 120 fps, vẽ vòng 360 độ. Phí: 1 draw/ribbon.

## 5. Ribbon năng lượng [RIÊNG: tụ lực, liên kết] — ĐÃ CHẠY trên PC (`FxFine.ribbons`, `min_dai`)
- Dùng: dòng chảy về điểm tụ, nối hai đối tượng. Không: trang trí thường trực, tia đặc xuyên màn (che đường né).
- Cách: 3-6 sợi theo Bezier, UV cuộn về đích, cạnh đứt bằng nhiễu; bám toạ độ nội suy của chủ. Ví dụ: chưa có. Lỗi: sợi đều nhau, "ống nhựa". Kiểm: ảnh xám thấy hướng chảy. Phí: gộp 1 mesh.

## 6. Đạn tích lực [RIÊNG: đạn] — LÝ THUYẾT
- Dùng: kỹ năng có lấy đà. Không: đòn thường.
- Cách: vật thật lớn dần + mảnh hút vào (hạt sống ngắn, vận tốc hướng tâm) → ngừng sinh 6 khung → phóng; bóng đất báo độ cao; giờ bay khớp gameplay, huỷ được (Realtime mục 3). Ví dụ: sỏi khổng lồ `game/scripts/combat/skill_fx.gd` có model và vết, thiếu lấy đà/phóng. Kiểm: ngắt giữa chừng không treo hình.

## 7. Tia nhiều lớp [RIÊNG: tia, sét] — ĐÃ CHẠY trên PC (`LightVault.sh()`)
- Hai tấm phẳng: tia trên cao (lõi sáng, hai bên loãng, nhiễu trôi dọc) và vệt hắt xuống đất (cờ `soft`, không lõi). Đầu tia thêm đốm sáng đất và hạt mịn bay dọc thân.
- Lớp: lõi hẹp sáng, thân, tua rìa có lỗ, chớp gốc và đích; hiện trọn trong 1 khung, tắt từ đuôi. Đổi dáng 2-4 lần thay vì trượt một ảnh. Không dùng tia đặc dài ở màn dọc. Ví dụ: chưa có. Nguồn: `../nghien_cuu/07` (nhịp đo được; cách dựng là suy luận). Phí: fill theo diện tích.

## 8. Nứt đất và vết trên đất [CHUNG]
- **Chiến đấu: `FxFine.crack`** (nứt nóng, nguội dần).
- Dùng: va chạm nặng, cháy. Không: đòn thường; nền dốc/bậc.
- Cách: quad phẳng y 0,02-0,05, `depth_draw_never`, xoay ngẫu nhiên, mép méo bằng nhiễu, nguội màu, tan bằng ngưỡng; kho ô cố định; dưới vùng báo địch. Không có Decal.
- Mã: `fx_blast_pool.gd` shader `MARK` (ĐANG THỬ); `FxLayer.scar` (đang chạy, nứt Voronoi lộ ô). Lỗi: z-fight, cạnh vuông, chồng vết. Phí: 1 draw/vết.

## 9. Sóng xung kích và mảnh vỡ [CHUNG]
- **Chiến đấu: `FxFine.shock`** (sóng trong mờ nằm trên đất) là hình phụ, đi sau lõi 20 ms.
- Dùng: nện, nổ. Không: vòng trơn đều làm hình chính; distortion đọc screen texture (đắt).
- Cách: lưỡi bụi toả rỗng giữa, rìa đúng bán kính; 3 cỡ mảnh: vài tảng, nhiều vụn; mảnh mesh từ `FxRock.mesh` (cầu thưa gọt phẳng), chịu trọng lực, nảy 1 lần. `FxImpact.debris` — ĐANG THỬ. Kiểm: mảnh không tắt giữa không. Phí: CAP 90 mảnh/khối.

## 10. Tan biến và dư ảnh [CHUNG]
- Tan: ngưỡng nhiễu tăng theo tuổi (viền sáng ngay trên ngưỡng nếu cần), phần mỏng mất trước (`hat_chuoi` CUSTOM.z, `khoi.gdshader`) — ĐANG THỬ. Không fade đều.
- Dư ảnh (bản sao tư thế bậc thang): chỉ lướt/lao xuyên; 3 bóng, tắt trong 10-20 khung — LÝ THUYẾT, chưa có ví dụ.

## 11. Vật liệu trạng thái [RIÊNG: choáng, cháy, độc, băng] — một phần đã có
- Dùng: trạng thái đổi cách chơi. Không: phủ kín silhouette.
- Cách: instance uniform chớp/nhuộm; vật thật bám quanh (lửa ngang gối, vật quay trên đầu). Đã chạy trong game: `fx_stun.gd`; `assets/shaders/frost.gdshader`. Bám theo Realtime mục 1. Lỗi: treo hình khi quái chết. Kiểm: chết giữa trạng thái.

## 12. Timeline kỹ năng [CHUNG] — ĐANG THỬ (`skill_timeline.gd` ở nhánh `b4x/vfx_ky_nang`, chưa gộp; `FxStrike` cho cú đá rơi)
- Ghép các mục trên theo Playbook mục 4. Một mốc giờ game, một hàm chạy các pha theo tuổi (`_process`), huỷ được theo thế hệ; đèn/quầng dựng sẵn. Ví dụ hoàn chỉnh: chưa có (`fx_blast.gd` là ghép lớp một pha, ĐANG THỬ, chưa đủ asset).

## 13. Dòng liên tục: mesh + ảnh cuộn [CHUNG cho dòng chảy] — LÝ THUYẾT
- Dùng: thứ có đường đi ổn định, chỉ chuyển động bên trong. Không: khối đổi dáng (dùng mục 1, 2).
- Cách: mesh dựng theo đường dòng, UV.y dọc dòng; 2 lớp cùng ảnh nhiễu, khác tỉ lệ và tốc độ, tốc độ đổi theo vật lý của dòng; rìa mesh không được lộ (ngưỡng theo nhiễu, không chỉ mờ theo UV). Shader mẫu chưa chạy: `../nghien_cuu/06_MESH_HAT_ANH_SANG.md` mục 2.1.
- Chỗ bắt đầu, chỗ kết thúc, chỗ chạm vật là các bộ phận riêng với chuyển động riêng; che đường nối bằng vật hoặc lớp hạt, đừng để mesh đâm xuyên đất lộ mép.
- Ảnh nhiễu lặp liền: hàm `nhieu()`/`fbm()` trong `V/tools/vfx/anh_hat.py`; kiểm bằng ghép 3x3 xem đường nối.
- Ví dụ: chưa có. Lỗi: hai lớp cùng tốc thành tấm vải trượt; giãn hình do UV không đều; `TIME` không theo khựng/quay chậm (đòn đánh thì truyền uniform tuổi). Kiểm: xem 30 s; S2 chỉ áp khi có một chu kỳ duy nhất. Phí: 1 draw/mesh, fill theo diện tích.

## Làm nóng shader [CHUNG] — ĐANG THỬ
Mỗi shader/vật liệu mới thêm vào `V/game/scripts/world/warm.gd` đúng dạng dùng (MultiMesh có color + custom). Nguồn: tài liệu Godot về pipeline compilation. Bộ `min_*` đã thêm trong `V` (gọi mỗi lớp một lần rồi bỏ kho).
