shader_type spatial;
// Màu: unshaded trong Compatibility 4.7.2 ghi thẳng sRGB ra màn hình (đo bằng tests/vfx_lab/do_mau), nên alpha nhân trước chỉ là màu * a.
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, skip_vertex_transform;
// Ngọn lửa từ ảnh chuỗi bake bằng mô phỏng Blender. Neo ở gốc lửa, quay mặt về máy quay, trộn hai khung liền nhau; ngả theo gió, càng cao càng ngả.
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable; uniform vec2 luoi = vec2(8.0, 5.0); uniform float khung = 40.0; uniform float fps = 24.0;
uniform float pha = 0.0; uniform float co = 3.0; uniform float goc = 0.39; uniform float k = 1.0; uniform float gio = 0.0; uniform float lat = 1.0; uniform float day = 0.35; uniform float manh = 1.0; uniform vec3 nhuom : source_color = vec3(1.0);
varying vec2 u;
void vertex() {
	vec3 o = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0)).xyz; float s = co * length(MODEL_MATRIX[0].xyz) * (0.35 + 0.65 * k); float y = VERTEX.y + goc;
	VERTEX = o + vec3(VERTEX.x * s * lat + gio * y * y * s * 0.5, y * s, day * s * 0.5); NORMAL = vec3(0.0, 0.0, 1.0); u = clamp(UV, vec2(0.004), vec2(0.996));
}
vec4 o_(float f) { f = mod(f, khung); return texture(tex, (vec2(mod(f, luoi.x), floor(f / luoi.x)) + u) / luoi); }
void fragment() {
	float f = TIME * fps + pha; float i = floor(f); vec4 a = o_(i); vec4 b = o_(i + 1.0); float t = smoothstep(0.55, 1.0, f - i); vec4 c; c.a = mix(a.a, b.a, t); c.rgb = mix(a.rgb * a.a, b.rgb * b.a, t) / max(c.a, 0.001);  // trộn hai khung theo độ đục, không thì mép khung này nhuộm khung kia
	
	float al = c.a * smoothstep(0.0, 0.25, k) * manh; 
	ALBEDO = c.rgb * nhuom * al; ALPHA = al * 0.92;   // hơi cộng sáng: lửa là nguồn sáng, không phải miếng dán
}
