# Kỹ thuật VFX: Godot 4.7, Compatibility (GLES3/WebGL2), web + Redmi Note 8

> **Sửa 01/01/2027:** đo thật thì shader unshaded ghi thẳng sRGB, KHÔNG dùng `to_lin`/`dau_ra`/pow bên dưới (xem `../kho/VFX_TECHNIQUES.md` mục 0). Bản Compatibility cũng không có Decal: dùng quad phẳng.


Ngày tra cứu 01/01/2027. [TL] = tài liệu/mã nguồn có link. [ĐX] = đề xuất của tôi, chưa đo. Shader dưới CHƯA chạy thử.

## 0. Giới hạn của Compatibility
- [TL] Không có: particle trail, SDF collision của hạt, compute. Có: depth texture, screen texture, glow, decal (8/lưới). OmniLight 8/lưới. https://docs.godotengine.org/en/stable/tutorials/rendering/renderers.html
- [TL] `GPUParticles3D.emit_particle()` chỉ có ở Forward+/Mobile. https://docs.godotengine.org/en/stable/classes/class_gpuparticles3d.html (sub-emitter, va chạm box/sphere: chưa xác minh)
- [TL] Node `Trail3D` chạy mọi renderer nhưng chỉ có từ bản 4.8, dự án đang 4.7. https://docs.godotengine.org/en/stable/tutorials/3d/particles/trails.html
- [TL] Nén chất lượng cao (ASTC/BPTC) luôn tắt ở Compatibility. https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_images.html
- [ĐX] Soft particles: làm được qua depth texture nhưng thêm một lần đọc depth và một biến thể shader. Thay bằng làm mờ chân quad theo UV.y (miễn phí).
- [ĐX] Không dùng GPUParticles3D/CPUParticles3D cho lớp mới: giữ MultiMesh do CPU điều khiển (đã có `vfx.gd`), điều khiển được từng khung, ít biến thể shader.

## 1. Flipbook nhiều hạt bằng một MultiMesh
- [TL] Đặt `use_colors`, `use_custom_data` khi `instance_count = 0`; ở Compatibility custom data nén 16 bit; đặt `custom_aabb` để khỏi tính lại AABB. https://docs.godotengine.org/en/stable/classes/class_multimesh.html
- [TL] Ghi một lần mỗi khung bằng `multimesh.buffer`: 20 float/hạt = 12 transform (theo hàng) + 4 màu + 4 custom. https://docs.godotengine.org/en/stable/classes/class_renderingserver.html#class-renderingserver-method-multimesh-set-buffer
- [TL] `blend_premul_alpha`: alpha 0 là cộng, alpha 1 là che. https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/spatial_shader.html
- [TL] Mã 4.7: ma trận hạt đã nhân vào `MODEL_MATRIX` trước `vertex()`; màu ra được đổi linear→sRGB SAU khi shader chạy, nên phải nhân premultiply trong sRGB rồi đổi ngược (nếu không viền bị sáng). https://github.com/godotengine/godot/blob/4.7/drivers/gles3/shaders/scene.glsl
- [TL] Tham khảo trộn khung + flowmap (CC0): https://godotshaders.com/shader/particle-flipbook-flowmap-smoothing/

Quy ước: `QuadMesh` 1x1; basis = diag(rộng, cao, 1), rộng âm = lật ngang; custom = (khung thực trong atlas, góc xoay, xói mòn 0..1, cộng 0..1); COLOR = tint + độ đục. Ảnh alpha thẳng, viền đã loang màu, chung một atlas.

