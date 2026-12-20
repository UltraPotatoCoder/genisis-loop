extends Node3D
## Câmara de vigilância. Em repouso aponta para +z (para a rua).
## Quando o Eli se aproxima (e está à frente dela), roda para o seguir.

@export var track_range := 14.0
@export var max_yaw_deg := 80.0
@export var turn_speed := 3.0
@export var idle_pitch_deg := 25.0 ## positivo = inclinada para baixo

@onready var pan: Node3D = $Pan
@onready var tilt: Node3D = $Pan/Tilt
@onready var led: MeshInstance3D = $Pan/Tilt/LED
var _player: Node3D
var _blink := 0.0

func _ready() -> void:
	tilt.rotation.x = deg_to_rad(idle_pitch_deg)

func _process(delta: float) -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
	var yaw := 0.0
	var pitch := deg_to_rad(idle_pitch_deg)
	var tracking := false
	if _player:
		var target := _player.global_position + Vector3(0, 1.6, 0)
		var d := to_local(target)
		if d.length() < track_range and d.z > 0.0:
			var y := atan2(d.x, d.z)
			if absf(y) < deg_to_rad(max_yaw_deg):
				tracking = true
				yaw = y
				pitch = -atan2(d.y, Vector2(d.x, d.z).length())
	var t := clampf(delta * turn_speed, 0.0, 1.0)
	pan.rotation.y = lerp_angle(pan.rotation.y, yaw, t)
	tilt.rotation.x = lerp_angle(tilt.rotation.x, pitch, t)
	_blink += delta * (6.0 if tracking else 1.2)
	led.visible = fmod(_blink, 1.0) < 0.5
