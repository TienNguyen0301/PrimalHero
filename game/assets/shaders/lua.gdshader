shader_type spatial;
render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled;
// Ngọn lửa: nhiễu trôi lên bẻ cong một bóng giọt nước, càng lên cao càng đứt thành lưỡi. Gốc đặc và sáng, ngọn mảnh và đỏ.
uniform sampler2D nhieu : filter_linear, repeat_enable;
uniform float seed = 0.0;
uniform float k = 1.0;       // sức lửa: 0 tắt, 1 thường, 1.6 bùng
uniform float gio = 0.0;     // gió: ngả ngọn sang ngang
uniform float nhanh = 1.0;
uniform float hep = 1.0;     // đuốc hẹp hơn lửa trại
varying vec2 q;
void vertex() {
	q = vec2(UV.x - 0.5, 1.0 - UV.y);
	vec3 o = MODEL_MATRIX[3].xyz; float sx = length(MODEL_MATRIX[0].xyz); float sy = length(MODEL_MATRIX[1].xyz);
	// quay mặt về máy quay, trục đứng nằm giữa "thẳng đứng" và "trục lên của màn hình": nhìn từ trên xuống vẫn cao ngọn
	vec3 r = INV_VIEW_MATRIX[0].xyz; vec3 up = normalize(mix(vec3(0.0, 1.0, 0.0), INV_VIEW_MATRIX[1].xyz, 0.62));
	vec3 w = o + r * q.x * sx + up * (q.y - 0.06) * sy * (0.55 + 0.45 * k);
	POSITION = PROJECTION_MATRIX * VIEW_MATRIX * vec4(w, 1.0);
}
float luoi(vec2 p, float s, float t, float w, float h) {  // một lưỡi lửa: trả độ nóng
	float y = p.y / h; if (y > 1.25) return 0.0;
	float a = texture(nhieu, vec2(p.x * 0.55 + s, p.y * 0.42 - t * 0.55)).r - 0.5;
	float b = texture(nhieu, vec2(p.x * 1.25 - s * 1.7, p.y * 0.95 - t * 1.05)).g - 0.5;
	float lac = (texture(nhieu, vec2(s * 2.3 + t * 0.16, p.y * 0.25 - t * 0.22)).b - 0.5);
	float x = p.x + lac * 0.34 * y * y + a * 0.24 * smoothstep(0.05, 0.7, y) + b * 0.10 * smoothstep(0.1, 0.5, y) - gio * y * y * 0.30;
	float ben = w * (0.62 + 0.38 * smoothstep(-0.02, 0.20, y)) * pow(max(0.0, 1.0 - y * 0.80), 0.95);
	float day = smoothstep(-0.10, 0.03, p.y + 0.5 * (ben - abs(x)) * 0.25);
	return (1.0 - abs(x) / max(ben, 0.004) + (a * 1.25 + b * 1.10) * smoothstep(0.12, 0.85, y) - 0.30 * y * y) * day;
}
vec3 dau_ra(vec3 m, float a) { return pow((m * a + 0.055) / 1.055, vec3(2.4)) * step(0.001, a); }  // đảo đúng phép đổi màu cuối của Compatibility: mép trong suốt không bị sẫm
void fragment() {
	float t = TIME * nhanh; vec2 p = vec2(q.x * hep, q.y - 0.06);
	float a1 = luoi(p, seed, t, 0.235, 0.80);
	float a2 = luoi(p - vec2(-0.125, 0.0), seed + 0.37, t * 1.12 + 3.1, 0.135, 0.52) * 0.92;
	float a3 = luoi(p - vec2(0.135, 0.0), seed + 0.71, t * 1.07 + 7.7, 0.130, 0.45) * 0.92;
	float h = log(exp(a1 * 9.0) + exp(a2 * 9.0) + exp(a3 * 9.0)) / 9.0 - 0.11;      // gộp mềm: chân lửa liền một khối, không tách ngón
	h += 0.42 * (1.0 - smoothstep(0.04, 0.30, p.y)) * (1.0 - smoothstep(0.08, 0.25, abs(p.x))) * smoothstep(-0.06, 0.03, p.y);  // lòng than: chân lửa đặc và sáng đều
	h *= smoothstep(0.5, 0.40, abs(q.x)) * smoothstep(1.0, 0.86, q.y);
	float y = clamp(p.y / 0.8, 0.0, 1.0);
	float van = texture(nhieu, vec2(p.x * 1.5 + seed, p.y * 0.8 - t * 0.85)).b - 0.5;  // vân nóng lạnh trôi lên trong lòng lửa
	float n = clamp(h * 1.15 - y * 0.30 + van * 0.36 * smoothstep(0.02, 0.2, y) + 0.10 * (1.0 - smoothstep(0.0, 0.25, y)), 0.0, 1.2);
	// bốn mảng màu mép mềm: đỏ than, cam, vàng, trắng ngà
	vec3 c = vec3(0.78, 0.10, 0.02);
	c = mix(c, vec3(1.0, 0.36, 0.04), smoothstep(0.10, 0.20, n));
	c = mix(c, vec3(1.0, 0.64, 0.14), smoothstep(0.44, 0.58, n));
	c = mix(c, vec3(1.0, 0.95, 0.70), smoothstep(0.74, 0.90, n));
	float a = smoothstep(0.02, 0.13, h) * min(1.0, k * 1.6);
	ALBEDO = dau_ra(c * 1.06, a);  // nhân độ đục trong sRGB (Compatibility đổi màu sau shader)
	ALPHA = a * mix(0.55, 0.92, smoothstep(0.1, 0.5, n));
}
