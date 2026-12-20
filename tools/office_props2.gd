extends SceneTree
## Adereços dos andares novos do escritório: lounge, cozinha, casas de banho e auditório.
const TEX := "res://textures/office/"
const MAT := "res://materials/office/"
const MOD := "res://models/office/"
const SC := "res://scenes/props/office/"
var M := {}

func mat(name: String, setup: Callable) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	setup.call(m)
	ResourceSaver.save(m, MAT + name + ".tres")
	M[name] = load(MAT + name + ".tres")
	return M[name]
func old(name: String) -> void:
	M[name] = load(MAT + name + ".tres")
func tex(n: String) -> Texture2D:
	return load(TEX + n)

var parts := {}
func begin() -> void: parts = {}
func _st(m: String) -> SurfaceTool:
	if not parts.has(m):
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); parts[m] = st
	return parts[m]
func box(m: String, size: Vector3, pos: Vector3, b := Basis()) -> void:
	var bm := BoxMesh.new(); bm.size = size
	_st(m).append_from(bm, 0, Transform3D(b, pos))
func cyl(m: String, r_top: float, r_bot: float, h: float, pos: Vector3, seg := 12, b := Basis()) -> void:
	var cm := CylinderMesh.new(); cm.top_radius = r_top; cm.bottom_radius = r_bot; cm.height = h
	cm.radial_segments = seg; cm.rings = 1
	_st(m).append_from(cm, 0, Transform3D(b, pos))
func sphere(m: String, r: float, pos: Vector3, scl := Vector3.ONE) -> void:
	var sm := SphereMesh.new(); sm.radius = r; sm.height = r * 2; sm.radial_segments = 12; sm.rings = 6
	_st(m).append_from(sm, 0, Transform3D(Basis.from_scale(scl), pos))
func quad(m: String, o: Vector3, u: Vector3, v: Vector3, uv0 := Vector2(0, 0), uv1 := Vector2(1, 1)) -> void:
	var st := _st(m)
	var p := [o - u - v, o + u - v, o + u + v, o - u + v]
	var t := [Vector2(uv0.x, uv1.y), Vector2(uv1.x, uv1.y), Vector2(uv1.x, uv0.y), Vector2(uv0.x, uv0.y)]
	var n := u.cross(v).normalized()
	for k in [0, 2, 1, 0, 3, 2]:
		st.set_normal(n); st.set_uv(t[k]); st.add_vertex(p[k])
func commit(name: String) -> ArrayMesh:
	var am := ArrayMesh.new()
	for m in parts:
		var st: SurfaceTool = parts[m]
		st.set_material(M[m]); st.commit(am)
	ResourceSaver.save(am, MOD + name + ".res")
	return load(MOD + name + ".res")
func scene(name: String, mesh: ArrayMesh, shapes: Array, root_type := "StaticBody3D", script_path := "") -> Node:
	var root: Node3D = ClassDB.instantiate(root_type)
	root.name = name.to_pascal_case()
	if script_path != "":
		root.set_script(load(script_path))
	var mi := MeshInstance3D.new(); mi.name = "Mesh"; mi.mesh = mesh
	root.add_child(mi); mi.owner = root
	var i := 0
	for s in shapes:
		var cs := CollisionShape3D.new(); cs.name = "Shape%d" % i; i += 1
		var bs := BoxShape3D.new(); bs.size = s[0]; cs.shape = bs; cs.position = s[1]
		if s.size() > 2: cs.rotation = s[2]
		root.add_child(cs); cs.owner = root
	var ps := PackedScene.new(); ps.pack(root)
	ResourceSaver.save(ps, SC + name + ".tscn")
	return root

