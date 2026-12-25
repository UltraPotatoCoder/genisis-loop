class_name Conversation
extends VBoxContainer
## Conversas com escolhas: a fala de quem está à frente, duas ou três respostas e uma réplica curta.
## Escolhe-se com 1, 2 e 3, ou com a roda do rato (ou a cruzeta) e E. O jogador nunca fica preso:
## afastar-se ou desviar o olhar acaba a conversa. As falas estão em choice_book.gd.

signal closed(index: int) ## -1 = foi-se embora sem responder
signal answered(key: String, index: int)

const MAX_DISTANCE := 3.0
const MAX_ANGLE := 35.0 ## graus entre o centro do ecrã e a pessoa
const AIM_HEIGHTS := [0.5, 1.0, 1.5]
const GUARD := 0.3 ## tempo em que o E ainda não escolhe, para não responder sem querer
const LEAN_LIMIT := 3
const INK := Color(0.72, 0.69, 0.6)
const LIT := Color(1.0, 0.86, 0.5)

enum Phase { IDLE, CHOOSING, REPLY }

var player: CharacterBody3D
var target: Node3D
var phase := Phase.IDLE
var selected := 0
var _key := ""
var _entry := {}
var _line := ""
var _options: Array = []
var _scripted := false
var _age := 0.0
var _left := 0.0
var _stamp := ""
var _done := {} ## o que já se respondeu neste dia (ou nesta volta da cidade)
var _held: Node

func _init(who: CharacterBody3D) -> void:
	player = who
	name = "Conversation"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_BEGIN
	offset_bottom = -128.0
	offset_top = -128.0
	add_theme_constant_override("separation", 4)
	visible = false

## O jogador ainda está perto desta pessoa e virado para ela?
static func engaged(who: Node3D, other: Node3D) -> bool:
	if not is_instance_valid(other) or not other.is_inside_tree() or not other.is_visible_in_tree():
		return false
	var cam: Camera3D = who.get_node("Head/Camera3D")
	var gap := other.global_position - who.global_position
	if Vector2(gap.x, gap.z).length() > MAX_DISTANCE or absf(gap.y) > 2.0:
		return false
	var limit := cos(deg_to_rad(MAX_ANGLE))
	for h in AIM_HEIGHTS:
		var to := other.global_position + Vector3(0, h, 0) - cam.global_position
		if (-cam.global_basis.z).dot(to.normalized()) >= limit:
			return true
	return false

func active() -> bool:
	return phase != Phase.IDLE

# ---------------------------------------------------------------- começar

## Começa a conversa desta pessoa, se ela tiver uma por responder. false = diz as falas normais.
func start(other: Node3D) -> bool:
	if active():
		if other == target:
			confirm()
			return true
		_close(-1)
	var entry := ChoiceBook.find(other, _gs())
	var level := _level()
	if entry.is_empty() or (_done.get(entry.key, "") == _now() and not entry.get("repeat", false)):
		return false
	if level and (level.get("_speech_on") or level.get("syncing")):
		return false # há outra pessoa a falar
	if "order" in other and int(other.get("order")) >= 3 and not other.is_in_group("anchor"):
		return false # na formatura cada um só sabe uma palavra
	_entry = entry
	_key = entry.key
	_scripted = false
	_open(other, entry.say, entry.options.map(func(o: Array) -> String: return o[0]))
	return true

## Para as cenas da história: mostra as respostas e espera. Devolve o número da escolhida, ou -1 se o jogador se foi embora.
func ask(other: Node3D, line: String, options: Array) -> int:
	if active():
		_close(-1)
	_entry = {}
	_key = ""
	_scripted = true
	_open(other, line, options)
	return await closed

func _open(other: Node3D, line: String, options: Array) -> void:
	target = other
	_line = line
	_options = options
	_age = 0.0
	selected = 0
	phase = Phase.CHOOSING
	_stamp = _now()
	_build()
	_hold_level(true)
	_keep_talking()

func _gs() -> Node:
	return get_node("/root/GameState")

func _level() -> Node:
	return get_tree().get_first_node_in_group("loop_manager")

## Muda a cada dia de Vesper e a cada sincronização da Cidade Exterior.
func _now() -> String:
	var level := _level()
	return "%d/%d" % [_gs().loop_count, int(level.get("syncs")) if level and "syncs" in level else 0]

## Enquanto se fala, os altifalantes calam-se e a hora não chega às 06:47.
func _hold_level(on: bool) -> void:
	if on:
		_held = _level()
	if is_instance_valid(_held):
		if "_speech_on" in _held:
			_held.set("_speech_on", on)
		if "held" in _held:
			_held.set("held", int(_held.get("held")) + (1 if on else -1))
	if not on:
		_held = null

# ---------------------------------------------------------------- decorrer

