extends SceneTree
## Constrói os adereços do escritório da Meridian Records (malhas .res + cenas .tscn).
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

func tex(n: String) -> Texture2D:
	return load(TEX + n)

# ---------- construção de malhas ----------
var parts := {} # nome do material -> SurfaceTool

func begin() -> void:
	parts = {}

func _st(m: String) -> SurfaceTool:
	if not parts.has(m):
		var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
		parts[m] = st
	return parts[m]

func box(m: String, size: Vector3, pos: Vector3, b := Basis()) -> void:
	var bm := BoxMesh.new(); bm.size = size
	_st(m).append_from(bm, 0, Transform3D(b, pos))

func cyl(m: String, r_top: float, r_bot: float, h: float, pos: Vector3, seg := 10, b := Basis()) -> void:
	var cm := CylinderMesh.new(); cm.top_radius = r_top; cm.bottom_radius = r_bot; cm.height = h
	cm.radial_segments = seg; cm.rings = 1
	_st(m).append_from(cm, 0, Transform3D(b, pos))

## quadrado com a textura inteira: centro o, meio-vetores u (direita) e v (cima); a frente é u × v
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
		st.set_material(M[m])
		st.commit(am)
	ResourceSaver.save(am, MOD + name + ".res")
	return load(MOD + name + ".res")

## cena: raiz StaticBody3D (ou o tipo dado), malha e caixas de colisão [tamanho, posição]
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
		root.add_child(cs); cs.owner = root
	var ps := PackedScene.new(); ps.pack(root)
	ResourceSaver.save(ps, SC + name + ".tscn")
	return root

