class_name Vfx
extends Node3D
## Hiệu ứng dùng lại: mảnh vỡ, nổ, vũng dầu, vòng chấn động, số sát thương, tàn lửa, dấu chấm than.
## Cầu lửa tan dần, nứt đất, gai băng, mảnh đá văng, sét rẽ nhánh và sóng bụi chuyển thể từ Eteru-ThreeJS-VFX của SunneV
## (Apache License 2.0, xem res://assets/licenses/eteru). Nổ, băng, độc, đá rơi, gai đá, trúng đòn: ảnh chuỗi kết xuất thẳng từ web đó (xem flip.gd).
var _balls: Array[MeshInstance3D] = []
var _rings: Array[MeshInstance3D] = []
var nums: Nums
var _embers: Array[MeshInstance3D] = []
var _stars: Array[MeshInstance3D] = []
var _si: int = 0
var _flips: Array[Flip] = []
var _fi: int = 0
var _bi: int = 0
var _ri: int = 0
var _ei: int = 0
var font: Font = preload("res://assets/fonts/BeVietnamPro-Bold.ttf")

const NOISE := """
float hash3(vec3 p) { p = fract(p * vec3(0.1031, 0.1030, 0.0973)); p += dot(p, p.yxz + 33.33); return fract((p.x + p.y) * p.z); }
float noise3(vec3 p) { vec3 i = floor(p); vec3 f = fract(p); f = f * f * (3.0 - 2.0 * f);
 return mix(mix(mix(hash3(i), hash3(i + vec3(1, 0, 0)), f.x), mix(hash3(i + vec3(0, 1, 0)), hash3(i + vec3(1, 1, 0)), f.x), f.y), mix(mix(hash3(i + vec3(0, 0, 1)), hash3(i + vec3(1, 0, 1)), f.x), mix(hash3(i + vec3(0, 1, 1)), hash3(i + vec3(1, 1, 1)), f.x), f.y), f.z); }
"""
## Khối lửa: mặt cầu lồi lõm, bốn mảng màu trắng - vàng - cam - than, thủng dần thành lỗ rồi tan hết. Không trong suốt nên không tốn trộn màu.
const BALL := """shader_type spatial; render_mode unshaded, shadows_disabled, cull_back;
uniform float t = 0.0; uniform float seed = 0.0; uniform vec3 a : source_color; uniform vec3 b : source_color; varying vec3 lp;
""" + NOISE + """void vertex() { lp = VERTEX; VERTEX += NORMAL * (noise3(lp * 1.7 + vec3(seed, -t * 1.6, seed)) - 0.45) * 0.60; }
void fragment() { float n = 0.64 * noise3(lp * 2.4 + vec3(seed, -t * 2.4, 0.0)) + 0.36 * noise3(lp * 5.3 + vec3(0.0, -t * 4.0, seed)); float cut = t * 1.10 - 0.22; if (n < cut) discard;
 float f = clamp(dot(NORMAL, VIEW), 0.0, 1.0); float h = f * 0.50 + n * 1.35 - 0.24 - t * 0.95; vec3 dk = mix(b * 0.34, vec3(0.05, 0.035, 0.04), smoothstep(0.35, 0.9, t));
 vec3 c = h > 0.90 ? mix(a, vec3(1.0), 0.70) : (h > 0.62 ? a : (h > 0.26 ? b : dk)); if (f < 0.20 || n < cut + 0.035) c = dk; ALBEDO = c; }"""