func _process(delta: float) -> void:
	if not active():
		return
	_age += delta
	if player.get("locked") or player.get("_reading") or _stamp != _now() or not engaged(player, target):
		_close(-1)
		return
	_keep_talking()
	if phase == Phase.REPLY:
		_left -= delta
		if _left <= 0.0:
			_close(selected)

func _keep_talking() -> void:
	player.call("show_message", _line, 0.4)
	get_tree().call_group("cinematics", "focus_on", target, 0.3)
	if "_talk" in target:
		target.set("_listener", player)
		target.set("_talk", 0.4)

## Devolve true se a tecla foi para a conversa.
func handle(event: InputEvent) -> bool:
	if not active():
		return false
	if event.is_action_pressed("interact"):
		if _age > GUARD:
			confirm()
		return true
	if phase != Phase.CHOOSING:
		return false
	if event is InputEventKey and event.pressed and not event.echo:
		for i in _options.size():
			if event.physical_keycode in [KEY_1 + i, KEY_KP_1 + i]:
				choose(i)
				return true
	elif event is InputEventMouseButton and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
		_move(1 if event.button_index == MOUSE_BUTTON_WHEEL_DOWN else -1)
		return true
	elif event is InputEventJoypadButton and event.pressed and event.button_index in [JOY_BUTTON_DPAD_UP, JOY_BUTTON_DPAD_DOWN]:
		_move(1 if event.button_index == JOY_BUTTON_DPAD_DOWN else -1)
		return true
	return false

func _move(step: int) -> void:
	selected = posmod(selected + step, _options.size())
	_paint()

## E: escolhe a resposta marcada ou, durante a réplica, segue em frente.
func confirm() -> void:
	if phase == Phase.CHOOSING:
		choose(selected)
	elif phase == Phase.REPLY:
		_close(selected)

func choose(index: int) -> void:
	if phase != Phase.CHOOSING or index < 0 or index >= _options.size():
		return
	selected = index
	if _scripted:
		_close(index)
		return
	var option: Array = _entry.options[index]
	_done[_key] = _now()
	_gs().flags["said_" + _key] = _options[index]
	_effects(option[2] if option.size() > 2 else {})
	if "_line" in target:
		# no 1.º dia a primeira fala normal já foi dita aqui; nos seguintes há falas novas
		var later: bool = _gs().loop_count >= 2 and "lines_loop_2" in target and not (target.lines_loop_2.is_empty() and target.lines_loop_3.is_empty())
		target.set("_line", 0 if later else 1)
	_line = option[1]
	_left = clampf(1.4 + _line.length() * 0.05, 2.4, 5.0)
	_age = 0.0
	phase = Phase.REPLY
	visible = false
	_keep_talking()
	answered.emit(_key, index)

## "mara" soma-se (quanto é que ela confia em ti); o resto guarda-se tal e qual.
func _effects(fx: Dictionary) -> void:
	var gs := _gs()
	for k in fx:
		if k == "mara":
			gs.flags["trust_mara"] = clampi(int(gs.flags.get("trust_mara", 0)) + int(fx[k]), -LEAN_LIMIT, LEAN_LIMIT)
		else:
			gs.flags[k] = fx[k]

func _close(index: int) -> void:
	phase = Phase.IDLE
	visible = false
	_hold_level(false)
	if is_instance_valid(target) and "_talk" in target:
		target.set("_talk", 0.0 if index < 0 else 0.6)
	closed.emit(index)

func _exit_tree() -> void:
	if active():
		phase = Phase.IDLE

# ---------------------------------------------------------------- ecrã

func _build() -> void:
	for c in get_children():
		remove_child(c)
		c.queue_free()
	for i in _options.size():
		var row := PanelContainer.new()
		var back := StyleBoxFlat.new()
		back.set_content_margin_all(6)
		back.content_margin_left = 16
		back.content_margin_right = 16
		row.add_theme_stylebox_override("panel", back)
		row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		row.custom_minimum_size.x = 460
		var l := Label.new()
		l.text = "%d   %s" % [i + 1, _options[i]]
		l.add_theme_font_size_override("font_size", 20)
		l.add_theme_color_override("font_shadow_color", Color.BLACK)
		row.add_child(l)
		add_child(row)
	_paint()
	visible = true
	reset_size()

func _paint() -> void:
	for i in get_child_count():
		var row := get_child(i) as PanelContainer
		var on := i == selected
		var back := row.get_theme_stylebox("panel") as StyleBoxFlat
		back.bg_color = Color(0.02, 0.02, 0.015, 0.82 if on else 0.55)
		back.border_color = LIT
		back.border_width_left = 3 if on else 0
		(row.get_child(0) as Label).add_theme_color_override("font_color", LIT if on else INK)
