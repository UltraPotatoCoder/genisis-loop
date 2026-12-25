extends Node
## Controla o dia em Vesper: o despertador das 06:47, o boletim do rádio,
## a chuva de 38 segundos e o reinício do loop.

@export var day_length := 600.0 ## segundos reais
@export var player_path: NodePath
@export var spawn_path: NodePath
@export var alarm_path: NodePath
@export var radio_path: NodePath
@export var rain_path: NodePath
@export var loop_only_nodes: Array[NodePath] = []
## Hora do jogo: o dia começa às 06:47:00 e cada segundo real vale time_scale segundos.
@export var start_hour := 6
@export var start_minute := 47
@export var time_scale := 12.0

const REPORT := [
	"Rádio: São 06:47. Bom dia, Vesper.",
	"Rádio: Previsão para hoje: chuva. Chuva durante todo o dia.",
	"Rádio: Para amanhã: chuva.",
	"Rádio: Lembrem-se: enquanto alguém estiver a ver, está tudo bem.",
]

var _time := 0.0
var _resetting := false
@onready var player: Node3D = get_node(player_path)
@onready var spawn: Node3D = get_node(spawn_path)
@onready var alarm: AudioStreamPlayer3D = get_node(alarm_path)
@onready var radio: AudioStreamPlayer3D = get_node(radio_path)
@onready var rain: AudioStreamPlayer = get_node(rain_path)
@onready var fade: ColorRect = $Overlay/Fade
@onready var clock: Label = $Overlay/Clock

## Segundos desde a meia-noite na hora do jogo (usado por todos os relógios).
func game_seconds() -> float:
	return fmod(start_hour * 3600.0 + start_minute * 60.0 + _time * time_scale, 86400.0)

func _ready() -> void:
	add_to_group("loop_manager")
	for p in [alarm, radio, rain]:
		p.finished.connect(p.play)
	rain.play()
	_start_day()

func _process(delta: float) -> void:
	if _resetting:
		return
	_time += delta
	if _time >= day_length:
		end_day("O dia acaba. Ninguém repara.")

func _start_day() -> void:
	_time = 0.0
	var gs := get_node("/root/GameState")
	for np in loop_only_nodes:
		var n := get_node_or_null(np)
		if n:
			n.visible = gs.loop_count >= 2
			n.process_mode = Node.PROCESS_MODE_INHERIT if n.visible else Node.PROCESS_MODE_DISABLED
			for c in n.get_children():
				if c is CollisionShape3D:
					c.disabled = not n.visible
	get_tree().call_group("loop_reset", "reset_loop")
	player.global_transform = spawn.global_transform
	player.velocity = Vector3.ZERO
	player.get_node("Head").rotation = Vector3.ZERO
	fade.color.a = 1.0
	clock.text = "06:47"
	clock.visible = true
	alarm.play()
	await get_tree().create_timer(2.5).timeout
	clock.visible = false
	var tw := create_tween()
	tw.tween_property(fade, "color:a", 0.0, 2.0)
	await tw.finished
	_resetting = false
	await get_tree().create_timer(2.0).timeout
	alarm.stop()
	radio.play()
	for line in REPORT:
		player.show_message(line, 3.5)
		await get_tree().create_timer(3.8).timeout
	radio.stop()
	if gs.loop_count == 1:
		player.show_message("(WASD para andar, rato para olhar, E para interagir)", 5.0)

func end_day(text: String) -> void:
	if _resetting:
		return
	_resetting = true
	player.show_message(text, 3.0)
	var tw := create_tween()
	tw.tween_property(fade, "color:a", 1.0, 2.5)
	await tw.finished
	var gs := get_node("/root/GameState")
	gs.loop_count += 1
	gs.add_awareness(2.0)
	await get_tree().create_timer(1.0).timeout
	_start_day()
