class_name DaLua
extends Node3D
## Mốc "Đá Lửa" ở cuối đường chính ngày 1 (chủ: Level): khối đá cháy xếp chồng, khe rực cam, cột khói và đốm lửa.
## Khối chắn và việc vỡ tung do Terrain lo; ở đây chỉ có hình. Terrain gọi crack() ở cú húc đầu.
var _glows: Array[ShaderMaterial] = []

func build(sc: float) -> void:
	var k := sc / 1.7
	# model -> [màu, độ sáng khe, các khối [vị trí, xoay, cỡ]]: mỗi model gộp một lượt vẽ
	for q: Array in [["env_boulder_moss", Terrain.CHAR, 0.3, [[Vector3(0, -0.2, -0.3), 0.25, 3.3]]],
			["env_lava_wall", Color(0.92, 0.80, 0.76), 2.0, [[Vector3(0.1, 0, 1.9), 0.05, 1.9], [Vector3(-2.0, 0, 0.2), 1.25, 1.6], [Vector3(2.0, 0, 0.3), -1.2, 1.6], [Vector3(0.1, 2.75, 0.35), 0.35, 1.45]]],
			["env_basalt_spire", Color(0.80, 0.70, 0.70), 1.6, [[Vector3(-1.7, 0.6, -1.5), 0.6, 2.7], [Vector3(1.7, 0.2, -1.3), 2.4, 2.4], [Vector3(0.1, 3.5, -0.6), 4.0, 1.7]]]]:
		var at: Array = (q[3] as Array).map(func(x: Array) -> Transform3D: return Terrain._xf((x[0] as Vector3) * k, Vector3(0, float(x[1]), 0), float(x[2]) * k))
		for m: ShaderMaterial in Terrain.merged(self, q[0], at, true, q[1])[1]:
			m.set_shader_parameter("glow_k", float(q[2])); _glows.append(m)

func crack() -> void:  # cú húc đầu: khe sáng rực hẳn lên, khối nghiêng đi
	for m in _glows: m.set_shader_parameter("glow_k", float(m.get_shader_parameter("glow_k")) + 1.6)
	var t := create_tween(); t.tween_property(self, "rotation:z", 0.11, 0.25).set_trans(Tween.TRANS_BACK); t.parallel().tween_property(self, "scale", Vector3(1.06, 0.88, 1.06), 0.25)
	var mm := CanhNgay1.billboards(self, 9, true)  # lửa phụt ra từ các kẽ vừa nứt, cháy tiếp tới lúc vỡ
	var at := [Vector3(0.2, 2.2, 3.4), Vector3(-2.2, 1.9, 2.5), Vector3(2.4, 1.7, 2.4), Vector3(0.1, 4.9, 1.9), Vector3(-1.3, 3.8, 2.4), Vector3(1.6, 3.4, 2.6), Vector3(-3.3, 1.2, 1.2), Vector3(3.4, 1.2, 1.1), Vector3(0.0, 1.0, 3.9)]
	for i in 9:
		mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(0.55, 1.35, 1.0)), at[i]))
		mm.set_instance_color(i, Color(1.0, 0.5 + (i % 3) * 0.12, 0.1, 0.75))
	var fl := (get_child(get_child_count() - 1) as Node3D).create_tween().set_loops(); fl.tween_property(get_child(get_child_count() - 1), "scale", Vector3(1.0, 1.07, 1.0), 0.11); fl.tween_property(get_child(get_child_count() - 1), "scale", Vector3.ONE, 0.09)
