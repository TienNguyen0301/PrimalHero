shader_type spatial;
render_mode blend_mix, depth_draw_never, specular_disabled, shadows_disabled;
// B4X: sương trên nền làng (lưng Cụ Rùa): đóng dày từ rìa mai vào, thở theo nhịp, tan quanh mảnh đá ấm.
uniform float k = 0.0;
uniform vec2 half_size = vec2(6.7, 9.5);
uniform vec3 warm_c = vec3(0.0);
uniform float warm_r = 0.0;
uniform float breath = 0.0;
varying vec3 wp;
varying vec2 lp;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1,0)), f.x), mix(hash(i + vec2(0,1)), hash(i + vec2(1,1)), f.x), f.y);
}
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; lp = VERTEX.xz / half_size; }
float cell(vec2 p) {  // hạt tinh thể: ô nhiều cạnh, gân sáng ở mép ô, không kéo vệt như nước
	vec2 i = floor(p); vec2 f = fract(p); float a = 8.0; float b = 8.0;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 g = vec2(float(x), float(y)); vec2 o = vec2(hash(i + g), hash(i + g + 17.3));
		float d = length(g + o - f);
		if (d < a) { b = a; a = d; } else if (d < b) { b = d; }
	}
	return 1.0 - smoothstep(0.0, 0.16, b - a);
}
void fragment() {
	float n = noise(wp.xz * 0.9) * 0.55 + noise(wp.xz * 2.6) * 0.27 + noise(wp.xz * 7.5) * 0.18;
	float vein = cell(wp.xz * 3.2 + noise(wp.xz * 4.0) * 0.9) * smoothstep(0.30, 0.75, noise(wp.xz * 1.7 + 9.0));
	float r = length(lp);
	float cover = k * (0.12 + 0.80 * smoothstep(0.38, 0.98, r)) + breath * 0.04 * k;
	float a = smoothstep(0.84 - cover * 0.62, 1.00 - cover * 0.62, n);
	float fringe = smoothstep(0.76 - cover * 0.62, 0.90 - cover * 0.62, n) * vein;   // gân sương bò lấn ra ngoài mảng
	float melt = warm_r > 0.01 ? smoothstep(warm_r * 0.6, warm_r + 0.8, distance(wp.xz, warm_c.xz) + (n - 0.5) * 1.2) : 1.0;
	float spark = step(0.975, noise(wp.xz * 14.0 + floor(TIME * 2.0 + n * 7.0))) * a;
	ALBEDO = mix(vec3(0.42, 0.62, 0.80), vec3(0.86, 0.94, 1.0), clamp(vein * 0.8 + (n - 0.5), 0.0, 1.0));
	EMISSION = vec3(0.05, 0.10, 0.17) * a + vec3(spark * 0.8 * melt);
	ALPHA = clamp(a * (0.44 + 0.22 * vein + 0.12 * smoothstep(0.5, 0.9, n)) + fringe * 0.34, 0.0, 0.72) * melt * (1.0 - smoothstep(0.96, 1.04, r)) * step(0.01, k);
}
