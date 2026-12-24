extends Node3D
## Corredor sem fim ao longo de X. Enquanto se anda sempre para o mesmo lado, repete-se. Depois de algumas voltas,
## a saída aparece atrás do jogador: só acaba para quem volta para trás.

signal ended

@export var module := 4.0
@export var modules := 17
@export var turns_needed := 3
@export var height := 2.7
@export var half_width := 1.2

var _player: CharacterBody3D
var _manager: Act2Level
var _laps := 0
var _dir := 0
var _cap: Node3D
var _hint := 0

func _ready() -> void:
	_cap = $EndCap
	_show_cap(false)

func _show_cap(on: bool) -> void:
	Act2Level.show_node(_cap, on)

func laps() -> int:
	return _laps

func solved() -> bool:
	return _cap.visible

func _physics_process(_delta: float) -> void:
	if _player == null:
		_player = get_tree().get_first_node_in_group("player") as CharacterBody3D
		_manager = get_tree().get_first_node_in_group("loop_manager") as Act2Level
		return
	var l := to_local(_player.global_position)
	if absf(l.z) > half_width + 0.5 or l.y < -1.0 or l.y > height or absf(l.x) > modules * module:
		return
	var side := 0
	if l.x > module:
		side = 1
	elif l.x < -module:
		side = -1
	if side == 0:
		return
	if solved():
		# com a saída já atrás, andar em frente continua a não levar a lado nenhum
		if side == _dir and _facing(_dir):
			_wrap(side)
		return
	_wrap(side)
	if side == _dir:
		_laps += 1
	else:
		_dir = side
		_laps = 1
	_after_lap()

## Volta ao meio do corredor sem se notar: recua exatamente um módulo.
func _wrap(side: int) -> void:
	_player.global_position -= global_basis * Vector3(side * module, 0, 0)
	_player.reset_physics_interpolation()

func _facing(dir: int) -> bool:
	return (global_basis.inverse() * -_player.global_basis.z).x * dir > 0.35

func _after_lap() -> void:
	var gs := get_node("/root/GameState")
	if _laps == 2:
		_player.show_message("A luz do fundo não se aproxima.", 3.5)
	if _laps >= turns_needed:
		_place_cap()
	if _laps == turns_needed:
		gs.add_awareness(4.0)
		var creak := get_node_or_null("Creak") as AudioStreamPlayer3D
		if creak:
			creak.position = Vector3(-_dir * module * 1.5, 1.2, 0)
			creak.play()

## Só aparece se o jogador não estiver a olhar para lá.
func _place_cap() -> void:
	if not _facing(_dir):
		return
	_cap.position.x = -_dir * module * 2.0
	_cap.rotation.y = 0.0 if _dir > 0 else PI
	_show_cap(true)
	for c in $Ceiling.get_children():
		var on := absf((c as Node3D).position.x - _cap.position.x - _dir * module * 0.5) > 0.6
		c.visible = on
	ended.emit()
