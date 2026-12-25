extends CanvasLayer
## Linguagem de cinema por cima do jogo: barras pretas ao acordar e nas conversas, plano mais fechado
## em quem fala, desfoque ao longe, levantar da cama e o nome do sítio quando se chega.
## Desliga-se em Definições > Gráficos > Modo cinematográfico.

@export var player_path: NodePath = ^"../Player"
## Altura de cada barra, em fração do ecrã.
@export var bar_height := 0.095
## Desfoque normal: começa a esta distância e cresce ao longo de blur_transition.
@export var blur_distance := 26.0
@export var blur_transition := 45.0
@export var blur_amount := 0.06

## Sítios com título: nome e caixa no mundo (x, z). O primeiro que contiver o jogador ganha.
const PLACES := [
	["Apartamento do Eli", Rect2(-16.0, -2.0, 8.9, 12.0)],
	["Meridian Records", Rect2(7.1, 2.9, 16.2, 17.2)],
	["Café", Rect2(-14.8, -34.8, 7.6, 6.7)],
	["Farmácia", Rect2(-14.8, -23.1, 7.6, 9.1)],
	["Bar O Último Turno", Rect2(-14.8, -9.1, 7.6, 9.2)],
	["Lavandaria", Rect2(-14.8, 15.7, 7.6, 11.7)],
	["Tabacaria", Rect2(7.2, -19.3, 7.6, 6.2)],
	["Relojoaria A Hora Certa", Rect2(7.2, -10.1, 7.6, 8.2)],
	["Vesper", Rect2(-7.0, -84.0, 14.0, 168.0)],
]
const BLACK_TIME := 2.6 ## o LoopManager mantém o ecrã preto durante 2.5 s
const WAKE_TIME := 4.0

var _bars := 0.0
var _day := 0.0
var _focus_left := 0.0
var _focus := 0.0
var _target: Node3D
var _focus_distance := 3.0
var _seen := {}
var _title_time := -1.0
var _top: ColorRect
var _bottom: ColorRect
var _title: Label
var _subtitle: Label
var _attributes: CameraAttributesPractical
@onready var player: CharacterBody3D = get_node_or_null(player_path)

func _ready() -> void:
	layer = 4 # por cima do filtro PS2, por baixo do HUD
	add_to_group("cinematics")
	add_to_group("loop_reset")
	_top = _bar()
	_bottom = _bar()
	_title = _label(preload("res://fonts/LiberationSans-Bold.ttf"), 30, 6)
	_subtitle = _label(preload("res://fonts/LiberationSerif-Italic.ttf"), 20, 1)
	_attributes = CameraAttributesPractical.new()
	if player:
		var cam: Camera3D = player.get_node("Head/Camera3D")
		cam.attributes = _attributes

func reset_loop() -> void:
	_day = 0.0
	_focus_left = 0.0
	_seen.clear()
	_title_time = -1.0

func enabled() -> bool:
	var s := get_node_or_null("/root/Settings")
	return s == null or s.get_value("video", "cinematic")

func _bar() -> ColorRect:
	var r := ColorRect.new()
	r.color = Color.BLACK
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(r)
	return r

func _label(font: Font, size: int, spacing: int) -> Label:
	var f := FontVariation.new()
	f.base_font = font
	f.spacing_glyph = spacing
	var l := Label.new()
	l.add_theme_font_override("font", f)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color(0.93, 0.88, 0.74))
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	l.modulate.a = 0.0
	add_child(l)
	return l

## Fecha o plano em alguém durante uma conversa. Desviar o olhar ou afastar-se devolve logo a vista normal.
func focus_on(target: Node, seconds: float) -> void:
	_focus_left = maxf(_focus_left, seconds) if target == _target else seconds
	_target = target as Node3D

func _process(delta: float) -> void:
	if player == null:
		return
	_day += delta
	var on := enabled()
	_focus_left = maxf(_focus_left - delta, 0.0)
	if _focus_left > 0.0:
		if Conversation.engaged(player, _target):
			_focus_distance = player.global_position.distance_to(_target.global_position)
		else:
			_focus_left = 0.0
	var talking := _focus_left > 0.0 and on
	_focus = move_toward(_focus, 1.0 if talking else 0.0, delta * (1.8 if talking else 3.5))
	var f := smoothstep(0.0, 1.0, _focus)
	player.focus = f

	# acordar: deitado enquanto está tudo preto, depois levanta-se
	var w := clampf((_day - BLACK_TIME) / WAKE_TIME, 0.0, 1.0)
	player.waking = (1.0 - smoothstep(0.0, 1.0, w)) if on else 0.0

	var want := on and (_day < BLACK_TIME + WAKE_TIME + 1.5 or _focus_left > 0.0)
	_bars = move_toward(_bars, 1.0 if want else 0.0, delta * (1.4 if want or _day < BLACK_TIME + WAKE_TIME + 3.0 else 3.5))
	_layout(smoothstep(0.0, 1.0, _bars))

	_attributes.dof_blur_far_enabled = on
	_attributes.dof_blur_far_distance = lerpf(blur_distance, _focus_distance + 1.0, f)
	_attributes.dof_blur_far_transition = lerpf(blur_transition, 6.0, f)
	_attributes.dof_blur_amount = lerpf(blur_amount, 0.09, f)
	_places(delta, on)

func _layout(k: float) -> void:
	var s := get_viewport().get_visible_rect().size
	var h := s.y * bar_height
	_top.size = Vector2(s.x, h)
	_top.position = Vector2(0, -h * (1.0 - k))
	_bottom.size = Vector2(s.x, h)
	_bottom.position = Vector2(0, s.y - h * k)
	_title.position = Vector2(s.x * 0.06, s.y * 0.74)
	_subtitle.position = Vector2(s.x * 0.06, s.y * 0.74 + 40.0)

## Mostra o nome do sítio e a hora do jogo na primeira vez que lá se chega em cada dia.
func _places(delta: float, on: bool) -> void:
	if _title_time >= 0.0:
		_title_time += delta
		var a := smoothstep(0.0, 0.8, _title_time) * (1.0 - smoothstep(3.6, 4.8, _title_time))
		_title.modulate.a = a * (1.0 - _focus) if on else 0.0 # não tapa as respostas de uma conversa
		_subtitle.modulate.a = _title.modulate.a
		if _title_time > 4.8:
			_title_time = -1.0
		return
	if not on or _day < BLACK_TIME + 1.0:
		return
	var p := Vector2(player.global_position.x, player.global_position.z)
	# os níveis do Ato 2 trazem a sua própria lista, em metadados na raiz da cena
	for place in owner_places():
		if (place[1] as Rect2).has_point(p) and (place.size() < 4 or (player.global_position.y > place[2] and player.global_position.y < place[3])):
			if not _seen.has(place[0]):
				_seen[place[0]] = true
				_title.text = String(place[0]).to_upper()
				_subtitle.text = _hour()
				_title_time = 0.0
			return

func owner_places() -> Array:
	var level := get_parent()
	return level.get_meta("places") if level and level.has_meta("places") else PLACES

func _hour() -> String:
	var m := get_tree().get_first_node_in_group("loop_manager")
	var t := int(m.game_seconds()) if m else 0
	var count: int = get_node("/root/GameState").loop_count
	return "%02d:%02d%s" % [t / 3600, (t / 60) % 60, "" if count < 2 else ", outra vez"]
