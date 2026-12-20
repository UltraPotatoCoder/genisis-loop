@tool
class_name StreetTree
extends StaticBody3D
## Árvore de rua em estilo PS2: tronco, ramos e copa de quadrados cruzados com folhas,
## numa caldeira com grelha metálica. A forma muda com a semente.

@export var tree_seed := 1:
	set(v): tree_seed = v; _queue()
@export var height := 5.5:
	set(v): height = v; _queue()
@export var leaf_tint := Color(0.75, 0.85, 0.65):
	set(v): leaf_tint = v; _queue()

var _pending := false
static var _bark: StandardMaterial3D
static var _grate: StandardMaterial3D

func _ready() -> void:
	_build()

func _queue() -> void:
	if not is_node_ready() or _pending:
		return
	_pending = true
	_build.call_deferred()

func _add(n: Node) -> void:
	n.set_meta("_tr", true)
	add_child(n, false, Node.INTERNAL_MODE_FRONT)

func _build() -> void:
	_pending = false
	for c in get_children(true):
		if c.has_meta("_tr"):
			c.free()
	var r := RandomNumberGenerator.new(); r.seed = tree_seed
	if _bark == null:
		_bark = StandardMaterial3D.new(); _bark.albedo_color = Color(0.22, 0.17, 0.13); _bark.roughness = 1.0
		_bark.albedo_texture = load("res://textures/wood_dark.png"); _bark.uv1_scale = Vector3(1, 3, 1)
		_grate = StandardMaterial3D.new(); _grate.albedo_color = Color(0.12, 0.12, 0.13); _grate.metallic = 0.6; _grate.roughness = 0.5
	var wood := SurfaceTool.new(); wood.begin(Mesh.PRIMITIVE_TRIANGLES)
	var trunk_h := height * 0.55
	var cm := CylinderMesh.new(); cm.top_radius = 0.09; cm.bottom_radius = 0.15; cm.height = trunk_h; cm.radial_segments = 7; cm.rings = 2
	wood.append_from(cm, 0, Transform3D(Basis(Vector3.FORWARD, r.randf_range(-0.04, 0.04)), Vector3(0, trunk_h / 2.0, 0)))
	var tips: Array[Vector3] = [Vector3(0, height * 0.82, 0)]
	for i in 4:
		var a := i * TAU / 4.0 + r.randf_range(-0.5, 0.5)
		var base := Vector3(0, trunk_h * r.randf_range(0.75, 1.0), 0)
		var tip := base + Vector3(cos(a) * r.randf_range(0.8, 1.3), r.randf_range(0.9, 1.6), sin(a) * r.randf_range(0.8, 1.3))
		var d := tip - base
		var bm := CylinderMesh.new(); bm.top_radius = 0.03; bm.bottom_radius = 0.06; bm.height = d.length(); bm.radial_segments = 5; bm.rings = 1
		var y := d.normalized(); var x := y.cross(Vector3.FORWARD).normalized(); var z := x.cross(y)
		wood.append_from(bm, 0, Transform3D(Basis(x, y, z), base + d / 2.0))
		tips.append(tip)
	wood.set_material(_bark)
	var wm := MeshInstance3D.new(); wm.mesh = wood.commit(); _add(wm)
	# copa: tufos de quadrados cruzados
	var lm := StandardMaterial3D.new()
	lm.albedo_texture = load("res://textures/office/plant_leaves.png")
	lm.albedo_color = leaf_tint
	lm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; lm.alpha_scissor_threshold = 0.5
	lm.cull_mode = BaseMaterial3D.CULL_DISABLED; lm.roughness = 0.9
	var leaves := SurfaceTool.new(); leaves.begin(Mesh.PRIMITIVE_TRIANGLES)
	for tip in tips:
		for k in 2:
			var c: Vector3 = tip + Vector3(r.randf_range(-0.4, 0.4), r.randf_range(-0.2, 0.4), r.randf_range(-0.4, 0.4))
			var s := r.randf_range(1.3, 1.9)
			for a in 3:
				var q := QuadMesh.new(); q.size = Vector2(s, s * 0.85)
				var b := Basis(Vector3.UP, a * PI / 3.0 + r.randf()) * Basis(Vector3.RIGHT, r.randf_range(-0.3, 0.3))
				leaves.append_from(q, 0, Transform3D(b, c))
			var top := QuadMesh.new(); top.size = Vector2(s, s); top.orientation = PlaneMesh.FACE_Y
			leaves.append_from(top, 0, Transform3D(Basis(Vector3.UP, r.randf() * TAU), c + Vector3(0, 0.1, 0)))
	leaves.set_material(lm)
	var lmi := MeshInstance3D.new(); lmi.mesh = leaves.commit(); _add(lmi)
	# caldeira com grelha
	var g := SurfaceTool.new(); g.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 7:
		var bm := BoxMesh.new(); bm.size = Vector3(1.2, 0.02, 0.05)
		g.append_from(bm, 0, Transform3D(Basis(), Vector3(0, 0.01, -0.54 + i * 0.18)))
	for sx in [-1, 1]:
		var bm := BoxMesh.new(); bm.size = Vector3(0.05, 0.025, 1.2)
		g.append_from(bm, 0, Transform3D(Basis(), Vector3(sx * 0.58, 0.012, 0)))
	g.set_material(_grate)
	var gmi := MeshInstance3D.new(); gmi.mesh = g.commit(); _add(gmi)
	var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = Vector3(0.32, trunk_h, 0.32)
	cs.shape = bs; cs.position = Vector3(0, trunk_h / 2.0, 0); _add(cs)
