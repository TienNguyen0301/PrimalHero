shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, skip_vertex_transform;
// Hai hình có hướng dùng chung một lượt vẽ. Trục X của hạt = hướng (độ dài là bề dài), trục Y = bề ngang.
// CUSTOM = (tuổi 0..1, số ngẫu nhiên, mức nóng, kiểu): kiểu 0 vết toé ở chỗ trúng, 1 vệt khí sau đạn.
uniform sampler2D nhieu : filter_linear, repeat_enable;
varying vec2 u; varying vec4 cu; varying vec4 co;
void vertex() {
	cu = INSTANCE_CUSTOM; co = COLOR; u = UV * 2.0 - 1.0; u.y = -u.y;
	vec3 o = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0)).xyz; vec3 x = (VIEW_MATRIX * vec4(MODEL_MATRIX[0].xyz, 0.0)).xyz; float l = length(x); float w = length(MODEL_MATRIX[1].xyz);
	vec2 d = length(x.xy) > 0.001 ? normalize(x.xy) : vec2(1.0, 0.0);
	if (cu.w < 0.5) x = vec3(d * max(length(x.xy), l * 0.72), 0.0);  // vết toé không bị lép khi đòn hướng vào máy quay
	VERTEX = o + x * VERTEX.x + vec3(-d.y, d.x, 0.0) * w * VERTEX.y + vec3(0.0, 0.0, 0.25); NORMAL = vec3(0.0, 0.0, 1.0);
}
vec3 dau_ra(vec3 m, float a) { return pow((m * a + 0.055) / 1.055, vec3(2.4)) * step(0.001, a); }  // đảo đúng phép đổi màu cuối của Compatibility: mép trong suốt không bị sẫm
void fragment() {
	float t = cu.x; float s = cu.y * 7.0; float a; vec3 c;
	if (cu.w < 0.5) {
		vec2 p = vec2(u.x + 0.62, u.y * 1.05); float r = length(p) / 1.62; float g = atan(p.y, p.x);
		float n = texture(nhieu, vec2(g * 0.20 + s, 0.13 + t * 0.06)).g; float n2 = texture(nhieu, vec2(g * 0.5 - s, r * 0.45 - t * 0.5)).r;
		float mo = pow(max(0.0, cos(g * 0.58)), 1.6);                                  // xoè về phía trước, lùi sau rất ít
		float voi = 0.02 + (0.20 + 0.95 * n * n) * mo * (0.60 + 0.40 * smoothstep(0.0, 0.30, t));  // vài nhánh to, dài ngắn khác nhau
		float trong = smoothstep(0.15, 1.0, t) * voi * 1.05;                           // rỗng dần từ trong ra: toé xong là bay đi
		float rr = r + (n2 - 0.5) * 0.22 * smoothstep(0.0, 0.3, r); a = (1.0 - smoothstep(voi * 0.80, voi, rr)) * smoothstep(trong - 0.06, trong + 0.05, rr + 0.02) * step(0.03, mo);
		float nong = clamp(1.0 - r / max(voi, 0.02) * 0.75 - t * 0.9, 0.0, 1.0) * cu.z;
		c = mix(co.rgb, vec3(1.0, 0.95, 0.80), smoothstep(0.30, 0.62, nong)); a *= co.a * (1.0 - smoothstep(0.80, 1.0, t));
	} else {
		float x = u.x * 0.5 + 0.5; float be = pow(x, 1.3) * (1.0 - smoothstep(0.93, 1.0, x));   // đuôi nhọn, đầu đầy
		float n = texture(nhieu, vec2(x * 0.5 - s - t * 0.3, u.y * 0.22 + s)).g; float y = abs(u.y + (n - 0.5) * 0.5 * (1.0 - x));
		a = (1.0 - smoothstep(be * 0.3, be + 0.001, y)) * smoothstep(0.18, 0.55, n + x * 0.55 - t * 0.9) * co.a * (1.0 - t);
		c = mix(co.rgb, vec3(1.0, 0.97, 0.88), smoothstep(0.55, 0.0, y / max(be, 0.01)) * cu.z);
	}
	ALBEDO = dau_ra(pow(max(c, vec3(0.0)), vec3(0.4545)), a); ALPHA = a;
}