## Mặt đất. solid 0: sóng xung kích có viền bụi rách; 0,25: bản mịn của B4X, làn bụi mềm không viền; 1: vũng dầu; 2: nứt đất nóng rồi nguội. 8: vòng tích thế đầy theo t; 9: đất vỡ mảng; 10: vành giáp đá.
const RING := """shader_type spatial; render_mode unshaded, shadows_disabled, cull_disabled, depth_draw_never;
uniform float t = 0.0; uniform float seed = 0.0; uniform vec3 a : source_color; uniform float solid = 0.0; uniform float op = 1.0; varying vec3 lp;
""" + NOISE + """void vertex() { lp = VERTEX; }
float zig(float x, float id, float s) { float i = floor(x); return mix(hash3(vec3(i, id, s)), hash3(vec3(i + 1.0, id, s)), fract(x)) - 0.5; }
float vein(float w, float r, float k, float s, float r0) { float q = (w / 6.2832 + 0.5) * k; float id = mod(floor(q), k); float len = 0.58 + 0.40 * hash3(vec3(id, s, 3.0)); if (r > len || r < r0) return 0.0;
 float f = fract(q) - 0.5 + zig(r * 6.0, id * 7.3, s) * 0.75 * smoothstep(0.0, 0.25, r); return 0.036 * (1.0 - r / len) + 0.005 - abs(f) * 6.2832 / k * r; }
void fragment() { float r = length(lp.xz); float w = atan(lp.x, lp.z);
 if (solid > 9.5) { if (r > 1.0 || r < 0.74) discard; float seg = step(abs(fract(w * 6.0 / 6.2832) - 0.5), 0.40); float body = step(abs(r - 0.87), 0.075); float line = step(abs(r - 0.87), 0.13); if (line * seg < 0.5) discard; ALBEDO = body > 0.5 ? a : vec3(0.09, 0.08, 0.10); ALPHA = 0.95; }
 else if (solid > 8.5) { vec2 p = lp.xz * 2.2 + vec2(seed, seed * 1.7); vec2 c = floor(p); vec2 f = fract(p); float d1 = 8.0; float d2 = 8.0;
  for (int i = -1; i <= 1; i++) for (int j = -1; j <= 1; j++) { vec2 o = vec2(float(i), float(j)); vec2 h = vec2(hash3(vec3(c + o, seed)), hash3(vec3(c + o, seed + 7.0))); float d = length(o + h - f); if (d < d1) { d2 = d1; d1 = d; } else if (d < d2) d2 = d; }
  float n = noise3(vec3(lp.xz * 5.0, seed)); float edge = 0.70 + 0.28 * n; if (r > edge) discard; float wid = 0.13 * (1.0 - r / edge) + 0.02; float g = d2 - d1; float hole = step(r, 0.16 + 0.14 * n);
  if (g > wid * 2.2 && hole < 0.5) discard; bool dark = g < wid || hole > 0.5; ALBEDO = dark ? vec3(0.14, 0.09, 0.06) : mix(a, vec3(1.0, 0.95, 0.83), 0.35); ALPHA = (dark ? 0.68 : 0.40) * (1.0 - smoothstep(0.65, 1.0, t)) * (1.0 - smoothstep(0.55, 1.0, r / edge) * 0.5); }
 else if (solid > 7.5) { if (r > 1.0) discard; float at = fract(atan(lp.x, -lp.z) / 6.2832); float full = step(0.999, t); float got = max(step(at, t), full);
  if (r > 0.74) { float band = step(abs(r - 0.87), 0.095); if (band > 0.5) { ALBEDO = got > 0.5 ? mix(a, vec3(1.0, 0.97, 0.88), full * 0.7) : vec3(0.06, 0.10, 0.12); ALPHA = got > 0.5 ? 0.97 : 0.50; } else { ALBEDO = vec3(0.04, 0.08, 0.10); ALPHA = 0.65; } }
  else { if (r > 0.74 * t && full < 0.5) discard; ALBEDO = mix(a, vec3(1.0, 0.97, 0.88), full * 0.5); ALPHA = mix(0.20 + 0.16 * t + 0.20 * step(0.74 * t - 0.05, r), 0.24, full); } }
 else if (solid > 6.5) { float arc = smoothstep(0.15, -0.55, lp.z / max(r, 0.01)); float th = 0.13 * arc; if (abs(r - 0.82) > th || th < 0.012) discard; ALBEDO = mix(a, vec3(1.0, 0.95, 0.83), step(abs(r - 0.82), th * 0.4)); ALPHA = 0.9; }
 else if (solid > 5.5) { float breathe = t < 1.0 ? mix(0.96, 0.62, fract(t * 2.2)) : 0.90; float outer = step(abs(r - breathe), 0.045); float inner = step(abs(r - 0.55), 0.028 + 0.03 * step(1.0, t)); float tick = step(0.68, r) * step(r, 1.0) * step(abs(fract(w / 1.5708) - 0.5), 0.035) * step(1.0, t);
  float v = max(max(outer, inner * step(0.25, t)), tick); if (v < 0.5) discard; ALBEDO = mix(a, vec3(1.0, 0.95, 0.83), max(tick, inner * step(1.0, t))); ALPHA = 0.45 + 0.5 * min(t, 1.0); }
 else if (solid > 4.5) { float n = noise3(vec3(lp.xz * 4.0, seed)); float e = 0.72 + 0.34 * n; if (r > e) discard; ALBEDO = a; ALPHA = (1.0 - smoothstep(e - 0.30, e, r) * 0.7) * (1.0 - smoothstep(0.45, 1.0, t)) * 0.85; }
 else if (solid > 3.5) { if (r > 0.97) discard; float rim = step(0.86, r); ALBEDO = rim > 0.5 ? a : vec3(0.10, 0.05, 0.03); ALPHA = rim > 0.5 ? 0.95 : (r < t ? 0.55 : 0.16); }
 else if (solid > 1.5) { float v = max(vein(w, r, 7.0, seed, 0.0), vein(w + 0.4, r, 11.0, seed + 5.0, 0.34) - 0.010); if (v < 0.001) discard; float hot = 1.0 - smoothstep(0.10, 0.50, t + r * 0.42);
  ALBEDO = v > 0.010 && hot > 0.05 ? mix(vec3(0.20, 0.10, 0.06), mix(a, vec3(1.0, 0.95, 0.75), 0.6 * step(0.022, v)), step(0.35, hot)) : vec3(0.12, 0.075, 0.055); ALPHA = 1.0 - smoothstep(0.6, 1.0, t); }
 else if (solid > 0.5) { float e = 0.86 + 0.09 * sin(w * 5.0) + 0.05 * sin(w * 9.0 + 1.0); if (r > e) discard; ALBEDO = mix(a, a * 2.6, smoothstep(e - 0.10, e, r) * 0.6 + 0.35 * step(0.93, sin(lp.x * 7.0 + lp.z * 4.0))); ALPHA = 0.82 * (1.0 - smoothstep(0.75, 1.0, t)); }
 else if (solid > 0.1) { if (r > 1.0) discard; float d = r - t * 0.90; float n = 0.6 * noise3(vec3(lp.xz * 4.0, seed + t * 1.5)) + 0.4 * noise3(vec3(lp.xz * 9.0, seed)); float w1 = d > 0.0 ? 0.045 : 0.20; float band = exp(-d * d / (w1 * w1));
  ALBEDO = a; ALPHA = band * smoothstep(0.22, 0.75, n) * 0.62 * (1.0 - t) * (1.0 - smoothstep(0.90, 1.0, r)); }
 else { float d = r - t * 0.93; float n = noise3(vec3(lp.xz * 6.0, t * 3.0 + seed)); float front = step(abs(d + 0.02), 0.050 * (1.0 - t) + 0.010); float tail = step(d, 0.0) * step(0.28 + -d * 1.5 + t * 0.35, n); if (front + tail < 0.5) discard;
  ALBEDO = front > 0.5 ? mix(a, vec3(1.0), 0.65 * (1.0 - t)) : a * 0.86; ALPHA = (front > 0.5 ? 1.0 : 0.72) * (1.0 - t * t); }
 ALPHA *= op; }"""
