# Mô phỏng khí/chất lỏng, dựng khối, sản xuất flipbook

Tra cứu 01/01/2027. [TL] có nguồn, [ĐX] đề xuất chưa đo, [NH] theo trí nhớ, chưa kiểm nguồn. Không chạy Blender/Godot; shader chưa chạy thử. Bổ sung cho 03_KY_THUAT_GODOT.md và mục 6 BANG_CHUAN_VFX.md.

## 0. Tám chỗ nên sửa trong quy trình hiện tại (xếp theo lợi ích hình ảnh)
Mã đọc: `~/lam_viec/ph_b4x/vfx/tools/vfx/{mo_phong,ve_khung,to_mau}.py`, `game/assets/shaders/lua_chuoi.gdshader`, `game/scripts/b4x/fx_bonfire.gd`.

1. **Lửa chưa được làm lặp.** `to_mau.py` ghi tham số `[lặp]` trong docstring nhưng không có mã; shader chạy `mod(f, khung)` nên mỗi vòng (1,7 s ở 24 fps) nhảy một phát. Sửa: hoà chéo trên dữ liệu EXR trước khi gom bậc (mục 2).
2. **Mảng đứt đang trông chờ may rủi.** Nguồn phun đều liên tục. Cho `fuel_amount`/cỡ nguồn đập theo nhịp 2–3 lần/giây, lệch pha giữa 7 nguồn; `flame_vorticity` 0,35 -> 0,6; thử `burning_rate` 0,5 (lưỡi cao hơn 0,75) (mục 1).
3. **Nhịp thời gian.** `ve_khung.py` lấy `so` khung trong `a-b` bằng `round`, bước không đều thì giật; shader phát 24 fps. Dùng bước nguyên và đặt fps phát = 24 / bước (bù bằng `time_scale` nếu cần), không thì lửa chạy nhanh gấp `bước` lần. Chưa kiểm được lệnh vẽ thật đã dùng khoảng khung nào.
4. **Rung viền ở kiểu `tay`.** Kuwahara + 5 bậc + alpha `ss(.17,.25)` làm từng khung độc lập, mảng nhỏ chớp tắt. Lọc nhiệt theo thời gian (0,25/0,5/0,25, vòng tròn khi lặp) trước khi gom bậc; xoá đảo < ~12 px.
5. **Trộn khung bằng alpha thẳng.** `lua_chuoi` mix hai mẫu alpha thẳng rồi mới nhân alpha: viền lệch màu, bóng đôi. Premultiply từng mẫu rồi mix (shader ở 03, mục 1). Nếu vẫn giật: motion vector (mục 3).
6. **Mipmap trên atlas không có gutter.** 8x5, `filter_linear_mipmap`, chỉ mờ 5% mép, màu loang theo cả tấm: mip xa lem ô bên. Loang màu từng ô, gutter 4–8 px, hoặc dùng `textureLod 0`.
7. **Thời gian mô phỏng thô cho khí nhanh.** `cfl_condition=4`, `timesteps_max=2`: thử 2 và 4 để lưỡi mảnh không vỡ nấc. Bake lâu hơn khoảng 1,5–2 lần [ĐX].
8. **Khử răng cưa mép.** Ngưỡng alpha cứng nên áp ở độ phân giải 2x ô rồi `INTER_AREA` xuống. Nếu đang vẽ đúng cỡ ô, hãy vẽ 2x, hoặc phóng nhiệt 2x trước ngưỡng (rẻ hơn).

## 1. Mantaflow cho lửa trại có lưỡi cao và mảng đứt
[TL] Blender Manual, Domain Settings: https://docs.blender.org/manual/en/4.2/physics/fluid/type/domain/settings.html (đọc qua trích đoạn tìm kiếm; tải trực tiếp bị 403). [TL] Gợi ý cộng đồng: Reaction Speed 0,5; flame vorticity 0,6–0,7, quá cao thì loạn (kết quả WebSearch từ bài hướng dẫn, chưa mở được bài gốc).

| Thông số | Đang dùng | Thử | Vì sao |
|---|---|---|---|
| Reaction speed (`burning_rate`) | 0,75 | 0,45–0,6 | Cao: nhiên liệu cháy hết sớm, lửa thấp [TL] |
| Flame vorticity | 0,35 | 0,55–0,7 | Xoáy riêng cho lửa, cắt lưỡi thành móc [TL] |
| Vorticity chung | 0,22 | 0,1–0,25 | Cao: nhiều xoáy nhỏ, vụn ở ô nhỏ [TL] |
| Buoyancy heat (`beta`) | 3,0 | 2–4 | Kéo lưỡi lên, thắt gốc; cao quá thì thành cột [TL/ĐX] |
| Buoyancy density | 0,6 | giữ | Ít ảnh hưởng vì gần như không có khói |
| Noise | tắt | tắt | Thêm chi tiết mịn, ngược phong cách mảng [ĐX]; bật cho khói tả thực |
| Resolution | tham số | 96 thử, 128–160 chốt | Bốn nhân CPU; đổi lưới là đổi dáng, đừng chốt dáng ở 64 [ĐX] |
| Time scale | 1 | 0,8–1,2 | Chỉnh nhịp mà không đổi độ phân giải [TL] |
| CFL / timesteps max | 4 / 2 | 2 / 4 | Chính xác hơn với dòng nhanh [TL] |

