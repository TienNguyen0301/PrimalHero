shader_type spatial;
// HẠT MỊN, tính trọn trên GPU: CPU chỉ ghi một lần lúc sinh, vị trí mọi khung suy ra từ tuổi bằng công thức kín. Chạy được trên Compatibility và WebGL2
// (không cần GPUParticles, emit_particle, trail của engine). Một lượt vẽ cho mọi tia, tàn, hạt năng lượng trong trận.
// Cột ma trận của hạt là DỮ LIỆU: X vận tốc đầu (kiểu 2: độ lệch so với tâm hút) · Y (giờ sinh, đời, cỡ) · Z (cản gió, rơi, độ kéo dài) · gốc: chỗ sinh.
// COLOR rgb màu thân, a cường độ · CUSTOM (kiểu, ngẫu nhiên, cuộn xoáy, xoáy quanh tâm). Kiểu: 0 tia kim, 1 hạt tròn mềm, 2 bị hút về tâm.
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, skip_vertex_transform;
uniform float gio = 0.0;
varying vec2 u; varying vec4 mau; varying vec3 tt;  // tt: tuổi 0..1, kiểu, tỉ lệ dài/rộng
vec3 xoay(vec3 v, float a) { float c = cos(a); float s = sin(a); return vec3(c * v.x + s * v.z, v.y, -s * v.x + c * v.z); }
vec3 cuon(vec3 p, float t, float s) { return vec3(sin(p.y * 2.3 + t * 2.1 + s * 17.0) + 0.5 * sin(p.z * 4.1 - t * 3.3 + s * 5.0), 0.6 * sin(p.x * 2.7 + t * 1.7 + s * 29.0), cos(p.x * 2.1 - t * 1.9 + s * 11.0) + 0.5 * sin(p.y * 3.7 + t * 2.9 + s * 23.0)); }
vec3 o_dau(vec3 g, vec3 v, float a, float d, float k, float r, vec4 c) {
	if (c.x > 1.5) { float x = clamp(a / d, 0.0, 1.0); float e = 1.0 - pow(x, 2.2); return g + xoay(v, c.w * (1.0 - e * e)) * e + cuon(v, a, c.y) * c.z * x * (1.0 - x); }
	float e = (1.0 - exp(-k * a)) / max(k, 0.001); vec3 p = g + v * e; p.y -= 0.5 * r * a * a; p += cuon(g + v * 0.1, a, c.y) * c.z * a; if (c.w != 0.0) p = g + xoay(p - g, c.w * a);
	if (p.y < 0.04) p.y = 0.04 + (0.04 - p.y) * 0.28 * exp(-a * 3.0);  // chạm đất: nảy rất nhẹ rồi nằm lại
	return p;
}
void vertex() {
	vec3 g = MODEL_MATRIX[3].xyz; vec3 v = MODEL_MATRIX[0].xyz; vec3 y = MODEL_MATRIX[1].xyz; vec3 z = MODEL_MATRIX[2].xyz; vec4 c = INSTANCE_CUSTOM; float a = gio - y.x; float d = y.y; u = UV * 2.0 - 1.0; mau = COLOR; NORMAL = vec3(0.0, 0.0, 1.0);
	float x = a / max(d, 0.001); tt = vec3(x, c.x, 1.0);
	if (a < 0.0 || x >= 1.0 || d <= 0.0) { VERTEX = vec3(0.0, 0.0, 9999.0); }
	else {
		vec3 p1 = o_dau(g, v, a, d, z.x, z.y, c); vec3 p0 = o_dau(g, v, max(0.0, a - 0.012), d, z.x, z.y, c); vec3 q1 = (VIEW_MATRIX * vec4(p1, 1.0)).xyz; vec3 q0 = (VIEW_MATRIX * vec4(p0, 1.0)).xyz; vec3 w = (q1 - q0) / max(0.001, min(a, 0.012));
		float s = y.z * (c.x > 1.5 ? smoothstep(0.0, 0.25, x) * (1.0 - 0.55 * x) : smoothstep(0.0, 0.04, x) * pow(1.0 - x, c.x < 0.5 ? 0.45 : 0.30));
		vec2 h = length(w.xy) > 0.05 ? normalize(w.xy) : vec2(1.0, 0.0); float dai = max(1.0, z.z * length(w.xy) / max(y.z * 2.0, 0.001)); if (c.x < 0.5) dai = max(dai, mix(1.0, 3.6, smoothstep(0.6, 3.0, length(w.xy)))); if (c.x > 0.5 && c.x < 1.5) dai = 1.0 + 0.35 * min(1.0, length(w.xy) * 0.3); tt.z = dai;
		VERTEX = q1 + vec3(h * (u.x - (dai > 1.3 ? 0.9 : 0.0)) * s * dai + vec2(-h.y, h.x) * u.y * s, 0.06);
		mau.a *= smoothstep(0.0, 0.10, p1.y + 0.06) * (0.72 + 0.28 * sin(gio * (31.0 + 23.0 * c.y) + c.y * 40.0));  // lấp lánh lệch nhịp từng hạt
	}
}
float lanh(vec3 m) { return max(smoothstep(0.19, 0.26, m.b - m.r), smoothstep(0.10, 0.18, m.g - m.r)); }  // 1: màu lạnh, độc
vec3 nhiet(vec3 m, float h) { // h 1 trắng ngà → 0 nguội: màu đậm dần và ngả ấm, không chỉ tối đi
	float l = max(step(m.r, m.b), lanh(m)); vec3 n = m * mix(mix(vec3(0.80, 0.30, 0.10), vec3(0.30, 0.42, 0.55), l), mix(mix(vec3(1.0, 0.68, 0.34), vec3(0.70, 0.85, 0.95), l), vec3(1.0), smoothstep(0.22, 0.5, h)), smoothstep(0.0, 0.24, h)); return mix(n, vec3(1.0, 0.985, 0.90), smoothstep(0.50, 0.92, h)); }
void fragment() {
	float x = tt.x; float sang; float loi;
	if (tt.z > 1.3) { // tia kim: đầu sáng, đuôi thuôn về không, lõi mảnh nằm trong quầng
		float t = u.x * 0.5 + 0.5; float be = pow(t, 1.35) * (1.0 - smoothstep(0.90, 1.0, t)); float r = abs(u.y) / max(be, 0.004); loi = exp(-r * r * 26.0) * be; float quang = exp(-r * r * 4.2) * be * (1.0 - smoothstep(0.75, 1.0, abs(u.y))); sang = loi + quang * 0.60; loi *= 1.15 * pow(t, 0.7);
	} else { float r2 = dot(u, u); float mep = max(0.0, 1.0 - r2); loi = exp(-r2 * 34.0); sang = loi + (exp(-r2 * 8.0) * 0.55 + exp(-r2 * 2.4) * 0.16) * mep * mep; }
	float h = clamp(loi * 1.25 + (1.0 - x) * 0.46 - 0.10, 0.0, 1.0); h *= 0.55 + 0.45 * mau.a; float a = min(1.0, sang * 1.25) * mau.a * (1.0 - smoothstep(0.55, 1.0, x)); vec3 c = nhiet(mau.rgb, h);
	ALBEDO = c * a; ALBEDO *= 1.0; ALPHA = clamp(a * mix(0.80, 0.95, loi), 0.0, 1.0);  // nền cỏ ban ngày rất sáng: cộng sáng thì vàng ngả xanh, nên quầng phải phủ gần kín
}
