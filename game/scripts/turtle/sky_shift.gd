class_name SkyShift
extends ColorRect
## Chuyển buổi: vòm trời hiện thoáng ở nửa trên màn hình, mặt trời hay mặt trăng chạy theo vòng cung rồi tan đi. Không chặn chạm, không dừng game.
## Vẽ bằng một shader trên một ô duy nhất; bình thường thì ẩn nên không tốn gì. Ánh sáng 3D đổi theo ở TurtleWorld.mood().
const SKY := {  # đỉnh trời, giữa, chân trời
	"morning": ["#34597f", "#8a7078", "#b08a68"], "day": ["#2f628c", "#5587a0", "#7d9f96"], "dusk": ["#35294f", "#8c4640", "#b0713f"], "night": ["#0a102b", "#182349", "#2c3766"]}
const MIX := {"night": ["#22183f", "#552c54", "#8e4745"], "morning": ["#222d58", "#6c4a66", "#a5685a"]}  # màu ở giữa chừng: tím khi tắt nắng, hồng khi rạng đông
var _t: float = -1.0
var _len: float = 2.4
var _a: Array = SKY.day
var _b: Array = SKY.dusk
var _to: String = "dusk"
var _low: float = 1.0
var blood: float = 0.0       # đêm trăng đỏ: trời ngả đỏ, trăng đỏ sẫm
var _warm: int = 4  # mấy khung đầu vẽ trong suốt sau màn chờ để trình duyệt dịch shader sẵn
var _m: ShaderMaterial

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE; process_mode = Node.PROCESS_MODE_ALWAYS; set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT); var s := Shader.new(); s.code = CODE; _m = ShaderMaterial.new(); _m.shader = s; material = _m; _m.set_shader_parameter("a", 0.0)

func play(from: String, to: String, sec: float, low: float = 1.0) -> void:
	_a = SKY.get(from, SKY.day); _b = SKY[to]; _to = to; _len = sec; _low = low; _t = 0.0; visible = true; _step()

static func arc(p: Vector2, q: Vector2, k: float, lift: float) -> Vector2: return p.lerp(q, k) - Vector2(0, sin(k * PI) * lift)
static func bodies(to: String, k: float) -> Array:  # vị trí mặt trời, mặt trăng; đơn vị là bề ngang màn hình, gốc ở góc trái trên
	var off := Vector2(0.5, 3.0); var e := ease(k, -1.7)
	match to:
		"day": return [arc(Vector2(0.06, 0.86), Vector2(0.66, 0.36), ease(k, 0.45), 0.16), off]  # nắng vút lên
		"dusk": return [arc(Vector2(0.46, 0.30), Vector2(0.86, 0.92), e, 0.10), off]
		"night": return [Vector2(0.86, 0.66).lerp(Vector2(0.95, 1.10), ease(clampf(k / 0.42, 0, 1), 1.4)), arc(Vector2(0.12, 1.02), Vector2(0.80, 0.47), ease(clampf((k - 0.12) / 0.70, 0, 1), 0.5), 0.12)]
		_: return [arc(Vector2(0.10, 1.04), Vector2(0.44, 0.44), ease(clampf((k - 0.24) / 0.70, 0, 1), 0.55), 0.10), Vector2(0.76, 0.47).lerp(Vector2(0.96, 1.10), ease(clampf(k / 0.52, 0, 1), 1.7))]

func _process(dt: float) -> void:
	if _t < 0.0:
		_warm -= 1
		if _warm <= 0: visible = false; set_process(false)
		return
	_t += dt / maxf(Engine.time_scale, 0.05); _step()
	if _t >= _len: _t = -1.0; _warm = 0; _m.set_shader_parameter("a", 0.0)

func _step() -> void:
	set_process(true); var k := clampf(_t / _len, 0, 1); var w := smoothstep(0.05, 0.85, k); var c: Array = []
	for i in 3:
		var p := Color(_a[i]); var q := Color(_b[i])
		if MIX.has(_to): var x := Color(MIX[_to][i]); c.append(p.lerp(x, w * 2.0) if w < 0.5 else x.lerp(q, w * 2.0 - 1.0))
		else: c.append(p.lerp(q, w))
	var b := bodies(_to, k); var st := w if _to == "night" else (1.0 - smoothstep(0.0, 0.5, k) if _to == "morning" else 0.0); var hot := {"day": 0.0, "dusk": 0.25 + 0.75 * w, "night": 1.0}.get(_to, 1.0 - 0.8 * w) as float
	for q: Array in [["c0", c[0]], ["c1", c[1]], ["c2", c[2]], ["sun", b[0]], ["moon", b[1]], ["stars", st], ["hot", hot], ["k", _t], ["blood", blood], ["ratio", size.y / maxf(1.0, size.x)], ["a", smoothstep(0.0, 0.14, k) * (1.0 - smoothstep(0.70, 1.0, k)) * _low]]: _m.set_shader_parameter(q[0], q[1])

