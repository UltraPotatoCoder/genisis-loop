extends SceneTree
var scene: Node
var f := 0
func _initialize() -> void:
	scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
func _process(_d: float) -> bool:
	f += 1
	if f < 3: return false
	var bad := 0
	var fes := scene.find_children("*", "FireEscape", true, false)
	for fe in fes:
		var b: Node3D = fe.get_parent().get_parent()
		var box := AABB(); var first := true
		for m in b.find_children("*", "MeshInstance3D", true, false):
			if fe.is_ancestor_of(m) or (fe.get_parent().is_ancestor_of(m) and not str(m.get_path()).contains("/Shop/")): continue
			var a: AABB = m.global_transform * m.get_aabb()
			box = a if first else box.merge(a); first = false
		var ok := true
		var msgs := []
		for p in [Vector3(0,0,0), Vector3(6,0,0), Vector3(0, fe.levels*3.0+1.0, 0), Vector3(6, fe.levels*3.0+1.0, 0)]:
			var g: Vector3 = fe.to_global(p + Vector3(0,0,-0.05))
			if not box.grow(0.05).has_point(g): ok = false; msgs.append(str(p))
		# a frente da escada não pode tocar noutro prédio
		if not ok: bad += 1; print(fe.get_path(), " fora: ", msgs, " box ", box)
	print("fire escapes ", fes.size(), " com problemas ", bad)
	return true