## Chớp trúng đòn: ngôi sao bốn cánh dài, bốn cánh ngắn, luôn quay mặt về máy quay và vẽ đè lên trên.
const STAR := """shader_type spatial; render_mode unshaded, shadows_disabled, cull_disabled, depth_test_disabled, depth_draw_never;
uniform float t = 0.0; uniform float seed = 0.0; uniform vec3 a : source_color; uniform vec3 core : source_color = vec3(1.0);
void vertex() { MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0] * length(MODEL_MATRIX[0].xyz), INV_VIEW_MATRIX[1] * length(MODEL_MATRIX[1].xyz), INV_VIEW_MATRIX[2], MODEL_MATRIX[3]); }
void fragment() { vec2 q = UV * 2.0 - 1.0; float r = length(q); float w = atan(q.y, q.x) + seed; float s = 0.20 + 0.80 * pow(abs(cos(w * 2.0)), 9.0) + 0.34 * pow(abs(sin(w * 2.0)), 9.0); s *= t < 0.25 ? 0.6 + t * 1.6 : 1.0 - (t - 0.25) / 0.75;
 if (r > s) discard; ALBEDO = r < s * 0.58 ? core : a; }"""
## Mảnh pha lê hoặc đá: ba mức sáng theo mặt, không cần đèn.
const GEM := """shader_type spatial; render_mode unshaded, shadows_disabled;
varying vec3 wn; void vertex() { wn = normalize(MODEL_NORMAL_MATRIX * NORMAL); }
void fragment() { float l = dot(normalize(wn), normalize(vec3(-0.45, 0.75, 0.5))); ALBEDO = COLOR.rgb * (l > 0.55 ? 1.25 : (l > 0.0 ? 0.84 : 0.52)) + (l > 0.80 ? vec3(0.16) : vec3(0.0)); }"""

func play(n: String, p: Vector3, r: float, air: bool = false, speed: float = 1.0) -> void:  # hiệu ứng Eteru: slam meteor spikes bomb react ice toxic dust hit boulder lava icehit thunder
	var o := _flips[_fi]; _fi = (_fi + 1) % _flips.size(); o.play(n, p, r, air, speed)

func skill(n: String, p: Vector3, k: float, mir: float = 1.0, rot: float = 0.0, lie: float = 0.0, out: float = 9.0) -> void:  # quills orbit nails briar claws rift_*
	var o := _flips[_fi]; _fi = (_fi + 1) % _flips.size(); o.skill(n, p, k, mir, rot, lie, out)

func _ready() -> void:
	for i in 26: var o := Flip.new(); add_child(o); _flips.append(o)
	if WaitScreen.now: Flip.warm(["hit"])  # các ảnh còn lại nạp sau khi vào làng, xem late.gd
	else: Flip.warm(["hit", "dust", "bomb", "boulder", "lava", "icehit", "thunder", "ice", "toxic", "react", "slam", "meteor", "spikes"] + SkillFx.sheets(Progress.skill_id()))  # nạp sẵn cả bộ, khỏi khựng giữa trận
	Progress.stats_changed.connect(func() -> void: Flip.warm(SkillFx.sheets(Progress.skill_id())))  # đổi kỹ năng là nạp ảnh ngay trong màn, khỏi khựng lúc tung
	_make_lines()
	_make_gems()
	var s1 := Shader.new(); s1.code = BALL; var s2 := Shader.new(); s2.code = RING
	var sp := SphereMesh.new(); sp.radial_segments = 24; sp.rings = 12
	for i in 6: _balls.append(_mi(sp, s1))
	var pl := PlaneMesh.new(); pl.size = Vector2(2, 2)
	for i in 28: _rings.append(_mi(pl, s2))
	var s3 := Shader.new(); s3.code = STAR; var qd := QuadMesh.new(); qd.size = Vector2(2, 2)
	for i in 14: _stars.append(_mi(qd, s3))
	nums = Nums.new(); add_child(nums)
	var eb := BoxMesh.new(); eb.size = Vector3(0.10, 0.10, 0.10); var em := StandardMaterial3D.new(); em.albedo_color = Color("#ffb030"); em.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; eb.material = em
	for i in 20:
		var e := MeshInstance3D.new(); e.mesh = eb; e.visible = false; e.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(e); _embers.append(e)

