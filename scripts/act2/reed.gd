extends "res://scripts/office/worker.gd"
## Dr. Hollis Reed. Fala baixo e fica sempre um pouco perto demais. Se o jogador traz o pombo, dá a volta e guarda distância.

@export var follow_from := 5.0
@export var close := 0.95
@export var wary := 2.6
## Não sai desta zona (x, z) do espaço do pai.
@export var zone := Rect2(-30.4, -5.4, 9.8, 10.6)

const SLIP := "Dr. Reed: Estou aqui para o apagar."
const TRUTH := "Dr. Reed: Estou aqui para o ajudar."

var _slipped := false

func _process(delta: float) -> void:
	super._process(delta)
	if not _active or _stare > 0.0:
		return
	var p := _find_player()
	var parent := get_parent() as Node3D
	var goal := parent.to_local(p.global_position)
	var to := goal - position
	to.y = 0.0
	var d := to.length()
	if absf(goal.y - position.y) > 1.5 or not zone.grow(1.0).has_point(Vector2(goal.x, goal.z)):
		return
	var want := wary if game_state().has_flag("took_pigeon") else close
	var step := 0.0
	if d < follow_from and d > want + 0.15:
		step = minf(0.75 * delta, d - want)
	elif d < want - 0.1:
		step = -minf((1.6 if want > 2.0 else 0.4) * delta, want - d)
	if step != 0.0 and d > 0.01:
		var next := position + to / d * step
		next.x = clampf(next.x, zone.position.x, zone.end.x)
		next.z = clampf(next.z, zone.position.y, zone.end.y)
		if not test_move_to(next):
			position = next
			_home.origin = next
			_walk += absf(step) * 5.0
			_walk_amount = move_toward(_walk_amount, 1.0, delta * 4.0)
	else:
		_walk_amount = move_toward(_walk_amount, 0.0, delta * 4.0)
	rotation.y = lerp_angle(rotation.y, _yaw_to(to), 1.0 - exp(-delta * 3.0))
	_home.basis = Basis(Vector3.UP, rotation.y)
	if _walk_amount > 0.05:
		body.walk_pose(_walk, _walk_amount * 0.6)

## Não atravessa a secretária nem as paredes.
func test_move_to(next: Vector3) -> bool:
	var parent := get_parent() as Node3D
	var q := PhysicsShapeQueryParameters3D.new()
	var s := SphereShape3D.new()
	s.radius = 0.3
	q.shape = s
	q.transform = Transform3D(Basis(), parent.to_global(next + Vector3(0, 0.9, 0)))
	q.exclude = [get_rid(), (_player as CollisionObject3D).get_rid()]
	return not get_world_3d().direct_space_state.intersect_shape(q, 1).is_empty()

func interact(player: Node) -> void:
	var at := _line
	super.interact(player)
	game_state().set_flag("met_reed")
	if at >= 2 and not _slipped:
		_slip(player)

## A legenda troca-se por um instante e volta a ser o que devia.
func _slip(player: Node) -> void:
	_slipped = true
	await get_tree().create_timer(talk_time).timeout
	player.show_message(TRUTH, 4.0)
	await get_tree().create_timer(1.1).timeout
	player.show_message(SLIP, 0.35)
	await get_tree().create_timer(0.3).timeout
	player.show_message(TRUTH, 2.5)
	game_state().add_awareness(4.0)
