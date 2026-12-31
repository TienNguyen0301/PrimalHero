shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
// Suối cạn chảy qua rừng: UV.x ngang lòng suối, UV.y theo dòng (mét).
uniform vec3 deep : source_color = vec3(0.13, 0.50, 0.56);
uniform vec3 pale : source_color = vec3(0.36, 0.76, 0.76);
uniform float blend = 0.0;  // 1: hai đầu dải (COLOR.r = 0) hoà sang màu nước bên cạnh. Mặc định 0 = y như cũ
uniform vec3 deep_b : source_color = vec3(0.04, 0.17, 0.33);
uniform vec3 pale_b : source_color = vec3(0.16, 0.45, 0.62);
float h(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	float e = abs(UV.x - 0.5) * 2.0 + (n(vec2(UV.x * 2.0, UV.y * 0.9)) - 0.5) * 0.28; if (e > 0.94) discard;
	float a = n(vec2(UV.x * 5.0, UV.y * 0.8 - TIME * 1.3)); float b = n(vec2(UV.x * 9.0 + 4.0, UV.y * 1.7 - TIME * 2.0));
	float k = blend * smoothstep(0.1, 0.9, 1.0 - COLOR.r + (n(UV * vec2(4.0, 1.3)) - 0.5) * 0.5 * COLOR.r * (1.0 - COLOR.r) * 4.0); vec3 dd = mix(deep, deep_b, k); vec3 pp = mix(pale, pale_b, k);
	vec3 c = mix(dd, pp, smoothstep(0.45, 0.95, e)); c = mix(c, pp * 1.12, smoothstep(0.62, 0.70, a * 0.6 + b * 0.4));
	c = mix(c, vec3(0.90, 0.98, 0.95), smoothstep(0.80, 0.88, e + 0.05 * sin(TIME * 2.0 + UV.y * 1.5)));
	ALBEDO = c;
}
