extends CanvasLayer
## God mode para testar o jogo (só em builds de debug, por exemplo ao correr a partir do editor).
##
## F1  painel          F2  voar (noclip)          F3  parar / retomar o tempo
## F4  info no ecrã    F5  nova nota aqui         F6  teleportar para onde estou a olhar
## F7  voltar ao sítio anterior                   F8  mostrar / esconder marcadores
## F9  seletor de texturas: aponta para uma superfície (ver scripts/dev/texture_picker.gd)
## Com o painel aberto: clique direito no mundo teleporta para esse ponto.
##
## As notas ficam em res://dev_notes/notes.json (com capturas em dev_notes/shots/)
## para o Claude as ler e fazer as alterações. Num jogo exportado vão para user://dev_notes/.

const CATEGORIES := ["bug", "arte", "som", "gameplay", "ideia"]
const CAT_COLORS := {"bug": Color(1, 0.25, 0.2), "arte": Color(1, 0.6, 0.15), "som": Color(0.3, 0.85, 1),
	"gameplay": Color(1, 0.92, 0.3), "ideia": Color(0.8, 0.5, 1)}
const SPEEDS := [0.0, 0.1, 0.25, 0.5, 1.0, 2.0, 4.0]

var notes_dir := ""
var notes: Array = []
var spots: Array = []

var _player: CharacterBody3D
var _scene: Node
var _panel: PanelContainer
var _catcher: Control
var _info: Label
var _toast: Label
var _toast_time := 0.0
var _dialog: PanelContainer
var _dialog_title: Label
var _dialog_text: TextEdit
var _dialog_cat: OptionButton
var _pending_note := {}
var _markers: Node3D
var _markers_visible := true
var _noclip := false
var _fly_speed := 8.0
var _time_scale := 1.0
var _frozen := false
var _back: Array = [] # [posição, yaw, pitch]
var _last_us := 0
var _unshaded := false
var picker: Control # seletor de texturas (F9)

# controlos que se actualizam a cada frame
var _time_label: Label
var _day_slider: HSlider
var _day_dragging := false
var _loop_spin: SpinBox
var _flags_label: Label
var _notes_box: VBoxContainer
var _spots_box: VBoxContainer
var _spots: GridContainer
var _coords: LineEdit
var _find: LineEdit
var _spot_name: LineEdit
var _flag_name: LineEdit
var _awareness: HSlider
var _noclip_check: CheckBox
var _clock_check: CheckBox

func _ready() -> void:
	if not OS.is_debug_build():
		queue_free()
		return
	layer = 120
	process_mode = Node.PROCESS_MODE_ALWAYS
	notes_dir = ProjectSettings.globalize_path("res://dev_notes") if OS.has_feature("editor") else ProjectSettings.globalize_path("user://dev_notes")
	DirAccess.make_dir_recursive_absolute(notes_dir + "/shots")
	if not FileAccess.file_exists(notes_dir + "/.gdignore"):
		FileAccess.open(notes_dir + "/.gdignore", FileAccess.WRITE).store_string("")
	_load_files()
	_build_ui()
	picker = preload("res://scripts/dev/texture_picker.gd").new()
	picker.gm = self
	add_child(picker)
	_last_us = Time.get_ticks_usec()

# ---------------------------------------------------------------- ficheiros

func _load_json(path: String, key: String) -> Array:
	if not FileAccess.file_exists(path):
		return []
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if data is Dictionary and data.get(key) is Array:
		return data[key]
	return []

func _load_files() -> void:
	notes = _load_json(notes_dir + "/notes.json", "notes")
	spots = _load_json(notes_dir + "/spots.json", "spots")

