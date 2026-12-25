extends Interactable
## Mara Voss, a vizinha. Repete a mesma frase todas as manhãs,
## mas a cada loop lembra-se de um pouco mais.

## O que diz depois de responderes (as escolhas estão em scripts/dialogue/choice_book.gd).
const LINES := {
	1: ["Vai chover o dia todo."],
	2: ["...Engraçado. Tenho a sensação de que já te disse isto."],
	3: ["Encontrei isto debaixo da minha porta. Não é a tua letra. É a minha."],
}

@export var talk_time := 6.0
@export var turn_speed := 5.0

var _line := 0
var _talk := 0.0
var _listener: Node3D
var _rest_yaw := 0.0

func _ready() -> void:
	prompt = "Falar com a Mara"
	_rest_yaw = rotation.y
	add_to_group("loop_reset")

func reset_loop() -> void:
	_talk = 0.0
	rotation.y = _rest_yaw

func _process(delta: float) -> void:
	# Olha para o jogador enquanto falam; depois volta à posição de antes.
	var yaw := _rest_yaw
	if _talk > 0.0:
		_talk -= delta
		if is_instance_valid(_listener):
			var d := _listener.global_position - global_position
			if Vector2(d.x, d.z).length() > 0.01:
				yaw = atan2(-d.x, -d.z)
	rotation.y = lerp_angle(rotation.y, yaw, clampf(delta * turn_speed, 0.0, 1.0))

func interact(player: Node) -> void:
	if player.talk(self):
		var talk: Conversation = player.conversation
		if not talk.closed.is_connected(_after_talk):
			talk.closed.connect(_after_talk.bind(player), CONNECT_ONE_SHOT)
		return
	_listener = player as Node3D
	_talk = talk_time
	var gs := game_state()
	var lines: Array = LINES[min(gs.loop_count, 3)]
	player.show_message("Mara: " + lines[_line % lines.size()], 5.0)
	_give_note(player)
	_line += 1

## Se lhe respondeste no 3.º loop, ela dá a nota sem ser preciso insistir.
func _after_talk(index: int, player: Node) -> void:
	if index >= 0:
		_give_note(player)

func _give_note(player: Node) -> void:
	var gs := game_state()
	if gs.loop_count < 3 or gs.has_flag("mara_note"):
		return
	gs.set_flag("mara_note")
	gs.add_awareness(8.0)
	player.show_reading("(A letra é arredondada, apressada. Não é a tua.)\n\nEli,\nTu já acordaste 411 vezes.\nEu conto-as com riscos na parede da casa de banho.\nPorque é que eu me lembro e tu não?\n\n- M.")
