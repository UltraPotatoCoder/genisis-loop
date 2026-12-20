@tool
class_name BusStop
extends StaticBody3D
## Paragem de autocarro: telhado, vidro atrás, banco, painel publicitário retroiluminado
## na ponta e poste com a placa da linha. Frente (+Z) virada para a estrada; comprimento em X.

@export var ad: Texture2D:
	set(v): ad = v; _queue()
@export var ad_back: Texture2D:
	set(v): ad_back = v; _queue()
@export var line_text := "38":
	set(v): line_text = v; _queue()
@export var stop_name := "AVENIDA":
	set(v): stop_name = v; _queue()

var _pending := false

func _ready() -> void:
	_build()

func _queue() -> void:
	if not is_node_ready() or _pending:
		return
	_pending = true
	_build.call_deferred()

func _add(n: Node) -> void:
	n.set_meta("_bs", true)
	add_child(n, false, Node.INTERNAL_MODE_FRONT)

func _shape(sz: Vector3, p: Vector3) -> void:
	var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = sz
	cs.shape = bs; cs.position = p; _add(cs)

func _build() -> void:
	_pending = false
	for c in get_children(true):
		if c.has_meta("_bs"):
			c.free()
	var L := 3.6; var D := 1.4; var H := 2.45
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var box := func(sz: Vector3, p: Vector3) -> void:
		var bm := BoxMesh.new(); bm.size = sz
		st.append_from(bm, 0, Transform3D(Basis(), p))
	for x in [-L / 2.0, L / 2.0]:
		box.call(Vector3(0.08, H, 0.08), Vector3(x, H / 2.0, -D / 2.0 + 0.05))
		box.call(Vector3(0.06, 0.06, D), Vector3(x, H - 0.03, 0))
	box.call(Vector3(L + 0.1, 0.06, 0.08), Vector3(0, H - 0.03, -D / 2.0 + 0.05))
	box.call(Vector3(L + 0.1, 0.05, 0.08), Vector3(0, 0.25, -D / 2.0 + 0.05))
	# banco
	box.call(Vector3(L * 0.6, 0.05, 0.38), Vector3(-0.3, 0.46, -D / 2.0 + 0.3))
	for x in [-1.2, 0.6]:
		box.call(Vector3(0.05, 0.44, 0.3), Vector3(x, 0.22, -D / 2.0 + 0.3))
	# poste da placa
	box.call(Vector3(0.07, 3.0, 0.07), Vector3(L / 2.0 + 0.5, 1.5, D / 2.0 - 0.1))
	st.set_material(Billboard.metal())
	var mi := MeshInstance3D.new(); mi.mesh = st.commit(); _add(mi)
	# telhado e vidros
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.7, 0.8, 0.85, 0.25); glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.05; glass.metallic_specular = 1.0; glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	for g in [[Vector3(L + 0.3, 0.05, D + 0.3), Vector3(0, H + 0.02, 0.05)], [Vector3(L * 0.66, H - 0.4, 0.02), Vector3(-L * 0.17, 0.25 + (H - 0.4) / 2.0, -D / 2.0 + 0.05)]]:
		var gm := MeshInstance3D.new(); var b := BoxMesh.new(); b.size = g[0]; b.material = glass
		gm.mesh = b; gm.position = g[1]; gm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _add(gm)
	# painel publicitário de ponta (luz por trás), entre o banco e a ponta direita
	var pw := L * 0.3
	for side in [1, -1]:
		var t := ad if side == 1 else (ad_back if ad_back else ad)
		var p := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(pw, 1.9)
		var m := StandardMaterial3D.new(); m.albedo_texture = t; m.emission_enabled = true; m.emission_texture = t
		m.emission_energy_multiplier = 1.1; m.roughness = 0.15
		q.material = m; p.mesh = q
		p.position = Vector3(L / 2.0 - pw / 2.0 - 0.05, 0.3 + 0.95, -D / 2.0 + 0.05 + side * 0.065)
		if side == -1: p.rotation.y = PI
		_add(p)
	var frame := MeshInstance3D.new(); var fb := BoxMesh.new(); fb.size = Vector3(pw + 0.08, 2.0, 0.12); fb.material = Billboard.metal()
	frame.mesh = fb; frame.position = Vector3(L / 2.0 - pw / 2.0 - 0.05, 1.25, -D / 2.0 + 0.05); _add(frame)
	# placa da linha
	var sign := MeshInstance3D.new(); var sb := BoxMesh.new(); sb.size = Vector3(0.6, 0.5, 0.04)
	var sm := StandardMaterial3D.new(); sm.albedo_color = Color(0.95, 0.75, 0.1); sm.emission_enabled = true; sm.emission = Color(0.95, 0.75, 0.1); sm.emission_energy_multiplier = 0.3
	sb.material = sm; sign.mesh = sb; sign.position = Vector3(L / 2.0 + 0.5, 2.7, D / 2.0 - 0.1); _add(sign)
	for side in [1, -1]:
		var lb := Label3D.new(); lb.text = "BUS\n%s" % line_text; lb.font_size = 64; lb.pixel_size = 0.004
		lb.modulate = Color(0.08, 0.08, 0.1); lb.outline_size = 0
		lb.position = Vector3(L / 2.0 + 0.5, 2.7, D / 2.0 - 0.1 + side * 0.025)
		if side == -1: lb.rotation.y = PI
		_add(lb)
	var nm := Label3D.new(); nm.text = stop_name; nm.font_size = 40; nm.pixel_size = 0.003
	nm.modulate = Color(0.9, 0.9, 0.9); nm.position = Vector3(-L * 0.17, H - 0.18, -D / 2.0 + 0.08); _add(nm)
	var l := OmniLight3D.new(); l.light_color = Color(0.85, 0.92, 1.0); l.light_energy = 0.6; l.omni_range = 4.0
	l.position = Vector3(0, H - 0.2, 0); _add(l)
	_shape(Vector3(L * 0.66, H - 0.4, 0.1), Vector3(-L * 0.17, 0.25 + (H - 0.4) / 2.0, -D / 2.0 + 0.05))
	_shape(Vector3(pw + 0.08, 2.0, 0.12), Vector3(L / 2.0 - pw / 2.0 - 0.05, 1.25, -D / 2.0 + 0.05))
	_shape(Vector3(L * 0.6, 0.5, 0.4), Vector3(-0.3, 0.25, -D / 2.0 + 0.3))
	_shape(Vector3(0.1, 3.0, 0.1), Vector3(L / 2.0 + 0.5, 1.5, D / 2.0 - 0.1))
	for x in [-L / 2.0, L / 2.0]:
		_shape(Vector3(0.1, H, 0.1), Vector3(x, H / 2.0, -D / 2.0 + 0.05))