const LINES := 380
var _lm: MultiMesh
var _ln: Array = []  # [vị trí, vận tốc, dài, rộng, sống, tổng, màu]
func _make_lines() -> void:
	var q := QuadMesh.new(); q.size = Vector2.ONE; var m := StandardMaterial3D.new(); m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.vertex_color_use_as_albedo = true; m.vertex_color_is_srgb = true; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.disable_fog = true; m.albedo_texture = _soft(); q.material = m
	_lm = MultiMesh.new(); _lm.transform_format = MultiMesh.TRANSFORM_3D; _lm.use_colors = true; _lm.mesh = q; _lm.instance_count = LINES; _lm.visible_instance_count = 0
	var o := MultiMeshInstance3D.new(); o.multimesh = _lm; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.custom_aabb = AABB(Vector3(-400, -50, -400), Vector3(800, 100, 800)); add_child(o)

static func _soft() -> Texture2D:  # mép vệt mờ dần, khỏi thành ống cứng
	var g := Gradient.new(); g.offsets = PackedFloat32Array([0.0, 0.32, 0.5, 0.68, 1.0]); g.colors = PackedColorArray([Color(1, 1, 1, 0), Color(1, 1, 1, 0.85), Color.WHITE, Color(1, 1, 1, 0.85), Color(1, 1, 1, 0)]); var t := GradientTexture2D.new(); t.gradient = g; t.width = 4; t.height = 32; t.fill_from = Vector2.ZERO; t.fill_to = Vector2(0, 1); return t
func line(p: Vector3, v: Vector3, len_: float, wide: float, life: float, c: Color) -> void:
	if _ln.size() >= LINES: _ln.pop_front()
	_ln.append([p, v, len_, wide, life, life, c])

func lines_free() -> int: return LINES - _ln.size()
func trail(a: Vector3, b: Vector3, c: Color, wide: float, life: float = 0.20) -> void:  # một khúc vệt sau viên đá
	var d := b - a
	if d.length() > 0.01: line((a + b) * 0.5, d.normalized() * 0.001, d.length() * 1.03, wide * 1.35, life, c)

func sparks(p: Vector3, c: Color, n: int, v: float, wide: float = 0.10) -> void:  # tia tóe quanh chỗ trúng
	if FxStrike.on(): FxFine.of(get_parent()).sparks(p, n, v, clampf(wide * 0.65, 0.04, 0.08), 0.28, Color(c, 1.0)); return
	for i in n:
		var a := TAU * (i + randf() * 0.7) / n; line(p, Vector3(cos(a), randf_range(-0.1, 1.0), sin(a)).normalized() * v * randf_range(0.6, 1.1), 0.55, wide, randf_range(0.14, 0.24), c)

func flash(p: Vector3, r: float, c: Color, dur: float = 0.16, core: Color = Color.WHITE) -> void:  # chớp trúng đòn
	if FxStrike.on(): FxFine.of(get_parent()).flare(p, r * 1.15, dur * 1.1, 0.9, c, 0.0, false, 0.5); return  # B4X: loé mềm có lõi, không còn sao phẳng
	var o := _stars[_si]; _si = (_si + 1) % _stars.size(); var m: ShaderMaterial = o.material_override; _stop(o)
	o.global_position = p; o.scale = Vector3(r, r, r); o.visible = true; m.set_shader_parameter("a", c); m.set_shader_parameter("core", core); m.set_shader_parameter("seed", randf() * 0.9 - 0.45); m.set_shader_parameter("t", 0.0)
	var tw := create_tween(); o.set_meta("tw", tw); tw.tween_method(func(t: float) -> void: m.set_shader_parameter("t", t), 0.0, 1.0, dur); tw.tween_callback(func() -> void: o.visible = false)

func impact(p: Vector3, big: bool, c: Color = Color("#fff0b8"), kind: String = "hit") -> void:  # đá trúng: chớp sao, tia và hiệu ứng riêng của từng loại đá
	if kind == "hit" and Juice.on() and FxStrike.on(): flash(p, 0.6 if big else 0.4, c, 0.09); sparks(p, c, 7 if big else 4, 6.0); return
	if kind == "hit" and Juice.on(): flash(p, 0.6 if big else 0.4, c, 0.09, Color("#fff4dc")); sparks(p, c, 4 if big else 3, 6.0, 0.06); return  # phần còn lại Juice.hit lo, khỏi chồng hai lớp
	if kind != "hit" and FxStrike.on(): FxElem.cham(get_parent(), p, kind, big); return
	flash(p, 1.25 if big else 0.80, c, 0.18 if big else 0.13); sparks(p, c, 11 if big else 7, 9.5 if big else 7.0, 0.11 if big else 0.08)
	if kind != "hit" or Progress.mode != "rua": play(kind, p, (1.35 if big else 0.95) * (1.25 if kind != "hit" else 1.0), true)  # ảnh "hit" là đá vỡ văng lên, chỉ còn dùng ở chế độ cũ
	else: ring(Vector3(p.x, maxf(0.05, p.y - 0.5), p.z), 1.1 if big else 0.7, c, false, 0.2)

