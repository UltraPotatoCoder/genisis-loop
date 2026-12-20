extends Interactable
## Porta com dobradiça: E abre e fecha. A origem do nó é a dobradiça.

@export var open_angle := -95.0 ## graus; negativo abre para dentro do quarto
@export var duration := 0.6
@export var start_open := false
@export var prompt_open := "Abrir a porta"
@export var prompt_close := "Fechar a porta"

var is_open := false
var _closed_yaw := 0.0
var _tween: Tween

func _ready() -> void:
	add_to_group("loop_reset")
	_closed_yaw = rotation_degrees.y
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
	_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_property(self, "rotation_degrees:y", target, duration)
