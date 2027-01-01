shader_type spatial;
// DẢI NĂNG LƯỢNG: một lưới dải dùng chung, mỗi dải một hạt MultiMesh. Đường đi tính bằng công thức xoắn quanh tâm; bề ngang luôn quay về máy, thuôn hai đầu; sợi sáng chảy dọc dải.
// Gốc: tâm · X (bán kính đầu, cuối, góc quét) · Y (giờ sinh, đời, bề ngang) · Z (cao đầu, cao cuối, phần dài dải 0..1) · COLOR · CUSTOM (góc đầu, ngẫu nhiên, vồng, tốc chảy)
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, skip_vertex_transform;
uniform float gio = 0.0; uniform sampler2D nhieu : filter_linear_mipmap, repeat_enable; varying vec2 u; varying vec4 mau; varying vec3 t3; varying float cuoi;
vec3 duong(vec3 g, vec3 a, vec3 z, vec4 c, float s) { float e = s * s * (3.0 - 2.0 * s); float w = c.x + a.z * s; float r = mix(a.x, a.y, e) * (1.0 + 0.10 * sin(s * 9.0 + c.y * 30.0)); return g + vec3(cos(w) * r, mix(z.x, z.y, e) + sin(s * 3.1416) * c.z + 0.07 * sin(s * 13.0 + c.y * 50.0), sin(w) * r); }
void vertex() {
	vec3 g = MODEL_MATRIX[3].xyz; vec3 a = MODEL_MATRIX[0].xyz; vec3 y = MODEL_MATRIX[1].xyz; vec3 z = MODEL_MATRIX[2].xyz; vec4 c = INSTANCE_CUSTOM; float x = (gio - y.x) / max(y.y, 0.001); mau = COLOR; u = vec2(UV.x, UV.y * 2.0 - 1.0); t3 = vec3(x, c.y, c.w); NORMAL = vec3(0.0, 0.0, 1.0); cuoi = 1.0;
	if (x < 0.0 || x >= 1.0 || y.y <= 0.0) { VERTEX = vec3(0.0, 0.0, 9999.0); }
	else { float dau = (1.0 - pow(1.0 - x, 1.9)) * (1.0 + z.z); float s = clamp(dau - (1.0 - UV.x) * z.z, 0.0, 1.0); cuoi = 1.0 - smoothstep(0.72, 0.99, s); vec3 p = (VIEW_MATRIX * vec4(duong(g, a, z, c, s), 1.0)).xyz; vec3 q = (VIEW_MATRIX * vec4(duong(g, a, z, c, min(1.0, s + 0.01)), 1.0)).xyz - (VIEW_MATRIX * vec4(duong(g, a, z, c, max(0.0, s - 0.01)), 1.0)).xyz; vec2 h = length(q.xy) > 0.0001 ? normalize(q.xy) : vec2(1.0, 0.0); float b = y.z * pow(UV.x, 0.7) * sqrt(max(0.0, 1.0 - pow(UV.x, 6.0))) * (1.0 - 0.5 * x); VERTEX = p + vec3(vec2(-h.y, h.x) * u.y * b, 0.05); }
}
void fragment() {
	float x = t3.x; float n = texture(nhieu, vec2(u.x * 0.9 - gio * t3.z * 0.5 + t3.y, u.y * 0.16 + t3.y * 3.0)).r; float n2 = texture(nhieu, vec2(u.x * 1.7 - gio * t3.z + t3.y * 2.0, u.y * 0.30 + t3.y * 7.0)).g; float y = abs(u.y + (n - 0.5) * 0.75); float than = exp(-y * y * 6.5) * (0.40 + 0.9 * n); float soi = exp(-y * y * 46.0);
	float rach = smoothstep(x * 1.1 - 0.45, x * 1.1 - 0.05, n * 0.7 + 0.35 * u.x); float a = (than * 0.70 + soi * 0.80 + n2 * than * 0.5) * rach * (1.0 - smoothstep(0.7, 1.0, abs(u.y))) * smoothstep(0.0, 0.2, u.x) * (1.0 - smoothstep(0.42, 0.92, x)) * cuoi * mau.a; a = clamp(a, 0.0, 1.0);
	float h = clamp(soi * 0.8 + u.x * 0.35 - x * 0.35, 0.0, 1.0); vec3 c = mix(mau.rgb * vec3(0.95, 0.46, 0.16), mau.rgb, smoothstep(0.0, 0.5, h)); c = mix(c, vec3(1.0, 0.98, 0.92), smoothstep(0.62, 1.0, h)); ALBEDO = c * a; ALPHA = a * mix(0.75, 0.92, soi);
}
