extends Node3D
## Gato vadio: corre pelo passeio e enfia-se num beco, desaparece e, passado um bocado,
## aparece noutro sítio. As rotas são listas de pontos (o último fica no fundo do beco).
## Foge mais depressa se o jogador estiver perto.

@export var fur := Color(0.08, 0.07, 0.07)
@export var routes: Array[PackedVector3Array] = []
@export var run_speed := 4.2
@export var cat_seed := 1
@export var player_path: NodePath

var _player: Node3D
var _rng := RandomNumberGenerator.new()
var _route: PackedVector3Array
var _i := 0
var _wait := 0.0
var _legs: Array = []
var _tail: Node3D
var _t := 0.0
var _y := 0.0

func _ready() -> void:
	_rng.seed = cat_seed
	_player = get_node_or_null(player_path)
	_build_model()
	visible = false
	_wait = _rng.randf_range(1.0, 8.0)

func _box(parent: Node3D, sz: Vector3, p: Vector3, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = sz; bm.material = m
	mi.mesh = bm; mi.position = p; parent.add_child(mi)
	return mi

func _build_model() -> void:
	var m := StandardMaterial3D.new(); m.albedo_color = fur; m.roughness = 1.0
	var eye := StandardMaterial3D.new(); eye.albedo_color = Color(0.8, 0.9, 0.2); eye.emission_enabled = true
	eye.emission = Color(0.7, 0.9, 0.2); eye.emission_energy_multiplier = 1.5
	# o gato olha para -Z
	_box(self, Vector3(0.15, 0.14, 0.42), Vector3(0, 0.24, 0), m)
	var head := Node3D.new(); head.position = Vector3(0, 0.33, -0.25); add_child(head)
	_box(head, Vector3(0.14, 0.12, 0.13), Vector3.ZERO, m)
	_box(head, Vector3(0.08, 0.05, 0.05), Vector3(0, -0.02, -0.08), m)
	for sx in [-1, 1]:
		var ear := _box(head, Vector3(0.04, 0.06, 0.02), Vector3(sx * 0.045, 0.08, 0.01), m)
		ear.rotation.z = sx * 0.3
		_box(head, Vector3(0.025, 0.02, 0.01), Vector3(sx * 0.035, 0.015, -0.066), eye)
	for p in [Vector3(-0.05, 0.17, -0.15), Vector3(0.05, 0.17, -0.15), Vector3(-0.05, 0.17, 0.15), Vector3(0.05, 0.17, 0.15)]:
		var pivot := Node3D.new(); pivot.position = p; add_child(pivot)
		_box(pivot, Vector3(0.04, 0.17, 0.04), Vector3(0, -0.085, 0), m)
		_legs.append(pivot)
	_tail = Node3D.new(); _tail.position = Vector3(0, 0.29, 0.2); add_child(_tail)
	var t := _box(_tail, Vector3(0.03, 0.03, 0.3), Vector3(0, 0.05, 0.14), m)
	t.rotation.x = 0.5

func _ground(p: Vector3) -> float:
	var space := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(p + Vector3.UP * 1.0, p + Vector3.DOWN * 3.0)
	var hit := space.intersect_ray(q)
	return hit.position.y if not hit.is_empty() else p.y

func _pick() -> void:
	if routes.is_empty():
		return
	# escolhe uma rota cujo início não esteja mesmo ao lado do jogador
	for tries in 6:
		_route = routes[_rng.randi_range(0, routes.size() - 1)]
		if _player == null or _player.global_position.distance_to(_route[0]) > 8.0:
			break
	_i = 1
	global_position = _route[0]
	_y = _ground(_route[0])
	global_position.y = _y
	visible = true

func _process(delta: float) -> void:
	if not visible:
		_wait -= delta
		if _wait <= 0.0:
			_pick()
		return
	if _i >= _route.size():
		visible = false
		_wait = _rng.randf_range(10.0, 30.0)
		return
	var target := _route[_i]
	var flat := Vector3(target.x - global_position.x, 0, target.z - global_position.z)
	var spd := run_speed
	if _player and _player.global_position.distance_to(global_position) < 5.0:
		spd *= 1.5
	if flat.length() < 0.15:
		_i += 1
		return
	var step := flat.normalized() * minf(spd * delta, flat.length())
	var np := global_position + step
	_y = lerpf(_y, _ground(np), clampf(delta * 12.0, 0.0, 1.0))
	np.y = _y + absf(sin(_t)) * 0.03
	global_position = np
	var yaw := atan2(-flat.x, -flat.z)
	rotation.y = lerp_angle(rotation.y, yaw, clampf(delta * 10.0, 0.0, 1.0))
	# galope: pernas da frente e de trás desfasadas, cauda a abanar
	_t += delta * spd * 3.2
	for k in 4:
		var ph := 0.0 if k < 2 else PI * 0.8
		(_legs[k] as Node3D).rotation.x = sin(_t + ph + (0.3 if k % 2 == 1 else 0.0)) * 0.8
	_tail.rotation.y = sin(_t * 0.5) * 0.3