const ROCK := Color("#a08f80")
func rocks(p: Vector3, c: Color, n: int, v: float, k: float = 1.0) -> void:  # đá vỡ có khối, văng cong rồi nằm lại, dùng cho đập đá và đòn nện của thú
	var cl := c.srgb_to_linear()
	for i in n:
		var a := 2.39996 * i + randf(); var z := randf_range(0.16, 0.40) * k; var life := randf_range(0.55, 0.9)
		_gem([p + Vector3.UP * 0.2, Vector3(cos(a) * randf_range(0.35, 0.85), randf_range(0.6, 1.25), sin(a) * randf_range(0.35, 0.85)) * v, Vector3(z, z * randf_range(0.7, 1.0), z * randf_range(0.8, 1.2)), life, life, cl * randf_range(0.78, 1.12), _rv().normalized(), 0.0, true])

func dust(p: Vector3, r: float, n: int = 1) -> void:  # bụi cuộn sát đất
	for i in n: var a := TAU * (i + randf() * 0.7) / n; play("dust", p + Vector3(cos(a), 0, sin(a)) * (r * 0.55 if n > 1 else 0.0), r * (0.55 if n > 1 else 1.0), false, randf_range(0.85, 1.2))

func quake(p: Vector3, r: float, c: Color = Color("#ffb648")) -> void:  # đá tảng nện xuống: đất nứt, đá hộc bật lên
	if B4x.on("vfx2"): FxBlast.dust(get_parent(), p, r, Vector3.ZERO, Color.WHITE, 0.55); return
	play("boulder", p, r * 1.15); rocks(p, ROCK, 6, 7.0, 0.55 + 0.16 * r)

func smack(p: Vector3, r: float, c: Color, ground: bool = true) -> void:  # vũ khí của hero trúng cả vùng: vòng lan và tia quét ngang, không có đá văng
	if FxStrike.on(): FxFine.of(get_parent()).dust(Vector3(p.x, 0.0, p.z), r * 0.65, 6, 1.4, 0.50, 0.40, 0.26); return  # chút bụi ở mép tầm trúng, không vòng kẻ; phần còn lại Juice.hit lo
	ring(p, r, c, false, 0.28)
	if ground and not Juice.on(): crack(p, r * 0.7, c, 0.5); dust(p, r * 0.7, 2)  # có lớp cảm giác đòn: nứt và bụi thấp để Juice.hit lo, khỏi hai lớp chồng nhau
	var tia := 6 if Juice.on() else 10
	for i in tia: var a := TAU * (i + randf() * 0.6) / tia; line(p * Vector3(1, 0, 1) + Vector3.UP * 0.35, Vector3(cos(a), 0.05, sin(a)) * r * randf_range(4.5, 6.5), 0.55, 0.12, randf_range(0.16, 0.24), Color(c, 0.9))

func stomp(p: Vector3, r: float) -> void:  # dậm đất: vành bụi và đá lan ra
	if B4x.on("vfx2"): FxBlast.dust(get_parent(), p, r); return
	play("slam", p, r * 1.10); rocks(p, ROCK, 9, 7.5, 1.0); sparks(p + Vector3.UP * 0.2, Color("#ffd98a"), 10, 11.0, 0.11)

func spikes(p: Vector3, r: float) -> void:  # gai đá trồi lên dưới chân quái
	play("spikes", p, r * 1.5); rocks(p, ROCK, 5, 6.0, 0.8)

var _falls: Array[Telegraph] = []
func fall_mark(p: Vector3, r: float, c: Color, dur: float) -> void:
	if FxStrike.on() and c.r > c.b * 2.0:  # đá rơi, thiên thạch: cùng một kiểu đất nung với đòn của quái
		for t in _falls:
			if not t.active: t.circle(p, r, dur); return
		var o := Telegraph.new(); add_child(o); _falls.append(o); o.circle(p, r, dur); return
	_disc(p, r, c, 4.0, dur)  # vòng báo chỗ đá sắp rơi, tâm đầy dần

func rock_hit(p: Vector3, r: float) -> void:  # đá lửa rơi
	if FxStrike.on(): FxElem.no(get_parent(), p, r); return
	play("meteor", p, r * 1.25); rocks(p, Color("#7d5a48"), 6, 7.0, 0.95)

func crack(p: Vector3, r: float, c: Color, dur: float = 1.1) -> void: _disc(p, r, c, 2.0, dur)

