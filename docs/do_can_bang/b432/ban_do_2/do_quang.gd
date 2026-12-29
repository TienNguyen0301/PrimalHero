extends "res://tests/test_b43_tuyen.gd"
## Quãng đường mỗi ngày, bố cục cũ so với mới: từ chỗ xuống tới mục tiêu xa nhất; đi hết 10 mỏ lớn và mục tiêu rồi về. Mọi ngày, mọi lối có bản đồ.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS; seed(3); Progress.mode = "rua"; SV = "user://do_quang.json"; Progress.store = SaveStore.new(SV); _xoa(); bat = Data.layouts.on.duplicate(); var g := {}
	for v in range(1, 6):
		await _vao_vung(v)
		for c in range(1, int(Tribe.LENS[v - 1]) + 1):
			_ngay_(v, c)
			for r: String in _cac_loi():
				for moi: bool in [false, true]:
					for k: String in KHUNG: Data.layouts.on[k] = moi and bat[k]
					Tribe.d()["route"] = r; tw._drop_hunt(); await get_tree().process_frame; tw._build_hunt(); tw._clear_enemies(); tw.at = "hunt"; tw.solids = tw._hsol; tw.guide.org = Vector3(8, 0, 5); tw.guide.build()
					var dau := tw.shell.tail() + Vector3(-1.0, 0, 2.9); var mo: Array = tw._nodes.slice(0, 10).map(func(q: Dictionary) -> Vector3: return q.p); var xa := 0.0
					for k: String in ["chest", "heart", "cage"]:
						if tw.def.has(k): var z := Vector3(tw.def[k][0], 0, tw.def[k][1]); mo.append(z); xa = maxf(xa, _quang(dau, z))
					var kh := "%s %s" % ["mới" if moi else "cũ ", {"safe": "an toàn", "danger": "nguy hiểm", "": "một lối"}[r]]
					if not g.has(kh): g[kh] = [[], []]
					g[kh][0].append(_chuyen(mo, dau))
					if xa > 0.0: g[kh][1].append(xa)
	for k: String in g:
		for i in 2: g[k][i].sort()
		var a: Array = g[k][0]; var b: Array = g[k][1]; print("QUANG %s: %d bản đồ, chuyến trọn trung vị %.0f m (%.0f tới %.0f); tới mục tiêu %s" % [k, a.size(), a[a.size() / 2], a[0], a[-1], "không có" if b.is_empty() else "trung vị %.0f m (%.0f tới %.0f)" % [b[b.size() / 2], b[0], b[-1]]])
	get_tree().quit()
