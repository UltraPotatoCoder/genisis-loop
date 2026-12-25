extends "res://scripts/office/worker.gd"
## O Supervisor Aurel. Se o jogador lhe fixar a cara durante uns segundos, ela falha e por baixo está a do Eli.

signal talked
signal face_slipped

const EXTRA_BLINKS := [0.12, 0.3, 0.08, 0.5, 0.1, 2.2]

@export var other_look: CharacterLook
@export var stare_time := 3.6

var _gaze_time := 0.0
var _slipping := false
var _own: CharacterLook
var _worn: CharacterLook

func _process(delta: float) -> void:
	super(delta)
	if _slipping or not _active or other_look == null:
		return
	var p := _find_player()
	if p == null:
		return
	var cam: Camera3D = p.get_node("Head/Camera3D")
	var to := global_position + Vector3(0, _head_height(), 0) - cam.global_position
	var looking := to.length() < 5.0 and -cam.global_basis.z.dot(to.normalized()) > 0.985
	_gaze_time = _gaze_time + delta if looking else maxf(_gaze_time - delta * 2.0, 0.0)
	if _gaze_time > stare_time:
		_gaze_time = 0.0
		_slip()

func _slip() -> void:
	_slipping = true
	face_slipped.emit()
	if _own == null:
		_own = look
		wear_face(other_look)
		_worn = look
	for i in EXTRA_BLINKS.size():
		look = _worn if i % 2 else _own
		await get_tree().create_timer(EXTRA_BLINKS[i]).timeout
		if not is_inside_tree():
			return
	look = _own
	await get_tree().create_timer(8.0).timeout
	_slipping = false

func interact(player: Node) -> void:
	_listener = player as Node3D
	_talk = talk_time
	talked.emit()
