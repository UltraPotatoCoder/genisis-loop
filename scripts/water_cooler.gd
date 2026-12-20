extends Interactable
## Bebedouro: dá um copo de água e uma frase ao Eli.

const LINES := [
	"A água sabe a ferro.",
	"O copo já estava cheio antes de carregares no botão.",
	"Bebes. Tens a sensação de que já bebeste este copo.",
]
var _i := 0

func _ready() -> void:
	prompt = "Beber água"

func interact(player: Node) -> void:
	if player.has_method("show_message"):
		player.show_message(LINES[_i % LINES.size()])
	_i += 1
