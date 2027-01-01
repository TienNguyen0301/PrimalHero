shader_type spatial;
render_mode specular_disabled;
// Bếp củi: nhận nắng hai tông như mọi vật trong game; than hồng thở chậm, đợt nóng trườn qua kẽ nứt, mỗi chỗ một nhịp.
uniform sampler2D mau : source_color, filter_linear_mipmap; uniform sampler2D than : filter_linear_mipmap; uniform sampler2D nhieu : filter_linear, repeat_enable;
uniform float k = 1.0;   // sức lửa: 0 nguội hẳn
varying vec3 wp;
void vertex() { wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	float n = texture(nhieu, wp.xz * 0.38 + vec2(TIME * 0.035, -TIME * 0.05)).r; float n2 = texture(nhieu, wp.xz * 1.1 - vec2(TIME * 0.09, TIME * 0.06)).g;
	float h = texture(than, UV).r * (0.45 + 0.75 * n + 0.30 * n2) * k;
	vec3 e = mix(vec3(0.0), vec3(0.62, 0.028, 0.002), smoothstep(0.04, 0.30, h)); e = mix(e, vec3(1.0, 0.17, 0.010), smoothstep(0.30, 0.62, h)); e = mix(e, vec3(1.0, 0.62, 0.16), smoothstep(0.66, 1.05, h));
	ALBEDO = texture(mau, UV).rgb * mix(1.0, 0.55, smoothstep(0.1, 0.5, h)); EMISSION = e * 1.15;
}
void light() { float r = min(smoothstep(0.39, 0.81, dot(NORMAL, LIGHT) * 0.5 + 0.5), ATTENUATION); DIFFUSE_LIGHT += mix(vec3(0.50, 0.42, 0.44), vec3(1.0), r) * LIGHT_COLOR / PI * (LIGHT_IS_DIRECTIONAL ? 1.0 : ATTENUATION * 0.30); }  // đèn bếp đặt ngay trên củi: bớt phần của nó kẻo đá và củi trắng bệch
