shader_type spatial;
// VÙNG ĐỌNG LẠI TRÊN ĐẤT. kieu 0: khí độc sủi · 1: hơi nước bỏng · 2: đất nóng nứt. Mép tan theo nhiễu, sáng nhẹ đúng bằng bán kính tác dụng, không có đường kẻ.
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled;
uniform sampler2D nhieu : filter_linear_mipmap, repeat_enable; uniform float a = 1.0; uniform float kieu = 0.0; uniform float seed = 0.0; uniform vec3 toi : source_color; uniform vec3 mau : source_color;
void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * 1.12; float g = TIME * 0.06; float n = texture(nhieu, p * 0.38 + vec2(seed, g)).r; float n2 = texture(nhieu, p * 0.85 + vec2(-g * 1.7, seed + g * 0.6)).r; float r = length(p) + (n - 0.5) * 0.30 + (n2 - 0.5) * 0.14;
	float trong = smoothstep(1.02, 0.66, r); float mep = exp(-pow((r - 0.86) / 0.11, 2.0)) * smoothstep(0.30, 0.66, n2); float k = 0.0; vec3 c; float al;
	if (kieu > 1.5) { float w = abs(texture(nhieu, p * 0.20 + seed * 2.0).r - 0.5) * 2.0; float w2 = abs(texture(nhieu, p * 0.42 - seed).r - 0.5) * 2.0; float o = smoothstep(0.34, 0.62, texture(nhieu, p * 0.24 + seed + 0.37).r); k = pow(1.0 - min(w * 1.3, 1.0), 8.0) + 0.45 * o * pow(1.0 - min(w2 * 1.3, 1.0), 9.0); k *= (0.70 + 0.30 * sin(TIME * 2.3 + n * 12.0)) * trong; c = mix(toi, mau, smoothstep(0.06, 0.50, k)); c = mix(c, vec3(1.0, 0.86, 0.50), smoothstep(0.60, 1.2, k)); al = trong * 0.66 + k * 0.5; c += mau * 0.10 * trong; }
	else { vec2 bp = p + (vec2(n, n2) - 0.5) * 0.5; float s1 = texture(nhieu, bp * 0.26 + vec2(seed, -g)).r; float s2 = texture(nhieu, bp * 0.26 + vec2(seed + 0.05, -g + 0.06)).r; float cuon = smoothstep(0.28, 0.74, s1); float nang = clamp(0.5 + (s1 - s2) * 3.2, 0.0, 1.0); k = cuon; c = mix(toi, mau, 0.22 + 0.34 * cuon + 0.34 * nang * cuon + mep * 0.25); al = trong * mix(0.50, 0.74, cuon) + mep * 0.20; }  // hai lần dò lệch nhau cho khói có mặt nắng, mặt tối
	al = clamp(al, 0.0, 0.86) * a * smoothstep(1.12, 1.0, length(p)); ALBEDO = c * al; ALPHA = al;
}