func lightning(a: Vector3, b: Vector3, c: Color) -> void:  # sét rẽ nhánh, chớp hai nhịp
	if FxStrike.on(): FxElem.set_(get_parent(), a, b); return
	_fork(a, b, c); create_tween().tween_callback(_fork.bind(a, b, c)).set_delay(0.07)

func _fork(a: Vector3, b: Vector3, c: Color) -> void:
	var len_ := a.distance_to(b); var bend := minf(0.58, 0.14 + 0.14 * len_); var p := a; var n := 7
	for i in range(1, n + 1):
		var u := float(i) / n; var q := a.lerp(b, u) + _rv() * bend * sin(PI * u); _seg(p, q, c, 0.46 * (1.0 - 0.45 * u), 0.17 * (1.0 - 0.4 * u))
		if i == 2 or i == 4:  # hai nhánh phụ
			var e := q; var to := q + _rv() * Vector3(1, 0.5, 1) * len_ * 0.55
			for j in range(1, 4): var f := q.lerp(to, j / 3.0) + _rv() * 0.12; _seg(e, f, c, 0.26 - 0.05 * j, 0.10 - 0.02 * j); e = f
		p = q
func _rv() -> Vector3: return Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1))
func _seg(p: Vector3, q: Vector3, c: Color, wide: float, core: float) -> void:
	var d := q - p
	if d.length() < 0.02: return
	line((p + q) * 0.5, d.normalized() * 0.001, d.length() * 1.12, wide, 0.19, Color(c, 0.85)); line((p + q) * 0.5, d.normalized() * 0.001, d.length() * 1.12, core, 0.22, Color.WHITE)

func frost(p: Vector3, r: float) -> void:  # bom băng: chùm băng mọc lên rồi vỡ thành vành sương
	if FxStrike.on(): FxElem.bang(get_parent(), p, r); return
	play("ice", p, r * 1.15); burst(p, Color("#c6f1ff"), 8, 6.5)

func toxic(p: Vector3, r: float) -> void:  # bom độc: bóng khói xanh phình ra
	if FxStrike.on(): FxElem.doc(get_parent(), p, r); return
	ring(p, r * 1.1, Color("#a6e83a"), false, 0.4); play("toxic", p, r * 1.15); burst(p, Color("#a6e83a"), 8, 5.0)

func forge(p: Vector3) -> void:  # rèn xong một món: hoa lửa phun lên khỏi bàn
	_ball(p + Vector3.UP * 0.7, 0.8, Color("#ffe89a"), Color("#ff8a1e"), 0.4); ring(p, 2.4, Color("#ffd35a")); burst(p + Vector3.UP, Color("#ffb030"), 10, 6.0)
	for i in 22: var a := TAU * i / 22.0; line(p + Vector3.UP * 0.9, Vector3(cos(a) * randf_range(1.0, 3.5), randf_range(4.0, 8.5), sin(a) * randf_range(1.0, 3.5)), 0.6, 0.10, randf_range(0.3, 0.6), Color("#ffd873") if i % 2 else Color("#ff9a3a"))

const GEMS := 220
var _gm: MultiMesh
var _rm: MultiMesh  # đá tảng nhiều mặt
var _gs: Array = []  # [gốc, hướng dựng hoặc vận tốc, cỡ, sống, tổng, màu, trục xoay (ZERO = gai đứng), mặt đất]
func _make_gems() -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); st.set_smooth_group(-1); var ring_: Array[Vector3] = []
	for i in 5: ring_.append(Vector3(cos(TAU * i / 5.0) * 0.5, 0.22, sin(TAU * i / 5.0) * 0.5))
	for i in 5:
		var a := ring_[i]; var b := ring_[(i + 1) % 5]
		for v: Vector3 in [a, b, Vector3.UP, b, a, Vector3(0, -0.12, 0)]: st.add_vertex(v)
	st.generate_normals(); var sh := Shader.new(); sh.code = GEM; var m := ShaderMaterial.new(); m.shader = sh; st.set_material(m)
	_gm = _many(st.commit())
	var rk := SurfaceTool.new(); rk.begin(Mesh.PRIMITIVE_TRIANGLES); rk.set_smooth_group(-1); var pt: Array[Vector3] = [Vector3(0, 0.50, 0)]; var kk := [0.52, 0.42, 0.55, 0.45, 0.50, 0.40, 0.54, 0.44, 0.50, 0.46]
	for i in 10: var a := TAU * (i % 5 + (0.5 if i > 4 else 0.0)) / 5.0; pt.append(Vector3(cos(a) * kk[i], 0.20 if i < 5 else -0.24, sin(a) * kk[i]))
	pt.append(Vector3(0, -0.44, 0))
	for i in 5:
		var n := (i + 1) % 5
		for v: Vector3 in [pt[0], pt[1 + n], pt[1 + i], pt[1 + i], pt[1 + n], pt[6 + i], pt[1 + n], pt[6 + n], pt[6 + i], pt[6 + i], pt[6 + n], pt[11]]: rk.add_vertex(v)
	rk.generate_normals(); rk.set_material(m); _rm = _many(rk.commit())
