shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, skip_vertex_transform;
// Khói bếp: cụm khói (ảnh chuỗi bui.webp, đã có bóng đổ) bốc lên, nở ra, ngả theo gió, tan thành mảng chứ không mờ đều.
uniform sampler2D tex : source_color, filter_linear, repeat_disable; uniform sampler2D nhieu : filter_linear, repeat_enable;
uniform float cao = 4.2; uniform float gio = 0.8; uniform float k = 1.0; uniform float co = 1.5; uniform vec3 mau : source_color = vec3(0.62, 0.58, 0.56); uniform vec3 lua : source_color = vec3(1.0, 0.45, 0.15); uniform float so = 6.0;
varying vec2 u; varying float t; varying float o; varying float id;
float h1(float n) { return fract(sin(n * 91.345) * 47453.5453); }
void vertex() {
	float i = float(INSTANCE_ID); float f = TIME * 0.17 + i / so; float j = floor(f); t = fract(f); id = h1(i + j * 3.1);
	float y = (1.0 - pow(1.0 - t, 1.5)) * cao;
	vec3 p = vec3((id - 0.5) * 0.35 + gio * t * t * 1.9 + sin(t * 4.0 + id * 6.3) * 0.16 * t, 0.95 + y, (h1(id) - 0.5) * 0.3);
	float s = co * (0.52 + 1.25 * sqrt(t)); float r = (id - 0.5) * 2.0 + t * (id > 0.5 ? 0.7 : -0.7);
	vec2 m = mat2(vec2(cos(r), sin(r)), vec2(-sin(r), cos(r))) * VERTEX.xy * s;
	vec3 v = (VIEW_MATRIX * MODEL_MATRIX * vec4(p, 1.0)).xyz; VERTEX = vec3(v.xy + m, v.z); NORMAL = vec3(0.0, 0.0, 1.0);
	u = UV; if (id > 0.5) u.x = 1.0 - u.x; o = smoothstep(0.0, 0.14, t) * k;
}
vec3 dau_ra(vec3 m, float a) { return pow((m * a + 0.055) / 1.055, vec3(2.4)) * step(0.001, a); }  // đảo đúng phép đổi màu cuối của Compatibility: mép trong suốt không bị sẫm
void fragment() {
	float fr = floor(mix(8.0, 17.0, t)); vec4 c = texture(tex, (vec2(mod(fr, 5.0), floor(fr / 5.0)) + clamp(u, vec2(0.01), vec2(0.99))) / 5.0);
	float n = texture(nhieu, u * 0.8 + id * 3.0 + vec2(0.0, t * 0.2)).r; float mon = smoothstep(t * 1.15 - 0.22, t * 1.15 + 0.16, n);
	float a = c.a * mon * o * (0.44 - 0.20 * t); vec3 m = mau * c.r * 1.15 + lua * pow(1.0 - t, 5.0) * 0.55;
	ALBEDO = dau_ra(pow(m, vec3(0.4545)), a); ALPHA = a;  // Compatibility đổi sang sRGB sau shader: nhân độ đục trong sRGB, không thì viền khói sáng lên
}
