extends Interactable
## Deitar na cama termina o dia e recomeça o loop.

func interact(_player: Node) -> void:
	var loop := get_tree().get_first_node_in_group("loop_manager")
	if loop:
		loop.end_day("Fechas os olhos. A chuva não para.")