```glsl
shader_type spatial;
render_mode unshaded, blend_premul_alpha, depth_draw_never, cull_disabled, shadows_disabled, fog_disabled;
uniform sampler2D atlas : filter_linear, repeat_disable; // KHÔNG source_color: lấy giá trị sRGB thô
uniform vec2 grid = vec2(8.0, 4.0);
uniform float lean : hint_range(0.0, 1.0) = 1.0; // 1 billboard đủ (bụi, nổ); 0..0.4 lửa đứng theo trục Y
uniform float foot = 0.0; // 0.5 = gốc ở chân quad (lửa)
varying flat vec4 cd;
void vertex() {
	cd = INSTANCE_CUSTOM;
	vec2 p = (VERTEX.xy + vec2(0.0, foot)) * vec2(MODEL_MATRIX[0].x, MODEL_MATRIX[1].y);
	float c = cos(cd.y), s = sin(cd.y);
	p = mat2(vec2(c, s), vec2(-s, c)) * p;
	vec3 right = INV_VIEW_MATRIX[0].xyz;
	vec3 up = normalize(mix(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[1].xyz, lean));
	VERTEX = MODEL_MATRIX[3].xyz + right * p.x + up * p.y;
	MODELVIEW_MATRIX = VIEW_MATRIX;
}
vec4 cell(float i, vec2 uv) { // trả về premultiplied
	vec2 o = vec2(mod(i, grid.x), floor(i / grid.x));
	vec4 t = textureLod(atlas, (o + clamp(uv, 0.004, 0.996)) / grid, 0.0);
	t.a *= smoothstep(cd.z * 1.1 - 0.1, cd.z * 1.1, t.a); // xói mòn
	return vec4(t.rgb * t.a, t.a);
}
vec3 to_lin(vec3 c) { return mix(pow((c + 0.055) / 1.055, vec3(2.4)), c / 12.92, lessThan(c, vec3(0.04045))); }
void fragment() {
	float f = floor(cd.x);
	vec4 x = mix(cell(f, UV), cell(f + 1.0, UV), cd.x - f) * vec4(COLOR.rgb * COLOR.a, COLOR.a);
	ALBEDO = to_lin(x.rgb);
	ALPHA = x.a * (1.0 - cd.w);
}
```
- CPU kẹp `cd.x` ≤ khung cuối của hiệu ứng (khung kế có trọng số 0). Trộn khung tốn 2 lần lấy mẫu.
- Hai vật liệu cùng shader (lửa: lean 0.3, foot 0.5; còn lại: 1, 0) = 2 draw call. Camera cúi 50°, quad đứng hẳn bị lùn còn 0,64 nên mới cần `lean`.
- [ĐX] MultiMesh vẽ theo thứ tự trong buffer, không tự xếp hạt: xếp xa→gần cho khói che; phần cộng thuần không cần.

## 2. Vệt bay
- [ĐX] Vệt ngắn của đạn/tia: quad kéo giãn theo vận tốc trong MultiMesh (đã có `line()/trail()`): 1 draw call cho hàng trăm vệt. Thêm ảnh vệt có đầu/đuôi và xói mòn ở đuôi.
- [ĐX] Cung chém, dây ná, lao cong: ribbon giữ 8–16 điểm. Gộp MỌI ribbon vào một mesh, cập nhật một lần/khung; mỗi node riêng = 1 draw call.
- [TL] `ImmediateMesh` hợp hình đơn giản đổi liên tục, hình phức tạp rất kém. https://docs.godotengine.org/en/stable/classes/class_immediatemesh.html
- [TL] `ArrayMesh.surface_update_vertex_region()` cập nhật tại chỗ, không dựng lại surface (dùng khi số điểm cố định). https://docs.godotengine.org/en/stable/classes/class_arraymesh.html

## 3. Lửa và ánh sáng
- [ĐX] Dùng flipbook (hình khối đẹp, rẻ), thêm MỘT mẫu nhiễu cuộn lên bóp UV (mạnh dần về ngọn). Shader nhiễu thuần nhiều octave như `BALL` đắt hơn trên phần lớn màn.
- [ĐX] Hết lộ lặp: 2–3 lớp (gốc, lưỡi lửa, tàn) khác pha đầu ngẫu nhiên, tốc độ ±15%, cỡ ±10%, lật ngang; chu kỳ các lớp không chia hết nhau; vòng lặp ảnh trộn đuôi vào đầu lúc kết xuất.
- [ĐX] Nhấp nháy: quad quầng sáng nằm trên đất, cộng màu, cường độ = `0.85 + 0.1*sin(t*11.3) + 0.05*sin(t*23.7)`, lệch pha mỗi đống. Vẽ chung một MultiMesh.
- [TL] OmniLight có bóng tốn nhất (6 mặt hoặc 2); tăng giới hạn đèn/lưới làm shader dịch lâu hơn. https://docs.godotengine.org/en/stable/tutorials/3d/lights_and_shadows.html
- [ĐX] Đèn thật: tối đa 1–2, không bóng, chỉ lửa trại chính; đuốc dùng quầng. Đừng bật/tắt đèn giữa trận (đổi biến thể shader, xem `warm.gd`).

