extends GPUParticles3D
## Chuva que acompanha o jogador. O ciclo repete-se a cada 38 segundos.

@export var target_path: NodePath
var _target: Node3D

func _ready() -> void:
	_target = get_node_or_null(target_path)

func _process(_delta: float) -> void:
	if _target:
		global_position = Vector3(_target.global_position.x, 9.0, _target.global_position.z)
