extends Interactable
## O pombo morto. O único objeto não programado de Vesper.

func interact(player: Node) -> void:
	game_state().set_flag("took_pigeon")
	player.show_message("Está frio. Mas é mais real do que tudo o resto aqui.")
	queue_free()
