extends StaticBody3D
## Pêndulo do relógio de caixa alta: um segundo para cada lado.

var _t := 0.0

func _process(delta: float) -> void:
	if is_visible_in_tree():
		_t += delta
		$Pendulum.rotation.z = 0.13 * sin(_t * PI)
