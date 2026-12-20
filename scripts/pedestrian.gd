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
@export var lines: Array[String] = ["Bom dia."]

var _t := 0.0
var _dir := 1.0
var _pause := 0.0
var _walk := 0.0
var _line := 0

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
	_line = 0
	_place()

func _physics_process(delta: float) -> void:
	var length := point_a.distance_to(point_b)
	if length < 0.01:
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
	_place()
	_animate(delta, true)

func _place() -> void:
	var pos := point_a.lerp(point_b, _t)
	global_position = pos
	var facing := (point_b - point_a) * _dir
	facing.y = 0
	if facing.length() > 0.01:
		look_at(pos + facing, Vector3.UP)

func _animate(delta: float, moving: bool) -> void:
	var body := get_node_or_null("Body")
	if body == null:
		return
	if moving:
		_walk += delta * speed * 5.0
	else:
		_walk = lerpf(_walk, roundf(_walk / PI) * PI, delta * 6.0)
	var s := sin(_walk) * 0.45
	for n in [["LegL", s], ["LegR", -s], ["ArmL", -s * 0.7], ["ArmR", s * 0.7]]:
		var node := body.get_node_or_null(n[0]) as Node3D
		if node:
			node.rotation.x = n[1]
	body.position.y = absf(sin(_walk)) * 0.03

func interact(player: Node) -> void:
	player.show_message(lines[_line % lines.size()], 3.0)
	_line += 1
