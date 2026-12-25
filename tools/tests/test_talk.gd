extends SceneTree
var scene: Node
var f := 0
var c: Node3D
var p0: Vector3
func _initialize() -> void:
	scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
func face_dot(n: Node3D, target: Vector3) -> float:
	var fwd := -n.global_transform.basis.z; fwd.y = 0
	var d := target - n.global_position; d.y = 0
	return fwd.normalized().dot(d.normalized())
func _process(_d: float) -> bool:
	f += 1
	var p: Node3D = scene.get_node("Player")
	if f == 60:
		c = scene.get_node("Level/NPCs/Citizens").get_child(0)
		p.global_position = c.global_position + Vector3(1.5, 0, 1.0)
		c.interact(p); p0 = c.global_position
	if f == 150:
		print("citizen moved=", snappedf(c.global_position.distance_to(p0), 0.01), " facing=", snappedf(face_dot(c, p.global_position), 0.01))
		var m: Node3D = scene.get_node("Level/NPCs/Mara")
		p.global_position = m.global_position + Vector3(1.2, 0, 0.8)
		var d := m.global_position - p.global_position
		p.rotation.y = atan2(-d.x, -d.z)
		m.interact(p)
	if f == 240:
		var m: Node3D = scene.get_node("Level/NPCs/Mara")
		print("mara facing=", snappedf(face_dot(m, p.global_position), 0.01))
	if f == 1500:
		print("t=", Time.get_ticks_msec(), " citizen later moved=", snappedf(c.global_position.distance_to(p0), 0.01))
		return true
	return false
