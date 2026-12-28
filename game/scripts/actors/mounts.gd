class_name Mounts
extends RefCounted
## Dựng model thú cưỡi, kèm kiểu yên đã mua.
static func make(id: String, saddle: String = "-") -> Node3D:
	var m: Node3D = Data.model("creatures", Data.mounts.items[id].model).instantiate(); var mats := Toon.calm(Toon.apply(m, true, 0.9)); var s := String(Progress.s.look.saddle) if saddle == "-" else saddle
	if s != "":
		for q in mats: q.set_shader_parameter("tex", load("res://assets/models/creatures/skins/%s_%s.jpg" % [Data.mounts.items[id].model, s]))
	var ap := Toon.anim(m); Toon.loops(ap, ["idle", "run"]); ap.play("idle")
	if Data.mounts.items[id].has("eye"): Blink.put(m, Data.mounts.items[id].eye)
	return m
