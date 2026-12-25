extends Interactable
## Cidadão de Vesper: anda de um lado para o outro num passeio, sempre igual,
## e recomeça o mesmo percurso em cada loop.

@export var point_a := Vector3.ZERO
@export var point_b := Vector3(0, 0, 10)
@export var speed := 1.3
@export var pause_time := 1.5
## Onde começa no percurso (0 = em A, 1 = em B), para não andarem todos em sincronia.
@export_range(0.0, 1.0) var start_progress := 0.0
## Aspeto (corpo, rosto, roupa). Escolhe um .tres de characters/looks/.
@export var look: CharacterLook:
	set(v):
		look = v
		if is_node_ready():
			$Body.look = look
## Frases próprias, juntas às de ChoiceBook.STREET.
@export var lines: Array[String] = ["Bom dia."]
## Segundos que fica parado a olhar para o jogador depois de falar.
@export var talk_time := 4.0
@export var turn_speed := 7.0

var _t := 0.0
var _dir := 1.0
var _pause := 0.0
var _walk := 0.0
var _line := -1
var _talk := 0.0
var _listener: Node3D

func _ready() -> void:
	prompt = "Falar"
	add_to_group("loop_reset")
	if look:
		$Body.look = look
	reset_loop()

func reset_loop() -> void:
	_t = start_progress
	_dir = 1.0
	_pause = 0.0
	_line = -1
	_talk = 0.0
	_place(0.0)

func _physics_process(delta: float) -> void:
	var length := point_a.distance_to(point_b)
	if length < 0.01:
		return
	if _talk > 0.0:
		# parado a falar: vira-se para o jogador
		_talk -= delta
		if is_instance_valid(_listener):
			_turn_to(_listener.global_position - global_position, delta)
		_animate(delta, false)
		return
	if _pause > 0.0:
		_pause -= delta
		_animate(delta, false)
		return
	_t += _dir * speed * delta / length
	if _t >= 1.0 or _t <= 0.0:
		_t = clampf(_t, 0.0, 1.0)
		_dir = -_dir
		_pause = pause_time
	_place(delta)
	_animate(delta, true)

## delta 0 = vira-se de imediato
func _place(delta: float) -> void:
	global_position = point_a.lerp(point_b, _t)
	_turn_to((point_b - point_a) * _dir, delta)

func _turn_to(dir: Vector3, delta: float) -> void:
	dir.y = 0
	if dir.length() < 0.01:
		return
	var yaw := atan2(-dir.x, -dir.z)
	if delta <= 0.0:
		rotation.y = yaw
	else:
		rotation.y = lerp_angle(rotation.y, yaw, clampf(delta * turn_speed, 0.0, 1.0))

func _animate(delta: float, moving: bool) -> void:
	var body := get_node_or_null("Body")
	if body == null:
		return
	if moving:
		_walk += delta * speed * 5.0
	else:
		_walk = lerpf(_walk, roundf(_walk / PI) * PI, delta * 6.0)
	(body as Humanoid).walk_pose(_walk, 1.0)
	body.position.y = absf(sin(_walk)) * 0.03

func interact(player: Node) -> void:
	_listener = player as Node3D
	_talk = talk_time
	player.show_message(_small_talk(), 3.0)

## Uma frase solta, nunca a mesma duas vezes seguidas. As que estão na cena também entram no sorteio.
func _small_talk() -> String:
	var pool: Array = ChoiceBook.STREET + lines
	var i := randi() % pool.size()
	if i == _line:
		i = (i + 1) % pool.size()
	_line = i
	return pool[i]
