extends Node
## Quay không người: -- phong=show|san kich=<bài> quay=<giây> [ra=<thư mục>]. Dùng được với quay_ss.sh (cảnh vfx_show/quay).
func _ready() -> void:
	SanVfx.own_save(); Late.start(get_tree())
	while not Late.full: await get_tree().process_frame
	add_child(load("res://scripts/b4x/san_vfx/%s.tscn" % ("show" if SanVfx.arg("phong") == "show" else "san")).instantiate())