func _initialize() -> void:
	# ---------- materiais ----------
	mat("carpet", func(m): m.albedo_texture = tex("carpet.png"); m.roughness = 1.0; m.uv1_triplanar = true; m.uv1_scale = Vector3(0.5, 0.5, 0.5))
	mat("ceiling_tiles", func(m): m.albedo_texture = tex("ceiling_tiles.png"); m.roughness = 0.95; m.uv1_triplanar = true; m.uv1_scale = Vector3(1.0 / 0.6, 1.0 / 0.6, 1.0 / 0.6))
	mat("lobby_tiles", func(m): m.albedo_texture = tex("lobby_tiles.png"); m.roughness = 0.35; m.uv1_triplanar = true; m.uv1_scale = Vector3(1.0 / 0.8, 1.0 / 0.8, 1.0 / 0.8))
	mat("wall", func(m): m.albedo_texture = tex("office_wall.png"); m.roughness = 0.9; m.uv1_triplanar = true; m.uv1_scale = Vector3(0.4, 0.4, 0.4))
	mat("laminate", func(m): m.albedo_texture = tex("desk_laminate.png"); m.roughness = 0.55; m.uv1_triplanar = true; m.uv1_scale = Vector3(0.7, 0.7, 0.7))
	mat("metal_grey", func(m): m.albedo_color = Color(0.42, 0.44, 0.46); m.metallic = 0.4; m.roughness = 0.55)
	mat("metal_light", func(m): m.albedo_color = Color(0.72, 0.73, 0.74); m.metallic = 0.6; m.roughness = 0.35)
	mat("beige_plastic", func(m): m.albedo_color = Color(0.80, 0.76, 0.66); m.roughness = 0.6)
	mat("black_plastic", func(m): m.albedo_color = Color(0.07, 0.07, 0.08); m.roughness = 0.5)
	mat("white_plastic", func(m): m.albedo_color = Color(0.88, 0.88, 0.86); m.roughness = 0.5)
	mat("chair_fabric", func(m): m.albedo_texture = load("res://textures/clothes/fabric_plain.png"); m.albedo_color = Color(0.16, 0.2, 0.32); m.roughness = 1.0; m.uv1_triplanar = true; m.uv1_scale = Vector3(3, 3, 3))
	mat("sofa_fabric", func(m): m.albedo_texture = load("res://textures/clothes/knit.png"); m.albedo_color = Color(0.45, 0.22, 0.18); m.roughness = 1.0; m.uv1_triplanar = true; m.uv1_scale = Vector3(2, 2, 2))
	mat("partition_fabric", func(m): m.albedo_texture = load("res://textures/clothes/fabric_plain.png"); m.albedo_color = Color(0.42, 0.45, 0.5); m.roughness = 1.0; m.uv1_triplanar = true; m.uv1_scale = Vector3(2, 2, 2))
	mat("wood_dark", func(m): m.albedo_texture = load("res://textures/wood_dark.png"); m.roughness = 0.6; m.uv1_triplanar = true; m.uv1_scale = Vector3(0.8, 0.8, 0.8))
	mat("keyboard", func(m): m.albedo_texture = tex("keyboard.png"); m.roughness = 0.6)
	for i in 4:
		var t := tex("crt_screen_%d.png" % i)
		mat("crt_screen_%d" % i, func(m): m.albedo_texture = t; m.emission_enabled = true; m.emission_texture = t; m.emission_energy_multiplier = 1.4; m.roughness = 0.15)
	for i in 3:
		var t := tex("board_schematic_%d.png" % i)
		mat("board_%d" % i, func(m): m.albedo_texture = t; m.roughness = 0.3)
	for i in 4:
		var t := tex("poster_memory_%d.png" % i)
		mat("poster_%d" % i, func(m): m.albedo_texture = t; m.roughness = 0.8)
	mat("glass", func(m): m.albedo_color = Color(0.7, 0.85, 0.85, 0.22); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.metallic_specular = 1.0; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.roughness_texture = load("res://textures/glass/droplets_roughness.png"); m.normal_enabled = true; m.normal_scale = 1.6; m.normal_texture = load("res://textures/glass/droplets_normal.png"); m.uv1_triplanar = true; m.uv1_world_triplanar = true; m.uv1_scale = Vector3(1, 1, 1))
	mat("water", func(m): m.albedo_color = Color(0.35, 0.6, 0.95, 0.45); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.roughness = 0.1)
	mat("leaves", func(m): m.albedo_texture = tex("plant_leaves.png"); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; m.alpha_scissor_threshold = 0.5; m.cull_mode = BaseMaterial3D.CULL_DISABLED; m.roughness = 0.8)
	mat("pot", func(m): m.albedo_color = Color(0.22, 0.2, 0.19); m.roughness = 0.7)
	mat("soil", func(m): m.albedo_color = Color(0.12, 0.08, 0.05); m.roughness = 1.0)
	mat("server_front", func(m): var t := tex("server_front.png"); m.albedo_texture = t; m.emission_enabled = true; m.emission_texture = t; m.emission_energy_multiplier = 1.2)
	mat("filing", func(m): m.albedo_texture = tex("filing_cabinet.png"); m.metallic = 0.3; m.roughness = 0.6)
	mat("logo", func(m): var t := tex("meridian_logo.png"); m.albedo_texture = t; m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR; m.alpha_scissor_threshold = 0.4; m.emission_enabled = true; m.emission = Color(0.8, 0.85, 0.9); m.emission_energy_multiplier = 0.6)
	mat("panel_light", func(m): m.albedo_color = Color(0.95, 0.97, 1.0); m.emission_enabled = true; m.emission = Color(0.9, 0.95, 1.0); m.emission_energy_multiplier = 2.5)
	mat("paper", func(m): m.albedo_color = Color(0.92, 0.91, 0.86); m.roughness = 0.9)
	mat("red_plastic", func(m): m.albedo_color = Color(0.7, 0.12, 0.1); m.roughness = 0.5)
	mat("blue_plastic", func(m): m.albedo_color = Color(0.12, 0.25, 0.7); m.roughness = 0.5)
	mat("mug", func(m): m.albedo_color = Color(0.85, 0.82, 0.75); m.roughness = 0.4)

	# ---------- secretária com divisória (frente = +z, onde se senta) ----------
	begin()
	box("laminate", Vector3(1.5, 0.035, 0.75), Vector3(0, 0.74, 0))
	for sx in [-1, 1]:
		box("metal_grey", Vector3(0.03, 0.72, 0.7), Vector3(sx * 0.72, 0.36, 0))
	box("metal_grey", Vector3(1.41, 0.35, 0.02), Vector3(0, 0.5, -0.33))
	box("metal_grey", Vector3(0.42, 0.62, 0.62), Vector3(0.48, 0.31, 0.02))
	for k in 3:
		box("metal_light", Vector3(0.12, 0.015, 0.01), Vector3(0.48, 0.52 - k * 0.19, 0.335))
	box("partition_fabric", Vector3(1.5, 0.5, 0.04), Vector3(0, 1.0, -0.40))
	box("metal_light", Vector3(1.52, 0.03, 0.05), Vector3(0, 1.26, -0.40))
	scene("desk", commit("desk"), [[Vector3(1.5, 0.76, 0.75), Vector3(0, 0.38, 0)], [Vector3(1.52, 0.55, 0.06), Vector3(0, 1.0, -0.4)]])

	# ---------- monitor CRT grande (origem: base, frente +z) ----------
	for i in 4:
		begin()
		box("beige_plastic", Vector3(0.24, 0.025, 0.22), Vector3(0, 0.0125, 0))
		box("beige_plastic", Vector3(0.08, 0.06, 0.08), Vector3(0, 0.05, 0))
		box("beige_plastic", Vector3(0.44, 0.38, 0.1), Vector3(0, 0.27, 0.09))
		box("beige_plastic", Vector3(0.36, 0.31, 0.32), Vector3(0, 0.26, -0.11))
		box("beige_plastic", Vector3(0.24, 0.2, 0.08), Vector3(0, 0.25, -0.3))
		box("black_plastic", Vector3(0.36, 0.28, 0.01), Vector3(0, 0.28, 0.137))
		quad("crt_screen_%d" % i, Vector3(0, 0.28, 0.1425), Vector3(0.165, 0, 0), Vector3(0, 0.125, 0))
		box("black_plastic", Vector3(0.02, 0.02, 0.01), Vector3(0.17, 0.1, 0.142))
		scene("crt_monitor_%d" % i, commit("crt_monitor_%d" % i), [[Vector3(0.44, 0.46, 0.6), Vector3(0, 0.23, -0.06)]], "Node3D")
	# teclado + rato
	begin()
	box("beige_plastic", Vector3(0.46, 0.03, 0.17), Vector3(0, 0.015, 0), Basis(Vector3.RIGHT, -0.06))
	quad("keyboard", Vector3(0, 0.032, 0.0), Vector3(0.22, 0, 0), Vector3(0, 0.005, -0.08))
	box("beige_plastic", Vector3(0.06, 0.03, 0.1), Vector3(0.33, 0.015, 0.02))
	scene("keyboard", commit("keyboard"), [], "Node3D")

	# ---------- cadeira de escritório (quem se senta olha para -z) ----------
	begin()
	for k in 5:
		var a := k * TAU / 5.0
		var d := Vector3(sin(a), 0, cos(a))
		box("black_plastic", Vector3(0.05, 0.04, 0.32), d * 0.16 + Vector3(0, 0.07, 0), Basis(Vector3.UP, a))
		cyl("black_plastic", 0.03, 0.03, 0.05, d * 0.31 + Vector3(0, 0.025, 0), 6)
	cyl("metal_light", 0.025, 0.025, 0.36, Vector3(0, 0.27, 0), 8)
	box("chair_fabric", Vector3(0.48, 0.08, 0.46), Vector3(0, 0.48, 0))
	box("black_plastic", Vector3(0.05, 0.3, 0.04), Vector3(0, 0.63, 0.22))
	box("chair_fabric", Vector3(0.44, 0.5, 0.07), Vector3(0, 0.88, 0.27), Basis(Vector3.RIGHT, 0.14))
	for sx in [-1, 1]:
		box("black_plastic", Vector3(0.04, 0.2, 0.04), Vector3(sx * 0.25, 0.6, 0.02))
		box("black_plastic", Vector3(0.06, 0.03, 0.28), Vector3(sx * 0.25, 0.7, 0.02))
	scene("office_chair", commit("office_chair"), [[Vector3(0.5, 1.0, 0.5), Vector3(0, 0.5, 0.03)]])

	# ---------- mesa de reuniões ----------
	begin()
	box("wood_dark", Vector3(3.6, 0.05, 1.3), Vector3(0, 0.75, 0))
	for sx in [-1, 1]:
		box("metal_grey", Vector3(0.12, 0.72, 0.7), Vector3(sx * 1.1, 0.36, 0))
		box("metal_grey", Vector3(0.6, 0.03, 0.8), Vector3(sx * 1.1, 0.015, 0))
	scene("conference_table", commit("conference_table"), [[Vector3(3.6, 0.78, 1.3), Vector3(0, 0.39, 0)]])

	# ---------- plantas ----------
	for v in [["plant_tall", 0.2, 0.42, 0.9, 1.3], ["plant_small", 0.13, 0.24, 0.55, 0.6]]:
		begin()
		var r: float = v[1]; var ph: float = v[2]; var w: float = v[3]; var h: float = v[4]
		cyl("pot", r, r * 0.8, ph, Vector3(0, ph / 2, 0), 10)
		cyl("soil", r * 0.92, r * 0.92, 0.02, Vector3(0, ph - 0.03, 0), 10)
		for k in 3:
			var a := k * PI / 3.0
			var u := Vector3(cos(a), 0, sin(a)) * w / 2
			quad("leaves", Vector3(0, ph + h / 2 - 0.05, 0), u, Vector3(0, h / 2, 0))
		quad("leaves", Vector3(0, ph + h * 0.55, 0), Vector3(w * 0.45, 0, 0), Vector3(0, 0, w * 0.45))
		scene(v[0], commit(v[0]), [[Vector3(r * 2, ph, r * 2), Vector3(0, ph / 2, 0)]])

	# ---------- bebedouro ----------
	begin()
	box("white_plastic", Vector3(0.32, 0.95, 0.32), Vector3(0, 0.475, 0))
	box("black_plastic", Vector3(0.22, 0.02, 0.1), Vector3(0, 0.62, 0.12))
	box("red_plastic", Vector3(0.03, 0.05, 0.04), Vector3(-0.05, 0.74, 0.17))
	box("blue_plastic", Vector3(0.03, 0.05, 0.04), Vector3(0.05, 0.74, 0.17))
	cyl("water", 0.14, 0.14, 0.42, Vector3(0, 1.17, 0), 12)
	cyl("water", 0.05, 0.14, 0.08, Vector3(0, 0.99, 0), 12)
	cyl("white_plastic", 0.04, 0.04, 0.3, Vector3(0.2, 0.75, 0), 8)
	scene("water_cooler", commit("water_cooler"), [[Vector3(0.34, 1.4, 0.34), Vector3(0, 0.7, 0)]], "StaticBody3D", "res://scripts/water_cooler.gd")

	# ---------- arquivo metálico ----------
	begin()
	box("metal_grey", Vector3(0.47, 1.32, 0.62), Vector3(0, 0.66, 0))
	quad("filing", Vector3(0, 0.66, 0.311), Vector3(0.23, 0, 0), Vector3(0, 0.65, 0))
	scene("filing_cabinet", commit("filing_cabinet"), [[Vector3(0.47, 1.32, 0.62), Vector3(0, 0.66, 0)]])

	# ---------- quadros brancos com esquemas (na parede, frente +z, origem no centro) ----------
	for i in 3:
		begin()
		box("metal_light", Vector3(1.84, 1.24, 0.02), Vector3(0, 0, 0.01))
		quad("board_%d" % i, Vector3(0, 0, 0.0215), Vector3(0.9, 0, 0), Vector3(0, 0.6, 0))
		box("metal_light", Vector3(1.6, 0.03, 0.06), Vector3(0, -0.63, 0.03))
		scene("whiteboard_%d" % i, commit("whiteboard_%d" % i), [], "Node3D")
	# ---------- posters ----------
	for i in 4:
		begin()
		box("black_plastic", Vector3(0.64, 0.94, 0.015), Vector3(0, 0, 0.0075))
		quad("poster_%d" % i, Vector3(0, 0, 0.0155), Vector3(0.3, 0, 0), Vector3(0, 0.45, 0))
		scene("poster_memory_%d" % i, commit("poster_memory_%d" % i), [], "Node3D")

	# ---------- balcão da receção (frente para os visitantes: +z) ----------
	begin()
	box("wood_dark", Vector3(3.0, 1.08, 0.06), Vector3(0, 0.54, 0.37))
	for sx in [-1, 1]:
		box("wood_dark", Vector3(0.06, 1.08, 0.8), Vector3(sx * 1.47, 0.54, 0))
	box("laminate", Vector3(3.1, 0.04, 0.42), Vector3(0, 1.1, 0.22))
	box("laminate", Vector3(2.9, 0.035, 0.7), Vector3(0, 0.74, -0.02))
	quad("logo", Vector3(0, 0.62, 0.401), Vector3(0.7, 0, 0), Vector3(0, 0.175, 0))
	scene("reception_desk", commit("reception_desk"), [[Vector3(3.1, 1.12, 0.84), Vector3(0, 0.56, 0)]])

	# ---------- painel de luz do teto (origem: face de baixo, encostada ao teto) ----------
	begin()
	box("metal_light", Vector3(1.24, 0.04, 0.64), Vector3(0, 0.02, 0))
	quad("panel_light", Vector3(0, -0.001, 0), Vector3(0.6, 0, 0), Vector3(0, 0, 0.3))
	scene("ceiling_panel", commit("ceiling_panel"), [], "Node3D")

	# ---------- porta de vidro (dobradiça na origem, folha ao longo de -z como a door_wood) ----------
	begin()
	var dw := 1.0; var dh := 2.15
	box("metal_light", Vector3(0.05, dh, 0.06), Vector3(0, dh / 2, -0.03))
	box("metal_light", Vector3(0.05, dh, 0.06), Vector3(0, dh / 2, -dw + 0.03))
	box("metal_light", Vector3(0.05, 0.08, dw), Vector3(0, 0.04, -dw / 2))
	box("metal_light", Vector3(0.05, 0.06, dw), Vector3(0, dh - 0.03, -dw / 2))
	quad("glass", Vector3(0, dh / 2, -dw / 2), Vector3(0, 0, -dw / 2 + 0.06), Vector3(0, dh / 2 - 0.07, 0))
	for sx in [-1, 1]:
		box("metal_light", Vector3(0.02, 0.03, 0.7), Vector3(sx * 0.06, 1.05, -dw / 2))
		box("metal_light", Vector3(0.05, 0.03, 0.03), Vector3(sx * 0.04, 1.05, -dw / 2 - 0.3))
		box("metal_light", Vector3(0.05, 0.03, 0.03), Vector3(sx * 0.04, 1.05, -dw / 2 + 0.3))
	var gd := scene("glass_door", commit("glass_door"), [[Vector3(0.06, dh, dw), Vector3(0, dh / 2, -dw / 2)]], "AnimatableBody3D", "res://scripts/door.gd")

	# ---------- servidor ----------
	begin()
	box("black_plastic", Vector3(0.6, 2.0, 1.0), Vector3(0, 1.0, 0))
	quad("server_front", Vector3(0, 1.0, 0.501), Vector3(0.28, 0, 0), Vector3(0, 0.95, 0))
	scene("server_rack", commit("server_rack"), [[Vector3(0.6, 2.0, 1.0), Vector3(0, 1.0, 0)]])

	# ---------- sofá da receção (frente +z) ----------
	begin()
	box("sofa_fabric", Vector3(1.8, 0.42, 0.8), Vector3(0, 0.21, 0))
	box("sofa_fabric", Vector3(1.8, 0.45, 0.18), Vector3(0, 0.62, -0.31))
	for sx in [-1, 1]:
		box("sofa_fabric", Vector3(0.18, 0.62, 0.8), Vector3(sx * 0.9, 0.31, 0))
	scene("sofa", commit("sofa"), [[Vector3(1.98, 0.9, 0.8), Vector3(0, 0.45, 0)]])

	# ---------- pequenos objetos ----------
	begin(); cyl("black_plastic", 0.15, 0.12, 0.3, Vector3(0, 0.15, 0), 10)
	scene("wastebasket", commit("wastebasket"), [[Vector3(0.28, 0.3, 0.28), Vector3(0, 0.15, 0)]])
	begin()
	for k in 3:
		box("paper", Vector3(0.21, 0.02, 0.297), Vector3(0, 0.01 + k * 0.02, 0), Basis(Vector3.UP, k * 0.07 - 0.05))
	cyl("mug", 0.04, 0.04, 0.1, Vector3(0.24, 0.05, 0.05), 10)
	scene("desk_clutter", commit("desk_clutter"), [], "Node3D")
	# logótipo grande para a parede (frente +z)
	begin(); quad("logo", Vector3(0, 0, 0.01), Vector3(1.4, 0, 0), Vector3(0, 0.35, 0))
	scene("logo_wall", commit("logo_wall"), [], "Node3D")
	print("props ok")
	quit()