func _initialize() -> void:
	for n in ["laminate", "metal_grey", "metal_light", "beige_plastic", "black_plastic", "white_plastic", "sofa_fabric",
			"wood_dark", "panel_light", "paper", "red_plastic", "mug", "logo", "glass", "crt_screen_2", "pot", "soil", "leaves"]:
		old(n)
	mat("bath_wall", func(m): m.albedo_texture = tex("bath_wall.png"); m.roughness = 0.25; m.uv1_triplanar = true; m.uv1_scale = Vector3(0.5, 0.5, 0.5))
	mat("bath_floor", func(m): m.albedo_texture = tex("bath_floor.png"); m.roughness = 0.4; m.uv1_triplanar = true; m.uv1_scale = Vector3(0.6, 0.6, 0.6))
	mat("kitchen_floor", func(m): m.albedo_texture = tex("kitchen_floor.png"); m.roughness = 0.5; m.uv1_triplanar = true; m.uv1_scale = Vector3(0.6, 0.6, 0.6))
	mat("rug", func(m): m.albedo_texture = tex("rug.png"); m.roughness = 1.0)
	mat("vending_front", func(m): var t := tex("vending_front.png"); m.albedo_texture = t; m.emission_enabled = true; m.emission_texture = t; m.emission_energy_multiplier = 0.7; m.roughness = 0.2)
	mat("books", func(m): m.albedo_texture = tex("books.png"); m.roughness = 0.9)
	mat("porcelain", func(m): m.albedo_color = Color(0.93, 0.93, 0.9); m.roughness = 0.15; m.metallic_specular = 0.8)
	mat("chrome", func(m): m.albedo_color = Color(0.8, 0.82, 0.85); m.metallic = 1.0; m.roughness = 0.15)
	mat("mirror", func(m): m.albedo_color = Color(0.75, 0.78, 0.8); m.metallic = 1.0; m.roughness = 0.02)
	mat("stall_panel", func(m): m.albedo_color = Color(0.55, 0.62, 0.6); m.roughness = 0.45)
	mat("seat_fabric", func(m): m.albedo_texture = load("res://textures/clothes/fabric_plain.png"); m.albedo_color = Color(0.42, 0.08, 0.1); m.roughness = 1.0; m.uv1_triplanar = true; m.uv1_scale = Vector3(3, 3, 3))
	mat("screen_white", func(m): m.albedo_color = Color(0.92, 0.92, 0.9); m.roughness = 0.9)
	mat("lamp_shade", func(m): m.albedo_color = Color(0.95, 0.85, 0.65); m.emission_enabled = true; m.emission = Color(1.0, 0.8, 0.5); m.emission_energy_multiplier = 1.5; m.cull_mode = BaseMaterial3D.CULL_DISABLED)
	mat("beam", func(m): m.albedo_color = Color(0.85, 0.9, 1.0, 0.022); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.no_depth_test = false)
	mat("lens", func(m): m.albedo_color = Color(0.9, 0.95, 1.0); m.emission_enabled = true; m.emission = Color(0.9, 0.95, 1.0); m.emission_energy_multiplier = 4.0)
	mat("led_red", func(m): m.albedo_color = Color(1, 0.1, 0.05); m.emission_enabled = true; m.emission = Color(1, 0.1, 0.05); m.emission_energy_multiplier = 3.0)
	mat("coffee", func(m): m.albedo_color = Color(0.12, 0.06, 0.03); m.roughness = 0.1)

	# ---------- poltrona (frente +z) ----------
	begin()
	box("sofa_fabric", Vector3(0.85, 0.42, 0.8), Vector3(0, 0.21, 0))
	box("sofa_fabric", Vector3(0.85, 0.5, 0.2), Vector3(0, 0.67, -0.3))
	for sx in [-1, 1]:
		box("sofa_fabric", Vector3(0.16, 0.25, 0.8), Vector3(sx * 0.42, 0.54, 0))
	box("sofa_fabric", Vector3(0.6, 0.12, 0.6), Vector3(0, 0.48, 0.05))
	scene("armchair", commit("armchair"), [[Vector3(0.9, 0.85, 0.8), Vector3(0, 0.42, 0)]])
	# ---------- mesa de centro ----------
	begin()
	box("wood_dark", Vector3(1.1, 0.05, 0.6), Vector3(0, 0.42, 0))
	box("wood_dark", Vector3(1.0, 0.03, 0.5), Vector3(0, 0.14, 0))
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			box("metal_grey", Vector3(0.04, 0.42, 0.04), Vector3(sx * 0.5, 0.2, sz * 0.26))
	box("paper", Vector3(0.3, 0.012, 0.22), Vector3(-0.2, 0.452, 0.05), Basis(Vector3.UP, 0.3))
	box("red_plastic", Vector3(0.28, 0.01, 0.2), Vector3(-0.18, 0.463, 0.02), Basis(Vector3.UP, -0.2))
	cyl("mug", 0.04, 0.04, 0.09, Vector3(0.3, 0.49, -0.05))
	scene("coffee_table", commit("coffee_table"), [[Vector3(1.1, 0.45, 0.6), Vector3(0, 0.22, 0)]])
	# ---------- tapete ----------
	begin(); quad("rug", Vector3(0, 0.006, 0), Vector3(1.4, 0, 0), Vector3(0, 0, -1.0))
	scene("rug", commit("rug"), [], "Node3D")
	# ---------- estante com livros (frente +z) ----------
	begin()
	box("wood_dark", Vector3(1.2, 2.0, 0.04), Vector3(0, 1.0, -0.16))
	for sx in [-1, 1]:
		box("wood_dark", Vector3(0.04, 2.0, 0.36), Vector3(sx * 0.58, 1.0, 0))
	for k in 5:
		box("wood_dark", Vector3(1.16, 0.03, 0.34), Vector3(0, 0.05 + k * 0.48, 0))
	quad("books", Vector3(0, 1.0, 0.1), Vector3(0.56, 0, 0), Vector3(0, 0.94, 0))
	scene("bookshelf", commit("bookshelf"), [[Vector3(1.2, 2.0, 0.36), Vector3(0, 1.0, 0)]])
	# ---------- máquina de venda ----------
	begin()
	box("black_plastic", Vector3(0.9, 1.85, 0.8), Vector3(0, 0.925, 0))
	quad("vending_front", Vector3(0, 0.95, 0.401), Vector3(0.43, 0, 0), Vector3(0, 0.86, 0))
	scene("vending_machine", commit("vending_machine"), [[Vector3(0.9, 1.85, 0.8), Vector3(0, 0.925, 0)]])
	# ---------- candeeiro de pé ----------
	begin()
	cyl("metal_grey", 0.16, 0.18, 0.03, Vector3(0, 0.015, 0))
	cyl("metal_grey", 0.015, 0.015, 1.5, Vector3(0, 0.77, 0))
	cyl("lamp_shade", 0.14, 0.24, 0.3, Vector3(0, 1.55, 0))
	scene("floor_lamp", commit("floor_lamp"), [[Vector3(0.3, 1.7, 0.3), Vector3(0, 0.85, 0)]])
	# ---------- móvel de TV com televisor CRT (frente +z) ----------
	begin()
	box("wood_dark", Vector3(1.3, 0.5, 0.45), Vector3(0, 0.25, 0))
	box("beige_plastic", Vector3(0.7, 0.55, 0.5), Vector3(0, 0.78, -0.02))
	box("beige_plastic", Vector3(0.5, 0.4, 0.15), Vector3(0, 0.78, -0.33))
	quad("crt_screen_2", Vector3(0, 0.8, 0.231), Vector3(0.27, 0, 0), Vector3(0, 0.2, 0))
	scene("tv_cabinet", commit("tv_cabinet"), [[Vector3(1.3, 1.06, 0.6), Vector3(0, 0.53, -0.05)]])

	# ---------- cozinha: bancada (frente +z, 1.2 m) e versão com lava-loiça ----------
	for v in ["kitchen_counter", "kitchen_sink"]:
		begin()
		box("white_plastic", Vector3(1.2, 0.85, 0.58), Vector3(0, 0.425, -0.01))
		box("black_plastic", Vector3(1.2, 0.08, 0.5), Vector3(0, 0.04, 0.02))
		box("laminate", Vector3(1.22, 0.04, 0.62), Vector3(0, 0.87, 0))
		for sx in [-1, 1]:
			box("metal_light", Vector3(0.12, 0.015, 0.02), Vector3(sx * 0.3, 0.74, 0.29))
		box("black_plastic", Vector3(0.01, 0.7, 0.01), Vector3(0, 0.45, 0.285))
		if v == "kitchen_sink":
			box("chrome", Vector3(0.55, 0.02, 0.4), Vector3(0, 0.885, 0.02))
			box("black_plastic", Vector3(0.48, 0.01, 0.33), Vector3(0, 0.892, 0.02))
			cyl("chrome", 0.015, 0.015, 0.3, Vector3(0, 1.03, -0.22))
			box("chrome", Vector3(0.025, 0.025, 0.2), Vector3(0, 1.17, -0.13))
		scene(v, commit(v), [[Vector3(1.22, 0.9, 0.62), Vector3(0, 0.45, 0)]])
	begin()
	box("white_plastic", Vector3(1.2, 0.7, 0.35), Vector3(0, 0.35, 0))
	box("black_plastic", Vector3(0.01, 0.6, 0.01), Vector3(0, 0.35, 0.176))
	for sx in [-1, 1]:
		box("metal_light", Vector3(0.015, 0.12, 0.02), Vector3(sx * 0.05, 0.1, 0.185))
	scene("upper_cabinet", commit("upper_cabinet"), [], "Node3D")
	begin()
	box("white_plastic", Vector3(0.72, 1.82, 0.7), Vector3(0, 0.91, 0))
	box("black_plastic", Vector3(0.72, 0.01, 0.01), Vector3(0, 1.25, 0.352))
	box("metal_light", Vector3(0.03, 0.35, 0.04), Vector3(0.3, 1.5, 0.37))
	box("metal_light", Vector3(0.03, 0.45, 0.04), Vector3(0.3, 0.85, 0.37))
	quad("paper", Vector3(-0.12, 1.5, 0.352), Vector3(0.08, 0, 0), Vector3(0, 0.1, 0))
	scene("fridge", commit("fridge"), [[Vector3(0.72, 1.82, 0.7), Vector3(0, 0.91, 0)]])
	begin()
	box("white_plastic", Vector3(0.48, 0.28, 0.36), Vector3(0, 0.14, 0))
	box("black_plastic", Vector3(0.3, 0.2, 0.01), Vector3(-0.06, 0.14, 0.181))
	box("black_plastic", Vector3(0.09, 0.2, 0.01), Vector3(0.17, 0.14, 0.181))
	box("led_red", Vector3(0.05, 0.015, 0.005), Vector3(0.17, 0.21, 0.188))
	scene("microwave", commit("microwave"), [], "Node3D")
	begin()
	box("black_plastic", Vector3(0.3, 0.42, 0.34), Vector3(0, 0.21, 0))
	box("metal_light", Vector3(0.22, 0.04, 0.1), Vector3(0, 0.27, 0.15))
	cyl("mug", 0.04, 0.035, 0.08, Vector3(0, 0.08, 0.1))
	cyl("coffee", 0.034, 0.034, 0.005, Vector3(0, 0.118, 0.1))
	box("led_red", Vector3(0.02, 0.02, 0.005), Vector3(0.1, 0.36, 0.171))
	scene("coffee_machine", commit("coffee_machine"), [], "Node3D")
	# mesa redonda de cozinha
	begin()
	cyl("laminate", 0.5, 0.5, 0.04, Vector3(0, 0.74, 0), 18)
	cyl("metal_grey", 0.04, 0.04, 0.72, Vector3(0, 0.36, 0))
	cyl("metal_grey", 0.25, 0.28, 0.03, Vector3(0, 0.015, 0), 14)
	cyl("mug", 0.04, 0.04, 0.09, Vector3(0.15, 0.805, 0.1))
	scene("cafe_table", commit("cafe_table"), [[Vector3(0.9, 0.76, 0.9), Vector3(0, 0.38, 0)]])
	# cadeira simples (quem se senta olha para -z, como a de escritório)
	begin()
	box("wood_dark", Vector3(0.42, 0.04, 0.42), Vector3(0, 0.45, 0))
	box("wood_dark", Vector3(0.42, 0.4, 0.03), Vector3(0, 0.7, 0.21), Basis(Vector3.RIGHT, 0.1))
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			box("metal_grey", Vector3(0.025, 0.45, 0.025), Vector3(sx * 0.18, 0.225, sz * 0.18))
	scene("cafe_chair", commit("cafe_chair"), [[Vector3(0.44, 0.9, 0.44), Vector3(0, 0.45, 0)]])

	# ---------- casa de banho ----------
	begin()
	cyl("porcelain", 0.2, 0.15, 0.38, Vector3(0, 0.19, 0.08), 14)
	box("porcelain", Vector3(0.38, 0.03, 0.44), Vector3(0, 0.395, 0.08))
	box("porcelain", Vector3(0.42, 0.38, 0.16), Vector3(0, 0.62, -0.18))
	box("chrome", Vector3(0.06, 0.015, 0.03), Vector3(0.12, 0.82, -0.1))
	scene("toilet", commit("toilet"), [[Vector3(0.42, 0.8, 0.55), Vector3(0, 0.4, 0)]])
	begin()
	box("porcelain", Vector3(0.38, 0.65, 0.3), Vector3(0, 0.85, 0.15))
	box("black_plastic", Vector3(0.26, 0.4, 0.02), Vector3(0, 0.85, 0.301))
	cyl("chrome", 0.012, 0.012, 0.35, Vector3(0, 1.35, 0.05))
	scene("urinal", commit("urinal"), [[Vector3(0.4, 0.7, 0.32), Vector3(0, 0.85, 0.16)]])
	begin()
	box("laminate", Vector3(1.9, 0.06, 0.55), Vector3(0, 0.85, 0))
	box("stall_panel", Vector3(1.9, 0.2, 0.02), Vector3(0, 0.75, 0.27))
	for sx in [-0.45, 0.45]:
		cyl("porcelain", 0.2, 0.17, 0.08, Vector3(sx, 0.86, 0.03), 14)
		cyl("black_plastic", 0.16, 0.16, 0.01, Vector3(sx, 0.903, 0.03), 12)
		cyl("chrome", 0.012, 0.012, 0.2, Vector3(sx, 0.98, -0.2))
		box("chrome", Vector3(0.02, 0.02, 0.12), Vector3(sx, 1.08, -0.15))
	quad("mirror", Vector3(0, 1.55, -0.265), Vector3(0.9, 0, 0), Vector3(0, 0.45, 0))
	box("metal_grey", Vector3(1.86, 0.94, 0.01), Vector3(0, 1.55, -0.272))
	scene("bath_sinks", commit("bath_sinks"), [[Vector3(1.9, 0.9, 0.55), Vector3(0, 0.45, 0)]])
	begin()
	box("white_plastic", Vector3(0.28, 0.32, 0.18), Vector3(0, 0, 0.09))
	box("black_plastic", Vector3(0.12, 0.04, 0.08), Vector3(0, -0.17, 0.12))
	scene("hand_dryer", commit("hand_dryer"), [], "Node3D")
	# cabine: largura 1.0, profundidade 1.5; origem no canto de trás-esquerdo; abre para +z
	begin()
	box("stall_panel", Vector3(0.03, 1.8, 1.5), Vector3(0, 1.05, 0.75))
	box("stall_panel", Vector3(0.18, 1.8, 0.03), Vector3(0.09, 1.05, 1.5))
	box("stall_panel", Vector3(0.12, 1.8, 0.03), Vector3(0.94, 1.05, 1.5))
	var hinge := Vector3(0.18, 0, 1.5)
	var db := Basis(Vector3.UP, deg_to_rad(-55))
	box("stall_panel", Vector3(0.68, 1.7, 0.03), hinge + db * Vector3(0.34, 1.0, 0) , db)
	box("chrome", Vector3(0.05, 0.03, 0.04), hinge + db * Vector3(0.6, 1.0, 0.03), db)
	for sx in [0.0, 1.0]:
		cyl("chrome", 0.015, 0.015, 0.15, Vector3(sx, 0.075, 1.5))
	box("metal_light", Vector3(1.0, 0.03, 0.03), Vector3(0.5, 1.95, 1.5))
	scene("bath_stall", commit("bath_stall"), [
		[Vector3(0.04, 1.8, 1.5), Vector3(0, 1.05, 0.75)],
		[Vector3(0.18, 1.8, 0.04), Vector3(0.09, 1.05, 1.5)],
		[Vector3(0.12, 1.8, 0.04), Vector3(0.94, 1.05, 1.5)],
		[Vector3(0.68, 1.7, 0.04), hinge + db * Vector3(0.34, 1.0, 0), Vector3(0, deg_to_rad(-55), 0)],
	])

	# ---------- auditório ----------
	# fila de 4 lugares (quem se senta olha para -z), largura 0.6 cada
	begin()
	for i in 4:
		var x := (i - 1.5) * 0.6
		box("seat_fabric", Vector3(0.5, 0.1, 0.48), Vector3(x, 0.45, -0.02))
		box("seat_fabric", Vector3(0.5, 0.6, 0.08), Vector3(x, 0.8, 0.26), Basis(Vector3.RIGHT, 0.14))
	for i in 5:
		var x := (i - 2.0) * 0.6
		box("black_plastic", Vector3(0.06, 0.62, 0.55), Vector3(x, 0.31, 0.02))
	box("metal_grey", Vector3(2.5, 0.05, 0.08), Vector3(0, 0.03, 0.15))
	scene("theatre_row", commit("theatre_row"), [[Vector3(2.46, 1.1, 0.62), Vector3(0, 0.55, 0.03)]])
	# púlpito (frente +z, onde está o público)
	begin()
	box("wood_dark", Vector3(0.6, 1.1, 0.45), Vector3(0, 0.55, 0))
	box("wood_dark", Vector3(0.7, 0.04, 0.5), Vector3(0, 1.13, -0.03), Basis(Vector3.RIGHT, 0.25))
	quad("logo", Vector3(0, 0.75, 0.226), Vector3(0.25, 0, 0), Vector3(0, 0.0625, 0))
	cyl("black_plastic", 0.006, 0.006, 0.3, Vector3(0.18, 1.3, -0.05), 6, Basis(Vector3.RIGHT, 0.5))
	scene("lectern", commit("lectern"), [[Vector3(0.6, 1.15, 0.5), Vector3(0, 0.57, 0)]])
	# projetor de teto (origem no teto, a lente aponta para +z)
	begin()
	box("metal_grey", Vector3(0.05, 0.4, 0.05), Vector3(0, -0.2, 0))
	box("white_plastic", Vector3(0.42, 0.14, 0.36), Vector3(0, -0.46, 0))
	cyl("black_plastic", 0.06, 0.06, 0.05, Vector3(0.1, -0.46, 0.19), 12, Basis(Vector3.RIGHT, PI / 2))
	cyl("lens", 0.045, 0.045, 0.01, Vector3(0.1, -0.46, 0.216), 12, Basis(Vector3.RIGHT, PI / 2))
	box("led_red", Vector3(0.015, 0.01, 0.005), Vector3(-0.15, -0.42, 0.181))
	scene("projector", commit("projector"), [], "Node3D")
	# coluna de som de parede
	begin()
	box("black_plastic", Vector3(0.3, 0.45, 0.22), Vector3(0, 0, 0.11))
	cyl("metal_grey", 0.09, 0.09, 0.01, Vector3(0, -0.06, 0.222), 12, Basis(Vector3.RIGHT, PI / 2))
	cyl("metal_grey", 0.04, 0.04, 0.01, Vector3(0, 0.13, 0.222), 10, Basis(Vector3.RIGHT, PI / 2))
	scene("wall_speaker", commit("wall_speaker"), [], "Node3D")
	for i in range(4, 8):
		var t := tex("poster_memory_%d.png" % i)
		mat("poster_%d" % i, func(m): m.albedo_texture = t; m.roughness = 0.8)
		begin()
		box("black_plastic", Vector3(0.64, 0.94, 0.015), Vector3(0, 0, 0.0075))
		quad("poster_%d" % i, Vector3(0, 0, 0.0155), Vector3(0.3, 0, 0), Vector3(0, 0.45, 0))
		scene("poster_memory_%d" % i, commit("poster_memory_%d" % i), [], "Node3D")
	print("props2 ok")
	quit()
