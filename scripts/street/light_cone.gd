@tool
class_name LightCone
extends MeshInstance3D
## Feixe de luz visível, como nos jogos da PS2: um cone aditivo barato, sem luz própria.
## A origem é a lâmpada; o cone abre para -Y.

@export var height := 4.75:
	set(v): height = v; _rebuild()
@export var top_radius := 0.16:
	set(v): top_radius = v; _rebuild()
@export var bottom_radius := 2.3:
	set(v): bottom_radius = v; _rebuild()
@export var color := Color(1, 0.72, 0.38):
	set(v): color = v; _rebuild()
@export_range(0.0, 1.0) var strength := 0.16:
	set(v): strength = v; _rebuild()

const SHADER := preload("res://shaders/light_cone.gdshader")
static var _meshes := {}

func _ready() -> void:
	_rebuild()

func _rebuild() -> void:
	if not is_node_ready():
		return
	var key := "%s|%s|%s" % [height, top_radius, bottom_radius]
	if not _meshes.has(key):
		_meshes[key] = _cone()
	mesh = _meshes[key]
	var m := ShaderMaterial.new()
	m.shader = SHADER
	m.set_shader_parameter("color", color)
	m.set_shader_parameter("strength", strength)
	material_override = m
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _cone() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seg := 20
	var slope := (bottom_radius - top_radius) / height
	for s in seg:
		var q := []
		for k in [s, s + 1]:
			var a := TAU * float(k) / seg
			var dir := Vector3(sin(a), 0, cos(a))
			var n := (dir + Vector3.UP * slope).normalized()
			q.append([dir * top_radius, n, Vector2(float(k) / seg, 0)])
			q.append([dir * bottom_radius + Vector3.DOWN * height, n, Vector2(float(k) / seg, 1)])
		for i in [0, 2, 3, 0, 3, 1]:
			st.set_normal(q[i][1])
			st.set_uv(q[i][2])
			st.add_vertex(q[i][0])
	return st.commit()
