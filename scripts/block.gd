@tool
class_name Block
extends StaticBody3D
## Bloco sólido reutilizável (prédios, estradas, passeios, muros).
## Muda o tamanho e o material no Inspector: a malha e a colisão atualizam sozinhas.

@export var size := Vector3(4, 4, 4):
	set(v):
		size = v
		_rebuild()
@export var material: Material:
	set(v):
		material = v
		_rebuild()
## Se ativo, o bloco assenta no chão: a origem fica na base em vez do centro.
@export var origin_at_base := true:
	set(v):
		origin_at_base = v
		_rebuild()

var _mesh: MeshInstance3D
var _shape: CollisionShape3D

func _ready() -> void:
	_rebuild()

func _rebuild() -> void:
	if not is_inside_tree():
		return
	if _mesh == null:
		_mesh = MeshInstance3D.new()
		_mesh.name = "_Mesh"
		add_child(_mesh, false, Node.INTERNAL_MODE_FRONT)
		_shape = CollisionShape3D.new()
		_shape.name = "_Shape"
		add_child(_shape, false, Node.INTERNAL_MODE_FRONT)
	var bm := BoxMesh.new()
	bm.size = size
	bm.material = material
	_mesh.mesh = bm
	var bs := BoxShape3D.new()
	bs.size = size
	_shape.shape = bs
	var y := size.y / 2.0 if origin_at_base else 0.0
	_mesh.position = Vector3(0, y, 0)
	_shape.position = Vector3(0, y, 0)
