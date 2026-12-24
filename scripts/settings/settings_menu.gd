extends CanvasLayer
## Menu de pausa e definições (autoload "Settings"). Abre com Esc ou Start no comando, em qualquer lado.
## No jogo põe o jogo em pausa e mostra Continuar / Menu inicial / Sair.
## As definições ficam em user://settings.cfg e aplicam-se logo no arranque.

const SAVE_PATH := "user://settings.cfg"
const GAME_MENU := "res://scenes/menu/main_menu.tscn"
const INK := Color(0.08, 0.08, 0.08)
const RED := Color(0.667, 0.157, 0.141)
const CREAM := Color(0.91, 0.886, 0.816)

const DEFAULTS := {
	"audio": {"master": 1.0, "ambient": 1.0, "sfx": 1.0},
	"video": {"fullscreen": true, "scale": 1.0, "vsync": true, "max_fps": 0, "shadows": 2,
		"volumetric": true, "aa": 1, "brightness": 1.0, "ps2_filter": true, "cinematic": true, "fov": 70.0},
	"controls": {"mouse_sens": 1.0, "stick_sens": 1.0, "invert_y": false},
}
const FPS_OPTIONS := [0, 30, 60, 120, 144]
const SCALE_OPTIONS := [0.5, 0.67, 0.75, 1.0]
const SHADOW_SIZES := [1024, 2048, 4096]

var cfg := {}
var _root: Control
var _game_buttons: HBoxContainer
var _first_focus: Control
var _was_mouse := Input.MOUSE_MODE_CAPTURED
var _font: Font
var _font_bold: Font
var _fullscreen_check: CheckBox

signal settings_changed

func _ready() -> void:
	layer = 110
	process_mode = Node.PROCESS_MODE_ALWAYS
	_font = load("res://fonts/LiberationSans-Regular.ttf")
	_font_bold = load("res://fonts/LiberationSans-Bold.ttf")
	_ensure_buses()
	_load()
	_build_ui()
	get_tree().node_added.connect(_on_node_added)
	apply_all()

# ---------------------------------------------------------------- guardar e carregar

func _load() -> void:
	cfg = DEFAULTS.duplicate(true)
	var f := ConfigFile.new()
	if f.load(SAVE_PATH) != OK:
		return
	for sec in cfg:
		for key in cfg[sec]:
			cfg[sec][key] = f.get_value(sec, key, cfg[sec][key])

func save() -> void:
	var f := ConfigFile.new()
	for sec in cfg:
		for key in cfg[sec]:
			f.set_value(sec, key, cfg[sec][key])
	f.save(SAVE_PATH)

func get_value(sec: String, key: String):
	return cfg[sec][key]

func set_value(sec: String, key: String, v) -> void:
	cfg[sec][key] = v
	save()
	apply_all()

# ---------------------------------------------------------------- aplicar

func _ensure_buses() -> void:
	for n in ["Ambiente", "Efeitos"]:
		if AudioServer.get_bus_index(n) == -1:
			var i := AudioServer.bus_count
			AudioServer.add_bus(i)
			AudioServer.set_bus_name(i, n)
			AudioServer.set_bus_send(i, "Master")

func _set_bus(name: String, linear: float) -> void:
	var i := AudioServer.get_bus_index(name)
	if i == -1:
		return
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(linear, 0.0001)))
	AudioServer.set_bus_mute(i, linear <= 0.001)

## Chuva e vento vão para "Ambiente"; tudo o resto (passos, portas, rádio, relógios) para "Efeitos".
func _on_node_added(n: Node) -> void:
	if n is AudioStreamPlayer or n is AudioStreamPlayer3D:
		var path := ""
		var st: AudioStream = n.get("stream")
		if st:
			path = st.resource_path
		var amb: bool = n.name in ["RainSound", "WindSound"] or "ambience" in path or "rain" in path
		if n.get("bus") == &"Master" or n.get("bus") == &"":
			n.set("bus", &"Ambiente" if amb else &"Efeitos")
		if n.name == "RainSound":
			n.ready.connect(_apply_audio, CONNECT_ONE_SHOT | CONNECT_DEFERRED)
	elif n is WorldEnvironment:
		n.ready.connect(_apply_environment, CONNECT_ONE_SHOT | CONNECT_DEFERRED)
	elif n is CharacterBody3D and n.name == "Player":
		n.ready.connect(_apply_player, CONNECT_ONE_SHOT | CONNECT_DEFERRED)
	elif n.name == "PS2Filter" and n is CanvasLayer:
		n.ready.connect(_apply_ps2, CONNECT_ONE_SHOT | CONNECT_DEFERRED)

