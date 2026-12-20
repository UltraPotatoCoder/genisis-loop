extends Light3D
## Luz fluorescente que falha de vez em quando.

@export var base_energy := 1.0
@export var flicker_chance := 0.04 ## por frame, quando está estável
var _t := 0.0

func _ready() -> void:
	base_energy = light_energy

func _process(delta: float) -> void:
	_t -= delta
	if _t > 0.0:
		return
	if randf() < flicker_chance:
		light_energy = base_energy * randf_range(0.0, 0.35)
		_t = randf_range(0.03, 0.12)
	else:
		light_energy = base_energy
		_t = randf_range(0.05, 0.4)
