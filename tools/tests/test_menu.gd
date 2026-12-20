extends SceneTree
var f := 0
var menu: Node
var yaw0 := 0.0
func _initialize() -> void:
	change_scene_to_file("res://scenes/menu/main_menu.tscn")
func _process(_d: float) -> bool:
	f += 1
	if f == 150:
		menu = current_scene
		print("menu ", menu.name, " foco ", root.gui_get_focus_owner().text if root.gui_get_focus_owner() else "nenhum", " vento db ", snappedf(menu._wind.volume_db, 0.1), " a tocar ", menu._wind.playing)
		root.get_texture().get_image().save_png("/tmp/menu0.png")
		var ev := InputEventAction.new(); ev.action = "ui_down"; ev.pressed = true
		Input.parse_input_event(ev)
	if f == 154:
		print("depois de baixo, foco ", root.gui_get_focus_owner().text)
		root.get_texture().get_image().save_png("/tmp/menu1.png")
		menu._start_game()
	if f > 154 and f < 2000 and current_scene and current_scene.name != "MainMenu" and yaw0 == 0.0:
		var p: Node3D = current_scene.get_node("Player")
		print("jogo carregado: ", current_scene.name, " frame ", f)
		yaw0 = p.rotation.y + 0.0001
		Input.action_press("zoom")
		Input.action_press("look_right", 1.0)
	if yaw0 != 0.0:
		var p: Node3D = current_scene.get_node("Player")
		var cam: Camera3D = p.get_node("Head/Camera3D")
		if f % 30 == 0 and cam.fov < 40:
			print("fov com zoom ", snappedf(cam.fov, 0.1), " rodou ", snappedf(rad_to_deg(p.rotation.y - yaw0), 0.1), "°")
			Input.action_release("zoom"); Input.action_release("look_right")
			yaw0 = -999.0
	if yaw0 == -999.0 and f % 30 == 15:
		var cam: Camera3D = current_scene.get_node("Player/Head/Camera3D")
		print("fov sem zoom ", snappedf(cam.fov, 0.1))
		return true
	return f > 3000
