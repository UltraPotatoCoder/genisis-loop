extends SceneTree
var sc: Node
var f := 0
func _initialize() -> void:
	sc = load("res://scenes/main.tscn").instantiate()
	root.add_child(sc)
func _process(_d: float) -> bool:
	f += 1
	if f < 3: return false
	var bad := 0; var n := 0
	for d in sc.find_children("*", "StaticBody3D", true, false):
		if d.scene_file_path != "res://scenes/props/street/dumpster.tscn": continue
		n += 1
		var back: Vector3 = d.global_basis.z.normalized()
		var ss: PhysicsDirectSpaceState3D = d.get_world_3d().direct_space_state
		var from: Vector3 = d.global_position + Vector3(0, 0.7, 0)
		var q := PhysicsRayQueryParameters3D.create(from, from + back * 1.2); q.exclude = [d.get_rid()]
		var q2 := PhysicsRayQueryParameters3D.create(from, from - back * 1.2); q2.exclude = [d.get_rid()]
		var wall_behind := not ss.intersect_ray(q).is_empty()
		var wall_front := not ss.intersect_ray(q2).is_empty()
		if not wall_behind or wall_front: bad += 1
	print("dumpsters ", n, " virados ao contrário ", bad)
	return true