## 4. Chi phí
- [TL] Vật trong suốt ăn fill rate, giữ vùng trong suốt càng nhỏ càng tốt; shader mobile càng đơn giản càng tốt. https://docs.godotengine.org/en/stable/tutorials/performance/gpu_optimization.html
- [TL] Hạt alpha to gây overdraw dù ít hạt; dùng mesh ôm sát phần đục (PowerVR, nguyên lý chung). https://docs.imgtec.com/performance-guides/graphics-recommendations/html/topics/optimal-particle-rendering-on-powervr.html
- [ĐX] Giữ cách cắt theo `bb` của `flip.gd` (đưa bb vào đỉnh quad) khi chuyển sang MultiMesh nếu hiệu ứng lớn.
- [TL] RGBA8 1024²: có mipmap 5,33 MiB, nén VRAM 1,33 MiB; mipmap +33%. Lossless/Lossy (webp) chỉ nhỏ file, trên GPU vẫn không nén. Web/mobile: ETC2 (link mục 0). WebGL2 phủ S3TC + ETC: https://developer.mozilla.org/en-US/docs/Web/API/WebGL_API/Compressed_texture_formats
- Đo trong dự án: 26 tấm eteru đang `compress/mode=1`, không mipmap, cộng lại khoảng 133 MiB VRAM nếu nạp hết (rộng×cao×4).
- [ĐX] Giữ lossy cho ảnh có dải mờ (ETC2 dễ sọc/khối); thử ETC2 trên atlas bụi/khói. Khung 112–128 px là đủ cho hiệu ứng ≤ 250 px trên màn 540 px; 160 px chỉ cho boss. Mipmap: tắt với `textureLod 0`; nếu hạt nhỏ bị lấp lánh thì bật và chừa viền 4 px mỗi ô.

Ngân sách [ĐX, không có số chính thức cho Adreno 610; phải đo trên máy thật]:
| Mục | Trần |
|---|---|
| Draw call VFX | ≤ 10 thêm vào |
| Hạt flipbook sống | ≤ 150 (vệt giữ 380 như hiện tại) |
| Diện tích trong suốt lúc đỉnh | ≤ 2 lần màn 3D (~1 triệu px ở 540x960) |
| Lớp chồng tại một điểm | ≤ 4 (lửa ≤ 3) |
| VRAM ảnh VFX nạp cùng lúc | ≤ 48 MiB |
Cách thử nghẽn fill: tắt vsync, so FPS cửa sổ to/nhỏ (link gpu_optimization).

## 5. Đồng bộ với sự kiện trúng
- [TL] `AnimationPlayer`: `callback_mode_process` chọn physics/idle/manual; method call mặc định deferred (gọi dồn sau), có chế độ immediate. https://docs.godotengine.org/en/stable/classes/class_animationmixer.html
- [ĐX] Một nguồn sự thật: chỗ trừ máu (`_physics_process`, 60 tick) phát luôn VFX, tiếng, số, giật. Không hẹn Timer/Tween riêng cho VFX.
- [ĐX] Animation canh để khung chạm trùng thời điểm đó (chỉnh `speed_scale` theo thời gian vung); không đổi chỉ số. Đạn: nổ tại vị trí va chạm, không tại vị trí hình đã nội suy (dự án đang tắt physics interpolation).
- [ĐX] Khung đầu của va chạm phải là khung mạnh nhất và được vẽ trọn một lần: không cộng `dt` ở khung vừa sinh. Tuổi hạt theo giây, khung ảnh = tuổi × fps ảnh, trộn khung; 20 fps hay 60 fps vẫn dài như nhau. Lửa loop không phụ thuộc hitstop; hiệu ứng trúng thì theo.
- [ĐX] Chỉ tiếng: có thể bù bằng `AudioServer.get_output_latency()` (gọi tốn, cache lại). https://docs.godotengine.org/en/stable/classes/class_audioserver.html

## 6. Làm nóng shader
- [TL] Ubershader, pipeline precompilation, shader baker KHÔNG áp dụng cho Compatibility. Cách duy nhất: vẽ mỗi vật liệu/mesh/hạt ít nhất một khung trong tầm camera lúc tải. https://docs.godotengine.org/en/stable/tutorials/performance/pipeline_compilations.html
- [TL] Báo cáo người dùng: dịch shader Compatibility chậm, cache ghi lại toàn bộ khi có biến thể mới: https://github.com/godotengine/godot/issues/86731 ; web khó giữ cache/dịch trước: https://forum.godotengine.org/t/handling-particle-shader-compilation-lag-in-godot-4-web-compatibility-renderer/36170
- [ĐX] `warm.gd` đã làm đúng hướng. Mỗi shader/vật liệu VFX mới PHẢI thêm vào đó, vẽ đúng dạng dùng thật (MultiMesh có color + custom, không phải chỉ MeshInstance3D; `_put` hiện chưa bật `use_custom_data`). Vật vẽ thử phải nằm trong khung nhìn.
- [ĐX] Ít shader unshaded, nhiều tham số, ít shader riêng. Giữ tham chiếu shader suốt phiên. Không đổi đường vẽ giữa trận (glow, MSAA, `scaling_3d` qua mốc 1.0, đèn bật/tắt). Đo bằng ghi thời gian khung lần đầu mỗi hiệu ứng, trên trình duyệt hồ sơ sạch.
