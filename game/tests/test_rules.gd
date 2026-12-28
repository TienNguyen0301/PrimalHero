extends Node
## Test luật chơi theo ví dụ nghiệm thu của GDD. Chạy: godot --headless --path game res://tests/test_rules.tscn
var fails: int = 0
var n: int = 0

func ok(c: bool, t: String) -> void:
	n += 1
	if not c:
		fails += 1
	print(("  DAT  " if c else "  HONG ") + t)

func mk(hp: int, armor: float) -> Health:
	var h := Health.new(); add_child(h); h.setup(hp, armor)
	return h

func reset() -> void:
	Progress.store = SaveStore.new("user://test_save.json"); Progress.s = SaveStore.fresh(); Progress.pending_levels = 0

func _ready() -> void:
	for f: String in ["user://test_save.json", "user://test_save.json.bak"]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)
	reset(); ok(Data.error == "", "du lieu nap duoc")
	# cong thuc
	ok(CombatMath.final_damage(20, 1, 1, 0) == 20 and CombatMath.final_damage(30, 1, 1, 50) == 20 and CombatMath.final_damage(0.1, 1, 1, 900) == 1, "cong thuc sat thuong, toi thieu 1")
	ok([1, 2, 3, 4].map(func(l: int) -> int: return CombatMath.xp_need(l, 50, 1.35)) == [50, 127, 220, 325], "XP len cap 50/127/220/325")
	ok(is_equal_approx(CombatMath.weapon_mult(5, 0.12), 1.48), "vu khi cap 5 = +48%")
	var h := mk(60, 0); var c := 0
	while not h.dead:
		h.hit(20, 1, 1, false); c += 1
	ok(c == 3, "da cuoi ha quai 60 HP trong 3 hit")
	# trang thai + phan ung
	h = mk(300, 0); var re: Array = []; h.reacted.connect(func(r: Dictionary) -> void: re.append(r); h.reaction_hit(int(r.damage)))
	h.hit(8, 1, 1, false, "oil"); ok(h.status.has("oil") and is_equal_approx(h.status.slow(), 0.8), "dau lam cham 20%")
	h.hit(30, 1, 1, false, "fire"); ok(h.hp == 300 - 8 - 30 - 40 and re.size() == 1 and not h.status.has("oil"), "dau+lua: 30 truc tiep + 40 phan ung, dau bi xoa")
	h.hit(8, 1, 1, false, "oil"); h.hit(30, 1, 1, false, "fire"); ok(re.size() == 1, "khoa phan ung 0,5 giay")
	var s := StatusSet.new(Data.statuses); s.apply("fire"); var t := 0
	for i in 400: t += s.step(1.0 / 60.0)
	ok(t == 15 and not s.has("burn"), "Burn 3 tick x 5")
	s = StatusSet.new(Data.statuses); s.apply("oil"); s.step(4.0); s.apply("oil"); s.step(4.0); ok(s.has("oil"), "ap lai dau lam moi thoi han"); s.step(1.1); ok(not s.has("oil"), "dau het sau 5 giay")
	h = mk(20, 0); var d: Array = []; h.died.connect(func() -> void: d.append(1)); h.hit(50, 1, 1, false); h.hit(50, 1, 1, false); h.reaction_hit(40); ok(d.size() == 1, "chet chi xu ly mot lan")
	# kinh te
	reset(); Progress.s.wallet.gold = 29; Progress.s.wallet.stone = 5; ok(not Progress.upgrade_weapon("pebble") and Progress.have("stone") == 5 and Progress.have("gold") == 29, "29 vang: nang cap that bai, khong mat da")
	Progress.s.wallet.gold = 30; ok(Progress.upgrade_weapon("pebble") and Progress.have("gold") == 0 and Progress.have("stone") == 0 and int(Progress.s.weapons.pebble) == 2, "30 vang + 5 da: len cap 2"); ok(not Progress.upgrade_weapon("pebble"), "bam nhanh lan hai khong tru tien")
	Progress.s.wallet = {"gold": 40, "stone": 0, "wood": 6, "bone": 0, "gem": 0}; ok(Progress.craft("oil_flask") and not Progress.craft("oil_flask") and Progress.have("gold") == 20 and Progress.have("wood") == 3, "che tao binh dau chi tru mot lan")
	reset(); ok(Progress.claim_once("boss:x", {"gold": 100}, ["village", "pet"]) and not Progress.claim_once("boss:x", {"gold": 100}) and Progress.have("gold") == 100 and Progress.s.unlocks.pet, "thuong boss lan dau chi nhan mot lan")
	# cap va o vu khi
	reset(); Progress.add_xp(50); ok(Progress.s.level == 2 and Progress.s.equipped == ["pebble", "fire_bomb"], "cap 2 mo bom lua va tu trang bi")
	Progress.s.wallet.gold = 20; Progress.s.wallet.wood = 3; ok(Progress.craft("oil_flask") and Progress.s.equipped == ["pebble", "fire_bomb", "oil_flask"], "che tao binh dau xong la tu trang bi")
	Progress.add_xp(Progress.xp_need()); var r := RandomNumberGenerator.new(); var ch := Progress.upgrade_choices(r); ok(ch.size() == 3 and ch[0] != ch[1] and ch[1] != ch[2] and ch[0] != ch[2], "3 the nang cap khac nhau"); ok(Progress.choose_upgrade(ch[0]) and Progress.choose_upgrade(ch[1]) and not Progress.choose_upgrade(ch[2]), "2 lan len cap = 2 lan chon")
	# nhiem vu
	reset()
	for i in 3: Progress.event("kill", "wild_boar", 1)
	ok(int(Progress.s.quests.index) == 1, "ha 3 quai xong nhiem vu 1"); Progress.event("kill", "wild_boar", 5); Progress.add_item("stone", 5); ok(int(Progress.s.quests.index) == 2, "nhat 5 da xong nhiem vu 2"); Progress.event("upgrade", "pebble", 1); ok(Progress.quest().id == "q_elite" and not Data.quests.chain.any(func(q: Dictionary) -> bool: return q.type == "reaction"), "khong con nhiem vu dau + lua"); Progress.event("kill", "stone_rhino", 1); ok(Progress.quest().id == "q_boss", "toi nhiem vu boss"); Progress.event("kill", "stonehorn_king", 1); ok(Progress.quest().is_empty(), "xong chuoi nhiem vu")
	# luu
	var st := SaveStore.new("user://test_save.json"); var a := SaveStore.fresh(); a.level = 4; a.wallet.gold = 77; ok(st.save(a), "luu"); a.level = 5; st.save(a); var q := st.load_save(); ok(q.source == "main" and q.data.level == 5 and q.data.wallet.gold == 77, "doc lai dung")
	var f := FileAccess.open(st.path, FileAccess.WRITE); f.store_string("{hong"); f.close(); q = st.load_save(); ok(q.source == "backup" and q.data.level == 4, "file hong thi dung backup")
	f = FileAccess.open(st.path + ".bak", FileAccess.WRITE); f.store_string("x"); f.close(); ok(st.load_save().source == "reset", "ca hai hong thi bao truoc khi dat lai")
	var v := SaveStore.validate({"schema_version": 1, "level": 2.0, "wallet": {"gold": -5, "rac": 9}, "weapons": {"pebble": 3.0, "sung": 1}, "equipped": ["sung", "pebble"]}); ok(v.schema_version == SaveStore.VERSION and v.wallet.gold == 0 and not v.wallet.has("rac") and not v.weapons.has("sung") and v.equipped == ["pebble"], "nang version, bo ID la, khong am")
	ok(SaveStore.validate({"schema_version": 99}).is_empty(), "tu choi version moi hon")
	for p: String in [st.path, st.path + ".bak"]: DirAccess.remove_absolute(p)
	ok(Frame.aspect_for(Vector2(1920, 950)) == Window.CONTENT_SCALE_ASPECT_KEEP and Frame.aspect_for(Vector2(900, 420)) == Window.CONTENT_SCALE_ASPECT_KEEP, "cua so rong: giu khung doc")
	ok(Frame.aspect_for(Vector2(390, 844)) == Window.CONTENT_SCALE_ASPECT_EXPAND and Frame.aspect_for(Vector2(768, 1024)) == Window.CONTENT_SCALE_ASPECT_EXPAND, "dien thoai, may tinh bang doc: day man hinh")
	print("KET QUA %d/%d dat" % [n - fails, n]); get_tree().quit(1 if fails else 0)
