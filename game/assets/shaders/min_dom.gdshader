shader_type spatial;
// Đốm sáng bốc lên khỏi dấu đất, và vài làn hơi sáng đứng. Một lượt vẽ: chỗ đứng tính trong shader. INSTANCE_CUSTOM: pha, góc, bán kính, 0 đốm / 1 làn hơi.
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled, skip_vertex_transform;
uniform vec3 mau : source_color = vec3(1.0, 0.74, 0.30); uniform float op = 1.0; uniform float cao = 1.5;
varying vec2 u; varying float al; varying float la;
void vertex() {
	u = UV * 2.0 - 1.0; la = INSTANCE_CUSTOM.w; vec3 o = MODEL_MATRIX[3].xyz; float s = length(MODEL_MATRIX[0].xyz); float ph = INSTANCE_CUSTOM.x; float g = INSTANCE_CUSTOM.y * 6.28318; float r = INSTANCE_CUSTOM.z * s;
	if (la < 0.5) { float q = fract(TIME * (0.24 + 0.16 * ph) + ph * 7.3); g += q * 1.3; r *= 1.0 - 0.45 * q; vec3 w = o + vec3(cos(g) * r, 0.08 + q * cao, sin(g) * r); float z = 0.052 * (0.55 + fract(ph * 5.7)) * smoothstep(0.0, 0.18, q) * smoothstep(1.0, 0.55, q); al = 1.0; VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz + vec3(VERTEX.xy * z, 0.0); }
	else { float q = 0.5 + 0.5 * sin(TIME * (0.8 + ph) + ph * 6.28); vec3 w = o + vec3(cos(g) * r + VERTEX.x * (0.16 + 0.10 * ph) * s, (VERTEX.y + 1.0) * 0.5 * cao * (0.8 + 0.5 * ph), sin(g) * r); al = 0.10 + 0.16 * q; VERTEX = (VIEW_MATRIX * vec4(w, 1.0)).xyz; }
	NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	float a; vec3 c;
	if (la < 0.5) { float r = length(u); a = exp(-r * r * 5.0) * smoothstep(1.0, 0.7, r); c = mix(mau, vec3(1.0, 0.98, 0.90), smoothstep(0.35, 0.95, a)); }
	else { float h = UV.y; a = exp(-u.x * u.x * 4.5) * smoothstep(1.0, 0.6, abs(u.x)) * h * h * smoothstep(1.0, 0.90, h) * al * 2.0; c = mix(mau, vec3(1.0, 0.95, 0.82), 0.35); }
	a *= op; ALBEDO = c * a; ALPHA = a * 0.55;
}
