shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, skip_vertex_transform;
// Hạt lửa: tấm đứng quay mặt về máy quay, neo ở chân. Ảnh: R nhiệt, G ngưỡng xói, A phủ. Tô 4 dải màu, tuổi càng cao càng nguội và bị xói đứt.
uniform sampler2D tex : filter_linear_mipmap, repeat_disable; uniform sampler2D nhieu : filter_linear_mipmap, repeat_enable;
uniform vec2 rong_cao = vec2(0.5, 1.0); uniform float o_dau = 0.0; uniform float o_so = 4.0; uniform float nhiet = 1.0; uniform float meo = 0.12; uniform float xoi0 = 0.35; uniform float day = 0.25; uniform float dam = 1.0;
varying vec2 u; varying vec2 w; varying float tuoi; varying float hat; varying float mo;
void vertex() {
	vec3 c = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0)).xyz; float s = length(MODEL_MATRIX[0].xyz);
	tuoi = INSTANCE_CUSTOM.y; hat = INSTANCE_CUSTOM.z; mo = COLOR.a;
	float lat = fract(hat * 7.31) > 0.5 ? -1.0 : 1.0;
	u = vec2(lat > 0.0 ? UV.x : 1.0 - UV.x, UV.y);
	w = UV;
	float keo = 0.85 + 0.35 * fract(hat * 3.17) + 0.25 * tuoi;   // càng già càng kéo cao
	VERTEX = c + vec3(VERTEX.x * s * rong_cao.x, VERTEX.y * s * rong_cao.y * keo, day);
	NORMAL = vec3(0.0, 0.0, 1.0);
}
vec3 dau_ra(vec3 m, float a) { return m * a; }   // Godot 4.7.2 Compatibility: ALBEDO unshaded ra thẳng màn hình (đã đo bằng ô mẫu), không đổi sRGB
void fragment() {
	float n = texture(nhieu, w * vec2(0.9, 0.7) + vec2(hat, TIME * 1.35)).b - 0.5;
	float n2 = texture(nhieu, w * vec2(1.7, 1.3) + vec2(hat * 3.0, TIME * 2.1)).b - 0.5;
	vec2 q = u + vec2(n + n2 * 0.5, n2 * 0.4) * meo * (1.15 - u.y);   // gốc đứng yên hơn ngọn
	q = clamp(q, vec2(0.01), vec2(0.99));
	float o = o_dau + floor(min(hat, 0.999) * o_so);
	vec4 t = texture(tex, (vec2(mod(o, 4.0), floor(o / 4.0)) + q) / vec2(4.0, 2.0));
	float e = smoothstep(xoi0, 1.0, tuoi) * 0.95;
	float vet = texture(nhieu, w * vec2(1.6, 1.1) + vec2(hat, TIME * 1.1)).g;
	float g = mix(t.g, vet, 0.4);
	float al = t.a * smoothstep(e - 0.05, e + 0.03, g + 0.02) * mo * dam;
	float h = t.r * nhiet + 0.03 + (vet - 0.5) * 0.3 - smoothstep(0.35, 1.0, tuoi) * 0.24 - smoothstep(e + 0.15, e, g) * 0.16 * step(0.01, e);
	vec3 m = vec3(0.88, 0.24, 0.08);
	m = mix(m, vec3(1.0, 0.47, 0.07), smoothstep(0.14, 0.22, h));
	m = mix(m, vec3(1.0, 0.66, 0.13), smoothstep(0.38, 0.46, h));
	m = mix(m, vec3(1.0, 0.95, 0.74), smoothstep(0.75, 0.84, h));
	ALBEDO = dau_ra(m, al); ALPHA = al * mix(0.7, 0.94, smoothstep(0.35, 0.8, h));   // mép đỏ nửa cộng sáng: đè lên lõi không làm xỉn
}
