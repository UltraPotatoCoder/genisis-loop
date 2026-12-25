extends Interactable
## Porta de betão que desliza para o lado. Pode pedir uma flag; signal_only avisa o nível em vez de abrir.

signal opened

@export var needs_flag := ""
@export var open_prompt := "Abrir"
@export_multiline var locked_text := "Fechada."
@export var slide := Vector3(-2.3, 0, 0)
@export var seconds := 2.0
@export var signal_only := false

var is_open := false

func _ready() -> void:
	prompt = open_prompt

func interact(player: Node) -> void:
	if is_open:
		return
	if needs_flag != "" and not game_state().has_flag(needs_flag):
		player.show_message(locked_text, 4.0)
		return
	if signal_only:
		opened.emit()
		return
	open()

func open() -> void:
	if is_open:
		return
	is_open = true
	prompt = ""
	var s := get_node_or_null("Slide") as AudioStreamPlayer3D
	if s:
		s.play()
	create_tween().tween_property(self, "position", position + basis * slide, seconds).set_trans(Tween.TRANS_SINE)
	opened.emit()
