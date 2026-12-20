extends Node3D
## Bando de pássaros escuros a voar em círculos largos por cima dos prédios.
## Cada um tem a sua órbita; o centro do bando deriva devagar pela cidade.
## Batem as asas e de vez em quando planam.

@export var count := 9
@export var radius := 22.0
@export var height := 26.0
@export var speed := 7.0
@export var drift := Vector2(40.0, 55.0) ## amplitude do passeio do centro (x, z)
@export var bird_seed := 1
@export var player_path: NodePath ## o bando anda pela zona onde o jogador está

var _birds: Array = []
var _t := 0.0
var _mat: StandardMaterial3D
var _player: Node3D
var _home := Vector3.ZERO

func _ready() -> void:
	_player = get_node_or_null(player_path)
	if _player: _home = Vector3(_player.global_position.x, 0, _player.global_position.z)
	var r := RandomNumberGenerator.new(); r.seed = bird_seed
	_mat = StandardMaterial3D.new(); _mat.albedo_color = Color(0.06, 0.06, 0.07); _mat.roughness = 1.0
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_t = r.randf() * 100.0
	for i in count:
		var b := Node3D.new()
		var s := r.randf_range(1.3, 1.8)
		b.scale = Vector3.ONE * s
		var body := MeshInstance3D.new(); var bm := BoxMesh.new(); bm.size = Vector3(0.09, 0.07, 0.32); bm.material = _mat
		body.mesh = bm; b.add_child(body)
		var tail := MeshInstance3D.new(); var tm := BoxMesh.new(); tm.size = Vector3(0.12, 0.01, 0.1); tm.material = _mat
		tail.mesh = tm; tail.position = Vector3(0, 0, 0.2); b.add_child(tail)
		var wings: Array = []
		for side in [-1, 1]:
			var pivot := Node3D.new(); pivot.position = Vector3(side * 0.04, 0.02, -0.02)
			var w := MeshInstance3D.new(); var wm := BoxMesh.new(); wm.size = Vector3(0.34, 0.01, 0.13); wm.material = _mat
			w.mesh = wm; w.position = Vector3(side * 0.17, 0, 0)
			pivot.add_child(w); b.add_child(pivot); wings.append(pivot)
		add_child(b)
		_birds.append({
			"node": b, "wings": wings,
			"r": radius * r.randf_range(0.55, 1.1), "h": height + r.randf_range(-4.0, 5.0),
			"ph": r.randf() * TAU, "dir": 1.0 if r.randf() < 0.85 else -1.0,
			"off": Vector3(r.randf_range(-4, 4), 0, r.randf_range(-4, 4)),
			"flap": r.randf_range(9.0, 13.0), "seed": r.randf() * 50.0,
		})

func _process(delta: float) -> void:
	_t += delta
	if _player:
		var pp := Vector3(_player.global_position.x, 0, _player.global_position.z)
		_home = _home.lerp(pp, clampf(delta * 0.05, 0.0, 1.0)) # segue o jogador muito devagar
	var center := _home + Vector3(sin(_t * 0.011) * drift.x, 0, sin(_t * 0.007 + 1.3) * drift.y) * 0.5
	for d in _birds:
		var w: float = speed / d.r * d.dir
		var a: float = d.ph + _t * w
		var pos: Vector3 = center + d.off + Vector3(cos(a) * d.r, d.h + sin(_t * 0.4 + d.seed) * 1.5, sin(a) * d.r)
		var b: Node3D = d.node
		var prev := b.position
		b.position = pos
		var vel := pos - prev
		if vel.length() > 0.0001:
			b.look_at(pos + vel, Vector3.UP)
			b.rotate_object_local(Vector3.FORWARD, -0.35 * d.dir) # inclina na curva
		# bate as asas, mas às vezes plana
		var glide: float = clampf(sin(_t * 0.3 + d.seed) * 2.0, 0.0, 1.0)
		var flap: float = sin(_t * d.flap + d.seed) * 0.75 * (1.0 - glide) + 0.08
		(d.wings[0] as Node3D).rotation.z = -flap
		(d.wings[1] as Node3D).rotation.z = flap
