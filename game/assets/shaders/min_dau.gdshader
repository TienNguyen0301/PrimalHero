shader_type spatial;
// DẤU ĐẤT SÁNG: đất nứt, ánh sáng thấm lên từ kẽ. kieu 0: chỗ phải tới · 1: đứng giữ, từng mảng đất sáng dần từ giữa ra theo k · 2: tầm với.
// Mép là mép của các mảng đất nên không bao giờ ra đường tròn. Kẽ nứt lấy theo toạ độ thế giới: dấu chạy thì sáng đổi kẽ, không phải tấm dán trượt.
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled;
uniform sampler2D ke : filter_linear_mipmap, repeat_enable; uniform sampler2D nhieu : filter_linear_mipmap, repeat_enable;
uniform vec3 mau : source_color = vec3(1.0, 0.74, 0.30); uniform float kieu = 0.0; uniform float k = 0.0; uniform float op = 1.0; uniform float cat = -99.0;
varying vec2 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xz; }
void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * 1.6; float r = length(p); vec3 e = texture(ke, wp * 0.27).rgb; float n = texture(nhieu, wp * 0.16 + vec2(TIME * 0.03, -TIME * 0.02)).r;
	float rr = r + (e.b - 0.5) * 0.42; float tho = 0.90 + 0.10 * sin(TIME * 2.4); float chay = 0.55 + 0.9 * smoothstep(0.34, 0.68, n);  // ánh sáng chạy trong kẽ
	float sang; float vung; float toi; float mat = 0.0;
	if (kieu < 0.5) { sang = smoothstep(1.28, 0.30, rr) * chay * tho; vung = exp(-r * r * 2.0) * 0.42 * tho; toi = smoothstep(1.35, 0.35, r) * 0.30; mat = exp(-r * r * 3.0) * 0.10; }
	else if (kieu < 1.5) {
		float trong_ = smoothstep(1.10, 1.00, rr); float f = k * 1.30; float da = smoothstep(f, f - 0.16, rr) * step(0.002, k); float moi = exp(-pow((rr - f + 0.08) * 6.0, 2.0)) * step(0.002, k) * step(k, 0.999);
		sang = trong_ * (0.15 + da * (0.55 + 0.42 * chay) + moi * 0.45); vung = exp(-r * r * 1.6) * (0.10 + 0.34 * k) * step(0.002, k); mat = trong_ * (da * (0.03 + 0.13 * e.b * e.b) + moi * 0.16); toi = smoothstep(1.25, 0.7, r) * 0.26;
	} else { float q = r + (e.b - 0.5) * 0.06; float mep = smoothstep(1.02, 0.99, q); float vao = exp(-max(0.0, 1.0 - q) * 7.5) * mep; float c = step(cat, -wp.x); sang = vao * (0.30 + 0.75 * chay) * c; vung = vao * 0.10 * c; toi = vao * 0.18 * c; mat = vao * 0.10 * smoothstep(0.5, 0.9, e.b) * c; }
	float kh = smoothstep(0.05, 0.85, e.r); float a = kh * sang * 0.80; float h = e.g * e.g * sang * 0.95; float nong = smoothstep(0.55, 1.15, e.r * sang + vung * 0.5);
	vec3 c = mix(mau * vec3(0.92, 0.70, 0.46), mau, smoothstep(0.1, 0.5, a + h)); c = mix(c, vec3(1.0, 0.975, 0.88), nong * 0.85);
	float s = clamp(a * 1.15 + h + vung + mat, 0.0, 1.0) * op; toi *= op * (1.0 - s); ALBEDO = c * s + mau * vec3(0.10, 0.055, 0.04) * toi; ALPHA = clamp(s * 0.78 + toi, 0.0, 1.0);
}
