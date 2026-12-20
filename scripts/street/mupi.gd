@tool
class_name Mupi
extends StaticBody3D
## Mupi: painel de publicidade de pé com luz por trás (retroiluminado), duas faces.
## Origem no chão, faces viradas para +Z e -Z.

@export var ad_front: Texture2D:
	set(v): ad_front = v; _queue()
@export var ad_back: Texture2D:
	set(v): ad_back = v; _queue()
@export var glow := 1.1:
	set(v): glow = v; _queue()
@export var with_light := true

var _pending := false

func _ready() -> void:
	_build()

func _queue() -> void:
	if not is_node_ready() or _pending:
		return
	_pending = true
	_build.call_deferred()

func _add(n: Node) -> void:
	n.set_meta("_mp", true)
	add_child(n, false, Node.INTERNAL_MODE_FRONT)

func _panel_mat(t: Texture2D) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = t; m.roughness = 0.15; m.metallic_specular = 0.8
	m.emission_enabled = true; m.emission_texture = t; m.emission_energy_multiplier = glow
	return m

func _build() -> void:
	_pending = false
	for c in get_children(true):
		if c.has_meta("_mp"):
			c.free()
	var W := 1.3; var H := 2.0; var D := 0.24; var y0 := 0.35
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for sz in [[Vector3(W + 0.12, 0.08, D), Vector3(0, y0 - 0.04, 0)], [Vector3(W + 0.12, 0.08, D), Vector3(0, y0 + H + 0.04, 0)],
			[Vector3(0.06, H, D), Vector3(-W / 2.0 - 0.03, y0 + H / 2.0, 0)], [Vector3(0.06, H, D), Vector3(W / 2.0 + 0.03, y0 + H / 2.0, 0)],
			[Vector3(0.1, y0, 0.1), Vector3(-W * 0.3, y0 / 2.0, 0)], [Vector3(0.1, y0, 0.1), Vector3(W * 0.3, y0 / 2.0, 0)],
			[Vector3(W + 0.3, 0.05, D + 0.1), Vector3(0, 0.025, 0)]]:
		var bm := BoxMesh.new(); bm.size = sz[0]
		st.append_from(bm, 0, Transform3D(Basis(), sz[1]))
	st.set_material(Billboard.metal())
	var mi := MeshInstance3D.new(); mi.mesh = st.commit(); _add(mi)
	for side in [1, -1]:
		var t := ad_front if side == 1 else (ad_back if ad_back else ad_front)
		var p := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(W, H)
		q.material = _panel_mat(t); p.mesh = q
		p.position = Vector3(0, y0 + H / 2.0, side * (D / 2.0 - 0.01))
		if side == -1: p.rotation.y = PI
		p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_add(p)
	if with_light:
		var l := OmniLight3D.new(); l.light_color = Color(0.85, 0.92, 1.0); l.light_energy = 0.5; l.omni_range = 3.0
		l.position = Vector3(0, y0 + H * 0.5, 0); l.shadow_enabled = false
		_add(l)
	var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = Vector3(W + 0.15, y0 + H + 0.1, D)
	cs.shape = bs; cs.position = Vector3(0, (y0 + H + 0.1) / 2.0, 0); _add(cs)
