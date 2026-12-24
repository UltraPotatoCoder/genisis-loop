extends Interactable
## Porta do elevador (ou qualquer porta que leve a outro ponto do mesmo nível): corte a preto, som e chegada ao destino.

@export var target_path: NodePath
@export var needs_flag := ""
@export var go_prompt := "Descer à cave"
@export var locked_text := "O elevador só obedece ao teclado."
@export var arrive_text := ""
@export var hold := 3.4

func _ready() -> void:
	prompt = go_prompt

func interact(player: Node) -> void:
	if needs_flag != "" and not game_state().has_flag(needs_flag):
		player.show_message(locked_text, 3.5)
		return
	var ride := get_node_or_null("Ride") as AudioStreamPlayer3D
	var say := func() -> void:
		if arrive_text != "":
			player.show_message(arrive_text, 4.0)
	if ride:
		ride.play()
	get_tree().get_first_node_in_group("loop_manager").move_to(get_node(target_path), say, 0.8, hold, 1.5)
