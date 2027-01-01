shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, skip_vertex_transform;
// Hạt khói: ảnh cụm có lỗ, xoay chậm, đáy nhuộm ấm lúc mới sinh, tan bằng xói.
uniform sampler2D tex : filter_linear_mipmap, repeat_disable; uniform float duc = 0.42;
varying vec2 u; varying float tuoi; varying float hat; varying float mo; varying vec2 v;
void vertex() {
	vec3 c = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0)).xyz; float s = length(MODEL_MATRIX[0].xyz);
	tuoi = INSTANCE_CUSTOM.y; hat = INSTANCE_CUSTOM.z; mo = COLOR.a;
	float g = hat * 6.283 + TIME * (hat - 0.5) * 0.9; mat2 r = mat2(vec2(cos(g), sin(g)), vec2(-sin(g), cos(g)));
	v = VERTEX.xy * 2.0;
	VERTEX = c + vec3(r * VERTEX.xy * s, -0.2);
	u = UV; NORMAL = vec3(0.0, 0.0, 1.0);
}
vec3 dau_ra(vec3 m, float a) { return m * a; }   // Godot 4.7.2 Compatibility: ALBEDO unshaded ra thẳng màn hình (đã đo bằng ô mẫu), không đổi sRGB
void fragment() {
	float o = floor(min(fract(hat * 5.7), 0.999) * 4.0);
	vec4 t = texture(tex, (vec2(mod(o, 2.0), floor(o / 2.0)) + u) / 2.0);
	float e = smoothstep(0.35, 1.0, tuoi);
	float al = t.a * smoothstep(e - 0.12, e + 0.08, t.g + 0.05) * mo * duc;
	vec3 m = mix(vec3(0.42, 0.41, 0.47), vec3(0.66, 0.64, 0.67), smoothstep(0.25, 0.75, t.r));
	m = mix(m, vec3(0.72, 0.45, 0.30), (1.0 - smoothstep(0.0, 0.4, tuoi)) * 0.65);
	ALBEDO = dau_ra(m, al); ALPHA = al;
}
