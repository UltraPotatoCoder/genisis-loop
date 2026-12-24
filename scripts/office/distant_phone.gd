extends AudioStreamPlayer3D
## Telefone que toca ao longe, sempre às mesmas horas do dia, e que ninguém atende.

@export var first_ring := 25.0 ## segundos desde o início do dia
@export var every := 70.0
@export var rings := 3

var _manager: Node
var _last := -1

func _ready() -> void:
	finished.connect(_on_finished)

func _process(_delta: float) -> void:
	if not is_instance_valid(_manager):
		_manager = get_tree().get_first_node_in_group("loop_manager")
		if _manager == null:
			return
	var t: float = fposmod(_manager.game_seconds() - _manager.start_hour * 3600.0 - _manager.start_minute * 60.0, 86400.0) / _manager.time_scale
	var n := int(floor((t - first_ring) / every))
	if n != _last:
		_last = n
		if n >= 0 and fposmod(t - first_ring, every) < 1.0:
			_left = rings
			_on_finished()

var _left := 0

func _on_finished() -> void:
	if _left > 0:
		_left -= 1
		play()
