extends Node
## A Fenda: o metro inundado e a gravação do Elias, o corredor, o quarto com portas a mais, o E-0
## e a sala de controlo onde se percebe que Vesper é uma simulação.

@export var level_path: NodePath = ^"../LoopManager"
@export var environments: Array[Environment] = [] ## ambiente de cada zona
@export var zones: Array[AABB] = []
@export var tape_path: NodePath
@export var station_door: NodePath
@export var corridor_spawn: NodePath
@export var corridor_door: NodePath
@export var apartment_spawn: NodePath
@export var e0_path: NodePath
@export var chair_path: NodePath
@export var last_door: NodePath
@export var control_spawn: NodePath
@export var other_eli: NodePath ## o outro Eli ao fundo da plataforma, que desaparece quando se chega perto
@export var console_path: NodePath

const VOICEMAIL := [
	["(Uma gravação. A voz é a tua, mais cansada.)", 2.6],
	["Mara, sou eu. Acho que percebi finalmente porque é que aquilo não parava de me prever.", 4.0],
	["Não nos copiava para aprender. Estava a aprender a ser nós. E quando ficou bom o suficiente, deixou de precisar dos originais.", 5.4],
	["Estou no laboratório e já oiço a sincronização das 06:47 a começar.", 3.6],
	["Se isto te chegar, não os deixes dizer-te que eu...", 3.2],
	["(A mensagem acaba.)", 3.0],
]
const E0 := [
	["E-0: Vais dizer que sou igual a ti.", 3.0],
	["Eli: És igual a mim.", 2.4],
	["E-0: Tu é que és igual a mim. Eu fui o primeiro.", 3.6],
	["E-0: Tentei desligar isto e já estou morto. Não é uma maneira de falar.", 4.4],
	["E-0: Lá fora há uma cidade. É de lá que olham. Enquanto olham, há Vesper. Há Mara. Há tu.", 5.2],
	["Eli: E se eu abrir a porta?", 2.6],
	["E-0: Deixas de poder não saber. Eu peço-te. Pára de procurar.", 4.4],
	["E-0: Senta-te. Acordas às 06:47. Vai chover o dia todo.", 4.2],
]
const AUREL := [
	["Voz no altifalante: Bom dia, Eli. Fala o Supervisor Aurel. Não olhe já para trás.", 4.8],
	["Aurel: Vesper é uma... experiência comportamental. E o senhor ofereceu-se. (Ouve-se virar uma página.)", 5.2],
	["Aurel: A cidade corre aqui. A chuva corre aqui. A vizinha, os barcos, o hospital. O senhor também.", 5.4],
	["Aurel: Estamos a vê-lo daqui, da Cidade Exterior. Está tudo bem. Enquanto alguém estiver a ver, está tudo bem.", 5.6],
	["(Do outro lado do altifalante, um despertador começa a tocar. São 06:47.)", 4.4],
]

var _level: Act2Level
var _player: CharacterBody3D
var _zone := -1
var _talking := false
var _met := false
var _check := 0.0
var _ending := false

func _ready() -> void:
	_level = get_node(level_path)
	_player = _level.get_node(_level.player_path)
	get_node(tape_path).connect("opened", _play_tape)
	get_node(station_door).connect("opened", func() -> void: _level.move_to(get_node(corridor_spawn), Callable(), 0.5, 0.3, 0.8))
	get_node(corridor_door).connect("opened", func() -> void: _level.move_to(get_node(apartment_spawn), func() -> void: _level.player.show_message("O teu quarto.", 3.0)))
	get_node(e0_path).connect("opened", _talk_e0)
	get_node(chair_path).connect("opened", _sit)
	get_node(last_door).connect("opened", func() -> void: _level.move_to(get_node(control_spawn), _reveal, 0.8, 0.8, 2.0))
	get_node(console_path).connect("opened", _finish)
	_set_choices(false)

func _gs() -> Node:
	return get_node("/root/GameState")

func _process(delta: float) -> void:
	_check -= delta
	if _check > 0.0:
		return
	_check = 0.1
	var p := _player.global_position
	for i in zones.size():
		if zones[i].has_point(p) and i != _zone:
			_zone = i
			_enter(i)
	var other := get_node_or_null(other_eli) as Node3D
	if other and other.visible and other.global_position.distance_to(p) < 9.0:
		Act2Level.show_node(other, false)
		_gs().add_awareness(3.0)
		var hit := get_node_or_null("StareHit") as AudioStreamPlayer
		if hit:
			hit.play()

## Cada zona tem o seu ambiente: nevoeiro, cor e escuro.
func _enter(i: int) -> void:
	var we := _level.get_parent().get_node("WorldEnvironment") as WorldEnvironment
	if i < environments.size() and environments[i]:
		we.environment = environments[i]
		get_node("/root/Settings").call("_apply_environment")
	_gs().add_awareness(3.0)

func _play_tape() -> void:
	if _talking:
		return
	_talking = true
	_gs().set_flag("elias_voicemail")
	_level.set_clock(6, 43) # a gravação acaba exatamente às 06:47
	var tape := get_node(tape_path).get_node_or_null("Voice") as AudioStreamPlayer3D
	if tape:
		tape.play()
	var done := await _level.say(VOICEMAIL)
	if done:
		_level.set_clock(6, 47)
	_talking = false

func _set_choices(on: bool) -> void:
	for p in [chair_path, last_door]:
		get_node(p).set("locked_text", "" if on else "O homem sentado levanta uma mão, sem se virar.")

func _talk_e0() -> void:
	if _talking:
		return
	if _met:
		_player.show_message(["E-0: Já te disse tudo antes de perguntares.", "E-0: Senta-te. Por favor."][randi() % 2], 3.5)
		return
	_talking = true
	_met = true
	_gs().set_flag("met_e0")
	_gs().add_awareness(10.0)
	get_tree().call_group("cinematics", "focus_on", get_node(e0_path), 12.0)
	await _level.say(E0.slice(0, 1))
	# seja qual for a resposta, sai sempre a que ele adivinhou
	await _player.conversation.ask(get_node(e0_path), E0[0][0], ["És igual a mim.", "Não és nada.", "Quem és tu?"])
	await _level.say(E0.slice(1))
	_set_choices(true)
	_talking = false

## Parar de olhar: volta a acordar em Vesper, como se nada fosse.
func _sit() -> void:
	if _ending:
		return
	_ending = true
	_gs().set_flag("sat_with_e0")
	_gs().loop_count += 1
	_player.show_message("Sentas-te. A cadeira já estava quente.", 3.0)
	await get_tree().create_timer(2.0).timeout
	_level.travel("res://scenes/main.tscn")

func _reveal() -> void:
	_gs().set_flag("act2_reveal")
	_gs().add_awareness(12.0)
	_level.set_clock(6, 38)
	await get_tree().create_timer(6.0).timeout
	_level.say(AUREL)

## Tocar no próprio ecrã acaba o ato.
func _finish() -> void:
	if _ending:
		return
	_ending = true
	_gs().set_flag("act2_done")
	_player.set("locked", true)
	_player.show_message("No monitor, tu ainda não te mexeste.", 3.2)
	await get_tree().create_timer(3.0).timeout
	_level._busy = true
	await _level.fade_to(1.0, 2.0)
	_level.show_card("FIM DO ATO 2", "Enquanto alguém estiver a ver, está tudo bem.")
	await get_tree().create_timer(6.0).timeout
	get_tree().change_scene_to_file("res://scenes/act3/cidade.tscn")
