shader_type spatial;
// TINH THỂ BĂNG: gai lục giác 3D mọc vọt lên rồi vỡ, tính trọn trên GPU như min_hat. Đục (không trộn màu): chiều sâu giả bằng viền sáng, vân trong lòng và ánh nắng theo mặt.
// Cột X hướng × cao (m) · Y (giờ sinh, đời, bề ngang) · Z (hạt giống, góc xoay, 0) · COLOR màu băng. Lưới: y 0..1 dọc gai, xz bán kính 0,5.
render_mode unshaded, shadows_disabled, cull_back, fog_disabled, skip_vertex_transform;
uniform float gio = 0.0; uniform sampler2D nhieu : filter_linear_mipmap, repeat_enable;
varying vec3 wn; varying vec3 wp; varying vec4 mau; varying vec3 q;  // q: dọc gai, tuổi 0..1, giây từ lúc mọc
void vertex() {
	vec3 g = MODEL_MATRIX[3].xyz; vec3 v = MODEL_MATRIX[0].xyz; vec3 y = MODEL_MATRIX[1].xyz; vec3 z = MODEL_MATRIX[2].xyz; float a = gio - y.x; float x = a / max(y.y, 0.001); mau = COLOR; q = vec3(VERTEX.y, x, a); wn = vec3(0.0, 1.0, 0.0); wp = g;
	if (a < 0.0 || x >= 1.0 || y.y <= 0.0) { VERTEX = vec3(0.0, 0.0, 9999.0); }
	else {
		float h = length(v); vec3 up = v / max(h, 0.001); vec3 s = normalize(cross(up, vec3(0.13, 0.05, 1.0))); vec3 f = cross(s, up); float c = cos(z.y); float n = sin(z.y); vec2 p = vec2(c * VERTEX.x - n * VERTEX.z, n * VERTEX.x + c * VERTEX.z); vec2 m = vec2(c * NORMAL.x - n * NORMAL.z, n * NORMAL.x + c * NORMAL.z);
		float moc = 1.0 - pow(1.0 - clamp(a / 0.085, 0.0, 1.0), 3.0); moc *= 1.0 + 0.16 * max(0.0, 1.0 - abs(a - 0.10) / 0.06); float tan_ = 1.0 - smoothstep(0.80, 1.0, x); float w = y.z * (0.35 + 0.65 * moc) * (0.45 + 0.55 * tan_);
		wp = g + s * p.x * w + f * p.y * w + up * VERTEX.y * h * moc * (0.35 + 0.65 * tan_); wn = normalize(s * m.x + f * m.y + up * NORMAL.y); VERTEX = (VIEW_MATRIX * vec4(wp, 1.0)).xyz;
	}
	NORMAL = vec3(0.0, 0.0, 1.0);
}
void fragment() {
	vec3 N = normalize(wn); vec3 V = normalize(CAMERA_POSITION_WORLD - wp); vec3 L = normalize(vec3(-0.45, 0.75, 0.5)); float n = texture(nhieu, vec2(wp.x + wp.z, wp.y * 0.8) * 0.55 + mau.a).r; float n2 = texture(nhieu, vec2(wp.x - wp.z * 0.7, wp.y * 1.7) * 1.3).r;
	if (q.y > 0.72 && n * 0.6 + n2 * 0.4 < smoothstep(0.72, 1.0, q.y) * 0.95) discard;
	float d = 0.5 + 0.5 * dot(N, L); float r = pow(1.0 - clamp(dot(N, V), 0.0, 1.0), 2.2); float s = pow(max(dot(reflect(-L, N), V), 0.0), 18.0); float van = smoothstep(0.56, 0.72, n * 0.55 + n2 * 0.45);
	vec3 sau = mau.rgb * vec3(0.16, 0.44, 0.66); vec3 c = mix(sau, mau.rgb * vec3(0.72, 0.94, 1.0), d * 0.72 + 0.22 * q.x); c = mix(c, vec3(0.93, 0.985, 1.0), van * 0.35 + smoothstep(0.55, 1.0, q.x) * 0.38); c += mau.rgb * r * 0.50 + vec3(s * 0.85); c *= mix(0.62, 1.0, smoothstep(0.0, 0.25, q.x));
	c = mix(c, vec3(1.0), (1.0 - smoothstep(0.03, 0.13, q.z)) * 0.75); ALBEDO = min(c, vec3(1.0));
}
