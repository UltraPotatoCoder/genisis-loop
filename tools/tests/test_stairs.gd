extends SceneTree
var f := 0
var scene: Node
var p: CharacterBody3D
var o: Node3D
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
	print(label, " local=", o.to_local(p.global_position).snapped(Vector3.ONE * 0.01), " som=", heard); heard.clear()
func _process(_d: float) -> bool:
	f += 1
	p = scene.get_node("Player"); o = scene.get_node("Level/Street/MeridianOffice")
	var fs: AudioStreamPlayer = p.get_node_or_null("Footsteps")
	if fs and fs.playing and fs.stream:
		heard[fs.stream.resource_path.get_file().split("_")[1]] = true
	var plan := [
		[Vector3(-7.74, 0.02, -10.0), Vector3(0, 0, -1), "A0 -> patamar (y~1.7)"],
		[Vector3(-6.05, 1.72, -15.3), Vector3(0, 0, 1), "B0 -> piso 1 (y~3.4, z>-11.4)"],
		[Vector3(-7.74, 3.42, -10.0), Vector3(0, 0, -1), "A1 -> patamar (y~5.1)"],
		[Vector3(-6.05, 5.12, -15.3), Vector3(0, 0, 1), "B1 -> piso 2 (y~6.8)"],
		[Vector3(-7.74, 6.82, -10.0), Vector3(0, 0, -1), "guarda piso 2 (z>-11.4, y 6.8)"],
		[Vector3(-6.05, 0.02, -10.0), Vector3(0, 0, -1), "debaixo da escada bloqueado (z>-11.4)"],
		[Vector3(-3.0, 6.82, -7.0), Vector3(0, 0, -1), "porta auditório fechada (z>-7.8)"],
		[Vector3(-3.0, 3.42, -6.0), Vector3(1, 0, 0), "lounge -> copa pelo vão? (x 0.5 parede) "],
		[Vector3(-1.0, 3.42, -3.6), Vector3(1, 0, 0), "lounge -> copa (x>1.5)"],
	]
	var idx := int((f - 20) / 220)
	var ph := (f - 20) % 220
	if f >= 20 and idx < plan.size():
		if ph == 0: go(plan[idx][0], plan[idx][1])
		if ph == 200:
			where(plan[idx][2]); Input.action_release("move_forward")
	if idx >= plan.size():
		return true
	return false