- Khi dùng: lửa, nổ, khói cần chuyển động cuộn thật. Không dùng: lửa < 64 px trên màn, dáng cần điều khiển từng khung (vẽ tay).
- Cách làm: nhiều nguồn nhỏ nghiêng vào tâm (đã có), nguồn đập nhịp, miền cao đủ để lưỡi đứt không chạm trần, bỏ 20–30 khung khởi động.
- Tần số phập phồng đám cháy xấp xỉ 1,5/√D Hz (D = đường kính, mét) [NH]: D 0,6 m cho khoảng 2 Hz. Đoạn lặp nên chứa 3–5 nhịp (1,7–2,5 s).
- Lỗi hay gặp: cột lửa đều; đỉnh bị miền cắt; đứt mảng do ngưỡng chứ không do sim.
- Cách kiểm: xem riêng kênh nhiệt đã ngưỡng, đen trắng, ở cỡ thật: mỗi giây có 1–3 mảng tách rời, mỗi mảng sống >= 3 khung, nhỏ dần rồi mất.
- Chi phí [ĐX]: thời gian tăng khoảng bậc 3–4 theo lưới; đo một lần 96 rồi ngoại suy.

## 2. Lửa lặp liền
**Hoà chéo đầu–đuôi** (nên dùng). Sim N+K khung (N=48, K=12). Với i < K: `w = smoothstep(i/K)`, `ra[i] = sim[N+i]*(1-w) + sim[i]*w`; i >= K: `ra[i] = sim[i]`. Khung N-1 nối `ra[0] = sim[N]` là liền. Trộn trên kênh nhiệt thô rồi mới ngưỡng: dáng biến hình, không thành hai bóng mờ [ĐX]. Giữa đoạn trộn biên độ giảm, lửa hơi lùn: bù ngưỡng theo w.
- Không dùng: hiệu ứng một lần. Lỗi: K quá ngắn (giật), quá dài (mờ). Kiểm: xem vòng 10 lần, đo |khung cuối - khung đầu| so với trung vị sai khác hai khung liền nhau (<= 1,3 lần). Chi phí: thêm K khung vẽ.
- [TL] Muốn lặp tốt thì nguồn phải dài hơn đoạn đích: https://vfxdoc.readthedocs.io/en/latest/textures/flipbooks/

**Offset / nhiều lớp**: 2–3 bản khác pha, tốc, lật ngang (đã làm 2 lớp 24 và 19 fps). Giấu lặp tốt, không giấu được cú nhảy ở mối nối. Chi phí: overdraw.
**Đối xứng thời gian (chạy xuôi rồi ngược)**: không dùng cho lửa, khói, nước vì lưỡi tụt xuống trông thấy ngay; chỉ hợp quầng sáng, than thở [ĐX].
**Cộng dồn nhiều khung / gói 4 khung vào RGBA**: được nhiều khung hơn nhưng có bóng ma, tác giả thừa nhận: https://realtimevfx.com/t/bruno-afonseca-sketch-48/19028
EmberGen có chế độ lặp riêng nhưng người dùng báo lỗi khi xuất flipbook: https://forums.jangafx.com/t/embergen-seamless-looping-not-working/544

## 3. Motion vector / optical flow cho flipbook ít khung
- Khi dùng: chuyển động chậm, to trên màn, ít khung (khói, nổ chậm). Không dùng: kiểu mảng phẳng giật cố ý, mảnh đứt/xuất hiện mới, hiệu ứng < 0,5 s, khi một lần đọc texture nữa là đắt.
- Cách làm [ĐX]: trong `to_mau.py` tính `cv2.calcOpticalFlowFarneback` (khung i -> i+1, vòng khi lặp) trên kênh nhiệt/alpha; làm mờ; `RG = flow_theo_UV_ô / MAX * 0.5 + 0.5`; atlas riêng cỡ nửa, import lossless, không sRGB.
- [TL] Độ mạnh quá thấp thành hoà chéo, quá cao thì đập mạch; thể tích có nhiều vận tốc chồng nhau nên vector sim kém ở mép: https://realtimevfx.com/t/motion-vectors-for-animated-textures-how-do-you-generate-them/575 . Bẻ khung hiện tại về trước, khung sau lùi lại; hợp chuyển động lớn chậm: http://www.klemenlozar.com/frame-blending-with-motion-vectors/