func apply_all() -> void:
	_apply_audio()
	_apply_video()
	_apply_environment()
	_apply_player()
	_apply_ps2()
	settings_changed.emit()

func _apply_audio() -> void:
	var a: Dictionary = cfg.audio
	_set_bus("Master", a.master)
	_set_bus("Ambiente", a.ambient)
	_set_bus("Efeitos", a.sfx)
	# o bus da chuva (com o filtro de interior) também passa pelo volume de ambiente
	var rain := AudioServer.get_bus_index("Rain")
	if rain != -1:
		AudioServer.set_bus_send(rain, "Ambiente")

func _apply_video() -> void:
	var v: Dictionary = cfg.video
	var vp := get_viewport()
	vp.scaling_3d_scale = v.scale
	Engine.max_fps = int(v.max_fps)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if v.vsync else DisplayServer.VSYNC_DISABLED)
	var sz: int = SHADOW_SIZES[clampi(int(v.shadows), 0, 2)]
	RenderingServer.directional_shadow_atlas_set_size(sz, true)
	vp.positional_shadow_atlas_size = sz
	match int(v.aa):
		0:
			vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED; vp.msaa_3d = Viewport.MSAA_DISABLED
		1:
			vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA; vp.msaa_3d = Viewport.MSAA_DISABLED
		_:
			vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_DISABLED; vp.msaa_3d = Viewport.MSAA_4X
	_apply_window_mode(v.fullscreen)

func _apply_window_mode(full: bool) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var mode := DisplayServer.window_get_mode()
	var is_full := mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	if full and not is_full:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	elif not full and is_full:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		var area := DisplayServer.screen_get_usable_rect()
		var size := Vector2i(mini(1920, area.size.x), mini(1080, area.size.y))
		DisplayServer.window_set_size(size)
		DisplayServer.window_set_position(area.position + (area.size - size) / 2)

func _apply_environment() -> void:
	var scn := get_tree().current_scene
	if scn == null:
		return
	var we := scn.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if we == null or we.environment == null:
		return
	var env := we.environment
	env.volumetric_fog_enabled = cfg.video.volumetric
	env.ssao_enabled = cfg.video.shadows > 0
	env.adjustment_enabled = true
	env.adjustment_brightness = cfg.video.brightness

func _apply_player() -> void:
	var p := get_tree().get_first_node_in_group("player")
	if p == null:
		return
	var c: Dictionary = cfg.controls
	p.set("mouse_sensitivity", 0.0022 * c.mouse_sens)
	p.set("stick_look_speed", 2.6 * c.stick_sens)
	p.set("invert_stick_y", c.invert_y)
	p.set("base_fov", cfg.video.fov)

func _apply_ps2() -> void:
	var scn := get_tree().current_scene
	if scn == null:
		return
	var f := scn.get_node_or_null("PS2Filter") as CanvasLayer
	if f:
		f.visible = cfg.video.ps2_filter

# ---------------------------------------------------------------- abrir e fechar

func _in_game() -> bool:
	return get_tree().get_first_node_in_group("player") != null

func is_open() -> bool:
	return _root.visible

func open() -> void:
	if _root.visible:
		return
	_was_mouse = Input.mouse_mode
	_root.visible = true
	_game_buttons.visible = _in_game()
	if _fullscreen_check:
		var m := DisplayServer.window_get_mode()
		cfg.video.fullscreen = m == DisplayServer.WINDOW_MODE_FULLSCREEN or m == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
		_fullscreen_check.set_pressed_no_signal(cfg.video.fullscreen)
		_fullscreen_check.text = "Ligado" if cfg.video.fullscreen else "Desligado"
	if _in_game():
		get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_first_focus.grab_focus()

func close() -> void:
	if not _root.visible:
		return
	_root.visible = false
	get_tree().paused = false
	if _in_game():
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		var f := get_viewport().gui_get_focus_owner()
		if f: f.release_focus()
		get_tree().call_group("menu_focus", "grab_focus")

func toggle() -> void:
	if _root.visible:
		close()
	else:
		open()

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause") or (_root.visible and event.is_action_pressed("ui_cancel")):
		toggle()
		get_viewport().set_input_as_handled()

# ---------------------------------------------------------------- interface

func _txt(parent: Node, text: String, size := 17, bold := false, col := INK) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", _font_bold if bold else _font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", col)
	parent.add_child(l)
	return l

func _line(parent: Node, label: String) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	parent.add_child(h)
	var l := _txt(h, label)
	l.custom_minimum_size = Vector2(250, 0)
	return h

