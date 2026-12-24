extends Interactable
## A gaveta 412, aberta e ainda quente. À segunda vez, o Eli deita-se.

signal lay_down

var _touched := false

func _ready() -> void:
	prompt = "Tocar no lençol"

func interact(player: Node) -> void:
	if not _touched:
		_touched = true
		game_state().set_flag("found_412")
		game_state().add_awareness(8.0)
		prompt = "Deitar-te"
		player.show_message("Gaveta 412. MARSH, ELI. O lençol ainda está quente.", 4.5)
		return
	prompt = ""
	lay_down.emit()
