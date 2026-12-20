extends SceneTree
var f := 0
var scene: Node
var p: CharacterBody3D
var heard := {}
var last := ""
func _initialize() -> void:
	scene = load("res://scenes/main.tscn").instantiate()
	scene.get_node("LoopManager").process_mode = Node.PROCESS_MODE_DISABLED
	scene.get_node("LoopManager/Overlay/Fade").visible = false
	root.add_child(scene)
func _process(_d: float) -> bool:
	f += 1
	p = scene.get_node("Player")
	var fs: AudioStreamPlayer = p.get_node_or_null("Footsteps")
	if fs and fs.playing and fs.stream and fs.stream.resource_path != last:
		last = fs.stream.resource_path
		var k := last.get_file().split("_")[1]
		heard[k] = heard.get(k, 0) + 1
	if f == 10:
		# quarto: anda a olhar para baixo
		p.get_node("Head").rotation.x = deg_to_rad(-70)
		Input.action_press("move_forward")
	if f == 60:
		root.get_texture().get_image().save_png("/tmp/body_room.png")
		print("quarto ", heard); heard.clear()
		p.global_position = Vector3(5.2, 0.4, 20); p.rotation.y = 0  # passeio
	if f == 150:
		root.get_texture().get_image().save_png("/tmp/body_walk.png")
		print("passeio ", heard); heard.clear()
		p.global_position = Vector3(1.5, 0.1, 20)  # estrada
	if f == 240:
		print("estrada ", heard); heard.clear()
		Input.action_release("move_forward")
	if f == 300:
		root.get_texture().get_image().save_png("/tmp/body_stand.png")
		return true
	return false