func _slider(parent: Node, label: String, sec: String, key: String, mn: float, mx: float, step: float, fmt: Callable) -> HSlider:
	var h := _line(parent, label)
	var s := HSlider.new()
	s.min_value = mn; s.max_value = mx; s.step = step
	s.value = cfg[sec][key]
	s.custom_minimum_size = Vector2(260, 28)
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var val := _txt(h, fmt.call(s.value))
	val.custom_minimum_size = Vector2(70, 0)
	s.value_changed.connect(func(v: float) -> void:
		val.text = fmt.call(v)
		set_value(sec, key, v))
	h.add_child(s)
	h.move_child(s, 1)
	return s

func _toggle(parent: Node, label: String, sec: String, key: String) -> CheckBox:
	var h := _line(parent, label)
	var c := CheckBox.new()
	c.button_pressed = cfg[sec][key]
	c.text = "Ligado" if c.button_pressed else "Desligado"
	c.add_theme_font_override("font", _font)
	c.add_theme_color_override("font_color", INK)
	c.add_theme_color_override("font_focus_color", RED)
	c.add_theme_color_override("font_hover_color", RED)
	c.add_theme_color_override("font_pressed_color", INK)
	c.toggled.connect(func(on: bool) -> void:
		c.text = "Ligado" if on else "Desligado"
		set_value(sec, key, on))
	h.add_child(c)
	return c

func _choice(parent: Node, label: String, sec: String, key: String, names: Array, values: Array) -> OptionButton:
	var h := _line(parent, label)
	var o := OptionButton.new()
	o.custom_minimum_size = Vector2(260, 0)
	for n in names:
		o.add_item(n)
	var cur = cfg[sec][key]
	var idx := 0
	for i in values.size():
		if is_equal_approx(float(values[i]), float(cur)):
			idx = i
	o.select(idx)
	o.item_selected.connect(func(i: int) -> void: set_value(sec, key, values[i]))
	h.add_child(o)
	return o

