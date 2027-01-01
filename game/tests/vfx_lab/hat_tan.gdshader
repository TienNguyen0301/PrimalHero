shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, skip_vertex_transform;
// Tàn: vệt thoi dài theo hướng bay trên màn, lõi vàng nguội dần sang đỏ, nhấp nháy.
varying float tuoi; varying float hat; varying float mo;
void vertex() {
	vec3 c = (VIEW_MATRIX * vec4(MODEL_MATRIX[3].xyz, 1.0)).xyz;
	tuoi = INSTANCE_CUSTOM.y; hat = INSTANCE_CUSTOM.z; mo = COLOR.a;
	vec2 d = (mat3(VIEW_MATRIX) * MODEL_MATRIX[1].xyz).xy; d = length(d) < 0.0001 ? vec2(0.0, 1.0) : normalize(d);
	float s = (0.6 + 0.8 * fract(hat * 9.1)) * (1.0 - tuoi * 0.5);
	vec2 p = vec2(d.y, -d.x) * VERTEX.x * 0.065 * s + d * VERTEX.y * 0.26 * s;
	VERTEX = c + vec3(p, 0.35); NORMAL = vec3(0.0, 0.0, 1.0);
}
vec3 dau_ra(vec3 m, float a) { return m * a; }   // Godot 4.7.2 Compatibility: ALBEDO unshaded ra thẳng màn hình (đã đo bằng ô mẫu), không đổi sRGB
void fragment() {
	vec2 p = UV * 2.0 - 1.0;
	float al = smoothstep(1.0, 0.55, abs(p.x) + abs(p.y)) * mo * (0.7 + 0.3 * sin(TIME * 23.0 + hat * 40.0));
	vec3 m = mix(vec3(1.0, 0.93, 0.55), vec3(1.0, 0.45, 0.08), smoothstep(0.15, 0.75, tuoi));
	ALBEDO = dau_ra(m, al); ALPHA = al;
}
