shader_type spatial;
// Màu: unshaded trong Compatibility 4.7.2 ghi thẳng sRGB ra màn hình (đo bằng tests/vfx_lab/do_mau), nên alpha nhân trước chỉ là màu * a.
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, skip_vertex_transform;
// Hạt ảnh chuỗi dùng chung (bụi, nổ). Mỗi hạt: COLOR = màu nhuộm và độ đục; CUSTOM = (khung hiện tại, góc xoay, xói mòn 0..1, mức cháy 0..1).
// Xói mòn cắt cụm thành mảng theo nhiễu, không mờ đều. Mức cháy giữ nguyên màu nóng của ảnh, không nhuộm.
uniform sampler2D tex : source_color, filter_linear_mipmap, repeat_disable; uniform sampler2D nhieu : filter_linear, repeat_enable; uniform vec2 luoi = vec2(5.0); uniform float khung = 25.0; uniform float day = 0.15;
varying vec2 u; varying vec4 cu; varying vec4 co; varying float id;
void vertex() {
	cu = INSTANCE_CUSTOM; co = COLOR; id = fract(sin(float(INSTANCE_ID) * 91.345) * 47453.5453);
	float s = length(MODEL_MATRIX[0].xyz); vec3 v = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0)).xyz; float r = cu.y;
	VERTEX = v + vec3(mat2(vec2(cos(r), sin(r)), vec2(-sin(r), cos(r))) * VERTEX.xy * s, s * day); NORMAL = vec3(0.0, 0.0, 1.0); u = UV;  // nhích về phía máy quay: cụm bụi không bị mặt đất cắt ngang
}
vec4 o_(float f) { f = clamp(f, 0.0, khung - 1.0); return texture(tex, (vec2(mod(f, luoi.x), floor(f / luoi.x)) + clamp(u, vec2(0.004), vec2(0.996))) / luoi); }
void fragment() {
	float f = floor(cu.x); vec4 a0 = o_(f); vec4 b0 = o_(f + 1.0); float t = smoothstep(0.75, 1.0, fract(cu.x));  // ảnh vẽ tay: giữ nguyên từng khung, chỉ hoà ở cuối; trộn đều hai khung sinh bóng đôi
	 vec4 c; c.a = mix(a0.a, b0.a, t); c.rgb = mix(a0.rgb * a0.a, b0.rgb * b0.a, t) / max(c.a, 0.001);
	float n = texture(nhieu, u * 0.9 + id * 5.0).r; float mon = smoothstep(cu.z * 1.3 - 0.20, cu.z * 1.3 + 0.02, n);
	float a = c.a * co.a * mon; vec3 m = c.rgb * mix(co.rgb, vec3(1.0), cu.w);
	ALBEDO = m * a; ALPHA = a;
}