```glsl
uniform sampler2D mv : filter_linear, repeat_disable; // không source_color
uniform float MAX = 0.06;                             // bằng MAX lúc nướng, đơn vị UV ô
vec2 o_uv(float i, vec2 uv) { return (vec2(mod(i, luoi.x), floor(i / luoi.x)) + clamp(uv, 0.004, 0.996)) / luoi; }
vec4 pm(vec4 c) { return vec4(c.rgb * c.a, c.a); }
vec4 lay(float f, vec2 uv) {
	float i = mod(floor(f), khung); float t = fract(f);
	vec2 d = (textureLod(mv, o_uv(i, uv), 0.0).rg * 2.0 - 1.0) * MAX;
	vec4 a = pm(textureLod(tex, o_uv(i, uv - d * t), 0.0));
	vec4 b = pm(textureLod(tex, o_uv(mod(i + 1.0, khung), uv + d * (1.0 - t)), 0.0));
	return mix(a, b, t);   // premultiplied; tex ở đây KHÔNG source_color
}
```
- Lỗi: đảo dấu V (ảnh Y xuống), nén ETC2 làm vector rung, mảng méo như cao su. Kiểm: phát chậm 0,25x, bật/tắt MV so cạnh nhau. Chi phí: 3 mẫu thay 2, thêm khoảng 1/4 bộ nhớ của atlas màu.

## 4. Chiếu sáng 6 hướng cho khói
[TL] Nướng 6 bản đồ sáng (trên, dưới, trái, phải, trước, sau), engine trộn theo đèn; điểm yếu là còn cảm giác phẳng: https://unity.com/blog/engine-platform/realistic-smoke-with-6-way-lighting-in-vfx-graph
- Dùng khi: khói to, đèn đổi mạnh (ngày/đêm, chớp nổ). **Không đáng cho dự án** [ĐX]: đèn và máy quay gần cố định, thêm ít nhất một atlas RGBA và shader riêng.
- Thay: giữ tách kênh đã có (nắng/nhiệt/sáng trời), nếu cần ngày/đêm thì xuất thẳng R=nắng, G=nhiệt, B=trời và tô màu trong shader bằng 3 uniform. Kiểm: đổi buổi, khói không lạc tông. Chi phí: 1 atlas, vài phép nhân.

## 5. Khung, ô, padding, mipmap, nén
- Khung: lửa lặp 32–48 ở 16–24 fps; nổ 24–36 dồn khung đầu; bụi 16–25. Ô 112–128 cho <= 250 px màn (03, mục 4); ưu tiên atlas POT (8x4 hơn 8x5) [TL vfxdoc].
- Padding: 4 px mỗi phía, loang màu từng ô; nhiều mip hơn cần gutter rộng hơn. Không mip + `textureLod 0` là đơn giản nhất [ĐX].
- WebP lossless/lossy chỉ nhỏ file, vào GPU vẫn RGBA8. Lossy làm bẩn dải alpha mờ: q >= 90 cho lửa/khói, MV và mặt nạ để lossless [ĐX].
- [TL] Compatibility không có chế độ nén chất lượng cao (ASTC/BPTC): https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_images.html . Thực tế là ETC2 (và S3TC trên PC).
- [TL] Thử nghiệm của Arm (lightmap RGBM): ETC2+EAC sai kiểu lấm tấm, ASTC 4x4 thành khối: https://community.arm.com/developer/tools-software/graphics/b/blog/posts/high-quality-rgbm-texture-compression-with-astc . ASTC sRGB có thể mất chính xác alpha trên Adreno: https://issuetracker.unity3d.com/issues/android-astc-compressed-texture-becomes-transparent-with-noticeable-artifacts-when-alpha-power-is-set-to-100-on-adreno-gpus
- [ĐX] Mảng phẳng mép gắt thường chịu ETC2 tốt hơn dải khói mờ, nhưng khối 4x4 nhiều màu có thể sai. Kiểm: chụp có/không nén, phóng 4x mép và dải mờ trên nền tối và sáng.

