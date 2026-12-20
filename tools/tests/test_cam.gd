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
		p.global_position = cam.to_global(Vector3(4, 0, 6)); p.global_position.y = 0.15
	if f == 200:
		print("near: pan=", snappedf(rad_to_deg(cam.get_node("Pan").rotation.y), 1), " expected~", snappedf(rad_to_deg(atan2(cam.to_local(p.global_position).x, cam.to_local(p.global_position).z)), 1))
		p.global_position = cam.to_global(Vector3(0, 0, 40)); p.global_position.y = 0.15
	if f == 400:
		print("far: pan=", snappedf(rad_to_deg(cam.get_node("Pan").rotation.y), 1))
		return true
	return false
