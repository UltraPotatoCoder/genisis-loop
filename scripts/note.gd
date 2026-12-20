extends Interactable
## Nota legível. Mostra o texto no ecrã quando o jogador carrega em E.

@export var flag := ""
@export_multiline var text := ""
@export var awareness_gain := 3.0

func interact(player: Node) -> void:
	if flag != "" and not game_state().has_flag(flag):
		game_state().set_flag(flag)
		game_state().add_awareness(awareness_gain)
	player.show_reading(text)