func _many(mesh_: Mesh) -> MultiMesh:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.mesh = mesh_; mm.instance_count = GEMS; mm.visible_instance_count = 0
	var o := MultiMeshInstance3D.new(); o.multimesh = mm; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; o.custom_aabb = AABB(Vector3(-400, -50, -400), Vector3(800, 100, 800)); add_child(o)
	return mm
func _gem(q: Array) -> void:
	if _gs.size() >= GEMS: _gs.pop_front()
	_gs.append(q)
func _gem_up(p: Vector3, lean: Vector3, h: float, w: float, life: float, c: Color, wait: float = 0.0) -> void: _gem([Vector3(p.x, -0.05, p.z), (Vector3.UP + lean).normalized(), Vector3(w, h, w) * 1.5, life + wait, life, c.srgb_to_linear(), Vector3.ZERO, 0.0])

func _run_gems(dt: float) -> void:
	var keep: Array = []; var n := 0; var nr := 0
	for q: Array in _gs:
		q[3] -= dt
		if q[3] <= 0.0: continue
		keep.append(q); var z: Vector3 = q[2]; var age: float = q[4] - q[3]; var bs: Basis
		if age < 0.0: continue
		if q[6] == Vector3.ZERO:  # gai: vọt lên, đứng yên, rồi tụt xuống
			var k := minf(1.0, age / 0.09) * (1.0 + 0.15 * maxf(0.0, 1.0 - absf(age - 0.10) / 0.08)) * minf(1.0, q[3] / (q[4] * 0.3)); var y: Vector3 = q[1]; var x := y.cross(Vector3(0.13, 0.05, 1.0)).normalized(); bs = Basis(x * z.x * minf(1.0, k + 0.3), y * z.y * maxf(k, 0.01), x.cross(y) * z.z * minf(1.0, k + 0.3))
		else:  # mảnh văng: bay cong, xoay, chạm đất thì trượt nhẹ rồi nằm yên, không nảy
			q[1].y -= 17.0 * dt; q[0] += q[1] * dt
			if q[0].y < 0.06 and q[1].y < 0.0: q[0].y = 0.06; q[1] = Vector3(q[1].x * 0.35, 0.0, q[1].z * 0.35); q[7] = age if float(q[7]) <= 0.0 else q[7]
			bs = Basis(q[6], (float(q[7]) if float(q[7]) > 0.0 else age) * 13.0).scaled(Vector3.ONE * minf(1.0, q[3] / (q[4] * 0.35))) * Basis.from_scale(z)
		if q.size() > 8: _rm.set_instance_transform(nr, Transform3D(bs, q[0])); _rm.set_instance_color(nr, q[5]); nr += 1
		else: _gm.set_instance_transform(n, Transform3D(bs, q[0])); _gm.set_instance_color(n, q[5]); n += 1
	_gs = keep; _gm.visible_instance_count = n; _rm.visible_instance_count = nr

func _process(dt: float) -> void:
	if _lm == null: return
	if not _gs.is_empty(): _run_gems(dt)
	elif _gm.visible_instance_count + _rm.visible_instance_count > 0: _gm.visible_instance_count = 0; _rm.visible_instance_count = 0
	var cam := get_viewport().get_camera_3d(); var n := 0
	if cam and not _ln.is_empty():
		var at := cam.global_position; var keep: Array = []
		for q: Array in _ln:
			q[4] -= dt
			if q[4] <= 0.0: continue
			keep.append(q); q[0] += q[1] * dt; var k: float = q[4] / q[5]; var x: Vector3 = q[1].normalized(); var z: Vector3 = (at - q[0]).normalized(); var y := z.cross(x).normalized(); var c: Color = q[6]; c.a *= k
			_lm.set_instance_transform(n, Transform3D(Basis(x * q[2] * (0.4 + 0.6 * k if q[1].length() > 0.1 else 1.0), y * q[3] * k, z), q[0])); _lm.set_instance_color(n, c); n += 1
		_ln = keep
	_lm.visible_instance_count = n

func _mi(m: Mesh, s: Shader) -> MeshInstance3D:
	var o := MeshInstance3D.new(); o.mesh = m; var sm := ShaderMaterial.new(); sm.shader = s; o.material_override = sm; o.visible = false; o.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(o)
	return o

func burst(p: Vector3, c: Color, n: int, v: float) -> void:  # mảnh vụn văng ra, mỗi mảnh một cỡ và một hướng riêng
	if FxStrike.on():  # B4X: màu rực là tia sáng, màu đất đá là mảnh thật có nắng có bóng
		if c.v > 0.85 and c.s > 0.42 or c.v > 0.97: FxFine.of(get_parent()).sparks(p + Vector3.UP * 0.15, FxTier.count(mini(n, 24)), v * 1.15, 0.06, 0.55, c, Vector2(0.25, 1.25))
		else: FxImpact.of(get_parent()).debris("dat", p + Vector3.UP * 0.15, Vector3.ZERO, mini(n, 16), v * 0.8, 0.17, 0.75, 1.0, 1.0, false, c)
		return
	var cl := c.srgb_to_linear()
	for i in maxi(1, n):
		var a := 2.39996 * i + randf(); var up := randf_range(0.45, 1.15); var k := randf_range(0.10, 0.26); var life := randf_range(0.45, 0.75)
		_gem([p + Vector3.UP * 0.15, Vector3(cos(a) * randf_range(0.3, 0.8), up, sin(a) * randf_range(0.3, 0.8)) * v, Vector3(k, k * randf_range(0.8, 1.7), k), life, life, cl * randf_range(0.8, 1.1), _rv().normalized(), 0.0])