func _button(parent: Node, text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_override("font", _font_bold)
	b.add_theme_font_size_override("font_size", 20)
	b.add_theme_color_override("font_color", INK)
	for st in ["font_hover_color", "font_focus_color", "font_pressed_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(st, RED)
	for st in ["normal", "hover", "focus", "pressed"]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0, 0, 0, 0)
		sb.border_color = RED
		sb.border_width_left = 0 if st == "normal" else 4
		sb.content_margin_left = 12; sb.content_margin_right = 12
		b.add_theme_stylebox_override(st, sb)
	b.pressed.connect(cb)
	b.mouse_entered.connect(b.grab_focus)
	parent.add_child(b)
	return b

func _section(parent: Node, title: String) -> VBoxContainer:
	_txt(parent, title, 22, true, RED)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	parent.add_child(v)
	return v

func _flat(bg: Color, border := Color(0, 0, 0, 0), bw := 0, margin := 0.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(bw)
	s.content_margin_left = margin; s.content_margin_right = margin
	s.content_margin_top = margin * 0.4; s.content_margin_bottom = margin * 0.4
	return s

## Tema no estilo do cartaz: creme, tinta preta e vermelho de destaque.
func _make_theme() -> Theme:
	var t := Theme.new()
	t.default_font = _font
	t.default_font_size = 17
	for cls in ["OptionButton", "PopupMenu", "CheckBox", "Label"]:
		t.set_color("font_color", cls, INK)
		t.set_color("font_hover_color", cls, RED)
		t.set_color("font_focus_color", cls, RED)
		t.set_color("font_pressed_color", cls, INK)
	t.set_stylebox("normal", "OptionButton", _flat(CREAM, INK, 1, 10))
	t.set_stylebox("hover", "OptionButton", _flat(CREAM, RED, 1, 10))
	t.set_stylebox("pressed", "OptionButton", _flat(CREAM.darkened(0.05), RED, 1, 10))
	t.set_stylebox("focus", "OptionButton", _flat(Color(0, 0, 0, 0), RED, 2))
	t.set_color("modulate_arrow", "OptionButton", INK)
	t.set_stylebox("panel", "PopupMenu", _flat(CREAM, INK, 1, 6))
	t.set_stylebox("hover", "PopupMenu", _flat(Color(RED, 0.18)))
	t.set_color("font_hover_color", "PopupMenu", RED)
	var track := _flat(Color(INK, 0.25)); track.content_margin_top = 2; track.content_margin_bottom = 2
	var fill := _flat(INK); fill.content_margin_top = 2; fill.content_margin_bottom = 2
	t.set_stylebox("slider", "HSlider", track)
	t.set_stylebox("grabber_area", "HSlider", fill)
	t.set_stylebox("grabber_area_highlight", "HSlider", _flat(RED))
	t.set_stylebox("focus", "HSlider", _flat(Color(0, 0, 0, 0), RED, 1))
	t.set_stylebox("focus", "CheckBox", _flat(Color(0, 0, 0, 0), RED, 1))
	t.set_stylebox("scroll", "VScrollBar", _flat(Color(INK, 0.1)))
	t.set_stylebox("grabber", "VScrollBar", _flat(Color(INK, 0.5)))
	t.set_stylebox("grabber_highlight", "VScrollBar", _flat(RED))
	return t

func _build_ui() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.visible = false
	add_child(_root)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.add_child(dim)

	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = CREAM
	sb.border_color = INK
	sb.set_border_width_all(2)
	sb.set_content_margin_all(28)
	panel.add_theme_stylebox_override("panel", sb)
	panel.theme = _make_theme()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -400; panel.offset_right = 400; panel.offset_top = -320; panel.offset_bottom = 320
	_root.add_child(panel)
	var outer := VBoxContainer.new()
	outer.add_theme_constant_override("separation", 10)
	panel.add_child(outer)
	var head := HBoxContainer.new()
	outer.add_child(head)
	_txt(head, "DEFINIÇÕES", 34, true)
	var sp := Control.new(); sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL; head.add_child(sp)
	var hint := _txt(head, "Esc / Start para fechar", 14, false, Color(INK, 0.55))
	hint.size_flags_vertical = Control.SIZE_SHRINK_CENTER

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	outer.add_child(scroll)
	var body := VBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 10)
	scroll.add_child(body)

	var pct := func(v: float) -> String: return "%d%%" % roundi(v * 100.0)
	var au := _section(body, "Áudio")
	_first_focus = _slider(au, "Volume geral", "audio", "master", 0, 1, 0.05, pct)
	_slider(au, "Ambiente (chuva, vento)", "audio", "ambient", 0, 1, 0.05, pct)
	_slider(au, "Efeitos (passos, portas, rádio)", "audio", "sfx", 0, 1, 0.05, pct)

	var gr := _section(body, "Gráficos")
	_fullscreen_check = _toggle(gr, "Ecrã inteiro (F11)", "video", "fullscreen")
	_choice(gr, "Resolução 3D", "video", "scale", ["50% (rápido)", "67%", "75%", "100% (nítido)"], SCALE_OPTIONS)
	_toggle(gr, "VSync", "video", "vsync")
	_choice(gr, "Limite de FPS", "video", "max_fps", ["Sem limite", "30", "60", "120", "144"], FPS_OPTIONS)
	_choice(gr, "Sombras", "video", "shadows", ["Baixas", "Médias", "Altas"], [0, 1, 2])
	_choice(gr, "Anti-aliasing", "video", "aa", ["Desligado", "FXAA", "MSAA 4x"], [0, 1, 2])
	_toggle(gr, "Nevoeiro volumétrico", "video", "volumetric")
	_toggle(gr, "Filtro PS2", "video", "ps2_filter")
	_toggle(gr, "Modo cinematográfico", "video", "cinematic")
	_slider(gr, "Brilho", "video", "brightness", 0.6, 1.5, 0.05, pct)
	_slider(gr, "Campo de visão", "video", "fov", 55, 95, 1, func(v: float) -> String: return "%d°" % roundi(v))

	var co := _section(body, "Controlos")
	_slider(co, "Sensibilidade do rato", "controls", "mouse_sens", 0.3, 2.5, 0.05, pct)
	_slider(co, "Sensibilidade do comando", "controls", "stick_sens", 0.3, 2.5, 0.05, pct)
	_toggle(co, "Inverter eixo Y do comando", "controls", "invert_y")

	var bottom := HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 18)
	outer.add_child(bottom)
	_button(bottom, "VOLTAR", close)
	_button(bottom, "REPOR", func() -> void:
		cfg = DEFAULTS.duplicate(true)
		save()
		apply_all()
		_rebuild())
	_game_buttons = HBoxContainer.new()
	_game_buttons.add_theme_constant_override("separation", 18)
	bottom.add_child(_game_buttons)
	_button(_game_buttons, "MENU INICIAL", func() -> void:
		close()
		get_tree().change_scene_to_file(GAME_MENU))
	_button(_game_buttons, "SAIR DO JOGO", func() -> void: get_tree().quit())

func _rebuild() -> void:
	var was := _root.visible
	_root.queue_free()
	_build_ui()
	if was:
		_root.visible = true
		_game_buttons.visible = _in_game()
		_first_focus.grab_focus.call_deferred()
