extends Node3D
## Interior de uma loja ou de outro edifício: móveis, luzes e pessoas só existem com o jogador por perto.
## Se tiver um som "Bell", toca quando o jogador entra.

@export var view_distance := 30.0
## Caixa do interior no espaço deste nó, para saber quando o jogador entra.
@export var room := AABB(Vector3(-4, 0, -4), Vector3(8, 3.5, 8))

var _player: Node3D
var _check := 0.0
var _inside := false

func _process(delta: float) -> void:
	_check -= delta
	if _check > 0.0:
		return
	_check = 0.2
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
		if _player == null:
			return
	var p := to_local(_player.global_position)
	var closest := p.clamp(room.position, room.end)
	var near := p.distance_to(closest) < view_distance
	if near != visible:
		visible = near
		for c in get_children():
			c.process_mode = Node.PROCESS_MODE_INHERIT if near else Node.PROCESS_MODE_DISABLED
	var inside := room.has_point(p)
	if inside and not _inside:
		var bell := get_node_or_null("Bell") as AudioStreamPlayer3D
		if bell:
			bell.play()
	_inside = inside
