extends SceneTree
var f := 0
var st: Node
func press(a: String) -> void:
	var e := InputEventAction.new(); e.action = a; e.pressed = true; Input.parse_input_event(e)
	var r := InputEventAction.new(); r.action = a; r.pressed = false; Input.parse_input_event(r)
func _initialize() -> void:
	change_scene_to_file("res://scenes/menu/main_menu.tscn")
func _process(_d: float) -> bool:
	f += 1
	if f == 120:
		st = root.get_node("Settings")
		root.get_texture().get_image().save_png("/tmp/set0.png")
		press("pause")
	if f == 125:
		print("menu: aberto ", st.is_open(), " pausado ", paused, " buses ", AudioServer.bus_count, " wind bus ", current_scene._wind.bus)
		root.get_texture().get_image().save_png("/tmp/set1.png")
		press("ui_cancel")
	if f == 130:
		print("fechou ", not st.is_open(), " foco ", root.gui_get_focus_owner().text if root.gui_get_focus_owner() else "-")
		current_scene._start_game()
	if f > 130 and current_scene and current_scene.name == "Vesper" and f < 5000 and not has_meta("g"):
		set_meta("g", f)
	if has_meta("g") and f == int(get_meta("g")) + 300:
		press("pause")
	if has_meta("g") and f == int(get_meta("g")) + 305:
		print("jogo: aberto ", st.is_open(), " pausado ", paused, " rain bus ", current_scene.get_node("RainSound").bus, " passos ", current_scene.get_node("Player/Footsteps").bus)
		st.set_value("video", "fov", 85.0); st.set_value("audio", "ambient", 0.5)
		print("fov ", current_scene.get_node("Player").base_fov, " amb db ", snappedf(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Ambiente")), 0.1), " rain send ", AudioServer.get_bus_send(AudioServer.get_bus_index("Rain")))
		root.get_texture().get_image().save_png("/tmp/set2.png")
		press("pause")
	if has_meta("g") and f == int(get_meta("g")) + 310:
		print("fechou ", not st.is_open(), " pausado ", paused, " rato ", Input.mouse_mode)
		st.set_value("video", "fov", 70.0); st.set_value("audio", "ambient", 1.0)
		return true
	return f > 6000
