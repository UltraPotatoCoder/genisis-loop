extends AudioStreamPlayer
## Vento ambiente em loop. O volume flutua devagar entre min_volume e max_volume
## (lineares, 0.05 = 5 %) com ruído suave e rajadas ocasionais.
## Dentro de edifícios (tecto por cima e paredes à volta) fica em silêncio.

@export var player_path: NodePath
@export_range(0.0, 1.0) var min_volume := 0.05
@export_range(0.0, 1.0) var max_volume := 0.30
@export var drift_speed := 0.045 ## ciclos por segundo do ruído principal
@export var fade_speed := 1.5
@export var check_interval := 0.25

var _player: Node3D
var _noise := FastNoiseLite.new()
var _gust := FastNoiseLite.new()
var _t := 0.0
var _outside := 1.0 ## 1 = rua, 0 = interior
var _outside_target := 1.0
var _check := 0.0

func _ready() -> void:
	_player = get_node_or_null(player_path)
	_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_noise.seed = randi()
	_noise.frequency = drift_speed
	_gust.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	_gust.seed = randi()
	_gust.frequency = drift_speed * 3.0
	var wav := stream as AudioStreamWAV
	if wav and wav.loop_mode == AudioStreamWAV.LOOP_DISABLED:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = int(wav.get_length() * wav.mix_rate)
	finished.connect(play) # rede de segurança caso o loop falhe
	_t = randf() * 100.0
	volume_db = linear_to_db(min_volume)
	play()

## Valor entre 0 e 1 que muda devagar, com picos suaves de rajada.
func level() -> float:
	var base := _noise.get_noise_1d(_t) * 0.5 + 0.5 # 0..1
	var gust := maxf(_gust.get_noise_1d(_t + 37.0), 0.0) # só a parte positiva
	return clampf(smoothstep(0.15, 0.85, base) * 0.8 + gust * 0.45, 0.0, 1.0)

func _process(delta: float) -> void:
	_t += delta
	_check -= delta
	if _check <= 0.0:
		_check = check_interval
		_outside_target = 0.0 if is_indoors() else 1.0
	_outside = move_toward(_outside, _outside_target, delta * fade_speed)
	var vol := lerpf(min_volume, max_volume, level()) * smoothstep(0.0, 1.0, _outside)
	volume_db = linear_to_db(maxf(vol, 0.0001))

## Interior = há um tecto até 6 m por cima e paredes em pelo menos 3 das 4 direcções.
func is_indoors() -> bool:
	if _player == null or not _player.is_inside_tree():
		return false
	var space := _player.get_world_3d().direct_space_state
	var head := _player.global_position + Vector3.UP * 1.5
	var ex: Array[RID] = []
	if _player is CollisionObject3D:
		ex.append((_player as CollisionObject3D).get_rid())
	if not _hit(space, head, head + Vector3.UP * 6.0, ex):
		return false
	var walls := 0
	for d in [Vector3.FORWARD, Vector3.BACK, Vector3.LEFT, Vector3.RIGHT]:
		if _hit(space, head, head + d * 14.0, ex):
			walls += 1
	return walls >= 3

func _hit(space: PhysicsDirectSpaceState3D, a: Vector3, b: Vector3, ex: Array[RID]) -> bool:
	var q := PhysicsRayQueryParameters3D.create(a, b)
	q.exclude = ex
	return not space.intersect_ray(q).is_empty()
