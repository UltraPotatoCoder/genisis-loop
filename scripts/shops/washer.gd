extends Interactable
## Máquina de lavar ou de secar: o tambor roda, muda de sentido e a máquina treme na centrifugação.
## Cada programa dura 38 segundos.

const CYCLE := 38.0
@export var running := true
@export var phase := 0.0
@export var lines: Array[String] = ["Faltam 38 segundos. Já faltavam 38 segundos."]

var _t := 0.0
var _line := 0
var _drums: Array[Node3D] = []
var _rest := Vector3.ZERO

func _ready() -> void:
	prompt = "Ver a máquina"
	_t = phase
	_rest = $Mesh.position
	for c in get_children():
		if c.name.begins_with("Drum"):
			_drums.append(c)

func _process(delta: float) -> void:
	if not running or not is_visible_in_tree():
		return
	_t = fmod(_t + delta, CYCLE)
	var spin := smoothstep(24.0, 28.0, _t) * (1.0 - smoothstep(34.0, 37.0, _t))
	var speed := lerpf(2.4 * signf(sin(_t * TAU / 9.5)), 17.0, spin)
	for i in _drums.size():
		_drums[i].rotation.z += speed * delta * (1.0 if i == 0 else -0.8)
	$Mesh.position = _rest + Vector3(sin(_t * 71.0), 0, sin(_t * 53.0)) * 0.004 * spin

func interact(player: Node) -> void:
	player.show_message(lines[_line % lines.size()] if running else "Está vazia. Ainda está quente.", 4.0)
	_line += 1
