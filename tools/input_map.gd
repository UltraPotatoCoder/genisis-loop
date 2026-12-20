extends SceneTree
## Acrescenta o comando (Xbox / 8BitDo / outros com mapeamento SDL) e o zoom ao mapa de entradas.
func key_ev(code: int) -> InputEventKey:
	var e := InputEventKey.new(); e.physical_keycode = code; return e
func axis(a: int, v: float) -> InputEventJoypadMotion:
	var e := InputEventJoypadMotion.new(); e.device = -1; e.axis = a; e.axis_value = v; return e
func btn(b: int) -> InputEventJoypadButton:
	var e := InputEventJoypadButton.new(); e.device = -1; e.button_index = b; return e
func mouse(b: int) -> InputEventMouseButton:
	var e := InputEventMouseButton.new(); e.device = -1; e.button_index = b; return e
func setact(name: String, dz: float, extra: Array) -> void:
	var cur = ProjectSettings.get_setting("input/" + name, {"deadzone": dz, "events": []})
	var evs: Array = []
	for e in cur.events:
		if not (e is InputEventJoypadMotion or e is InputEventJoypadButton or (e is InputEventMouseButton) or (name == "pause")):
			evs.append(e)
	evs.append_array(extra)
	ProjectSettings.set_setting("input/" + name, {"deadzone": dz, "events": evs})
func _initialize() -> void:
	setact("move_forward", 0.2, [axis(JOY_AXIS_LEFT_Y, -1.0)])
	setact("move_back", 0.2, [axis(JOY_AXIS_LEFT_Y, 1.0)])
	setact("move_left", 0.2, [axis(JOY_AXIS_LEFT_X, -1.0)])
	setact("move_right", 0.2, [axis(JOY_AXIS_LEFT_X, 1.0)])
	setact("sprint", 0.2, [btn(JOY_BUTTON_LEFT_STICK), btn(JOY_BUTTON_LEFT_SHOULDER)])
	setact("interact", 0.2, [btn(JOY_BUTTON_A)])
	setact("look_left", 0.15, [axis(JOY_AXIS_RIGHT_X, -1.0)])
	setact("look_right", 0.15, [axis(JOY_AXIS_RIGHT_X, 1.0)])
	setact("look_up", 0.15, [axis(JOY_AXIS_RIGHT_Y, -1.0)])
	setact("look_down", 0.15, [axis(JOY_AXIS_RIGHT_Y, 1.0)])
	setact("pause", 0.2, [key_ev(KEY_ESCAPE), btn(JOY_BUTTON_START)])
	setact("zoom", 0.3, [mouse(MOUSE_BUTTON_MIDDLE), axis(JOY_AXIS_TRIGGER_LEFT, 1.0)])
	print("save ", ProjectSettings.save())
	quit()
