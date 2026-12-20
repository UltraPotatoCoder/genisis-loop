extends SceneTree
var scene: Node
var f := 0
var cam: Node3D
func _initialize() -> void:
	scene = load("res://scenes/main.tscn").instantiate()
	scene.get_node("LoopManager").process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(scene)
func _process(_d: float) -> bool:
	f += 1
	var p: Node3D = scene.get_node("Player")
	if f == 20:
		cam = scene.find_children("SecurityCamera*", "Node3D", true, false)[0]
		p.global_position = cam.to_global(Vector3(0, 0, 60))
	if f == 200:
		var lens: Node3D = cam.get_node("Pan/Tilt")
		print("idle lens dir y=", snappedf(lens.global_basis.z.y, 0.01), " (negativo = para baixo)")
		p.global_position = cam.to_global(Vector3(2, 0, 5)); p.global_position.y = 0.15
	if f == 400:
		var lens: Node3D = cam.get_node("Pan/Tilt")
		var to_p := (p.global_position + Vector3(0, 1.6, 0) - lens.global_position).normalized()
		print("tracking dot=", snappedf(lens.global_basis.z.normalized().dot(to_p), 0.01), " dir y=", snappedf(lens.global_basis.z.y, 0.01))
		return true
	return false
