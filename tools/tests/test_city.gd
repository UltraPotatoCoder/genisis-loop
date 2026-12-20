extends SceneTree
var scene: Node
var f := 0
var fe: Node3D
var p: CharacterBody3D
var shop: Node3D
var phase := 0
func _initialize() -> void:
	scene = load("res://scenes/main.tscn").instantiate()
	scene.get_node("LoopManager").process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(scene)
func face(dir: Vector3) -> void:
	p.rotation.y = atan2(-dir.x, -dir.z)
func _process(_d: float) -> bool:
	f += 1
	p = scene.get_node("Player")
	if f == 30:
		for n in scene.find_children("*", "StaticBody3D", true, false):
			if n.get_script() and n.get_script().resource_path.ends_with("fire_escape.gd") and fe == null and n.get("levels") >= 2:
				fe = n
		print("fe ", fe.get_path(), " levels ", fe.get("levels"))
		p.global_position = fe.to_global(Vector3(0.6, 0.05, 0.425))
		face(fe.global_basis.x)
		Input.action_press("move_forward")
	if f == 330:
		print("after flight0 y=", snappedf(p.global_position.y - fe.global_position.y, 0.01), " local=", fe.to_local(p.global_position))
		# vira para a faixa de fora e sobe o lanço 1 (para -x)
		p.global_position = fe.to_global(Vector3(5.4, 3.05, 1.275))
		face(-fe.global_basis.x)
	if f == 630:
		print("after flight1 y=", snappedf(p.global_position.y - fe.global_position.y, 0.01), " local=", fe.to_local(p.global_position))
		Input.action_release("move_forward")
		for n in scene.find_children("Shop", "Node3D", true, false):
			shop = n; break
		var front: Node3D = shop.get_node("ShopFront")
		p.global_position = front.to_global(Vector3(0, 0.1, 2.0))
		face(-front.global_basis.z)
		Input.action_press("move_forward")
	if f == 900:
		Input.action_release("move_forward")
		var front: Node3D = shop.get_node("ShopFront")
		print("shop local z=", snappedf(front.to_local(p.global_position).z, 0.01), " (negativo = dentro)")
		return true
	return false
