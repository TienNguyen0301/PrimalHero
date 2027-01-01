shader_type spatial;
// BỤI KHÓI MỀM: cùng cách tính vị trí kín như min_hat. Độ đục thấp, chồng nhiều lớp mỏng; mép tan theo nhiễu; đổ sáng; lúc mới sinh ám màu lửa của cú chạm.
// Cột X vận tốc · Y (giờ sinh, đời, cỡ cuối) · Z (cản, bốc lên, cỡ đầu) · COLOR màu sáng, a độ đục · CUSTOM (ô ảnh 0..3, góc đầu, tốc độ xoay, sức ám nóng)
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, skip_vertex_transform;
uniform float gio = 0.0; uniform sampler2D tex : filter_linear_mipmap, repeat_disable; uniform sampler2D nhieu : filter_linear_mipmap, repeat_enable; uniform vec3 nong : source_color = vec3(1.0, 0.62, 0.26);
varying vec2 u; varying vec4 mau; varying vec4 cu; varying vec3 t3; varying float cao;
void vertex() {
	vec3 g = MODEL_MATRIX[3].xyz; vec3 v = MODEL_MATRIX[0].xyz; vec3 y = MODEL_MATRIX[1].xyz; vec3 z = MODEL_MATRIX[2].xyz; cu = INSTANCE_CUSTOM; float a = gio - y.x; float d = y.y; mau = COLOR; NORMAL = vec3(0.0, 0.0, 1.0); u = UV; float x = a / max(d, 0.001); t3 = vec3(x, cu.y, cu.w); cao = 1.0;
	if (a < 0.0 || x >= 1.0 || d <= 0.0) { VERTEX = vec3(0.0, 0.0, 9999.0); }
	else { vec3 p = g + v * (1.0 - exp(-z.x * a)) / max(z.x, 0.001); p.y += z.y * a; float s = mix(z.z, y.z, 1.0 - exp(-4.5 * x)); float r = cu.y * 6.283 + cu.z * (1.0 - exp(-2.0 * a)); vec2 q = VERTEX.xy; q = vec2(cos(r) * q.x - sin(r) * q.y, sin(r) * q.x + cos(r) * q.y) * s;
		vec3 o = (VIEW_MATRIX * vec4(p, 1.0)).xyz + vec3(q, 0.35 * s); cao = (INV_VIEW_MATRIX * vec4(o, 1.0)).y; VERTEX = o; t3.y = r; }
}
void fragment() {
	float x = t3.x; vec2 o = vec2(mod(floor(cu.x), 2.0), floor(cu.x * 0.5)); vec2 n = texture(nhieu, u * 0.7 + vec2(cu.y, x * 0.10)).ra - 0.5; vec2 w = clamp(u + n * (0.045 + 0.06 * x), 0.01, 0.99);  // bẻ toạ độ: khói cuộn chứ không trượt cứng
	vec3 t = texture(tex, (w + o) * 0.5).rgb; float mon = smoothstep(x * 1.05 - 0.28, x * 1.05 + 0.12, t.b + n.x * 0.25); float a = min(1.0, t.r * 1.45) * mon * mau.a * smoothstep(0.0, 0.07, x) * (1.0 - smoothstep(0.62, 1.0, x)) * smoothstep(-0.05, 0.30, cao);  // gần đất thì mỏng dần: không thấy đường cắt
	float s = clamp(t.g * 0.85 + 0.15, 0.0, 1.0); vec3 c = mau.rgb * mix(vec3(0.50, 0.44, 0.46), vec3(1.06, 1.03, 0.98), s); float h = t3.z * (1.0 - smoothstep(0.0, 0.42, x)) * (0.35 + 0.65 * t.r); c = mix(c, nong, h * 0.75);
	ALBEDO = (c + nong * h * 0.18) * a; ALPHA = a;
}
