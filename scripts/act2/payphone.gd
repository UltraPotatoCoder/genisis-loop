extends Interactable
## Telefone público 0647. Toca quando o jogador se aproxima; do outro lado está uma voz igual à do Eli, uns segundos adiantada.

@export var ring_distance := 16.0
@export var horn_path: NodePath

const CALL := [
	["(A voz é a tua.)  Vais perguntar quem fala.", 3.6],
	["Eli: Quem fala?", 2.4],
	["Voz: Tu. Uns segundos antes.", 3.4],
	["Voz: Vais dizer que é engano.", 2.8],
	["Eli: Deve ser engano.", 2.4],
	["Voz: Não vás ao hospital. Não contes as gavetas.", 4.0],
	["Eli: Que hospital?", 2.2],
	["Voz: O que está atrás de ti. Vais na mesma. Vais sempre.", 4.2],
	["Voz: Quando ouvires a buzina, já desligaste.", 3.4],
]
const DEAD := ["Só se ouve o mar.", "Um tom contínuo. Por baixo, muito longe, alguém a respirar ao mesmo tempo que tu.", "Marcas 0647. Está ocupado. És tu."]

var _calling := false
var _n := 0
var _ring: AudioStreamPlayer3D
var _player: Node3D

func _ready() -> void:
	prompt = "Atender o telefone"
	_ring = get_node_or_null("Ring") as AudioStreamPlayer3D
	if _ring:
		_ring.finished.connect(func() -> void:
			if not game_state().has_flag("e0_called"):
				_ring.play())

func _process(_delta: float) -> void:
	if _ring == null or game_state().has_flag("e0_called"):
		set_process(false)
		return
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
		return
	var near := _player.global_position.distance_to(global_position) < ring_distance
	if near and not _ring.playing:
		_ring.play()
	elif not near and _ring.playing:
		_ring.stop()

func interact(player: Node) -> void:
	if _calling:
		return
	if game_state().has_flag("e0_called"):
		player.show_message(DEAD[_n % DEAD.size()], 4.0)
		_n += 1
		return
	_calling = true
	game_state().set_flag("e0_called")
	game_state().add_awareness(6.0)
	if _ring:
		_ring.stop()
	prompt = "Telefone 0647"
	await get_tree().get_first_node_in_group("loop_manager").say(CALL)
	var horn := get_node_or_null(horn_path) as AudioStreamPlayer3D
	if horn:
		horn.play()
	_calling = false