const CODE := """shader_type canvas_item; render_mode blend_premul_alpha, unshaded;
uniform vec4 c0 : source_color; uniform vec4 c1 : source_color; uniform vec4 c2 : source_color;
uniform vec2 sun; uniform vec2 moon; uniform float stars; uniform float hot; uniform float k; uniform float ratio = 1.78; uniform float a; uniform float blood = 0.0;
float h2(vec2 p) { p = fract(p * vec2(123.34, 345.45)); p += dot(p, p + 34.3); return fract(p.x * p.y); }
void fragment() {
	if (a < 0.002) { COLOR = vec4(0.0); } else {
	vec2 p = vec2(UV.x, UV.y * ratio); float hz = 0.94;
	float band = 1.0 - smoothstep(0.46, hz, p.y + 0.035 * sin(p.x * 7.0 + 1.0));
	float g = clamp(p.y / 0.80, 0.0, 1.0); vec3 sky = mix(mix(c0.rgb, c1.rgb, smoothstep(0.0, 0.62, g)), c2.rgb, smoothstep(0.55, 1.0, g));
	float cl = sin(p.x * 5.0 + k * 0.35 + sin(p.y * 17.0) * 0.8) * sin(p.y * 23.0 + p.x * 2.2); sky = mix(sky, mix(c2.rgb, vec3(1.0), 0.25), smoothstep(0.35, 0.95, cl) * 0.22 * (1.0 - stars * 0.6));
	if (stars > 0.01) {
		vec2 q = p * 17.0; vec2 id = floor(q); float r = h2(id); vec2 o = vec2(h2(id + 3.1), h2(id + 7.7)) * 0.6 + 0.2; float d = length(fract(q) - o);
		sky += vec3(0.95, 0.96, 1.0) * step(0.62, r) * smoothstep(0.11 * r, 0.0, d) * stars * (0.65 + 0.35 * sin(k * 5.0 + r * 40.0));
	}
	sky = mix(sky, sky * vec3(1.25, 0.60, 0.62) + vec3(0.03, 0.0, 0.0), blood);
	vec3 sc = mix(vec3(1.0, 0.90, 0.52), vec3(1.0, 0.46, 0.20), hot); vec2 v = p - sun; float d = length(v); float rs = mix(0.085, 0.112, hot);
	float ray = 0.5 + 0.5 * sin(atan(v.y, v.x) * 12.0 + k * 1.1); float near = exp(-max(d - rs, 0.0) * 5.5);
	vec3 add = sc * (near * 0.17 + ray * exp(-max(d - rs, 0.0) * 9.0) * 0.10);
	float disc = (1.0 - smoothstep(rs - 0.004, rs + 0.002, d)) * smoothstep(0.0, 0.35, band); vec3 dc = mix(mix(vec3(0.90, 0.72, 0.38), vec3(0.86, 0.46, 0.22), hot), mix(vec3(0.95, 0.83, 0.55), vec3(0.92, 0.62, 0.34), hot), smoothstep(rs, rs * 0.25, d));
	vec2 u = p - moon; float e = length(u); float rm = 0.104; float full = (1.0 - smoothstep(rm - 0.004, rm + 0.002, e)) * smoothstep(0.0, 0.35, band);
	float bite = smoothstep(rm * 0.86 - 0.003, rm * 0.86 + 0.003, length(u - vec2(0.047, -0.026))); float md = full * mix(bite, 1.0, blood);  // trăng khuyết: khoét một vòng tròn lệch lên phải
	float cr = smoothstep(0.022, 0.016, length(u - vec2(-0.068, 0.018))) + smoothstep(0.015, 0.010, length(u - vec2(-0.034, 0.072))) + smoothstep(0.012, 0.008, length(u - vec2(-0.066, -0.028)));
	vec3 mc = mix(vec3(0.90, 0.87, 0.72), vec3(0.74, 0.72, 0.66), clamp(cr, 0.0, 1.0) * 0.6); mc = mix(mc, mc * vec3(0.92, 0.30, 0.22), blood);
	add += vec3(0.55, 0.66, 1.0) * exp(-max(e - rm, 0.0) * 8.0) * 0.16;
	vec3 col = mix(mix(sky + add, dc, disc), mc, md); float al = max(band * 0.80, max(disc, md) * smoothstep(0.0, 0.5, band));
	vec3 glow = add * 0.22 * (1.0 - band);  // ánh sáng hắt nhẹ xuống phần đất
	COLOR = vec4((col * al + glow) * a, al * a); }
}"""
