extends SceneTree
## Base dos construtores de adereços (shop_props.gd, act2_props.gd): materiais, malhas por peças e cenas.
## Cada adereço é uma só malha com uma superfície por material. A frente fica virada para +Z e a base em y = 0.
const OFFICE_MAT := "res://materials/office/"
var MAT := ""
var MOD := ""
var SC := ""
var M := {}
var parts := {} # nome do material -> SurfaceTool

func setup(folder: String) -> void:
	MAT = "res://materials/%s/" % folder
	MOD = "res://models/%s/" % folder
	SC = "res://scenes/props/%s/" % folder
	for d in [MAT, MOD, SC]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(d))

func office(names: Array) -> void:
	for n in names:
		M[n] = load(OFFICE_MAT + n + ".tres")

func mat(name: String, make: Callable) -> void:
	var m := StandardMaterial3D.new()
	make.call(m)
	ResourceSaver.save(m, MAT + name + ".tres")
	M[name] = load(MAT + name + ".tres")

func plain(name: String, color: Color, rough := 0.6, metal := 0.0) -> void:
	mat(name, func(m): m.albedo_color = color; m.roughness = rough; m.metallic = metal)

func tiled(name: String, tex: Texture2D, meters: float, rough := 0.8, color := Color.WHITE) -> void:
	mat(name, func(m): m.albedo_texture = tex; m.albedo_color = color; m.roughness = rough; m.uv1_triplanar = true; m.uv1_world_triplanar = false; m.uv1_scale = Vector3.ONE / meters)

func glow(name: String, color: Color, energy: float) -> void:
	mat(name, func(m): m.albedo_color = color; m.emission_enabled = true; m.emission = color; m.emission_energy_multiplier = energy)

func begin() -> void:
	parts = {}

func _st(m: String) -> SurfaceTool:
	assert(M.has(m), "material em falta: " + m)
	if not parts.has(m):
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		parts[m] = st
	return parts[m]

func _primitive(m: String, mesh: PrimitiveMesh, t: Transform3D, uv_from := Vector2.ZERO, uv_size := Vector2.ONE) -> void:
	var st := _st(m)
	var a := mesh.get_mesh_arrays()
	var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var n: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	var u: PackedVector2Array = a[Mesh.ARRAY_TEX_UV]
	for i: int in a[Mesh.ARRAY_INDEX]:
		st.set_normal((t.basis * n[i]).normalized())
		st.set_uv(uv_from + u[i] * uv_size)
		st.add_vertex(t * v[i])

func box(m: String, size: Vector3, pos: Vector3, b := Basis()) -> void:
	var bm := BoxMesh.new()
	bm.size = size
	_primitive(m, bm, Transform3D(b, pos))

func cyl(m: String, r_top: float, r_bot: float, h: float, pos: Vector3, seg := 10, b := Basis()) -> void:
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	cm.radial_segments = seg
	cm.rings = 0
	_primitive(m, cm, Transform3D(b, pos))

func sphere(m: String, r: float, pos: Vector3, scl := Vector3.ONE, seg := 10) -> void:
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2
	sm.radial_segments = seg
	sm.rings = seg / 2
	_primitive(m, sm, Transform3D(Basis.from_scale(scl), pos))

func torus(m: String, inner: float, outer: float, pos: Vector3, b := Basis(), seg := 20) -> void:
	var tm := TorusMesh.new()
	tm.inner_radius = inner
	tm.outer_radius = outer
	tm.rings = seg
	tm.ring_segments = 6
	_primitive(m, tm, Transform3D(b, pos))

## Quadrado com a textura: centro o, meios-vetores u (direita) e v (cima); a frente é u × v.
func quad(m: String, o: Vector3, u: Vector3, v: Vector3, uv0 := Vector2.ZERO, uv1 := Vector2.ONE) -> void:
	var st := _st(m)
	var p := [o - u - v, o + u - v, o + u + v, o - u + v]
	var t := [Vector2(uv0.x, uv1.y), uv1, Vector2(uv1.x, uv0.y), uv0]
	var n := u.cross(v).normalized()
	for k in [0, 2, 1, 0, 3, 2]:
		st.set_normal(n)
		st.set_uv(t[k])
		st.add_vertex(p[k])

## Caixa com a célula (c, r) de um atlas de cols × rows em todas as faces.
func cell_box(m: String, size: Vector3, pos: Vector3, c: int, r: int, b := Basis(), cols := 8, rows := 8) -> void:
	var h := size * 0.5
	var s := Vector2(1.0 / cols, 1.0 / rows)
	var a := Vector2(c, r) * s + s * 0.02
	var z := Vector2(c + 1, r + 1) * s - s * 0.02
	for f in [[Vector3.BACK, Vector3.RIGHT, Vector3.UP], [Vector3.FORWARD, Vector3.LEFT, Vector3.UP], [Vector3.RIGHT, Vector3.FORWARD, Vector3.UP],
			[Vector3.LEFT, Vector3.BACK, Vector3.UP], [Vector3.UP, Vector3.RIGHT, Vector3.FORWARD], [Vector3.DOWN, Vector3.RIGHT, Vector3.BACK]]:
		quad(m, pos + b * (f[0] * h), b * (f[1] * h), b * (f[2] * h), a, z)

func cell_cyl(m: String, r_top: float, r_bot: float, h: float, pos: Vector3, c: int, r: int, seg := 8, cols := 8, rows := 8) -> void:
	var cm := CylinderMesh.new()
	cm.top_radius = r_top
	cm.bottom_radius = r_bot
	cm.height = h
	cm.radial_segments = seg
	cm.rings = 0
	var s := Vector2(1.0 / cols, 1.0 / rows)
	# no cilindro do Godot a parede usa a metade de cima do mapa
	_primitive(m, cm, Transform3D(Basis(), pos), Vector2(c, r) * s + s * 0.02, s * Vector2(0.96, 1.92))

func commit(name: String) -> ArrayMesh:
	var am := ArrayMesh.new()
	for m in parts:
		var st: SurfaceTool = parts[m]
		st.set_material(M[m])
		st.commit(am)
	ResourceSaver.save(am, MOD + name + ".res", ResourceSaver.FLAG_COMPRESS)
	return load(MOD + name + ".res")

## Cena do adereço. shapes: caixas de colisão [tamanho, centro, rotação?]. extra: Callable(raiz) para juntar nós.
func scene(name: String, shapes := [], root_type := "StaticBody3D", script_path := "", extra := Callable()) -> void:
	var root: Node3D = ClassDB.instantiate(root_type)
	root.name = name.to_pascal_case()
	if script_path != "":
		root.set_script(load(script_path))
	if not parts.is_empty():
		var mi := MeshInstance3D.new()
		mi.name = "Mesh"
		mi.mesh = commit(name)
		root.add_child(mi)
	var i := 0
	for s in shapes:
		var cs := CollisionShape3D.new()
		cs.name = "Shape%d" % i
		i += 1
		var bs := BoxShape3D.new()
		bs.size = s[0]
		cs.shape = bs
		cs.position = s[1]
		if s.size() > 2:
			cs.rotation = s[2]
		root.add_child(cs)
	if extra.is_valid():
		extra.call(root)
	own(root, root)
	var ps := PackedScene.new()
	ps.pack(root)
	var err := ResourceSaver.save(ps, SC + name + ".tscn")
	if err != OK:
		push_error("não gravou %s: %d" % [name, err])
	root.free()

func own(n: Node, o: Node) -> void:
	if n != o:
		n.owner = o
		if n.scene_file_path != "":
			return
	for c in n.get_children():
		own(c, o)
