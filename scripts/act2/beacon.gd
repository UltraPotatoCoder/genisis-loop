extends Node3D
## Luz do farol: o feixe dá uma volta a cada 38 segundos.

@export var period := 38.0

func _process(delta: float) -> void:
	rotate_y(TAU * delta / period)
