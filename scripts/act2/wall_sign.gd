@tool
class_name WallSign
extends MeshInstance3D
## Letreiro ou cartaz de parede tirado de um atlas. Escolhe a célula no Inspector (frente +Z, origem no centro).

@export var atlas: Texture2D = preload("res://textures/act2/signs_atlas.png"):
	set(v): atlas = v; _rebuild()
@export var columns := 4:
	set(v): columns = v; _rebuild()
@export var rows := 8:
	set(v): rows = v; _rebuild()
@export var cell := 0:
	set(v): cell = v; _rebuild()
@export var size := Vector2(1.2, 0.6):
	set(v): size = v; _rebuild()
@export var depth := 0.04:
	set(v): depth = v; _rebuild()
## Brilho próprio: 0 = pintado, 1 ou mais = caixa de luz.
@export var light := 0.0:
	set(v): light = v; _rebuild()

static var _materials := {}

func _ready() -> void:
	_rebuild()

func _material() -> StandardMaterial3D:
	var key := "%s|%s" % [atlas.resource_path if atlas else "", light]
	if not _materials.has(key):
		var m := StandardMaterial3D.new()
		m.albedo_texture = atlas
		m.roughness = 0.8
		if light > 0.0:
			m.emission_enabled = true
			m.emission_texture = atlas
			m.emission_energy_multiplier = light
		_materials[key] = m
	return _materials[key]

func _rebuild() -> void:
	if not is_node_ready():
		return
	var uv := Vector2(1.0 / columns, 1.0 / rows)
	var a := Vector2(cell % columns, cell / columns) * uv + uv * 0.01
	var b := a + uv * 0.98
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var h := Vector3(size.x / 2, size.y / 2, depth)
	var edge := a + uv * 0.02
	for f in [[Vector3(0, 0, h.z), Vector3(h.x, 0, 0), Vector3(0, h.y, 0), a, b], [Vector3(0, h.y, h.z / 2), Vector3(h.x, 0, 0), Vector3(0, 0, -h.z / 2), edge, edge],
			[Vector3(0, -h.y, h.z / 2), Vector3(h.x, 0, 0), Vector3(0, 0, h.z / 2), edge, edge], [Vector3(h.x, 0, h.z / 2), Vector3(0, 0, -h.z / 2), Vector3(0, h.y, 0), edge, edge],
			[Vector3(-h.x, 0, h.z / 2), Vector3(0, 0, h.z / 2), Vector3(0, h.y, 0), edge, edge]]:
		var p := [f[0] - f[1] - f[2], f[0] + f[1] - f[2], f[0] + f[1] + f[2], f[0] - f[1] + f[2]]
		var t := [Vector2(f[3].x, f[4].y), f[4], Vector2(f[4].x, f[3].y), f[3]]
		for k in [0, 2, 1, 0, 3, 2]:
			st.set_normal((f[1] as Vector3).cross(f[2]).normalized())
			st.set_uv(t[k])
			st.add_vertex(p[k])
	mesh = st.commit()
	material_override = _material()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
