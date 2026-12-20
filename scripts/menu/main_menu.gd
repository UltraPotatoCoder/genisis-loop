extends Control
## Menu inicial no estilo dos cartazes da Meridian Records: Começar ou Sair.
## Funciona com rato, teclado (setas + Enter) e comando (D-pad / stick + A).

const GAME_SCENE := "res://scenes/main.tscn"
const NAVY := Color(0.11, 0.157, 0.275)
const GOLD := Color(0.886, 0.769, 0.471)
const CREAM := Color(0.94, 0.92, 0.86)

@export var wind_volume := 0.05 ## volume linear do vento (5%)

var _bg: TextureRect
var _fade: ColorRect
var _status: Label
var _buttons: Array[Button] = []
var _starting := false
var _wind: AudioStreamPlayer

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	set_anchors_preset(Control.PRESET_FULL_RECT)

	_bg = TextureRect.new()
	_bg.texture = load("res://textures/menu/menu_bg.png")
	_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bg)
	# aproximação muito lenta, como um cartaz visto de um carro parado no trânsito
	_bg.pivot_offset = Vector2(640, 360)
	var tw := create_tween().set_loops()
	tw.tween_property(_bg, "scale", Vector2(1.04, 1.04), 24.0).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_bg, "scale", Vector2(1.0, 1.0), 24.0).set_trans(Tween.TRANS_SINE)

	var box := VBoxContainer.new()
	box.position = Vector2(100, 505)
	box.custom_minimum_size = Vector2(300, 0)
	box.add_theme_constant_override("separation", 12)
	add_child(box)
	_buttons.append(_make_button(box, "COMEÇAR", _start_game))
	_buttons.append(_make_button(box, "SAIR", _quit))
	_buttons[0].focus_neighbor_top = _buttons[1].get_path()
	_buttons[1].focus_neighbor_bottom = _buttons[0].get_path()

	_status = Label.new()
	_status.position = Vector2(430, 570)
	_status.add_theme_font_override("font", load("res://fonts/LiberationSerif-Italic.ttf"))
	_status.add_theme_font_size_override("font_size", 18)
	_status.add_theme_color_override("font_color", Color(0.67, 0.69, 0.73))
	_status.text = ""
	add_child(_status)

	_fade = ColorRect.new()
	_fade.color = Color.BLACK
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade)
	create_tween().tween_property(_fade, "color:a", 0.0, 1.6)

	_wind = AudioStreamPlayer.new()
	_wind.stream = load("res://audio/ambience/ambient_wind_loop.wav")
	_wind.volume_db = linear_to_db(wind_volume)
	add_child(_wind)
	_wind.finished.connect(_wind.play)
	_wind.play()

	_buttons[0].grab_focus()

func _make_button(parent: Node, text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(300, 48)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_override("font", load("res://fonts/LiberationSans-Bold.ttf"))
	b.add_theme_font_size_override("font_size", 26)
	b.add_theme_color_override("font_color", CREAM)
	b.add_theme_color_override("font_hover_color", NAVY)
	b.add_theme_color_override("font_focus_color", NAVY)
	b.add_theme_color_override("font_pressed_color", NAVY)
	b.add_theme_color_override("font_hover_pressed_color", NAVY)
	b.add_theme_stylebox_override("normal", _style(Color(NAVY, 0.55)))
	b.add_theme_stylebox_override("hover", _style(GOLD))
	b.add_theme_stylebox_override("focus", _style(GOLD))
	b.add_theme_stylebox_override("pressed", _style(GOLD.darkened(0.15)))
	b.add_theme_stylebox_override("disabled", _style(Color(NAVY, 0.3)))
	b.pressed.connect(cb)
	# o rato e o comando partilham o mesmo destaque
	b.mouse_entered.connect(b.grab_focus)
	parent.add_child(b)
	return b

func _style(bg: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = GOLD
	s.set_border_width_all(2)
	s.content_margin_left = 22
	s.content_margin_right = 22
	return s

func _start_game() -> void:
	if _starting:
		return
	_starting = true
	for b in _buttons:
		b.disabled = true
	_status.text = "A abrir o arquivo…"
	ResourceLoader.load_threaded_request(GAME_SCENE)
	var tw := create_tween().set_parallel()
	tw.tween_property(_fade, "color:a", 1.0, 1.4)
	tw.tween_property(_wind, "volume_db", -60.0, 1.4)
	await tw.finished
	while ResourceLoader.load_threaded_get_status(GAME_SCENE) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await get_tree().process_frame
	var scene := ResourceLoader.load_threaded_get(GAME_SCENE) as PackedScene
	if scene == null:
		_status.text = "Não foi possível abrir o jogo."
		_starting = false
		for b in _buttons:
			b.disabled = false
		_fade.color.a = 0.0
		return
	get_tree().change_scene_to_packed(scene)

func _quit() -> void:
	get_tree().quit()
