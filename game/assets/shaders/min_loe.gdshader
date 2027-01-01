shader_type spatial;
// LOÉ VA CHẠM: lõi cháy, hào quang mềm, tia nan hoa mịn theo nhiễu. kieu 0: quay mặt về máy · 1: hắt sáng trên đất.
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, skip_vertex_transform;
uniform sampler2D nhieu : filter_linear_mipmap, repeat_enable; uniform float t = 0.0; uniform float seed = 0.0; uniform float manh = 1.0; uniform float dat = 0.0; uniform float nguoc = 0.0; uniform float day = 0.15; uniform float toi = 0.0; uniform vec3 mau : source_color = vec3(1.0, 0.66, 0.26);
varying vec2 u;
float lanh(vec3 m) { return max(smoothstep(0.19, 0.26, m.b - m.r), smoothstep(0.10, 0.18, m.g - m.r)); }  // 1: màu lạnh, độc
void vertex() { u = UV * 2.0 - 1.0; float s = length(MODEL_MATRIX[0].xyz); vec3 o = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0)).xyz; VERTEX = dat > 0.5 ? (VIEW_MATRIX * MODEL_MATRIX * vec4(VERTEX.x, 0.0, -VERTEX.y, 1.0)).xyz : o * (1.0 - min(0.4, day * s / length(o))) + vec3(VERTEX.xy * s, 0.0); NORMAL = vec3(0.0, 0.0, 1.0); }
void fragment() {
	if (toi > 0.5) { float rr = length(u) + (texture(nhieu, u * 0.55 + seed).r + texture(nhieu, u.yx * 0.9 - seed).r - 1.0) * 0.26; float aa = smoothstep(0.92, 0.25, rr) * smoothstep(1.0, 0.8, length(u)) * manh * (1.0 - smoothstep(0.45, 1.0, t)); ALBEDO = mau * aa; ALPHA = aa; } else {
	float r = length(u); vec2 d = u / max(r, 0.001); float e = nguoc > 0.5 ? t * t * (1.0 - smoothstep(0.92, 1.0, t)) : pow(1.0 - t, 2.0); float mep = smoothstep(1.0, 0.55, r); float a; float loi;
	if (dat > 0.5) { float n = texture(nhieu, u * 0.5 + seed).r; a = exp(-r * r * 4.2) * (0.55 + 0.75 * n) * e * mep; loi = exp(-r * r * 22.0) * e * 0.35; }
	else { float n = texture(nhieu, d * 0.55 + seed).r; float n2 = texture(nhieu, d * 1.6 - seed + t * 0.15).r; float dai = 0.16 + 0.95 * pow(smoothstep(0.42, 0.95, n * 0.6 + n2 * 0.5), 1.4); float tia = exp(-r / (dai * 0.34)) * smoothstep(0.0, 0.10, r) * smoothstep(0.35, 0.75, n2);
		loi = exp(-r * r * (nguoc > 0.5 ? mix(120.0, 15.0, t * t) : mix(34.0, 90.0, t))) * (nguoc > 0.5 ? smoothstep(0.0, 0.5, t) * (1.0 - smoothstep(0.95, 1.0, t)) : sqrt(e)); a = loi * 1.25 + exp(-r * r * 9.0) * 0.55 * e + exp(-r * 3.2) * 0.30 * e + tia * 1.2 * (nguoc > 0.5 ? e * 0.5 : pow(1.0 - t, 1.3)); a *= mep; }
	a = clamp(a * manh, 0.0, 1.0); vec3 c = mix(mau * mix(mix(vec3(1.0, 0.56, 0.26), vec3(0.45, 0.62, 0.78), step(mau.r, mau.b)), vec3(0.45, 0.68, 0.60), lanh(mau)), mau, smoothstep(0.10, 0.55, a)); c = mix(c, vec3(1.0, 0.98, 0.91), smoothstep(0.22, 1.25, loi + a * 0.35)); ALBEDO = c * a; ALPHA = a * (dat > 0.5 ? 0.35 : mix(0.72, 0.95, loi));
	}
}
