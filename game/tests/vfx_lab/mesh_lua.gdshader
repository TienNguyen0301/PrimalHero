shader_type spatial;
render_mode unshaded, shadows_disabled, cull_back, depth_draw_never, blend_premul_alpha, fog_disabled;
// Một lưới gộp cho cả ngọn lửa: lưỡi lồng nhau, mảng đứt, tàn (1 lượt vẽ). COLOR: r pha, g nhiệt gốc, b loại (0 lưỡi, 0.5 mảng đứt, 1 tàn).
// UV: (vòng quanh, cao 0..1); UV2: tàn dùng làm góc tấm. Màu ra thẳng màn hình (Godot 4.7.2 Compatibility không đổi sRGB ở unshaded).
uniform sampler2D nhieu : filter_linear_mipmap, repeat_enable; uniform float nga = 0.3;
varying vec4 d; varying float song; varying float mat_v;
void vertex() {
	// mặt hướng máy quay tính trên mặt ngang, vì máy cúi 57 độ làm dot(NORMAL, VIEW) không bao giờ tới 1
	mat_v = dot(normalize(NORMAL.xz + vec2(1e-5)), normalize(CAMERA_POSITION_WORLD.xz - MODEL_MATRIX[3].xz));
	d = COLOR; float ph = COLOR.r * 6.283; float h = UV.y; song = 0.0;
	if (COLOR.b > 0.75) {   // tàn: bay vòng lặp, mỗi hạt một đường, tấm quay về máy quay
		float f = fract(TIME / (0.9 + COLOR.r * 0.8) + COLOR.g * 7.0); song = f;
		vec3 c = VERTEX + vec3(sin(f * 7.0 + ph) * 0.16 + sin(ph * 3.0) * 0.25 * f, f * (1.3 + COLOR.r * 0.8), cos(f * 5.0 + ph * 2.0) * 0.12);
		c.z -= c.y * nga;
		float k = sin(min(f * 1.25, 1.0) * 3.1416) * (1.0 - 0.4 * f);
		VERTEX = c + (INV_VIEW_MATRIX[0].xyz * UV2.x * 0.028 + INV_VIEW_MATRIX[1].xyz * UV2.y * 0.095) * k;
	} else {
		if (COLOR.b > 0.25) {   // mảng đứt: rời đỉnh, bay lên, nhỏ dần
			float f = fract(TIME * (0.8 + COLOR.r * 0.5) + COLOR.r * 5.0); song = f;
			vec3 tam = vec3(VERTEX.x, 0.0, VERTEX.z) - NORMAL * UV2.x;
			tam.xz *= 1.0 + 0.25 * f;
			float co = sin(min(f * 1.6 + 0.12, 1.0) * 3.1416 * 0.5) * (1.0 - f * f);
			float rr = (sin(3.1416 * (h * 0.8 + 0.12)) * (1.0 - h * h) + 0.03) * UV2.x;
			vec3 q = vec3(NORMAL.x * rr, (h - 0.35) * UV2.y, NORMAL.z * rr) * co;
			VERTEX = tam + q + vec3(sin(f * 6.0 + ph) * 0.07, 0.98 + f * 0.85, 0.0);
		} else {
			float n = texture(nhieu, vec2(UV.x * 1.0 + COLOR.r, h * 0.7 - TIME * 1.25 + COLOR.r * 3.0)).b - 0.5;
			float n2 = texture(nhieu, vec2(COLOR.r * 2.0, TIME * 0.55 + COLOR.r)).b - 0.5;
			VERTEX.xz += NORMAL.xz * n * 0.2 * smoothstep(0.0, 0.25, h) * (1.0 - h * 0.6);   // bụng lửa cuộn đi lên
			VERTEX.y *= 1.0 + n2 * 0.65 * h;   // thè ra thụt vào
			VERTEX.x += (sin(h * 5.0 - TIME * 8.0 + ph) * 0.07 + n2 * 0.18) * h * h;
			VERTEX.z += sin(h * 4.0 - TIME * 6.3 + ph * 2.0) * 0.06 * h * h;
		}
		VERTEX.z -= VERTEX.y * nga;   // ngả ra xa: máy quay cúi 57 độ vẫn thấy ngọn cao
	}
}
void fragment() {
	float h = UV.y; vec3 m; float al; float t;
	if (d.b > 0.75) {
		al = 1.0 - smoothstep(0.6, 1.0, abs(UV.x - 0.5) * 2.0 + abs(UV.y - 0.5) * 2.0);
		m = mix(vec3(1.0, 0.92, 0.55), vec3(1.0, 0.42, 0.07), smoothstep(0.1, 0.7, song));
		ALBEDO = m * al; ALPHA = al * 0.7;
	} else {
		float mat_ = clamp(mat_v, 0.0, 1.0);   // 1 giữa bóng lưỡi lửa, 0 ở mép
		vec2 uv = vec2(UV.x + d.r, h * 0.55 - TIME * (0.75 + d.r * 0.3));
		float vet = texture(nhieu, uv).r; float cum = texture(nhieu, uv * vec2(1.0, 0.8) + vec2(0.37, -TIME * 0.45)).g;
		float e = d.b > 0.25 ? song * 0.65 : smoothstep(0.25, 1.0, h) * 0.75;
		float g = mix(vet, cum, 0.4) + (mat_ - 0.5) * 0.6;
		al = smoothstep(e - 0.04, e + 0.04, g) * smoothstep(0.04, 0.22, mat_ + (vet - 0.5) * 0.35) * smoothstep(0.0, 0.07, h);
		t = d.g + (mat_ - 0.72) * 0.95 - h * 0.46 + (vet - 0.45) * 0.55 - smoothstep(e + 0.14, e, g) * 0.14 * step(0.01, e);
		m = vec3(0.88, 0.24, 0.08);
		m = mix(m, vec3(1.0, 0.47, 0.07), smoothstep(0.14, 0.21, t));
		m = mix(m, vec3(1.0, 0.66, 0.13), smoothstep(0.38, 0.45, t));
		m = mix(m, vec3(1.0, 0.95, 0.74), smoothstep(0.75, 0.83, t));
		ALBEDO = m * al; ALPHA = al * mix(0.65, 0.94, smoothstep(0.3, 0.8, t));
	}
}