func _save_notes() -> void:
	var f := FileAccess.open(notes_dir + "/notes.json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"jogo": "Genisis Loop", "notes": notes}, "\t"))

func _save_spots() -> void:
	var f := FileAccess.open(notes_dir + "/spots.json", FileAccess.WRITE)
	f.store_string(JSON.stringify({"spots": spots}, "\t"))

static func _v(a) -> Vector3:
	return Vector3(a[0], a[1], a[2]) if a is Array and a.size() >= 3 else Vector3.ZERO

static func _arr(v: Vector3) -> Array:
	return [snappedf(v.x, 0.01), snappedf(v.y, 0.01), snappedf(v.z, 0.01)]

# ---------------------------------------------------------------- jogo

func _find_player() -> bool:
	if is_instance_valid(_player) and _player.is_inside_tree():
		return true
	_player = get_tree().get_first_node_in_group("player") as CharacterBody3D
	if _player == null:
		return false
	_scene = get_tree().current_scene
	if _scene == null:
		_scene = _player.owner if _player.owner else _player.get_parent()
	_markers = Node3D.new()
	_markers.name = "DevMarkers"
	_scene.add_child(_markers)
	_fill_spots()
	_rebuild_markers()
	return true

func _loop() -> Node:
	return get_tree().get_first_node_in_group("loop_manager")

func _head() -> Node3D:
	return _player.get_node("Head")

func _cam() -> Camera3D:
	return get_viewport().get_camera_3d()

func _ray(from: Vector3, to: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(from, to)
	q.exclude = [_player.get_rid()]
	return _player.get_world_3d().direct_space_state.intersect_ray(q)

func _look_hit(dist := 500.0) -> Dictionary:
	var c := _cam()
	if c == null:
		return {}
	return _ray(c.global_position, c.global_position - c.global_basis.z * dist)

func _node_path(n: Node) -> String:
	if n == null or _scene == null:
		return ""
	return str(_scene.get_path_to(n))

func _clock_text() -> String:
	var lm := _loop()
	var s: float = lm.game_seconds() if lm else 0.0
	return "%02d:%02d:%02d" % [int(s / 3600.0), int(fmod(s, 3600.0) / 60.0), int(fmod(s, 60.0))]

func teleport(pos: Vector3, yaw := NAN, pitch := NAN) -> void:
	if not _find_player():
		return
	_back = [_player.global_position, _player.rotation.y, _head().rotation.x]
	_player.global_position = pos
	_player.velocity = Vector3.ZERO
	if not is_nan(yaw):
		_player.rotation.y = yaw
	if not is_nan(pitch):
		_head().rotation.x = pitch
	toast("Teleporte para %s" % str(pos.snapped(Vector3(0.1, 0.1, 0.1))))

func teleport_look(target: Vector3, from: Vector3) -> void:
	var d := target - (from + Vector3(0, 1.6, 0))
	teleport(from, atan2(-d.x, -d.z), atan2(d.y, Vector2(d.x, d.z).length()))

func teleport_to_hit(hit: Dictionary) -> void:
	if hit.is_empty():
		toast("Nada à vista para onde teleportar")
		return
	var p: Vector3 = hit.position
	var n: Vector3 = hit.normal
	if n.y > 0.6:
		teleport(p + Vector3(0, 0.05, 0))
	else:
		teleport(p + Vector3(n.x, 0, n.z).normalized() * 0.6 + Vector3(0, -0.8, 0))

## Fica a 3 m do objeto, do lado de onde vens, a olhar para ele.
func teleport_near(n: Node3D) -> void:
	if not _find_player():
		return
	var tgt := n.global_position
	var away := (_player.global_position - tgt) * Vector3(1, 0, 1)
	away = away.normalized() if away.length() > 0.1 else Vector3.BACK
	teleport_look(tgt + Vector3(0, 1.0, 0), tgt + away * 3.0 + Vector3(0, 0.2, 0))

func go_back() -> void:
	if _back.is_empty():
		toast("Ainda não há posição anterior")
		return
	var b := _back.duplicate()
	teleport(b[0], b[1], b[2])

func set_time_scale(s: float) -> void:
	_time_scale = s
	_frozen = s == 0.0
	Engine.time_scale = s
	toast("Tempo parado (F2 para voar)" if _frozen else "Velocidade do tempo x%s" % str(s))

func toggle_freeze() -> void:
	if _frozen:
		set_time_scale(1.0)
	else:
		set_time_scale(0.0)

func set_noclip(on: bool) -> void:
	if not _find_player():
		return
	_noclip = on
	_player.set_physics_process(not on and not _panel_open())
	_player.velocity = Vector3.ZERO
	if _noclip_check:
		_noclip_check.set_pressed_no_signal(on)
	toast("A voar: WASD, Espaço sobe, Ctrl desce, Shift rápido, roda do rato muda a velocidade" if on else "Voo desligado")

func _panel_open() -> bool:
	return (_panel and _panel.visible) or (_dialog and _dialog.visible) or (picker and picker.visible)

func _apply_input_lock() -> void:
	var open := _panel_open()
	_catcher.visible = _panel.visible and not _dialog.visible
	if _find_player():
		_player.set_physics_process(not open and not _noclip)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if open else Input.MOUSE_MODE_CAPTURED

func toggle_panel() -> void:
	if picker and picker.visible:
		picker.close()
	_panel.visible = not _panel.visible
	if _panel.visible:
		_refresh_lists()
	_apply_input_lock()

func toast(text: String, seconds := 2.5) -> void:
	_toast.text = text
	_toast.visible = true
	_toast_time = seconds

# ---------------------------------------------------------------- entrada

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		var k: int = (event as InputEventKey).keycode
		var handled := true
		match k:
			KEY_F1: toggle_panel()
			KEY_F2: set_noclip(not _noclip)
			KEY_F3: toggle_freeze()
			KEY_F4: _info.visible = not _info.visible
			KEY_F5: start_note()
			KEY_F6:
				if _find_player(): teleport_to_hit(_look_hit())
			KEY_F7: go_back()
			KEY_F8: set_markers_visible(not _markers_visible)
			KEY_F9: picker.toggle()
			_: handled = false
		if handled:
			get_viewport().set_input_as_handled()
			return
		if _dialog.visible and k == KEY_ENTER and (event as InputEventKey).ctrl_pressed:
			_save_note()
			get_viewport().set_input_as_handled()
		elif _dialog.visible and k == KEY_ESCAPE:
			_close_dialog()
			get_viewport().set_input_as_handled()
	if _noclip and event is InputEventMouseButton and event.pressed and not _panel_open():
		var b: int = (event as InputEventMouseButton).button_index
		if b == MOUSE_BUTTON_WHEEL_UP:
			_fly_speed = minf(_fly_speed * 1.25, 80.0); toast("Velocidade de voo %.1f m/s" % _fly_speed, 1.0)
		elif b == MOUSE_BUTTON_WHEEL_DOWN:
			_fly_speed = maxf(_fly_speed / 1.25, 1.0); toast("Velocidade de voo %.1f m/s" % _fly_speed, 1.0)

func _on_catcher_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and _find_player():
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			var c := _cam()
			var mp := get_viewport().get_mouse_position()
			var from := c.project_ray_origin(mp)
			teleport_to_hit(_ray(from, from + c.project_ray_normal(mp) * 500.0))

# ---------------------------------------------------------------- ciclo

func _process(_delta: float) -> void:
	var now := Time.get_ticks_usec()
	var dt := minf((now - _last_us) / 1000000.0, 0.1) # tempo real: funciona com o tempo parado
	_last_us = now
	if _toast_time > 0.0:
		_toast_time -= dt
		if _toast_time <= 0.0:
			_toast.visible = false
	if not _find_player():
		return
	if _noclip and not _panel_open():
		_fly(dt)
	if _info.visible:
		_update_info()
	if _panel.visible:
		_update_panel()

func _fly(dt: float) -> void:
	var c := _cam()
	if c == null:
		return
	var dir := Vector3.ZERO
	var b := c.global_basis
	if Input.is_action_pressed("move_forward"): dir -= b.z
	if Input.is_action_pressed("move_back"): dir += b.z
	if Input.is_action_pressed("move_left"): dir -= b.x
	if Input.is_action_pressed("move_right"): dir += b.x
	if Input.is_physical_key_pressed(KEY_SPACE): dir += Vector3.UP
	if Input.is_physical_key_pressed(KEY_CTRL): dir += Vector3.DOWN
	var sp := _fly_speed * (4.0 if Input.is_action_pressed("sprint") else 1.0)
	_player.global_position += dir.normalized() * sp * dt
	_player.velocity = Vector3.ZERO

func _update_info() -> void:
	var p := _player.global_position
	var hit := _look_hit(80.0)
	var target := "—"
	if not hit.is_empty():
		target = "%s  (%.1f m)" % [_node_path(hit.collider), p.distance_to(hit.position)]
	var lm := _loop()
	var gs := get_node_or_null("/root/GameState")
	var surf: String = _player.call("_surface") if _player.has_method("_surface") else "?"
	_info.text = "FPS %d   draw calls %d\npos %.2f, %.2f, %.2f   rumo %d°\nchão: %s\na olhar para: %s\nhora %s   dia %.0f/%.0f s   loop %s   tempo x%s%s%s" % [
		Engine.get_frames_per_second(), Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME),
		p.x, p.y, p.z, int(fposmod(rad_to_deg(_player.rotation.y), 360.0)), surf, target,
		_clock_text(), lm._time if lm else 0.0, lm.day_length if lm else 0.0,
		str(gs.loop_count) if gs else "?", str(_time_scale),
		"   VOO" if _noclip else "", "   RELÓGIO PARADO" if lm and not lm.is_processing() else ""]

func _update_panel() -> void:
	var lm := _loop()
	if lm:
		_time_label.text = "Hora do jogo: %s" % _clock_text()
		_day_slider.max_value = lm.day_length
		if not _day_dragging:
			_day_slider.set_value_no_signal(lm._time)
		_clock_check.set_pressed_no_signal(not lm.is_processing())
	var gs := get_node_or_null("/root/GameState")
	if gs:
		if not _loop_spin.get_line_edit().has_focus():
			_loop_spin.set_value_no_signal(gs.loop_count)
		_awareness.set_value_no_signal(gs.awareness)
		_flags_label.text = "Flags: " + (JSON.stringify(gs.flags) if not gs.flags.is_empty() else "(nenhuma)")

# ---------------------------------------------------------------- notas

func start_note() -> void:
	if not _find_player() or _dialog.visible:
		return
	var was_panel := _panel.visible
	_panel.visible = false
	_info_hidden_for_shot(true)
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	_info_hidden_for_shot(false)
	_panel.visible = was_panel
	var id := 1
	for n in notes:
		id = maxi(id, int(n.get("id", 0)) + 1)
	if img:
		if img.get_width() > 960:
			img.resize(960, int(960.0 * img.get_height() / img.get_width()), Image.INTERPOLATE_BILINEAR)
		img.save_jpg(notes_dir + "/shots/note_%03d.jpg" % id, 0.85)
	var hit := _look_hit(60.0)
	var c := _cam()
	var target_pos: Vector3 = hit.position if not hit.is_empty() else c.global_position - c.global_basis.z * 2.0
	var lm := _loop()
	var gs := get_node_or_null("/root/GameState")
	_pending_note = {
		"id": id,
		"estado": "aberta",
		"criada": Time.get_datetime_string_from_system(false, true),
		"jogador": {"pos": _arr(_player.global_position), "yaw": snappedf(_player.rotation.y, 0.001), "pitch": snappedf(_head().rotation.x, 0.001)},
		"alvo": {"pos": _arr(target_pos), "no": _node_path(hit.collider) if not hit.is_empty() else "",
			"distancia": snappedf(c.global_position.distance_to(target_pos), 0.01)},
		"loop": gs.loop_count if gs else 1,
		"hora_jogo": _clock_text() if lm else "",
		"captura": "shots/note_%03d.jpg" % id,
	}
	_dialog_title.text = "Nota #%d\na apontar para: %s" % [id, _pending_note.alvo.no if _pending_note.alvo.no != "" else "(nada, fica 2 m à frente)"]
	_dialog_text.text = ""
	_dialog.visible = true
	_apply_input_lock()
	_dialog_text.grab_focus()

func _info_hidden_for_shot(h: bool) -> void:
	for n in [_info, _toast]:
		if h:
			n.set_meta("was", n.visible); n.visible = false
		elif n.has_meta("was"):
			n.visible = n.get_meta("was")
	if _markers:
		_markers.visible = _markers_visible and not h

func _save_note() -> void:
	var txt := _dialog_text.text.strip_edges()
	if txt == "":
		toast("Escreve alguma coisa na nota")
		return
	_pending_note["categoria"] = CATEGORIES[_dialog_cat.selected]
	_pending_note["texto"] = txt
	notes.append(_pending_note)
	_save_notes()
	toast("Nota #%d guardada em %s" % [_pending_note.id, notes_dir.get_file() + "/notes.json"], 3.0)
	_close_dialog()
	_rebuild_markers()
	_refresh_lists()

func _close_dialog() -> void:
	_dialog.visible = false
	_apply_input_lock()

func delete_note(id: int) -> void:
	for i in notes.size():
		if int(notes[i].get("id", -1)) == id:
			notes.remove_at(i)
			break
	_save_notes()
	_rebuild_markers()
	_refresh_lists()

func toggle_note_state(id: int) -> void:
	for n in notes:
		if int(n.get("id", -1)) == id:
			n["estado"] = "resolvida" if n.get("estado") == "aberta" else "aberta"
	_save_notes()
	_rebuild_markers()
	_refresh_lists()

func go_to_note(n: Dictionary) -> void:
	var j: Dictionary = n.get("jogador", {})
	teleport(_v(j.get("pos")), float(j.get("yaw", 0.0)), float(j.get("pitch", 0.0)))

func set_markers_visible(on: bool) -> void:
	_markers_visible = on
	if _markers:
		_markers.visible = on
	toast("Marcadores visíveis" if on else "Marcadores escondidos", 1.2)

func _rebuild_markers() -> void:
	if not is_instance_valid(_markers):
		return
	for c in _markers.get_children():
		c.free()
	_markers.visible = _markers_visible
	for n in notes:
		var done: bool = n.get("estado") == "resolvida"
		var col: Color = Color(0.45, 0.9, 0.45) if done else CAT_COLORS.get(n.get("categoria", "bug"), Color.WHITE)
		var m := Node3D.new()
		m.position = _v(n.get("alvo", {}).get("pos"))
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.no_depth_test = true
		mat.albedo_color = col
		mat.render_priority = 10
		var gem := MeshInstance3D.new()
		var sm := SphereMesh.new(); sm.radius = 0.09; sm.height = 0.18; sm.radial_segments = 8; sm.rings = 4
		sm.material = mat
		gem.mesh = sm
		gem.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		m.add_child(gem)
		var lb := Label3D.new()
		var t: String = n.get("texto", "")
		lb.text = "#%d %s%s" % [n.get("id", 0), t.substr(0, 42), "…" if t.length() > 42 else ""]
		lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lb.no_depth_test = true
		lb.fixed_size = true
		lb.pixel_size = 0.0009
		lb.font_size = 28
		lb.outline_size = 8
		lb.modulate = col
		lb.position = Vector3(0, 0.22, 0)
		lb.render_priority = 11
		lb.outline_render_priority = 10
		m.add_child(lb)
		_markers.add_child(m)

# ---------------------------------------------------------------- interface

func _btn(parent: Node, text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	parent.add_child(b)
	return b

func _check(parent: Node, text: String, on: bool, cb: Callable) -> CheckBox:
	var c := CheckBox.new()
	c.text = text
	c.button_pressed = on
	c.focus_mode = Control.FOCUS_NONE
	c.toggled.connect(cb)
	parent.add_child(c)
	return c

func _row(parent: Node) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 4)
	parent.add_child(h)
	return h

func _label(parent: Node, text: String, size := 13) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	if not parent is HBoxContainer: # numa linha fica numa só linha
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l

func _tab(tabs: TabContainer, title: String) -> VBoxContainer:
	var sc := ScrollContainer.new()
	sc.name = title
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tabs.add_child(sc)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 6)
	sc.add_child(v)
	return v

