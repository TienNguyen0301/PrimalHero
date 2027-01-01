shader_type spatial;
render_mode unshaded, shadows_disabled, cull_back, depth_draw_never, blend_premul_alpha, fog_disabled;
// Dải khói: ống hở nở dần, nhiễu cuộn lên khoét lỗ. COLOR.r pha.
uniform sampler2D nhieu : filter_linear_mipmap, repeat_enable; uniform float duc = 0.5; uniform float nga = 0.2;
varying float mat_v;
void vertex() {
	mat_v = dot(normalize(NORMAL.xz + vec2(1e-5)), normalize(CAMERA_POSITION_WORLD.xz - MODEL_MATRIX[3].xz));
	float h = UV.y; float ph = COLOR.r * 6.283;
	float n = texture(nhieu, vec2(UV.x + COLOR.r, h * 0.9 - TIME * 0.32)).b - 0.5;
	VERTEX.xz += NORMAL.xz * n * 0.45 * h;
	VERTEX.x += sin(h * 5.0 - TIME * 1.6 + ph) * 0.22 * h - h * h * 0.5;
	VERTEX.z -= VERTEX.y * nga;
}
void fragment() {
	float h = UV.y; float mat_ = clamp(mat_v, 0.0, 1.0);
	float a = texture(nhieu, vec2(UV.x * 1.0, h * 1.1 - TIME * 0.28) + COLOR.r).g;
	float b = texture(nhieu, vec2(UV.x * 2.0, h * 1.9 - TIME * 0.41) + COLOR.r * 2.0).g;
	float al = smoothstep(0.34, 0.76, a * 0.6 + b * 0.4) * smoothstep(0.1, 0.7, mat_) * smoothstep(0.0, 0.22, h) * (1.0 - smoothstep(0.55, 1.0, h)) * duc * 1.5;
	vec3 m = mix(vec3(0.42, 0.41, 0.47), vec3(0.66, 0.64, 0.67), smoothstep(0.45, 0.75, b));
	m = mix(vec3(0.72, 0.45, 0.30), m, smoothstep(0.0, 0.45, h));
	ALBEDO = m * al; ALPHA = al;
}
