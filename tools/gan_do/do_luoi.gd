extends Node3D
func _ready() -> void:
	for id: String in Data.beasts.items.keys() + ["tg_cuff_spike", "tg_cuff_stone", "tg_horn", "tg_crown", "tg_spike", "tg_plate"]:
		var th: bool = Data.beasts.items.has(id); var m: Node3D = Data.model("creatures" if th else "env", Data.beasts.items[id].model if th else id).instantiate(); add_child(m); var out := PackedVector3Array()
		for mi: MeshInstance3D in m.find_children("*", "MeshInstance3D", true, false):
			var r2 := Transform3D.IDENTITY; var q: Node = mi
			while q != m: r2 = (q as Node3D).transform * r2; q = q.get_parent()
			for p in mi.mesh.get_faces(): out.append(r2 * p)
		var f := FileAccess.open(OS.get_environment("RA") + "/" + id + ".bin", FileAccess.WRITE); f.store_buffer(out.to_byte_array()); f.close(); print("LUOI ", id, " ", out.size() / 3); m.queue_free()
	get_tree().quit()
