extends Node3D
## Vai de um ponto ao outro sempre no mesmo tempo (38 s, como a chuva), espera fora de vista e recomeça.

@export var from := Vector3(-70, 14, 0)
@export var to := Vector3(70, 14, 0)
@export var period := 38.0
@export var phase := 0.0

var _time := 0.0

func _process(delta: float) -> void:
	_time += delta
	position = from.lerp(to, fposmod(_time / period + phase, 1.0))
