class_name Act2Level
extends Node
## Conduz um nível do Ato 2: hora do jogo (com relógios que falham), ecrã preto, cartões de título,
## falas seguidas e passagem para outros sítios. Faz o papel do LoopManager, mas aqui o dia não recomeça.

@export var player_path: NodePath = ^"../Player"
@export var spawn_path: NodePath = ^"../Spawn"
## Cartão no ecrã preto antes de a cena abrir.
@export var card_title := ""
@export var card_text := ""
@export var start_hour := 9
@export var start_minute := 12
@export var time_scale := 12.0
## Abaixo desta altura o jogador caiu à água (ou ao vazio) e volta ao último sítio seguro.
@export var fall_height := -3.0
@export_multiline var fall_text := "A água devolve-te."
@export var rain_path: NodePath = ^"../RainSound"

const FADE_IN := 2.0
const STUTTER_EVERY := 27.0

var day_length := 3600.0
var _time := 0.0
var _busy := false
var _safe := Vector3.ZERO
var _safe_check := 0.0
var _next_stutter := STUTTER_EVERY
var _hold := 0.0
var _speech := 0
var _speech_on := false ## há uma conversa a decorrer
var _fade: ColorRect
var _title: Label
var _text: Label
@onready var player: CharacterBody3D = get_node(player_path)
@onready var spawn: Node3D = get_node(spawn_path)

func _ready() -> void:
	add_to_group("loop_manager")
	_build_overlay()
	var rain := get_node_or_null(rain_path) as AudioStreamPlayer
	if rain:
		rain.finished.connect(rain.play)
		rain.play()
	_start_day.call_deferred()

func _build_overlay() -> void:
	var layer := CanvasLayer.new()
	layer.name = "Overlay"
	layer.layer = 10
	add_child(layer)
	_fade = ColorRect.new()
	_fade.name = "Fade"
	_fade.color = Color.BLACK
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_fade)
	_title = _card(layer, preload("res://fonts/LiberationSans-Bold.ttf"), 46, -50)
	_text = _card(layer, preload("res://fonts/LiberationSerif-Italic.ttf"), 24, 20)

func _card(layer: CanvasLayer, font: Font, size: int, y: float) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color(0.91, 0.886, 0.816))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.set_anchors_preset(Control.PRESET_HCENTER_WIDE)
	l.anchor_top = 0.5
	l.anchor_bottom = 0.5
	l.offset_top = y
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(l)
	return l

func _start_day() -> void:
	place(spawn)
	_skip_wake()
	show_card(card_title, card_text)
	await get_tree().create_timer(2.6 if card_title != "" else 0.3).timeout
	show_card("", "")
	fade_to(0.0, FADE_IN)

## O nó Cinematics começa sempre com o Eli a levantar-se da cama; aqui ele chega de pé.
func _skip_wake() -> void:
	for c in get_tree().get_nodes_in_group("cinematics"):
		c.set("_day", 7.0)

func show_card(title: String, text: String) -> void:
	_title.text = title
	_text.text = text

func fade_to(alpha: float, seconds: float) -> void:
	var tw := create_tween()
	tw.tween_property(_fade, "color:a", alpha, seconds)
	await tw.finished

## Mostra ou tira por completo uma coisa do mundo: imagem, movimento e colisão.
static func show_node(n: Node3D, on: bool) -> void:
	n.visible = on
	n.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
	for c in n.find_children("*", "CollisionShape3D", true, false):
		(c as CollisionShape3D).disabled = not on

# ---------------------------------------------------------------- tempo

func game_seconds() -> float:
	return fposmod(start_hour * 3600.0 + start_minute * 60.0 + _time * time_scale, 86400.0)

func set_clock(hour: int, minute: int) -> void:
	start_hour = hour
	start_minute = minute
	_time = 0.0

func _process(delta: float) -> void:
	# os relógios engasgam-se: param um instante e recuam dois minutos
	if _hold > 0.0:
		_hold -= delta
		if _hold <= 0.0:
			_time -= 120.0 / time_scale
	else:
		_time += delta
		_next_stutter -= delta
		if _next_stutter <= 0.0:
			_next_stutter = STUTTER_EVERY * randf_range(0.7, 1.6)
			if get_node("/root/GameState").awareness > 25.0:
				_hold = 1.4
	_watch_fall(delta)

func _watch_fall(delta: float) -> void:
	if _busy:
		return
	var y := player.global_position.y
	if y < fall_height and y > fall_height - 10.0: # mais abaixo já é a cave (a morgue fica em y = -30)
		fall()
		return
	_safe_check -= delta
	if _safe_check <= 0.0 and player.is_on_floor():
		_safe_check = 1.0
		_safe = player.global_position

func fall() -> void:
	_busy = true
	await fade_to(1.0, 0.25)
	player.velocity = Vector3.ZERO
	player.global_position = _safe if _safe != Vector3.ZERO else spawn.global_position
	player.show_message(fall_text, 4.0)
	await get_tree().create_timer(0.6).timeout
	_busy = false
	fade_to(0.0, 1.0)

# ---------------------------------------------------------------- jogador, falas e viagens

func place(at: Node3D) -> void:
	player.global_position = at.global_position
	player.rotation = Vector3(0, at.global_rotation.y, 0)
	player.velocity = Vector3.ZERO
	player.get_node("Head").rotation = Vector3.ZERO
	player.reset_physics_interpolation()
	_safe = at.global_position

## Leva o jogador para outro ponto do mesmo nível, com um corte a preto. during corre no escuro.
func move_to(at: Node3D, during := Callable(), out := 0.5, hold := 0.4, back := 1.2) -> void:
	if _busy:
		return
	_busy = true
	await fade_to(1.0, out)
	place(at)
	if during.is_valid():
		during.call()
	await get_tree().create_timer(hold).timeout
	_busy = false
	fade_to(0.0, back)

## Falas seguidas. Cada linha é [texto, segundos]. Uma conversa nova interrompe a anterior.
func say(lines: Array) -> bool:
	_speech += 1
	var id := _speech
	_speech_on = true
	for l in lines:
		player.show_message(l[0], l[1])
		await get_tree().create_timer(l[1]).timeout
		if id != _speech or not is_inside_tree():
			return false
	_speech_on = false
	return true

func travel(scene_path: String, title := "", text := "") -> void:
	if _busy:
		return
	_busy = true
	await fade_to(1.0, 1.2)
	show_card(title, text)
	ResourceLoader.load_threaded_request(scene_path)
	await get_tree().create_timer(1.6 if title != "" else 0.2).timeout
	while ResourceLoader.load_threaded_get_status(scene_path) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await get_tree().process_frame
	get_tree().change_scene_to_packed(ResourceLoader.load_threaded_get(scene_path))

## Aqui deitar-se numa cama não recomeça o dia.
func end_day(_text_: String) -> void:
	if _busy:
		return
	_busy = true
	await fade_to(1.0, 0.8)
	set_clock(6, 47)
	await get_tree().create_timer(0.8).timeout
	_busy = false
	player.show_message("Fechas os olhos. Quando os abres, continuas de pé.", 4.0)
	fade_to(0.0, 1.2)
