extends SceneTree
var f := 0
var scene: Node
var p: CharacterBody3D
var o: Node3D
var step := 0
var heard := {}
func _initialize() -> void:
	scene = load("res://scenes/main.tscn").instantiate()
	scene.get_node("LoopManager").process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(scene)
func go(local_from: Vector3, local_dir: Vector3) -> void:
	p.global_position = o.to_global(local_from) + Vector3(0, 0.05, 0); p.velocity = Vector3.ZERO
	var d := o.global_basis * local_dir
	p.rotation.y = atan2(-d.x, -d.z)
	Input.action_press("move_forward")
func where(label: String) -> void:
	print(label, " local=", o.to_local(p.global_position).snapped(Vector3.ONE * 0.01))
func _process(_d: float) -> bool:
	f += 1
	p = scene.get_node("Player"); o = scene.get_node("Level/Street/MeridianOffice")
	var fs: AudioStreamPlayer = p.get_node_or_null("Footsteps")
	if fs and fs.playing and fs.stream:
		var k := fs.stream.resource_path.get_file().split("_")[1]; heard[k] = true
	var S := o.get_node("Structure")
	if f == 20:
		go(Vector3(-0.5, 0, 3.0), Vector3(0, 0, -1))   # do passeio para a porta fechada
	if f == 140:
		where("porta fechada (z deve ficar > 0)"); Input.action_release("move_forward")
		S.get_node("EntranceDoorL").interact(p); S.get_node("EntranceDoorR").interact(p)
	if f == 180:
		go(Vector3(-0.5, 0, 3.0), Vector3(0, 0, -1))
	if f == 480:
		where("porta aberta (z deve ser < -1)"); print("som: ", heard); heard.clear()
		Input.action_release("move_forward")
		S.get_node("DoorOpenSpace").interact(p)
	if f == 520:
		go(Vector3(-1.1, 0, -2.5), Vector3(0, 0, -1))
	if f == 670:
		where("open space (z deve ser < -5)"); print("som: ", heard); Input.action_release("move_forward")
		S.get_node("DoorConference").interact(p)
	if f == 710:
		go(Vector3(1.6, 0, -11.0), Vector3(1, 0, 0))
	if f == 830:
		where("reuniões (x deve ser > 2.8)"); print("som: ", heard); Input.action_release("move_forward")
		go(Vector3(1.6, 0, -6.7), Vector3(1, 0, 0))   # porta do supervisor ainda fechada
	if f == 950:
		where("supervisor fechado (x deve ficar < 2.5)"); Input.action_release("move_forward")
		return true
	return false
