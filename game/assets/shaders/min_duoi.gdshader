shader_type spatial;
// ĐUÔI LAO XUỐNG (hình chính lúc bay): một tấm quay về máy, đầu ôm vật, đuôi vuốt ngược hướng bay. Vật đục nằm giữa nên viền sáng hiện quanh vật như ánh ven.
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, skip_vertex_transform;
uniform sampler2D nhieu : filter_linear_mipmap, repeat_enable; uniform float gio = 0.0; uniform vec3 duoi = vec3(0.0, 3.0, 0.0); uniform float rong = 0.9; uniform float manh = 1.0; uniform float lech = 0.0; uniform float nong = 1.0; uniform vec3 mau : source_color = vec3(1.0, 0.58, 0.18);
varying vec2 u;
float lanh(vec3 m) { return max(smoothstep(0.19, 0.26, m.b - m.r), smoothstep(0.10, 0.18, m.g - m.r)); }  // 1: màu lạnh, độc
void vertex() { vec3 o = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0)).xyz; vec3 d = (VIEW_MATRIX * vec4(duoi, 0.0)).xyz; float l = max(length(d.xy), 0.001); vec2 h = d.xy / l; u = vec2(UV.x * 2.0 - 1.0, 1.0 - UV.y); float y = mix(-rong, l, u.y); VERTEX = o + vec3(h * y + vec2(-h.y, h.x) * u.x * rong, 0.0); u.y = y / max(l, rong); NORMAL = vec3(0.0, 0.0, 1.0); }
void fragment() {
	float y = u.y; float n = texture(nhieu, vec2(u.x * 0.30 + 0.3 + lech, y * 0.55 - gio * 2.4)).r; float n2 = texture(nhieu, vec2(u.x * 0.85 + lech, y * 1.1 - gio * 4.2)).r; float x = u.x + (n - 0.5) * 0.55 * smoothstep(0.0, 0.5, y);
	float be = y < 0.0 ? 1.0 : pow(max(0.0, 1.0 - y), 0.75); float r = y < 0.0 ? length(vec2(u.x, y * 2.2)) : abs(x) / max(be, 0.03); float than = exp(-r * r * 3.4) * (1.0 - smoothstep(0.8, 1.0, abs(u.x))); float loi = exp(-r * r * 16.0);
	float rach = smoothstep(y * 1.15 - 0.45, y * 1.15 + 0.10, n * 0.6 + n2 * 0.4); float a = clamp((than * 0.85 + loi * 0.5) * rach * (1.0 - smoothstep(0.55, 1.0, y)) * manh, 0.0, 1.0); float h = clamp(loi * 0.75 + than * 0.35 - max(y, 0.0) * 0.85 + (n2 - 0.5) * 0.4, 0.0, 1.0);
	vec3 c = mix(mau * mix(mix(vec3(0.80, 0.68, 0.55), vec3(0.82, 0.26, 0.10), nong), vec3(0.45, 0.66, 0.70), lanh(mau)), mau, smoothstep(0.05, 0.40, h)); c = mix(c, mix(vec3(1.0, 0.88, 0.56), mix(mau, vec3(1.0), 0.45), lanh(mau)), smoothstep(0.42, 0.72, h)); c = mix(c, vec3(1.0, 0.985, 0.93), smoothstep(0.74, 1.0, h)); ALBEDO = c * a; ALPHA = a * 0.90;
}
