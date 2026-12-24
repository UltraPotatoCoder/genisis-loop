extends Interactable
## Porta d'A Fenda: abre-se com E e avisa quem manda no nível. Pode desaparecer por completo.

signal opened

@export var open_prompt := "Abrir a porta"
@export var locked_text := ""

var _used := 0.0

func _ready() -> void:
	prompt = open_prompt

func _process(delta: float) -> void:
	_used = maxf(_used - delta, 0.0)

func set_shown(on: bool) -> void:
	visible = on
	for c in get_children():
		if c is CollisionShape3D:
			c.disabled = not on

func interact(player: Node) -> void:
	if locked_text != "":
		player.show_message(locked_text, 3.0)
		return
	if _used > 0.0:
		return
	_used = 3.0
	var creak := get_node_or_null("Creak") as AudioStreamPlayer3D
	if creak:
		creak.play()
	opened.emit()