func _box_style(alpha := 0.88) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.07, 0.07, 0.06, alpha)
	s.border_color = Color(0.85, 0.7, 0.3, 0.6)
	s.set_border_width_all(1)
	s.set_content_margin_all(10)
	s.set_corner_radius_all(4)
	return s

## Os sliders do tema por defeito quase não se vêem por cima do painel escuro.
func _style_sliders(n: Node) -> void:
	for c in n.get_children():
		if c is HSlider:
			var tr := StyleBoxFlat.new()
			tr.bg_color = Color(0.35, 0.32, 0.25); tr.content_margin_top = 3; tr.content_margin_bottom = 3
			var fill := StyleBoxFlat.new()
			fill.bg_color = Color(0.85, 0.7, 0.3); fill.content_margin_top = 3; fill.content_margin_bottom = 3
			(c as HSlider).add_theme_stylebox_override("slider", tr)
			(c as HSlider).add_theme_stylebox_override("grabber_area", fill)
			(c as HSlider).add_theme_stylebox_override("grabber_area_highlight", fill)
		_style_sliders(c)

func _build_ui() -> void:
	_catcher = Control.new()
	_catcher.set_anchors_preset(Control.PRESET_FULL_RECT)
	_catcher.mouse_filter = Control.MOUSE_FILTER_STOP
	_catcher.visible = false
	_catcher.gui_input.connect(_on_catcher_input)
	add_child(_catcher)

	_info = Label.new()
	_info.position = Vector2(10, 8)
	_info.add_theme_font_size_override("font_size", 13)
	_info.add_theme_color_override("font_outline_color", Color.BLACK)
	_info.add_theme_constant_override("outline_size", 4)
	_info.visible = false
	add_child(_info)

	_toast = Label.new()
	_toast.anchor_left = 0.5; _toast.anchor_right = 0.5; _toast.anchor_top = 1.0; _toast.anchor_bottom = 1.0
	_toast.offset_left = -400; _toast.offset_right = 400; _toast.offset_top = -175; _toast.offset_bottom = -145
	_toast.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_toast.add_theme_font_size_override("font_size", 15)
	_toast.add_theme_color_override("font_color", Color(1, 0.85, 0.4))
	_toast.add_theme_color_override("font_outline_color", Color.BLACK)
	_toast.add_theme_constant_override("outline_size", 5)
	_toast.visible = false
	add_child(_toast)

	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", _box_style())
	_panel.anchor_left = 1.0; _panel.anchor_right = 1.0; _panel.anchor_bottom = 1.0
	_panel.offset_left = -430; _panel.offset_right = -10; _panel.offset_top = 10; _panel.offset_bottom = -10
	_panel.visible = false
	add_child(_panel)
	var root := VBoxContainer.new()
	_panel.add_child(root)
	_label(root, "GOD MODE  ·  F1 fecha  ·  clique direito no mundo = teleporte", 14)
	var tabs := TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(tabs)

	# --- Tempo ---
	var t := _tab(tabs, "Tempo")
	_time_label = _label(t, "Hora do jogo", 16)
	_label(t, "Velocidade do mundo (0 = tempo parado; o voo continua a funcionar):")
	var r := _row(t)
	for s in SPEEDS:
		_btn(r, "x%s" % str(s), set_time_scale.bind(s))
	_clock_check = _check(t, "Parar o relógio do dia (o loop não acaba)", false, func(on: bool) -> void:
		var lm := _loop()
		if lm: lm.set_process(not on))
	_label(t, "Progresso do dia (arrasta para mudar a hora):")
	_day_slider = HSlider.new()
	_day_slider.step = 1.0
	_day_slider.custom_minimum_size = Vector2(0, 24)
	_day_slider.drag_started.connect(func() -> void: _day_dragging = true)
	_day_slider.drag_ended.connect(func(_c: bool) -> void: _day_dragging = false)
	_day_slider.value_changed.connect(func(v: float) -> void:
		var lm := _loop()
		if lm: lm._time = minf(v, lm.day_length - 0.5))
	t.add_child(_day_slider)
	r = _row(t)
	_btn(r, "Acabar o dia agora", func() -> void:
		var lm := _loop()
		if lm: lm.end_day("(god mode) Fim do dia."))
	_btn(r, "Recomeçar este dia", func() -> void:
		var lm := _loop()
		if lm: lm._start_day())
	r = _row(t)
	_label(r, "Loop nº")
	_loop_spin = SpinBox.new()
	_loop_spin.min_value = 1; _loop_spin.max_value = 99
	r.add_child(_loop_spin)
	_btn(r, "Aplicar e recomeçar", func() -> void:
		var gs := get_node_or_null("/root/GameState")
		var lm := _loop()
		if gs: gs.loop_count = int(_loop_spin.value)
		if lm: lm._start_day())
	r = _row(t)
	_label(r, "Consciência")
	_awareness = HSlider.new()
	_awareness.max_value = 100; _awareness.custom_minimum_size = Vector2(0, 24); _awareness.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_awareness.value_changed.connect(func(v: float) -> void:
		var gs := get_node_or_null("/root/GameState")
		if gs: gs.awareness = v)
	r.add_child(_awareness)
	_flags_label = _label(t, "Flags:")
	r = _row(t)
	_flag_name = LineEdit.new(); _flag_name.placeholder_text = "nome da flag (ex.: mara_note)"
	_flag_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_child(_flag_name)
	_btn(r, "Ligar/desligar", func() -> void:
		var gs := get_node_or_null("/root/GameState")
		var f := _flag_name.text.strip_edges()
		if gs and f != "": gs.set_flag(f, not gs.has_flag(f)))
	_btn(_row(t), "Ato 3: dar já uma ordem ao corpo", func() -> void:
		var watcher := get_tree().current_scene.get_node_or_null("Watcher")
		if watcher == null:
			toast("Só na Cidade Exterior"); return
		if _panel_open(): toggle_panel()
		watcher.command())

	# --- Teleporte ---
	var tp := _tab(tabs, "Teleporte")
	_noclip_check = _check(tp, "Voar / atravessar paredes (F2)", false, func(on: bool) -> void: set_noclip(on))
	r = _row(tp)
	_btn(r, "Para onde olho (F6)", func() -> void:
		if _find_player(): teleport_to_hit(_look_hit()))
	_btn(r, "Voltar (F7)", go_back)
	_label(tp, "Sítios:", 14)
	var grid := GridContainer.new(); grid.columns = 2
	tp.add_child(grid)
	_spots = grid
	_fill_spots()
	_label(tp, "Mudar de nível:", 14)
	var levels := GridContainer.new()
	levels.columns = 3
	tp.add_child(levels)
	for lv in [["Ato 1: Vesper", "res://scenes/main.tscn"], ["Ato 2: Porto", "res://scenes/act2/porto.tscn"], ["Ato 2: A Fenda", "res://scenes/act2/fenda.tscn"],
			["Ato 3: Cidade Exterior", "res://scenes/act3/cidade.tscn"], ["Ato 3: L1", "res://scenes/act3/raiz.tscn"]]:
		_btn(levels, lv[0], func() -> void:
			if _panel_open(): toggle_panel()
			get_tree().change_scene_to_file(lv[1]))
	_label(tp, "Coordenadas (x, y, z):", 14)
	r = _row(tp)
	_coords = LineEdit.new(); _coords.placeholder_text = "ex.: 0, 0.2, -42"
	_coords.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_child(_coords)
	_btn(r, "Ir", func() -> void:
		var parts := _coords.text.replace(";", ",").split(",")
		if parts.size() >= 3:
			teleport(Vector3(parts[0].to_float(), parts[1].to_float(), parts[2].to_float())))
	_label(tp, "Procurar objeto pelo nome (ex.: Mupi3, Car5, Mara):", 14)
	r = _row(tp)
	_find = LineEdit.new(); _find.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_child(_find)
	_btn(r, "Ir", func() -> void:
		var n := get_tree().current_scene.find_child(_find.text.strip_edges(), true, false) as Node3D
		if n == null:
			toast("Não encontrei '%s'" % _find.text); return
		teleport_near(n))
	_label(tp, "Os meus sítios:", 14)
	r = _row(tp)
	_spot_name = LineEdit.new(); _spot_name.placeholder_text = "nome para este sítio"
	_spot_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	r.add_child(_spot_name)
	_btn(r, "Guardar aqui", func() -> void:
		if not _find_player(): return
		var nm := _spot_name.text.strip_edges()
		if nm == "": nm = "Sítio %d" % (spots.size() + 1)
		spots.append({"nome": nm, "pos": _arr(_player.global_position), "yaw": snappedf(_player.rotation.y, 0.001), "pitch": snappedf(_head().rotation.x, 0.001)})
		_save_spots(); _spot_name.text = ""; _refresh_lists())
	_spots_box = VBoxContainer.new()
	tp.add_child(_spots_box)

	# --- Notas ---
	var nt := _tab(tabs, "Notas")
	_label(nt, "F5 cria uma nota onde estás a olhar, com captura de ecrã. Ficam em:\n%s" % notes_dir)
	r = _row(nt)
	_btn(r, "Nova nota aqui (F5)", start_note)
	_check(r, "Marcadores (F8)", true, func(on: bool) -> void: set_markers_visible(on))
	_btn(r, "Recarregar", func() -> void:
		_load_files(); _rebuild_markers(); _refresh_lists())
	_notes_box = VBoxContainer.new()
	nt.add_child(_notes_box)

	# --- Mundo ---
	var w := _tab(tabs, "Mundo")
	_check(w, "Chuva", true, func(on: bool) -> void:
		var rn := get_tree().current_scene.get_node_or_null("Rain") as GPUParticles3D
		if rn: rn.visible = on; rn.emitting = on
		var rs := get_tree().current_scene.get_node_or_null("RainSound") as AudioStreamPlayer
		if rs: rs.stream_paused = not on)
	_check(w, "Nevoeiro", true, func(on: bool) -> void:
		var env := _env()
		if env: env.fog_enabled = on; env.volumetric_fog_enabled = on)
	r = _row(w)
	_label(r, "Densidade do nevoeiro")
	var fog := HSlider.new(); fog.min_value = 0.0; fog.max_value = 3.0; fog.step = 0.05; fog.value = 1.0
	fog.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fog.value_changed.connect(func(v: float) -> void:
		var env := _env()
		if env == null: return
		if not env.has_meta("base_fog"): env.set_meta("base_fog", [env.fog_density, env.volumetric_fog_density])
		var bf: Array = env.get_meta("base_fog")
		env.fog_density = bf[0] * v; env.volumetric_fog_density = bf[1] * v)
	r.add_child(fog)
	_check(w, "Filtro PS2", true, func(on: bool) -> void:
		var f := get_tree().current_scene.get_node_or_null("PS2Filter") as CanvasLayer
		if f: f.visible = on)
	_check(w, "Luz total (sem sombras nem luzes)", false, func(on: bool) -> void:
		get_viewport().debug_draw = Viewport.DEBUG_DRAW_UNSHADED if on else Viewport.DEBUG_DRAW_DISABLED)
	_check(w, "Pessoas (NPCs)", true, func(on: bool) -> void: _toggle_node("Level/NPCs", on))
	_check(w, "Carros", true, func(on: bool) -> void: _toggle_node("Level/Street/Traffic", on))
	_check(w, "Gatos e pássaros", true, func(on: bool) -> void: _toggle_node("Level/Street/StreetLife", on))
	_check(w, "Vento", true, func(on: bool) -> void:
		var ws := get_tree().current_scene.get_node_or_null("WindSound") as AudioStreamPlayer
		if ws: ws.stream_paused = not on)
	_check(w, "Info no ecrã (F4)", false, func(on: bool) -> void: _info.visible = on)
	r = _row(w)
	_label(r, "Campo de visão")
	var fov := HSlider.new(); fov.min_value = 40; fov.max_value = 110; fov.value = 70
	fov.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fov.value_changed.connect(func(v: float) -> void:
		if _find_player(): _player.set("base_fov", v))
	r.add_child(fov)
	r = _row(w)
	_label(r, "Velocidade a andar")
	var ws := HSlider.new(); ws.min_value = 0.5; ws.max_value = 5.0; ws.step = 0.25; ws.value = 1.0
	ws.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ws.value_changed.connect(func(v: float) -> void:
		if _find_player():
			_player.set("walk_speed", 2.6 * v); _player.set("sprint_speed", 4.2 * v))
	r.add_child(ws)

	# --- Ajuda ---
	var hp := _tab(tabs, "Ajuda")
	_label(hp, "F1  abrir/fechar este painel\nF2  voar e atravessar paredes (Espaço sobe, Ctrl desce, Shift rápido, roda do rato muda a velocidade)\nF3  parar/retomar o tempo do mundo\nF4  info no ecrã (FPS, posição, chão, objeto que estás a olhar, hora)\nF5  nova nota com marcador e captura de ecrã\nF6  teleportar para onde estás a olhar\nF7  voltar ao sítio anterior\nF8  mostrar/esconder marcadores\nF9  seletor de texturas: aponta para uma superfície e escolhe a textura, a cor, o brilho, a repetição (UV), a emissão e as luzes perto. Fica guardado em data/texturas_escolhidas.txt. Regras para o mapa inteiro em data/regras_texturas.txt (pasta das texturas novas: textures/biblioteca)\nF11 ecrã inteiro / janela\n\nCom o painel aberto o jogador fica parado. Clique direito no mundo teleporta para esse ponto.\n\nQuando tiveres notas, pede ao Claude para analisar as notas do god mode: ele lê dev_notes/notes.json e as capturas, faz as mudanças e marca cada nota como resolvida.")

	_style_sliders(_panel)

	# --- janela da nota ---
	_dialog = PanelContainer.new()
	_dialog.add_theme_stylebox_override("panel", _box_style(0.95))
	_dialog.set_anchors_preset(Control.PRESET_CENTER)
	_dialog.offset_left = -260; _dialog.offset_right = 260; _dialog.offset_top = -150; _dialog.offset_bottom = 150
	_dialog.visible = false
	add_child(_dialog)
	var dv := VBoxContainer.new()
	_dialog.add_child(dv)
	_dialog_title = _label(dv, "Nota", 14)
	r = _row(dv)
	_label(r, "Tipo")
	_dialog_cat = OptionButton.new()
	for c in CATEGORIES:
		_dialog_cat.add_item(c)
	r.add_child(_dialog_cat)
	_dialog_text = TextEdit.new()
	_dialog_text.custom_minimum_size = Vector2(480, 150)
	_dialog_text.placeholder_text = "O que queres mudar aqui?"
	_dialog_text.wrap_mode = TextEdit.LINE_WRAPPING_BOUNDARY
	dv.add_child(_dialog_text)
	r = _row(dv)
	_btn(r, "Guardar (Ctrl+Enter)", _save_note)
	_btn(r, "Cancelar (Esc)", _close_dialog)

