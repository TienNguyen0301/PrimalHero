shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, fog_disabled;
// Ô xây trên lưng rùa: ô vuông bo góc nằm trên đất, viền sáng, hình công trình; phần đã góp dâng từ mép dưới lên.
uniform sampler2D icon : source_color, filter_linear_mipmap;
uniform vec4 rim : source_color = vec4(1.0);
uniform vec4 fill : source_color = vec4(0.22, 0.72, 0.42, 1.0);
uniform float prog = 0.0;  // 0..1
uniform float dim = 0.0;   // 1 = chưa làm được, mờ đi
uniform float glow = 0.0;  // 1 = làm được ngay, tỏa sáng nhẹ
uniform vec3 ic = vec3(0.0, 0.0, 0.6);  // chỗ đặt hình (x, y) và nửa cạnh, theo nửa ô
const float M = 1.18;
float box(vec2 p, float h, float r) { vec2 q = abs(p) - vec2(h - r); return length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - r; }
void fragment() {
	vec2 p = (UV - 0.5) * 2.0 * M; float d = box(p, 1.0, 0.24); float w = fwidth(d) + 0.003;
	float inside = 1.0 - smoothstep(-w, w, d);
	float t = mix(0.070, 0.045, dim); float band = inside * smoothstep(-t - w, -t + w, d);
	float on = step(1.0 - 2.0 * prog, p.y) * step(0.001, prog);
	vec3 c = mix(vec3(0.030, 0.036, 0.034), fill.rgb, on * 0.85); float al = inside * mix(0.62, 0.36, dim) + inside * on * 0.12;
	vec2 q = (p - ic.xy) / (ic.z * vec2(1.0, 1.12));
	if (abs(q.x) < 1.0 && abs(q.y) < 1.0) { vec4 x = texture(icon, q * 0.5 + 0.5); float k = x.a * mix(1.0, 0.6, dim); c = mix(c, x.rgb, k); al = max(al, k); }
	c = mix(c, rim.rgb, band); al = max(al, band * mix(1.0, 0.35, dim));
	float g = (1.0 - smoothstep(0.0, M - 1.0, d)) * (1.0 - inside) * glow * (0.24 + 0.16 * sin(TIME * 3.0));
	ALBEDO = mix(c, rim.rgb, g > 0.0 ? 1.0 - inside : 0.0); ALPHA = max(al, g);
}
