extends SceneTree
var scene: Node
var f := 0
func _initialize() -> void:
	scene = load("res://scenes/main.tscn").instantiate()
	scene.get_node("LoopManager").process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(scene)
func _physics_process(_d: float) -> bool:
	f += 1
	var p: CharacterBody3D = scene.get_node("Player")
	if f == 2:
		p.global_position = Vector3(-2.5, 0.3, -5.0); p.rotation = Vector3.ZERO
	if f == 30:
		print("start ", p.global_position)
		Input.action_press("move_left")
	if f == 150:
		Input.action_release("move_left")
		print("after left (curb L) ", p.global_position)
		Input.action_press("move_right")
	if f == 400:
		Input.action_release("move_right")
		print("after right (down + curb R) ", p.global_position); for i in p.get_slide_collision_count(): print("  hit ", (p.get_slide_collision(i).get_collider() as Node).get_path())
		Input.action_press("move_left")
	if f == 520:
		print("back left ", p.global_position)
		return true
	return false