## Os botões de teleporte são os do nível em que se está.
func _fill_spots() -> void:
	for c in _spots.get_children():
		_spots.remove_child(c)
		c.queue_free()
	for p in _presets():
		_btn(_spots, p[0], func() -> void:
			if p[1] is NodePath:
				var n := get_tree().current_scene.get_node_or_null(p[1]) as Node3D
				if n and n is Marker3D: teleport(n.global_position, n.global_rotation.y, 0.0)
				elif n: teleport_near(n)
			else:
				teleport_look(p[2], p[1])
			if p.size() > 3 and p[3]: set_noclip(true))

func _presets() -> Array:
	# [nome, posição dos pés ou NodePath, ponto para onde olha, começa a voar]
	# os níveis do Ato 2 trazem a sua lista em metadados na raiz da cena
	var scn := get_tree().current_scene
	if scn and scn.has_meta("spots"):
		return scn.get_meta("spots")
	return [
		["Quarto do Eli (acordar)", NodePath("WakeSpawn")],
		["Porta do prédio do Eli", Vector3(-5.4, 0.2, 5.5), Vector3(0, 1.4, 5.5)],
		["Café", Vector3(-8.0, 0.2, -31.4), Vector3(-13, 1.2, -31.4)],
		["Farmácia", Vector3(-8.0, 0.2, -18.5), Vector3(-13, 1.2, -18.5)],
		["Bar", Vector3(-8.0, 0.2, -4.5), Vector3(-13, 1.2, -4.5)],
		["Lavandaria", Vector3(-8.0, 0.2, 21.6), Vector3(-13, 1.2, 21.6)],
		["Tabacaria", Vector3(8.0, 0.2, -16.2), Vector3(13, 1.2, -16.2)],
		["Relojoaria", Vector3(8.0, 0.2, -6.0), Vector3(13, 1.2, -6.0)],
		["Escritório: entrada", Vector3(4.6, 0.2, 11.5), Vector3(8, 1.6, 11.5)],
		["Escritório: open space", Vector3(10.0, 0.2, 11.5), Vector3(14, 1.4, 8)],
		["Escritório: 1º andar", Vector3(13.1, 3.6, 12.0), Vector3(19, 4.4, 12)],
		["Escritório: 2º andar", Vector3(14.4, 7.0, 8.5), Vector3(14.4, 7.8, 14)],
		["Escritório: auditório", Vector3(19.0, 7.0, 7.0), Vector3(19.0, 7.6, 16)],
		["Mara", NodePath("Level/NPCs/Mara")],
		["Cruzamento norte", Vector3(5.5, 0.2, -36), Vector3(0, 1.2, -42)],
		["Cruzamento sul", Vector3(5.5, 0.2, 36), Vector3(0, 1.2, 42)],
		["Avenida, ponta norte", Vector3(5.5, 0.2, -80), Vector3(0, 1.4, -60)],
		["Vista aérea (a voar)", Vector3(0, 32, 20), Vector3(0, 0, -10), true],
	]

