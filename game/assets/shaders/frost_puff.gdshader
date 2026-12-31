shader_type spatial;
render_mode blend_mix, unshaded, depth_draw_never, shadows_disabled;
// B4X: làn khói lạnh Cụ Rùa thở ra, và hơi mù sát mép làng.
uniform float a = 0.0;
uniform float seed = 0.0;
float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float noise(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1,0)), f.x), mix(hash(i + vec2(0,1)), hash(i + vec2(1,1)), f.x), f.y);
}
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
	VERTEX.xy *= length(MODEL_MATRIX[0].xyz);
}
void fragment() {
	vec2 u = UV - 0.5;
	float n = noise(UV * 4.0 + seed) * 0.6 + noise(UV * 9.0 - seed) * 0.4;
	ALBEDO = vec3(0.86, 0.93, 1.0);
	ALPHA = a * smoothstep(0.5, 0.12, length(u) + (n - 0.5) * 0.28) * (0.55 + 0.6 * n);
}
