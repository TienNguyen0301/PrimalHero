extends SceneTree
func _init() -> void:
	for d: String in ["scripts/turtle", "scripts/ui", "scripts/ai", "scripts/save", "scripts/services", "tests"]:
		for f in DirAccess.get_files_at("res://" + d):
			if f.ends_with(".gd") and f != "soat.gd": load("res://%s/%s" % [d, f])
	print("SOAT XONG"); quit()
