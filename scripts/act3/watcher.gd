extends Node
## A cidade a reparar no jogador: os altifalantes comentam o que ele faz e, de vez em quando, tira-se-lhe o comando.
## Três truques: ordem (o corpo obedece sozinho), déjà-vu (os últimos segundos andam para trás) e sussurros.

@export var level_path: NodePath = ^"../LoopManager"
@export var voice_path: NodePath
@export var chime_path: NodePath
@export var whisper_path: NodePath
@export var glitch_path: NodePath

const RECORD := 3.4 ## segundos que se podem rebobinar
const COMMENTS := {
	"stop": ["Altifalante: O operador 412 parou.", "Altifalante: O operador 412 está a pensar. Aguardem.", "Altifalante: O operador 412 parou outra vez no mesmo sítio."],
	"back": ["Altifalante: O operador 412 olhou para trás.", "Altifalante: Não há nada atrás do operador 412.", "Altifalante: Olhou outra vez."],
	"run": ["Altifalante: Não há pressa. O corredor tem o tamanho que tiver.", "Altifalante: O operador 412 corre. Continua no mesmo sítio."],
	"late": ["Altifalante: Bom turno a todos. Bom turno, %USER%.", "Altifalante: Quem está a carregar no botão de andar, por favor continue."],
}

var enabled := false
var unease := 0.0 ## base, sobe com as sincronizações
var spike := 0.0 ## picos curtos
var busy := false

var _level: Act3Level
var _player: CharacterBody3D
var _history: Array[Transform3D] = []
var _record := 0.0
var _still := 0.0
var _run := 0.0
var _turn := 0.0
var _last_yaw := 0.0
var _quiet := 12.0
var _next := 26.0
var _turn_index := 0
var _said := {}
var _material: ShaderMaterial

func _ready() -> void:
	_level = get_node(level_path)
	_player = _level.get_node(_level.player_path)
	var filter := _level.get_parent().get_node_or_null("PS2Filter/Screen") as CanvasItem
	if filter:
		filter.material = load("res://materials/ps2_filter_cold.tres").duplicate()
		_material = filter.material

func _cinematic() -> bool:
	return get_node("/root/Settings").call("get_value", "video", "cinematic")

func _process(delta: float) -> void:
	spike = move_toward(spike, 0.0, delta * 0.45)
	if _material:
		_material.set_shader_parameter("unease", clampf(unease + spike, 0.0, 1.0) if _cinematic() else 0.0)
	var free: bool = not (_player.get("locked") or _player.get("_reading") or _level._busy or _level.syncing or busy)
	if not free:
		return
	_record += delta
	if _record > 0.1:
		_record = 0.0
		_history.append(_player.global_transform)
		if _history.size() > int(RECORD * 10):
			_history.pop_front()
	_watch(delta)
	if not enabled or _level._speech_on:
		return
	_next -= delta
	if _next <= 0.0:
		_next = randf_range(30.0, 44.0)
		_turn_index += 1
		match _turn_index % 3:
			1: command()
			2: whisper()
			0: rewind()

## Repara em quem pára, corre ou olha para trás.
func _watch(delta: float) -> void:
	_quiet = maxf(_quiet - delta, 0.0)
	var v := Vector2(_player.velocity.x, _player.velocity.z).length()
	var yaw := _player.rotation.y
	_turn = _turn * exp(-delta * 1.2) + angle_difference(_last_yaw, yaw)
	_last_yaw = yaw
	if v < 0.2:
		if _still < 6.0 and _still + delta >= 6.0:
			_count("a3_stops")
			comment("stop")
		_still += delta
	else:
		_still = 0.0
	_run = _run + delta if v > 3.4 else 0.0
	if absf(_turn) > 2.6:
		_turn = 0.0
		_count("a3_back")
		comment("back")
	elif _run > 5.0:
		_run = 0.0
		comment("run")

func _count(flag: String) -> void:
	var gs := get_node("/root/GameState")
	gs.flags[flag] = int(gs.flags.get(flag, 0)) + 1

func still_time() -> float:
	return _still

func comment(kind: String) -> void:
	if not enabled or _quiet > 0.0 or _level._speech_on:
		return
	_quiet = 20.0
	if _level.syncs >= 2 and randf() < 0.35:
		kind = "late"
	var list: Array = COMMENTS[kind]
	var i: int = _said.get(kind, 0)
	_said[kind] = i + 1
	speak(String(list[i % list.size()]).replace("%USER%", Intake.system_user()), 4.0)

## Uma frase pelos altifalantes, com sinal e voz.
func speak(text: String, seconds: float, chime := true) -> void:
	if chime:
		_play(chime_path)
	_play(voice_path)
	_player.show_message(text, seconds)

func _play(path: NodePath) -> void:
	var s := get_node_or_null(path)
	if s:
		s.play()

# ---------------------------------------------------------------- perder o comando

## O altifalante manda e o corpo obedece: vira, dá uns passos e levanta a cabeça.
func command() -> void:
	if busy:
		return
	busy = true
	var side := 1.0 if _clear(PI / 2) >= _clear(-PI / 2) else -1.0
	speak("Altifalante: Operador 412, vire à %s." % ("esquerda" if side > 0.0 else "direita"), 3.4)
	await _wait(1.5)
	_player.locked = true
	spike = 0.5
	var tw := create_tween()
	tw.tween_property(_player, "rotation:y", _player.rotation.y + side * PI / 2, 1.3).set_trans(Tween.TRANS_SINE)
	await tw.finished
	_player.show_message("As tuas pernas obedecem. Tu ainda não decidiste nada.", 3.4)
	_player.puppet = Vector2(0, -1)
	await _wait(1.1)
	_player.puppet = Vector2.INF
	tw = create_tween()
	tw.tween_property(_player.get_node("Head"), "rotation:x", 0.42, 0.9).set_trans(Tween.TRANS_SINE)
	await tw.finished
	await _wait(0.7)
	_player.show_message("Altifalante: Obrigado.", 2.0)
	_player.locked = false
	busy = false

## Espaço livre nessa direção, até 3 m.
func _clear(turn: float) -> float:
	var from := _player.global_position + Vector3.UP
	var dir := -_player.global_basis.z.rotated(Vector3.UP, turn)
	var q := PhysicsRayQueryParameters3D.create(from, from + dir * 3.0)
	q.exclude = [_player.get_rid()]
	var hit := _player.get_world_3d().direct_space_state.intersect_ray(q)
	return 3.0 if hit.is_empty() else from.distance_to(hit.position)

## Déjà-vu: os últimos segundos andam para trás e o jogador volta a vivê-los.
func rewind(text := "Já passaste por aqui.") -> void:
	if busy or _history.size() < 12:
		return
	if _history[0].origin.distance_to(_player.global_position) < 1.2:
		whisper() # parado não há nada para rebobinar
		return
	busy = true
	_player.locked = true
	_play(glitch_path)
	spike = 1.0
	while _history.size() > 0:
		_player.global_transform = _history.pop_back()
		_player.velocity = Vector3.ZERO
		await get_tree().physics_frame
	_player.reset_physics_interpolation()
	_player.locked = false
	_player.show_message(text, 3.4)
	busy = false

func whisper() -> void:
	spike = maxf(spike, 0.4)
	_play(whisper_path)
	_player.show_message(["(Alguém diz o teu nome atrás de ti. Não é o nome do Eli.)", "(Sussurros. Contam os teus passos.)", "(Uma voz igual à tua diz a próxima coisa que vais fazer.)"][_turn_index / 3 % 3], 3.8)

func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
