shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, skip_vertex_transform;
// Tàn lửa: mỗi hạt tự bay trong shader, không tốn CPU. Bốc nhanh rồi chậm, lượn theo gió, nguội từ vàng sang đỏ rồi tắt.
uniform float cao = 3.0; uniform float rong = 0.35; uniform float gio = 0.3; uniform float k = 1.0; uniform float co = 0.07;
varying vec3 c; varying float a; varying vec2 u;
float h1(float n) { return fract(sin(n * 91.345) * 47453.5453); }
vec3 duong(float i, float j, float t, float z) {
	float an = h1(i + j * 7.1) * 6.283; float r = rong * sqrt(h1(i * 3.3 + j));
	float y = (1.0 - pow(1.0 - t, 1.7)) * cao * (0.45 + 0.75 * h1(i * 5.7 + j * 2.0));
	return vec3(cos(an) * r + sin(t * (5.0 + 5.0 * z) + an) * 0.22 * t + gio * t * t * 1.3, 0.25 + y, sin(an) * r + cos(t * (4.0 + 4.0 * z) + an) * 0.16 * t);
}
void vertex() {
	float i = float(INSTANCE_ID); float z = h1(i * 1.7); float spd = 0.38 + 0.55 * h1(i * 2.9); float f = TIME * spd + z * 9.0; float j = floor(f); float t = fract(f);
	float con = step(h1(i * 8.1 + j), clamp(k * 0.85, 0.0, 1.0));
	vec3 p = duong(i, j, t, z); vec3 p2 = duong(i, j, min(1.0, t + 0.035), z);
	vec3 v0 = (VIEW_MATRIX * MODEL_MATRIX * vec4(p, 1.0)).xyz; vec3 v1 = (VIEW_MATRIX * MODEL_MATRIX * vec4(p2, 1.0)).xyz;
	vec2 d = v1.xy - v0.xy; float l = length(d); d = l > 0.0005 ? d / l : vec2(0.0, 1.0);
	float s = co * (0.45 + 0.9 * h1(i * 4.3 + j)) * smoothstep(0.0, 0.06, t) * (1.0 - t * 0.55) * con;
	vec2 m = vec2(-d.y, d.x) * VERTEX.x * s + d * VERTEX.y * (s + min(l, 0.10));
	VERTEX = vec3(v0.xy + m, v0.z); NORMAL = vec3(0.0, 0.0, 1.0); u = UV * 2.0 - 1.0;
	float nhay = 0.75 + 0.25 * sin(TIME * 23.0 + i * 2.4);
	c = mix(vec3(1.0, 0.72, 0.26), vec3(0.85, 0.10, 0.02), smoothstep(0.15, 0.9, t)) * nhay; a = (1.0 - smoothstep(0.62, 1.0, t)) * con;
}
void fragment() { float r = length(u); float m = smoothstep(1.0, 0.35, r); ALBEDO = (c * m + vec3(1.0, 0.8, 0.5) * smoothstep(0.45, 0.0, r) * 0.7) * a; ALPHA = m * a * 0.35; }