## 6. Flipbook vẽ tay, và vẽ đè lên mô phỏng
- Khi dùng: lửa, bụi, tia trúng cần dáng rõ ở màn nhỏ. Không: khói cuộn lớn, nhiều biến thể.
- Cách làm [NH, cách làm nghề phổ biến]: (1) bảng thời gian: khung, đỉnh, tan; (2) nháp dáng bóng đen các khung chính; (3) vẽ khung giữa theo cung chuyển động, lưỡi tách từ gốc, trôi lên, co lại; khoảng âm (lỗ) cũng là hình; (4) phát thử lặp ở cỡ thật trước khi tô; (5) tô 3–4 mảng, sáng nhất ở gốc; (6) xuất từng khung, gom atlas.
- Công cụ: Krita, Animate, Toon Boom, Photoshop [TL] https://www.vfxapprentice.com/blog/what-are-flipbooks-in-games . Ghép vài lưỡi nhỏ dễ hơn một đám lửa nguyên [TL] https://forums.unrealengine.com/t/stylized-fire-how/74299
- Sim làm khung xương [ĐX]: xuất 12–16 khung đã ngưỡng thành PNG làm lớp dưới, vẽ đè dáng: giữ nhịp và quỹ đạo, sửa bóng hình, bỏ mảnh vụn, cường điệu 20–30%.
- Asset: PNG 2x ô, bảng màu chung với `to_mau.py`. Lỗi: dáng "sôi" (khung không liên hệ), nét dày mỏng nhảy. Kiểm: onion skin, xem đen trắng. Chi phí máy: như mọi flipbook; công: vài giờ mỗi hiệu ứng [ĐX].
- Giới hạn: agent không vẽ tay được ở mức chuyên nghiệp; cần hoạ sĩ, hoặc ảnh do chủ dự án cung cấp hợp pháp [ĐX].

## 7. Chuyển mô phỏng thành stylized
- Voxel to, dáng đơn giản ngay từ sim [TL] https://80.lv/articles/making-anime-inspired-stylized-3d-explosions-with-jangafx-s-embergen ; Kuwahara ở hậu kỳ cho nét cọ [TL] https://80.lv/articles/how-to-achieve-a-2d-look-with-3d-smoke
- Thứ tự [ĐX]: lọc thời gian -> làm mờ nhẹ/Kuwahara -> bẻ toạ độ bằng nhiễu trôi (mép có ngón) -> gom 3–5 bậc -> dải màu -> viền = (alpha giãn 1–2 px) trừ alpha lõi, tô đậm hơn lòng (lửa: đỏ, không đen) -> thu nhỏ 2x.
- Khi dùng: đã có sim đúng nhịp. Không: sim vụn (lọc không cứu được). Lỗi: rung bậc, viền dày khác nhau giữa các cỡ. Kiểm: ảnh đen trắng còn đọc được 3 tầng. Chi phí: chỉ lúc nướng.

## 8. Lửa procedural, nước, sét, bụi bước chân
| | Nên làm | Không nên | Asset, lỗi, kiểm, chi phí |
|---|---|---|---|
| Thác nhỏ | Mesh dải cong + 2 lớp nhiễu cuộn dọc khác tốc, nhanh dần xuống đáy, mép răng cưa; bọt chân và bụi nước là flipbook nhỏ/hạt [TL] https://80.lv/articles/creating-a-stylized-waterfall-in-unity-part-1 | Sim chất lỏng (FLIP) rồi nướng: tốn, khó lặp | 1 ảnh nhiễu lặp; lỗi: lộ ô lặp, đường nối UV; kiểm: xem 30 s; cắt alpha (scissor) rẻ hơn trong suốt |
| Sét | Đường gãy sinh bằng mã thành ribbon, đổi dáng 2–4 lần trong 0,2 s + chớp + vết đất; hoặc 4–8 dáng vẽ tay đổi ngẫu nhiên [TL] https://realtimevfx.com/t/discharge-strike-vfx-breakdown/10878 | Sim; quad phẳng một hình | 1 ảnh vệt; lỗi: đều như răng cưa, sáng quá lâu; kiểm: khung đầu mạnh nhất; vài chục tam giác |
| Bụi bước chân | 4–6 hạt billboard dùng 2–3 dáng cụm (vẽ hoặc nướng từ nhiễu), nở nhanh, tan bằng xói mòn trừ ngưỡng [TL] https://realtimevfx.com/t/smoke-dissolve-texture/1135 | Sim riêng cho mỗi bước | Atlas chung với bụi khác; lỗi: mờ đều như sương; kiểm: 5 con chạy cùng lúc; MultiMesh 1 draw call |
| Lửa phụ (đuốc) | Shader giọt nước + nhiễu (`lua.gdshader` đã có) | Flipbook riêng cho mỗi đuốc | Nhiễu 128 px; lỗi: trông như cao su; không tốn atlas |

Sim nước/khí chỉ đáng khi cần thể tích cuộn thật; còn lại mesh + nhiễu + hạt rẻ và sửa nhanh hơn [ĐX].
