extends Control
## Menu inicial no estilo dos cartazes da Meridian Records: Começar, Definições ou Sair.
## Funciona com rato, teclado (setas + Enter) e comando (D-pad / stick + A).

const GAME_SCENE := "res://scenes/main.tscn"
const ACT_2_SCENE := "res://scenes/act2/porto.tscn"
const ACT_3_SCENE := "res://scenes/act3/cidade.tscn"
const INK := Color(0.08, 0.08, 0.08)
const RED := Color(0.667, 0.157, 0.141)
const CREAM := Color(0.91, 0.886, 0.816)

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
	box.position = Vector2(88, 535)
	box.custom_minimum_size = Vector2(300, 0)
	box.add_theme_constant_override("separation", 4)
	add_child(box)
	_buttons.append(_make_button(box, "COMEÇAR", _start_game))
	var acts := HBoxContainer.new()
	acts.add_theme_constant_override("separation", 0)
	box.add_child(acts)
	for a in [["ATO 2", _start_act_2], ["ATO 3", _start_act_3]]:
		var b := _make_button(acts, a[0], a[1])
		b.custom_minimum_size.x = 130
		_buttons.append(b)
	_buttons.append(_make_button(box, "DEFINIÇÕES", func() -> void: get_node("/root/Settings").open()))
	_buttons.append(_make_button(box, "SAIR", _quit))
	_buttons[0].focus_neighbor_top = _buttons[-1].get_path()
	# ATO 2 e ATO 3 estão lado a lado: descer passa sempre primeiro pelo ATO 2
	var act_2: Button = acts.get_child(0)
	var act_3: Button = acts.get_child(1)
	var below := _buttons[_buttons.find(act_3) + 1]
	_buttons[0].focus_neighbor_bottom = act_2.get_path()
	for b in [act_2, act_3]:
		b.focus_neighbor_top = _buttons[0].get_path()
		b.focus_neighbor_bottom = below.get_path()
	act_2.focus_neighbor_right = act_3.get_path()
	act_3.focus_neighbor_left = act_2.get_path()
	below.focus_neighbor_top = act_2.get_path()
	_buttons[-1].focus_neighbor_bottom = _buttons[0].get_path()
	_buttons[0].add_to_group("menu_focus") # o menu de definições devolve o foco aqui ao fechar

	_status = Label.new()
	_status.position = Vector2(400, 545)
	_status.add_theme_font_override("font", load("res://fonts/LiberationSerif-Italic.ttf"))
	_status.add_theme_font_size_override("font_size", 18)
	_status.add_theme_color_override("font_color", Color(INK, 0.6))
	_status.text = _archive_text()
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

## O que ficou das partidas anteriores (nada, até haver um final ou uma nota).
func _archive_text() -> String:
	var ends := Archive.endings()
	return "" if ends == 0 else "Arquivo: %d de %d finais, %d de %d notas" % [ends, Archive.ENDINGS.size(), Archive.notes(), Archive.NOTES.size()]

func _make_button(parent: Node, text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(260, 36)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_override("font", load("res://fonts/LiberationSans-Bold.ttf"))
	b.add_theme_font_size_override("font_size", 26)
	# só texto: o escolhido fica a vermelho com um traço à esquerda
	b.add_theme_color_override("font_color", INK)
	b.add_theme_color_override("font_hover_color", RED)
	b.add_theme_color_override("font_focus_color", RED)
	b.add_theme_color_override("font_pressed_color", RED)
	b.add_theme_color_override("font_hover_pressed_color", RED)
	b.add_theme_color_override("font_disabled_color", Color(INK, 0.35))
	b.add_theme_stylebox_override("normal", _style(false))
	b.add_theme_stylebox_override("hover", _style(true))
	b.add_theme_stylebox_override("focus", _style(true))
	b.add_theme_stylebox_override("pressed", _style(true))
	b.add_theme_stylebox_override("disabled", _style(false))
	b.pressed.connect(cb)
	# o rato e o comando partilham o mesmo destaque
	b.mouse_entered.connect(b.grab_focus)
	parent.add_child(b)
	return b

func _style(active: bool) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0, 0, 0, 0)
	s.border_color = RED
	s.border_width_left = 5 if active else 0
	s.content_margin_left = 18
	return s

func _start_game() -> void:
	if not _starting:
		get_node("/root/GameState").reset()
		_open(GAME_SCENE)

## Entra logo no Ato 2, como se a Mara já tivesse dado a nota no 3.º loop.
func _start_act_2() -> void:
	if not _starting:
		var gs := get_node("/root/GameState")
		gs.reset(3)
		gs.flags["mara_note"] = true # sem passar pelo arquivo: a nota não foi encontrada
		_open(ACT_2_SCENE)

## Entra logo no Ato 3, como quem acabou o Ato 2 a tocar no ecrã.
func _start_act_3() -> void:
	if not _starting:
		var gs := get_node("/root/GameState")
		gs.reset(3)
		gs.add_awareness(50.0)
		for f in ["mara_note", "act2_awake", "met_e0", "act2_reveal", "act2_done"]:
			gs.flags[f] = true
		_open(ACT_3_SCENE)

func _open(path: String) -> void:
	_starting = true
	for b in _buttons:
		b.disabled = true
	_status.text = "A abrir o arquivo…"
	ResourceLoader.load_threaded_request(path)
	var tw := create_tween().set_parallel()
	tw.tween_property(_fade, "color:a", 1.0, 1.4)
	tw.tween_property(_wind, "volume_db", -60.0, 1.4)
	await tw.finished
	while ResourceLoader.load_threaded_get_status(path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await get_tree().process_frame
	var scene := ResourceLoader.load_threaded_get(path) as PackedScene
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
