extends Node
## Âm thanh: nhóm tiếng dùng lại, chặn trùng trong 40 ms, mỗi tiếng hay lặp có vài bản khác nhau, tiếng nhặt đồ lên nốt dần khi nhặt liên tục,
## nhạc nền chuyển mềm và tự nhỏ lại lúc có nhạc hiệu. Tiếng và nhạc dựng bằng tools/am_thanh.
const VARS := {"chat_go": 4, "do_go": 2, "dap_da": 4, "vo_da": 2, "nhat_go": 2, "nhat_soi": 2, "nhat_vo_so": 2, "gop_go": 2, "gop_da": 2, "bua": 4, "nem_vut": 3, "ban_na": 3, "ban_cung": 3, "ban_no": 2,
	"da_trung_nguoi": 4, "quai_guc": 3, "bang_vo": 2, "set_danh": 2, "da_roi": 2, "bom_no": 3, "pet_khi_keu": 2, "buoc_co": 4, "ui_bam": 2}
const SCALE: Array[int] = [0, 2, 4, 7, 9, 12, 14, 16, 19, 21]  # Đô Rê Mi Son La, cùng thang với nhạc nền
const AMB := {"bgm_trai": "amb_rung", "bgm_rung": "amb_rung", "bgm_boss": "amb_dem"}
const DUCK := {"jingle_len_cap": 1.6, "jingle_thang": 2.4, "jingle_thua": 3.0, "xay_xong": 0.9, "chuong": 2.6, "boss_xuat_hien": 1.8, "boss_ha": 2.0}
var _pool: Array[AudioStreamPlayer] = []
var _music: AudioStreamPlayer
var _old: AudioStreamPlayer
var _amb: AudioStreamPlayer
var _last: Dictionary = {}
var _cache: Dictionary = {}
var _step: Dictionary = {}  # tiếng nhặt: [nốt đang tới, lúc nhặt gần nhất]
var _pick: Dictionary = {}
var _duck: float = 1.0
var _busy: Array[int] = []  # lúc bắt đầu của các tiếng vừa phát
var _tw: Tween
var _dtw: Tween

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 20:
		var p := AudioStreamPlayer.new(); add_child(p); _pool.append(p)
	_music = AudioStreamPlayer.new(); add_child(_music); _old = AudioStreamPlayer.new(); add_child(_old); _amb = AudioStreamPlayer.new(); add_child(_amb)

func _stream(path: String) -> AudioStream:
	if not _cache.has(path):
		if not ResourceLoader.exists(path): return null  # có thể còn nằm trong gói tải sau: lần tới hỏi lại
		_cache[path] = load(path)
	return _cache[path]

func sfx(n: String, vol: float = 1.0, vary: float = 0.06) -> void:
	_play(n, vol, randf_range(1.0 - vary, 1.0 + vary), 40)

## Tiếng có nốt: k là bậc trong thang (0 là nốt gốc). gap: hai lần phát cách nhau ít nhất bấy nhiêu mili giây.
func note(n: String, k: int, vol: float = 1.0, gap: int = 40) -> void:
	_play(n, vol, pow(2.0, SCALE[clampi(k, 0, SCALE.size() - 1)] / 12.0), gap)

## Nhặt liên tục thì lên từng nốt, ngừng một lát thì về nốt gốc.
func pick(n: String, vol: float = 1.0) -> void:
	var now := Time.get_ticks_msec(); var s: Array = _step.get(n, [-1, -9999])
	if now - int(s[1]) < 45: return
	var k := int(s[0]) + 1 if now - int(s[1]) < 700 else 0
	if k >= SCALE.size(): k = SCALE.size() - 3  # tới đỉnh thì rung quanh ba nốt cao nhất
	_step[n] = [k, now]; note(n, k, vol)

func _play(n: String, vol: float, pitch: float, gap: int) -> void:
	var now := Time.get_ticks_msec()
	if now - int(_last.get(n, -1000)) < gap: return
	_last[n] = now
	var v := float(Progress.s.settings.sfx) * vol * 0.75
	if v <= 0.001: return
	var f := n
	if VARS.has(n):  # không phát hai lần liền cùng một bản
		var c := int(VARS[n]); var i := (int(_pick.get(n, 0)) + randi_range(1, c - 1)) % c; _pick[n] = i
		if i > 0: f = "%s_%d" % [n, i + 1]
	var st := _stream("res://assets/audio/sfx/%s.ogg" % f)
	if st == null: return
	_busy = _busy.filter(func(t: int) -> bool: return now - t < 110); v /= 1.0 + 0.25 * _busy.size(); _busy.append(now)  # dồn dập quá thì mỗi tiếng nhỏ lại một chút cho khỏi vỡ
	for p in _pool:
		if not p.playing:
			p.stream = st; p.volume_db = linear_to_db(v); p.pitch_scale = pitch; p.play()
			if DUCK.has(n): _dip(float(DUCK[n]))
			return

func _dip(sec: float) -> void:  # nhạc nền lùi xuống nhường chỗ cho nhạc hiệu
	if _dtw: _dtw.kill()
	_dtw = create_tween(); _dtw.tween_method(_set_duck, _duck, 0.38, 0.08); _dtw.tween_interval(sec); _dtw.tween_method(_set_duck, 0.38, 1.0, 0.7)
func _set_duck(k: float) -> void: _duck = k; refresh()

func music(n: String) -> void:
	_ambient(String(AMB.get(n, "")))
	var st := _stream("res://assets/audio/music/%s.ogg" % n) as AudioStreamOggVorbis
	if st == null or _music.stream == st:
		return
	st.loop = true
	if _tw: _tw.kill(); _old.stop()
	var o := _old; _old = _music; _music = o; _music.stream = st; refresh(); _music.play()
	if _old.playing:  # bài cũ nhỏ dần rồi mới tắt
		var a := db_to_linear(_old.volume_db); _tw = create_tween(); _tw.tween_method(func(k: float) -> void: _old.volume_db = linear_to_db(maxf(0.0001, a * k)), 1.0, 0.0, 0.9); _tw.tween_callback(func() -> void: _old.stop(); _old.stream = null)
	else: _old.stream = null

func _ambient(n: String) -> void:  # chim, gió ban ngày; dế, cú ban đêm
	var st: AudioStreamOggVorbis = _stream("res://assets/audio/amb/%s.ogg" % n) as AudioStreamOggVorbis if n != "" else null
	if st == null or _amb.stream == st: return
	st.loop = true; _amb.stream = st; refresh(); _amb.play()

func refresh() -> void:
	_music.volume_db = linear_to_db(maxf(0.0001, float(Progress.s.settings.music) * _duck)); _amb.volume_db = linear_to_db(maxf(0.0001, float(Progress.s.settings.sfx) * 0.9))

func buzz(ms: int) -> void:
	if Progress.s.settings.vibrate:
		Input.vibrate_handheld(ms)
