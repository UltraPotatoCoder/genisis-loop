extends Interactable
## Porta com dobradiça: E abre e fecha. A origem do nó é a dobradiça.

@export var open_angle := -95.0 ## graus; negativo abre para dentro do quarto
@export var duration := 0.6
@export var start_open := false
@export var prompt_open := "Abrir a porta"
@export var prompt_close := "Fechar a porta"
@export var creak_db := -6.0

const CREAK := preload("res://audio/door/door_creak.wav")

var is_open := false
var _closed_yaw := 0.0
var _tween: Tween
var _creak: AudioStreamPlayer3D

func _ready() -> void:
	add_to_group("loop_reset")
	_closed_yaw = rotation_degrees.y
	_creak = AudioStreamPlayer3D.new()
	_creak.name = "Creak"
	_creak.stream = CREAK
	_creak.volume_db = creak_db
	_creak.unit_size = 4.0
	_creak.max_distance = 25.0
	_creak.position = Vector3(0, 1.2, -0.5)
	add_child(_creak, false, Node.INTERNAL_MODE_FRONT)
	_set_open(start_open, true)

func interact(_player: Node) -> void:
	_set_open(not is_open)

func reset_loop() -> void:
	_set_open(start_open, true)

func _set_open(value: bool, instant := false) -> void:
	is_open = value
	prompt = prompt_close if is_open else prompt_open
	var target := _closed_yaw + (open_angle if is_open else 0.0)
	if _tween:
		_tween.kill()
	if instant:
		rotation_degrees.y = target
		return
	if _creak and _creak.is_inside_tree():
		# a fechar range um pouco mais agudo e rápido
		_creak.pitch_scale = (1.0 if is_open else 1.12) * randf_range(0.94, 1.06)
		_creak.play()
	_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_property(self, "rotation_degrees:y", target, duration)