func _env() -> Environment:
	if get_tree().current_scene == null: return null
	var we := get_tree().current_scene.get_node_or_null("WorldEnvironment") as WorldEnvironment
	return we.environment if we else null

func _toggle_node(path: String, on: bool) -> void:
	var n := get_tree().current_scene.get_node_or_null(path) as Node3D
	if n == null:
		return
	n.visible = on
	n.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED

func _refresh_lists() -> void:
	if _notes_box == null:
		return
	for c in _notes_box.get_children():
		c.free()
	if notes.is_empty():
		_label(_notes_box, "(ainda não há notas)")
	for i in range(notes.size() - 1, -1, -1):
		var n: Dictionary = notes[i]
		var id := int(n.get("id", 0))
		var box := VBoxContainer.new()
		_notes_box.add_child(box)
		var l := _label(box, "#%d [%s · %s] %s" % [id, n.get("categoria", "?"), n.get("estado", "aberta"), n.get("texto", "")])
		l.add_theme_color_override("font_color", Color(0.6, 0.9, 0.6) if n.get("estado") == "resolvida" else CAT_COLORS.get(n.get("categoria", "bug"), Color.WHITE))
		var r := _row(box)
		_btn(r, "Ir", go_to_note.bind(n))
		_btn(r, "Aberta/resolvida", toggle_note_state.bind(id))
		_btn(r, "Apagar", delete_note.bind(id))
	for c in _spots_box.get_children():
		c.free()
	for i in spots.size():
		var s: Dictionary = spots[i]
		var r := _row(_spots_box)
		_btn(r, s.get("nome", "?"), func() -> void: teleport(_v(s.get("pos")), float(s.get("yaw", 0.0)), float(s.get("pitch", 0.0))))
		_btn(r, "×", func() -> void:
			spots.erase(s); _save_spots(); _refresh_lists())
