extends SceneTree
var scene: Node
var f := 0
func _initialize() -> void:
	scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
func _process(_d: float) -> bool:
	f += 1
	var door = scene.get_node("Level/Apartment/Structure/Door")
	var rain = scene.get_node("RainSound")
	var p: Node3D = scene.get_node("Player")
	if f == 120:
		print("closed yaw=", door.rotation_degrees.y, " prompt=", door.prompt, " rain_db=", rain.volume_db, " bus=", rain.bus)
		door.interact(p)
	if f == 200:
		print("open yaw=", door.rotation_degrees.y, " prompt=", door.prompt, " rain_db=", rain.volume_db)
		p.global_position = Vector3(-6.0, 0.15, 7.45)
	if f == 320:
		print("outside rain_db=", rain.volume_db)
		p.global_position = Vector3(-8.5, 0.15, 7.45)
		p.rotation_degrees.y = -90
		Input.action_press("move_forward")
	if f % 40 == 0 and f > 320 and f < 600:
		print("  x=", p.global_position.x, " y=", p.global_position.y)
	if f == 600:
		print("walk through doorway x=", p.global_position.x)
		Input.action_release("move_forward")
		print("is_open before reset=", door.is_open, " closed_yaw=", door._closed_yaw)
		door.reset_loop()
	if f == 640:
		print("after reset yaw=", door.rotation_degrees.y)
		return true
	return false
