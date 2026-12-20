extends SceneTree
var scene: Node
var f := 0
var fe: Node3D
var p: CharacterBody3D
func _initialize() -> void:
	scene = load("res://scenes/main.tscn").instantiate()
	scene.get_node("LoopManager").process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(scene)
func face(dir: Vector3) -> void:
	p.rotation.y = atan2(-dir.x, -dir.z)
func start(local: Vector3, dir: Vector3) -> void:
	p.global_position = fe.to_global(local); p.velocity = Vector3.ZERO
	face(dir); Input.action_press("move_forward"); Input.action_press("sprint")
func report(label: String) -> void:
	var l := fe.to_local(p.global_position)
	print(label, " local=", l.snapped(Vector3.ONE * 0.01))
func _process(_d: float) -> bool:
	f += 1
	p = scene.get_node("Player")
	if f == 30:
		for n in scene.find_children("*", "StaticBody3D", true, false):
			if n.get_script() and n.get_script().resource_path.ends_with("fire_escape.gd") and fe == null and n.get("levels") >= 3:
				fe = n
		# lanço 1 (faixa de fora, y 3..6), a meio: anda para fora
		start(Vector3(3.0, 4.6, 1.275), fe.global_basis.z)
	if f == 150: report("lanço1 para fora (z deve ficar < 1.7)"); start(Vector3(3.0, 4.6, 1.275), -fe.global_basis.z)
	if f == 270: report("lanço1 para dentro (z deve ficar > 0.85)"); start(Vector3(3.0, 1.6, 0.425), fe.global_basis.z)
	if f == 390: report("lanço0 para fora (z deve ficar < 0.85)"); Input.action_release("sprint"); Input.action_release("move_forward"); return true
	return false