func _ball(p: Vector3, r: float, a: Color, b: Color, dur: float, drift: Vector3 = Vector3.ZERO) -> void:
	var o := _balls[_bi]; _bi = (_bi + 1) % _balls.size(); var m: ShaderMaterial = o.material_override; var at := p + Vector3.UP * 0.3; _stop(o)
	o.global_position = at; o.visible = true; o.scale = Vector3.ONE * r * 0.55; m.set_shader_parameter("a", a); m.set_shader_parameter("b", b); m.set_shader_parameter("seed", randf() * 40.0); m.set_shader_parameter("t", 0.0)
	var tw := create_tween().set_parallel(); o.set_meta("tw", tw); tw.tween_property(o, "scale", Vector3.ONE * r * 1.45, dur).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUART)
	if drift != Vector3.ZERO: tw.tween_property(o, "global_position", at + drift, dur).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	tw.tween_method(func(t: float) -> void: m.set_shader_parameter("t", t), 0.0, 1.0, dur); tw.chain().tween_callback(func() -> void: o.visible = false)
func _stop(o: Node) -> void:  # node dùng lại khi hiệu ứng trước chưa xong: bỏ tween cũ, khỏi giật
	if o.has_meta("tw") and (o.get_meta("tw") as Tween).is_valid(): (o.get_meta("tw") as Tween).kill()

func ring(p: Vector3, r: float, c: Color, solid: bool = false, dur: float = 0.45) -> void:
	if FxStrike.on() and not solid: FxFine.of(get_parent()).pulse(p, r, c, dur); return
	_disc(p, r, c, 1.0 if solid else (0.25 if B4x.on("vfx2") else 0.0), dur)
func _disc(p: Vector3, r: float, c: Color, kind: float, dur: float, up: float = 0.0) -> void:
	var o := _rings[_ri]; _ri = (_ri + 1) % _rings.size(); var m: ShaderMaterial = o.material_override; _stop(o)
	o.global_position = Vector3(p.x, up + (0.035 if kind > 1.5 else 0.05) + 0.002 * _ri, p.z); o.scale = Vector3(r, 1, r); o.visible = true; m.set_shader_parameter("a", c); m.set_shader_parameter("solid", kind); m.set_shader_parameter("seed", randf() * 40.0); m.set_shader_parameter("t", 0.0)
	var tw := create_tween(); o.set_meta("tw", tw); tw.tween_method(func(t: float) -> void: m.set_shader_parameter("t", t), 0.0, 1.0, dur); tw.tween_callback(func() -> void: o.visible = false)

func explosion(p: Vector3, r: float) -> void:  # bom nổ
	if FxStrike.on(): FxElem.no(get_parent(), p, r, true); return
	if B4x.on("vfx2"): FxBlast.explode(get_parent(), p, r, true); return
	ring(p, r * 1.15, Color("#ffcf7a"), false, 0.32); play("bomb", p, r * 1.25); rocks(p, Color("#7a6458"), 5, 7.0, 0.85)

func reaction(p: Vector3, r: float) -> void:  # dầu bén lửa: quả cầu lửa lớn rồi hoá khói
	if FxStrike.on(): FxElem.no(get_parent(), p, r); return
	if B4x.on("vfx2"): FxBlast.explode(get_parent(), p, r * 1.15); return
	play("react", p, r * 1.35); rocks(p, Color("#5a4a46"), 8, 8.0, 0.9); burst(p, Color("#ffb030"), 8, 8.0)

func splash(p: Vector3, r: float) -> void:
	ring(p, r, Color("#2a1f26"), true, 1.6); burst(p, Color("#3b2b33"), 12, 4.5)

func number(p: Vector3, n: int, c: Color, small: bool = false, big: bool = false) -> void:
	nums.add(str(n) + ("!" if big else ""), p + Vector3(randf_range(-0.25, 0.25), 0, 0), c, 40 if small else (76 if big else 56), 2.0 if big else 1.5, 0.7)

func ember(p: Vector3) -> void:
	if FxStrike.on(): FxFine.of(get_parent()).embers(p, 0.2, 2, 0.8, FxElem.LUA, 0.9, 0.065); return
	var o := _embers[_ei]; _ei = (_ei + 1) % _embers.size(); o.visible = true; o.global_position = p; o.scale = Vector3.ONE
	var tw := create_tween().set_parallel(); tw.tween_property(o, "global_position:y", p.y + 1.1, 0.5); tw.tween_property(o, "scale", Vector3.ONE * 0.1, 0.5); tw.chain().tween_callback(func() -> void: o.visible = false)

func mark(n: Node3D, h: float) -> void: nums.add("!", n.global_position + Vector3.UP * h, Color("#E4B15B"), 110, 0.0, 0.5)
