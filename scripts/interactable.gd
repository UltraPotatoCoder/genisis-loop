class_name Interactable
extends StaticBody3D
## Base para objetos com que o jogador pode interagir com E.

@export var prompt := "Examinar"

func interact(_player: Node) -> void:
	pass

func game_state() -> Node:
	return get_node("/root/GameState")
