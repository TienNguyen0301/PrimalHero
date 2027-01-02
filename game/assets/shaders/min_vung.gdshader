shader_type spatial;
// VÙNG SẮP NỆN: mép là các mảng đất nứt hắt sáng (không có đường tròn); trong lòng có luồng bụi sáng rút về tâm, càng gần giờ chạm càng nhanh và nóng. Mép sáng nhất đúng bằng bán kính trúng.
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled;
uniform sampler2D nhieu : filter_linear_mipmap, repeat_enable; uniform sampler2D ke : filter_linear_mipmap, repeat_enable; varying vec2 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz; }
 uniform float t = 0.0; uniform float seed = 0.0; uniform float manh = 1.0; uniform vec3 mau : source_color = vec3(1.0, 0.62, 0.22);
void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * 1.12; float g = atan(p.y, p.x) / 6.28318; float chay = t * 0.55 + t * t * 0.9; float n = textureLod(nhieu, vec2(g * 2.0 + chay * 0.35, seed), 0.0).r; float n2 = texture(nhieu, p * 0.45 + seed).r; float r = length(p) + (n2 - 0.5) * 0.045;
	vec3 e = texture(ke, wp * 0.27).rgb; float rr = r + (e.b - 0.5) * 0.10; float mep = abs(r - 0.985); float song = 0.10 + 0.90 * smoothstep(0.36, 0.66, n); float nut = smoothstep(0.05, 0.85, e.r) * 0.9 + e.g * e.g * 0.7; float soi = nut * smoothstep(1.03, 0.99, rr) * (exp(-max(0.0, 1.0 - rr) * 5.5) * (0.45 + 0.55 * song) + 0.55 * t * t); float quang = exp(-mep * 15.0) * step(r, 0.985) * (0.55 + 0.45 * song) + exp(-mep * 42.0) * step(0.985, r) * 0.20;
	float luong = textureLod(nhieu, vec2(g * 6.0 + r * 0.35, r * 0.50 + chay * 1.5 + seed), 1.0).r; float luong2 = textureLod(nhieu, vec2(g * 11.0 - r * 0.25, r * 0.85 + chay * 2.3), 1.0).r; float hut = smoothstep(0.50, 0.86, luong * 0.6 + luong2 * 0.4) * smoothstep(0.12, 0.45, r) * smoothstep(1.0, 0.80, r);
	float den = smoothstep(0.0, 0.14, t); float nong = smoothstep(0.35, 1.0, t); float a = (soi * 0.95 + quang * (0.20 + 0.26 * nong) + hut * (0.30 + 0.55 * nong)) * den * manh; float tam = exp(-r * r * 9.0) * nong * nong * 0.5 * manh; float toi = smoothstep(1.0, 0.5, r) * 0.22 * den;  // lòng sẫm nhẹ cho luồng sáng nổi trên cỏ
	float h = clamp(soi * 0.75 + hut * 0.35 + nong * 0.30 + tam * 0.3 - 0.12, 0.0, 1.0); vec3 c = mix(mau * vec3(0.85, 0.38, 0.16), mau, smoothstep(0.0, 0.45, h)); c = mix(c, vec3(1.0, 0.95, 0.80), smoothstep(0.58, 1.0, h));
	float day = smoothstep(t * 1.08, t * 1.08 - 0.30, r) * step(r, 0.985) * (0.10 + 0.12 * t) * (0.7 + 0.6 * n2) * den; a = clamp(a + tam + day, 0.0, 1.0); ALBEDO = c * a + vec3(0.10, 0.06, 0.04) * toi * (1.0 - a); ALPHA = clamp(a * 0.85 + toi * (1.0 - a), 0.0, 1.0);
}
