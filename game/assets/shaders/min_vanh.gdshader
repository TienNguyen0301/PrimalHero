shader_type spatial;
// VƯƠNG MIỆN NĂNG LƯỢNG (hình chính của cú nện): mặt loe 3D bung từ chân vật nặng, các lưỡi sáng dài ngắn khác nhau theo nhiễu, rách dần từ ngọn xuống.
// Lưới: UV.x quanh vòng, UV.y từ chân (0) lên ngọn (1). t 0..1
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled;
uniform sampler2D nhieu : filter_linear_mipmap, repeat_enable; uniform float t = 0.0; uniform float seed = 0.0; uniform float manh = 1.0; uniform vec3 mau : source_color = vec3(1.0, 0.58, 0.18); uniform float cao = 0.8; uniform float nong = 1.0;
varying vec2 u;
float lanh(vec3 m) { return max(smoothstep(0.19, 0.26, m.b - m.r), smoothstep(0.10, 0.18, m.g - m.r)); }  // 1: màu lạnh, độc
void vertex() {
	u = UV; float e = 1.0 - pow(1.0 - t, 3.2); float w = UV.x * 6.2832; float lo = textureLod(nhieu, vec2(UV.x * 2.0 + seed, seed * 3.0), 2.0).a; float v = UV.y; float dai = e * (0.62 + 0.75 * lo);
	float r = 0.29 + 0.08 * e + v * dai * (0.42 + 0.58 * v); float y = cao * dai * sin(min(v, 1.0) * 1.9) * (1.0 - 0.45 * t); VERTEX = vec3(cos(w) * r, y, sin(w) * r);
}
void fragment() {
	float n = texture(nhieu, vec2(u.x * 3.0 + seed, u.y * 0.55 - t * 0.9 + seed)).r; float s = texture(nhieu, vec2(u.x * 7.0 - seed, u.y * 0.35 - t * 1.4)).r; float n2 = n * 0.65 + s * 0.35;
	float luoi = u.y + (0.5 - n2) * 1.35; float cat = mix(1.02, 0.10, pow(t, 1.25)); float a = smoothstep(cat, cat - 0.46, luoi) * smoothstep(0.0, 0.22, u.y) * (1.0 - smoothstep(0.80, 1.0, u.y)); a *= 1.0 - smoothstep(0.72, 1.0, t);
	float h = clamp((cat - luoi) * 1.25 + 0.10 - t * 0.55, 0.0, 1.0); vec3 c = mix(mau * mix(mix(vec3(0.74, 0.66, 0.58), vec3(0.72, 0.50, 0.42), nong), vec3(0.42, 0.62, 0.68), lanh(mau)), mau, smoothstep(0.05, 0.42, h)); c = mix(c, mix(vec3(1.0, 0.86, 0.52), mix(mau, vec3(1.0), 0.45), lanh(mau)), smoothstep(0.42, 0.70, h)); c = mix(c, vec3(1.0, 0.985, 0.92), smoothstep(0.72, 1.0, h));
	a = clamp(a * manh * (0.72 + 0.5 * n), 0.0, 1.0); ALBEDO = c * a; ALPHA = a * mix(0.88, 0.62, smoothstep(0.5, 1.0, h));
}
