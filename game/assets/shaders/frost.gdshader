shader_type spatial;
render_mode blend_mix, depth_draw_never, specular_disabled, shadows_disabled;
// B4X: sương bám trên Cụ Rùa và đá quanh làng. Phủ thêm (material_overlay) nên không đụng vật liệu gốc.
uniform float k = 0.0;             // mức lạnh 0..1
uniform float hide = 0.0;          // rùa đang lấm chấm vì che hero thì sương cũng thôi
uniform float lid = 0.0;           // mí mắt sụp 0..1
uniform float freq = 0.55;
uniform float world_noise = 0.0;   // vật đứng yên lấy hoa sương theo toạ độ cảnh
uniform vec3 warm_c = vec3(0.0);
uniform float warm_r = 0.0;        // sương tan quanh mảnh đá ấm
varying vec3 mp;
varying vec3 wp;
varying vec3 mn;
varying float up;
float hash(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
float noise(vec3 p) {
	vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1,0,0)), f.x), mix(hash(i + vec3(0,1,0)), hash(i + vec3(1,1,0)), f.x), f.y),
		mix(mix(hash(i + vec3(0,0,1)), hash(i + vec3(1,0,1)), f.x), mix(hash(i + vec3(0,1,1)), hash(i + vec3(1,1,1)), f.x), f.y), f.z);
}
void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	mp = mix(VERTEX, wp, world_noise);
	mn = NORMAL;
	up = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz).y;
}
void fragment() {
	vec3 p = mp * freq;
	float n = noise(p) * 0.55 + noise(p * 2.7) * 0.3 + noise(p * 7.0) * 0.15;
	float needle = 1.0 - abs(noise(p * 5.0) * 2.0 - 1.0);   // gân tinh thể, cho khỏi giống lớp sơn
	float cover = k * (0.30 + 0.62 * smoothstep(0.0, 0.9, up));
	float edge = n + needle * 0.14 - 0.07;
	float a = smoothstep(0.80 - cover * 0.60, 0.98 - cover * 0.60, edge);
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0) * k;   // rìa mai và rìa đầu trắng lên
	float melt = warm_r > 0.01 ? smoothstep(warm_r * 0.6, warm_r + 1.0, distance(wp.xz, warm_c.xz)) : 1.0;
	float spark = step(0.965, noise(mp * freq * 16.0 + vec3(floor(TIME * 2.0 + n * 9.0)))) * a;
	vec3 col = mix(vec3(0.50, 0.70, 0.88), vec3(0.90, 0.96, 1.0), smoothstep(0.55, 1.0, needle * 0.5 + n * 0.6));
	float al = clamp(a * (0.30 + 0.34 * needle * needle) + rim * 0.42, 0.0, 0.74) * melt * step(0.01, k);
	ALBEDO = col;
	EMISSION = vec3(0.07, 0.13, 0.22) * al + vec3(spark * 0.9 * melt);
	ALPHA = al;
	// mí mắt: chỉ đầu rùa có UV2 (chỗ lúc đứng yên)
	if (lid > 0.01 && mn.z > 0.1) {
		vec2 d = (vec2(abs(UV2.x), UV2.y) - vec2(1.62, 5.28)) / vec2(0.66, 0.64);
		float line = 1.05 - 2.0 * lid + 0.22 * d.x * d.x;
		if (length(d) < 1.05 && d.y > line) {
			ALBEDO = mix(vec3(0.33, 0.33, 0.07), vec3(0.09, 0.07, 0.02), 1.0 - smoothstep(0.08, 0.2, d.y - line));
			EMISSION = vec3(0.0); ALPHA = 1.0;
		}
	}
	ALPHA *= 1.0 - hide;
}
