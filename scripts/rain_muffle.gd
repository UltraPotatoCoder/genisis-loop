extends AudioStreamPlayer
## Abafa o som da chuva quando o jogador está dentro de uma divisão.
## Cria em runtime um bus "Rain" com filtro passa-baixo.

@export var player_path: NodePath
@export var door_path: NodePath ## opcional: com a porta fechada abafa ainda mais
@export var room_area := AABB(Vector3(-13.1, -1, 1.9), Vector3(6.0, 5, 7.2))
## Outros interiores onde a chuva também fica abafada (ex.: escritório da Meridian).
@export var extra_areas: Array[AABB] = [AABB(Vector3(7.0, -1, 3.0), Vector3(16.0, 13, 17.0))]
@export var outside_db := -25.0
@export var inside_db := -36.0
@export var inside_closed_db := -43.0
@export var outside_cutoff := 20000.0
@export var inside_cutoff := 600.0
@export var fade_speed := 4.0

var _bus := -1
var _filter: AudioEffectLowPassFilter
var _player: Node3D
var _door: Node
var _first := true

func _ready() -> void:
	_player = get_node_or_null(player_path)
	_door = get_node_or_null(door_path)
	_bus = AudioServer.get_bus_index("Rain")
	if _bus == -1:
		_bus = AudioServer.bus_count
		AudioServer.add_bus(_bus)
		AudioServer.set_bus_name(_bus, "Rain")
		AudioServer.set_bus_send(_bus, "Master")
		_filter = AudioEffectLowPassFilter.new()
		_filter.cutoff_hz = outside_cutoff
		AudioServer.add_bus_effect(_bus, _filter)
	else:
		_filter = AudioServer.get_bus_effect(_bus, 0)
	bus = "Rain"
	volume_db = outside_db

func _process(delta: float) -> void:
	if _player == null:
		return
	var pos := _player.global_position
	var inside := room_area.has_point(pos)
	var inside_other := false
	for a in extra_areas:
		if a.has_point(pos):
			inside_other = true
	var target_db := outside_db
	var target_cut := outside_cutoff
	if inside_other and not inside:
		target_db = inside_db
		target_cut = inside_cutoff
	elif inside:
		var closed: bool = _door != null and not _door.get("is_open")
		target_db = inside_closed_db if closed else inside_db
		target_cut = inside_cutoff
	var t := clampf(delta * fade_speed, 0.0, 1.0)
	if _first: # no arranque já começa com o volume certo
		_first = false
		t = 1.0
	volume_db = lerpf(volume_db, target_db, t)
	_filter.cutoff_hz = exp(lerpf(log(_filter.cutoff_hz), log(target_cut), t))
