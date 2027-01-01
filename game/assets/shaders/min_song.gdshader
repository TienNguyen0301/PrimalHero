shader_type spatial;
// SÓNG XUNG KÍCH TRONG MỜ nằm trên đất: mép trước gọn, đuôi tan mềm về phía tâm, nhiễu bẻ toạ độ, rách dần. Nằm dưới chân nên không che mục tiêu.
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled;
uniform sampler2D nhieu : filter_linear_mipmap, repeat_enable; uniform float t = 0.0; uniform float seed = 0.0; uniform float manh = 1.0; uniform float mem = 0.0; uniform vec3 c1 : source_color = vec3(1.0, 0.80, 0.42); uniform vec3 c2 : source_color = vec3(0.86, 0.42, 0.16);
void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * 1.12; vec4 n0 = texture(nhieu, p * 0.45 + seed); vec2 q = p + (n0.ra - 0.5) * 0.10 * (0.4 + t); float r = length(q); vec2 d = q / max(r, 0.001); float R = 0.10 + 0.88 * (1.0 - pow(1.0 - t, 2.6));
	float soi = texture(nhieu, d * 0.62 + seed * 1.7 + vec2(r * 0.22 - t * 0.30)).r; float soi2 = texture(nhieu, d * 1.7 - seed + vec2(r * 0.5 - t * 0.8)).g; float x = (R - r);  // >0: phía trong vành
	float day = mix(0.16, 0.055, t) * (1.0 + 2.2 * mem); float vanh = smoothstep(-0.018 - 0.10 * mem, 0.006 + 0.10 * mem, x) * exp(-max(x, 0.0) / (day * (0.45 + 0.9 * soi))); float soi_trong = smoothstep(0.0, 0.04, x) * exp(-max(x, 0.0) / (day * 2.6)) * (0.10 + 1.3 * soi2) * 0.20; float mep = exp(-abs(x) * 70.0) * (0.35 + 0.65 * soi) * (1.0 - mem);  // mem 1: luồng bụi lăn, không có đường mép (đòn thường); 0: sóng của kỹ năng
	float rach = smoothstep(t * 1.15 - 0.75, t * 1.15 - 0.15, soi * 0.75 + 0.25 * n0.r); float a = (vanh * 0.62 + soi_trong + mep * 0.80) * rach * pow(1.0 - t, 0.85) * manh; a *= smoothstep(1.11, 1.0, r);
	vec3 c = mix(c2, c1, clamp(vanh * 0.8 + mep * 0.5 - t * 0.35, 0.0, 1.0)); c = mix(c, vec3(1.0, 0.97, 0.88), clamp(mep * 1.1 * (1.0 - t * 1.2), 0.0, 0.9)); a = clamp(a, 0.0, 1.0); ALBEDO = c * a; ALPHA = a * 0.86;
}
