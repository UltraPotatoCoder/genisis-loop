extends SceneTree
var scene: Node
var f := 0
var gm: Node
var p: CharacterBody3D
var car: Node3D
var cpos: Vector3
var ppos: Vector3
func _initialize() -> void:
	scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	scene.get_node("LoopManager/Overlay/Fade").visible = false
func _process(_d: float) -> bool:
	f += 1
	if f == 10:
		gm = root.get_node("GodMode")
		p = scene.get_node("Player")
		print("notes_dir ", gm.notes_dir)
		gm.teleport_look(Vector3(14.4, 7.8, 14), Vector3(14.4, 7.0, 8.5))
	if f == 40:
		print("2º andar pos ", p.global_position.snapped(Vector3(0.01,0.01,0.01)))
		car = scene.get_node("Level/Street/Traffic/Car3"); cpos = car.global_position
		gm.set_time_scale(0.0)
	if f == 41:
		cpos = car.global_position
		gm.set_noclip(true); ppos = p.global_position
		Input.action_press("move_forward")
	if f == 80:
		Input.action_release("move_forward")
		print("tempo ", Engine.time_scale, " carro mexeu ", snappedf(car.global_position.distance_to(cpos), 0.01), " voo moveu ", snappedf(p.global_position.distance_to(ppos), 0.01))
		gm.set_time_scale(1.0); gm.set_noclip(false)
		gm.teleport_look(Vector3(0, 1.2, -42), Vector3(5.5, 0.2, -36))
	if f == 120:
		gm.start_note()
	if f == 130:
		gm._dialog_text.text = "Teste: o mupi tapa a montra?"
		gm._dialog_cat.select(1)
		gm._save_note()
		print("notas ", gm.notes.size(), " ", JSON.stringify(gm.notes[-1]))
		print("ficheiro ", FileAccess.file_exists(gm.notes_dir + "/notes.json"), " captura ", FileAccess.file_exists(gm.notes_dir + "/shots/note_001.jpg"))
		gm._info.visible = true
		gm.toggle_panel()
	if f == 150:
		pass
	if f == 151:
		root.get_texture().get_image().save_png("/tmp/god0.png")
		pass
	if f == 160:
		root.get_texture().get_image().save_png("/tmp/god1.png")
		gm._panel.get_child(0).get_child(1).current_tab = 2
	if f == 170:
		root.get_texture().get_image().save_png("/tmp/god2.png")
		gm.toggle_panel()
		gm.teleport_look(Vector3(0, 1.2, -42), Vector3(4.5, 0.2, -33))
	if f == 190:
		root.get_texture().get_image().save_png("/tmp/god3.png")
		return true
	return false
