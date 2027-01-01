shader_type spatial;
// NỨT ĐẤT CÓ NHIỆT: khe tối thật, lòng khe sáng rồi nguội dần trắng → vàng → cam → đỏ sẫm → than; nứt lan từ tâm ra.
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled;
uniform sampler2D tex : filter_linear_mipmap, repeat_disable; uniform float t = 0.0; uniform float a_dau = 0.0; uniform float lan = 1.0; uniform float nong = 1.0; uniform vec3 mau : source_color = vec3(1.0, 0.56, 0.18);
void fragment() {
	vec3 k = texture(tex, UV).rgb; float r = length(UV * 2.0 - 1.0); float mo = smoothstep(0.0, 0.10, lan - r); float khe = smoothstep(0.30 + 0.26 * r, 0.62 + 0.24 * r, k.r) * mo; float h = nong * pow(1.0 - t, 1.6) * (0.55 + 0.9 * k.b) * (1.15 - 0.55 * r) * mo; float con = 1.0 - smoothstep(0.72, 1.0, t + (k.b - 0.5) * 0.25);
	vec3 c = mix(vec3(0.16, 0.10, 0.065), mau * vec3(0.74, 0.44, 0.24), smoothstep(0.06, 0.28, h)); c = mix(c, mau, smoothstep(0.26, 0.55, h)); c = mix(c, vec3(1.0, 0.94, 0.72), smoothstep(0.62, 1.05, h)); float q = k.g * k.g * h * 0.62 * (1.0 - khe);  // quầng hắt quanh khe
	float vien = smoothstep(0.10, 0.34, k.r) * (1.0 - khe) * mo * 0.40; float a = khe * mix(0.62, 0.92, smoothstep(0.05, 0.3, h)) * con; ALBEDO = c * a + mau * vec3(1.0, 0.62, 0.38) * q * con; ALPHA = clamp(a + vien * con + q * 0.25, 0.0, 1.0);
}
