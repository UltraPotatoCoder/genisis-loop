@tool
class_name Billboard
extends Node3D
## Painel publicitário grande (frente +Z) com pernas e três candeeiros que o iluminam de baixo.
## Origem no meio da base das pernas.

@export var ad: Texture2D:
	set(v): ad = v; _queue()
@export var size := Vector2(7.0, 3.5):
	set(v): size = v; _queue()
@export var leg_height := 1.4:
	set(v): leg_height = v; _queue()
@export var lit := true:
	set(v): lit = v; _queue()
@export var light_color := Color(1.0, 0.88, 0.65)
@export var flicker := false ## um dos candeeiros falha de vez em quando

var _pending := false
var _bad_light: SpotLight3D
var _bad_lamp: StandardMaterial3D
var _t := 0.0

func _ready() -> void:
	_build()

func _queue() -> void:
	if not is_node_ready() or _pending:
		return
	_pending = true
	_build.call_deferred()

static var _metal: StandardMaterial3D
static func metal() -> StandardMaterial3D:
	if _metal == null:
		_metal = StandardMaterial3D.new(); _metal.albedo_color = Color(0.2, 0.21, 0.22); _metal.metallic = 0.5; _metal.roughness = 0.6
	return _metal

func _add(n: Node) -> void:
	n.set_meta("_bb", true)
	add_child(n, false, Node.INTERNAL_MODE_FRONT)

func _build() -> void:
	_pending = false
	for c in get_children(true):
		if c.has_meta("_bb"):
			c.free()
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var w := size.x; var h := size.y; var y0 := leg_height
	var box := func(sz: Vector3, p: Vector3) -> void:
		var bm := BoxMesh.new(); bm.size = sz
		st.append_from(bm, 0, Transform3D(Basis(), p))
	# pernas e travessas
	for x in [-w * 0.33, w * 0.33]:
		box.call(Vector3(0.22, y0 + h * 0.5, 0.22), Vector3(x, (y0 + h * 0.5) / 2.0, -0.25))
	box.call(Vector3(w + 0.3, 0.12, 0.12), Vector3(0, y0 - 0.05, -0.2))
	# moldura e caixa de trás
	box.call(Vector3(w + 0.3, h + 0.3, 0.2), Vector3(0, y0 + h / 2.0, -0.1))
	# passadiço de manutenção
	box.call(Vector3(w + 0.2, 0.05, 0.7), Vector3(0, y0 - 0.12, 0.35))
	for i in 9:
		box.call(Vector3(0.03, 0.9, 0.03), Vector3(-w / 2.0 + i * w / 8.0, y0 + 0.33, 0.68))
	box.call(Vector3(w + 0.2, 0.04, 0.04), Vector3(0, y0 + 0.78, 0.68))
	# braços dos candeeiros
	var lamps := [-w * 0.33, 0.0, w * 0.33]
	for x in lamps:
		box.call(Vector3(0.06, 0.06, 1.2), Vector3(x, y0 + 0.9, 0.6))
	st.set_material(metal())
	var mi := MeshInstance3D.new(); mi.mesh = st.commit(); _add(mi)
	# o anúncio
	var panel := MeshInstance3D.new()
	var q := QuadMesh.new(); q.size = size
	var pm := StandardMaterial3D.new()
	pm.albedo_texture = ad; pm.roughness = 0.7
	pm.emission_enabled = true; pm.emission_texture = ad; pm.emission_energy_multiplier = 0.25 if lit else 0.0
	q.material = pm
	panel.mesh = q; panel.position = Vector3(0, y0 + h / 2.0, 0.005)
	_add(panel)
	# cabeças dos candeeiros e luzes
	var hm := StandardMaterial3D.new(); hm.albedo_color = light_color; hm.emission_enabled = true
	hm.emission = light_color; hm.emission_energy_multiplier = 3.0 if lit else 0.0
	var i := 0
	for x in lamps:
		var head := MeshInstance3D.new()
		var hb := BoxMesh.new(); hb.size = Vector3(0.35, 0.1, 0.2)
		var my := hm if not (flicker and i == 0) else hm.duplicate()
		hb.material = my; head.mesh = hb
		head.position = Vector3(x, y0 + 0.95, 1.2); head.rotation.x = 0.5
		_add(head)
		if lit and i != 1: # duas luzes chegam; a do meio é só a cabeça acesa
			var sl := SpotLight3D.new()
			sl.light_color = light_color; sl.light_energy = 4.0; sl.spot_range = h + 2.5
			sl.spot_angle = 48.0; sl.spot_attenuation = 0.6
			sl.position = Vector3(x, y0 + 0.9, 1.25)
			sl.rotation.x = deg_to_rad(68.0) # aponta para cima e para trás, para o painel
			_add(sl)
			if flicker and i == 0:
				_bad_light = sl; _bad_lamp = my
		i += 1

func _process(delta: float) -> void:
	if _bad_light == null or Engine.is_editor_hint():
		return
	_t += delta
	var on := fmod(_t, 9.0) > 0.6 or sin(_t * 47.0) > 0.3
	_bad_light.visible = on
	_bad_lamp.emission_energy_multiplier = 3.0 if on else 0.2
