extends SceneTree
## Escritório da Meridian Records no lado nascente da avenida (z 3..20).
## Corre depois de city.gd sobre scenes/main.tscn (idempotente).
const SC := "res://scenes/props/office/"
const BLOCK := "res://scenes/props/street/block.tscn"
var scene: Node
var office: Node3D
var rng := RandomNumberGenerator.new()
var M := {}
var P := {}

func own(n: Node) -> void:
	n.owner = scene

func node3(parent: Node, name_: String, pos := Vector3.ZERO, yaw := 0.0) -> Node3D:
	var n := Node3D.new(); n.name = name_; parent.add_child(n); own(n)
	n.position = pos; n.rotation.y = yaw
	return n

func blk(parent: Node, name_: String, size: Vector3, base: Vector3, m: Material) -> Node3D:
	var b: Node3D = load(BLOCK).instantiate()
	b.name = name_; b.set("size", size); b.set("material", m)
	parent.add_child(b); own(b); b.position = base
	return b

## parede de a até b (ao longo de x ou z), de y0 a y1, com espessura t
func wall(parent: Node, name_: String, a: Vector2, b: Vector2, y0: float, y1: float, m: Material, t := 0.2) -> void:
	var c := (a + b) / 2.0
	var sz := Vector3(absf(b.x - a.x) + (t if a.x == b.x else 0.0), y1 - y0, absf(b.y - a.y) + (t if a.y == b.y else 0.0))
	blk(parent, name_, sz, Vector3(c.x, y0, c.y), m)

func put(parent: Node, key: String, pos: Vector3, yaw := 0.0, scl := 1.0) -> Node3D:
	if not P.has(key):
		P[key] = load(key if key.begins_with("res://") else SC + key + ".tscn")
	var n: Node3D = P[key].instantiate()
	parent.add_child(n); own(n)
	n.position = pos; n.rotation.y = yaw
	if scl != 1.0: n.scale = Vector3.ONE * scl
	return n

func light(parent: Node, name_: String, pos: Vector3, energy := 1.1, rng_ := 6.5, flicker := false) -> void:
	var l := OmniLight3D.new(); l.name = name_
	l.light_color = Color(0.86, 0.95, 0.9); l.light_energy = energy; l.omni_range = rng_
	l.omni_attenuation = 1.2
	if flicker: l.set_script(load("res://scripts/light_flicker.gd"))
	parent.add_child(l); own(l); l.position = pos

func _initialize() -> void:
	rng.seed = 412
	for k in ["carpet", "ceiling_tiles", "lobby_tiles", "wall", "glass", "metal_grey", "black_plastic"]:
		M[k] = load("res://materials/office/%s.tres" % k)
	var concrete: Material = load("res://materials/wall_concrete.tres")
	scene = load("res://scenes/main.tscn").instantiate()
	var street := scene.get_node("Level/Street")
	var blds := street.get_node("Buildings")
	if street.has_node("MeridianOffice"):
		street.get_node("MeridianOffice").free()
	for n in ["AvenueE_-38_3", "AvenueE_-38_4"]:
		if blds.has_node(n): blds.get_node(n).free()
	# o miolo do quarteirão abre espaço para o escritório (x 15..23, z 3..20)
	if blds.has_node("BlockCore4"):
		var core: Node3D = blds.get_node("BlockCore4")
		var cm: Material = core.get("material")
		var y := core.position.y
		core.free()
		blk(blds, "BlockCore4", Vector3(30, 10, 54), Vector3(38, y, 0), cm)
		blk(blds, "BlockCore4b", Vector3(8, 10, 30), Vector3(19, y, -12), cm)
		blk(blds, "BlockCore4c", Vector3(8, 10, 7), Vector3(19, y, 23.5), cm)

	office = node3(street, "MeridianOffice", Vector3(7, 0.15, 11.5), -PI / 2)
	# referencial local: x ao longo da rua (-8.5..8.5), z = 0 na fachada, interior até z = -16
	var S := node3(office, "Structure")
	var H := 3.2
	blk(S, "FloorLobby", Vector3(17, 0.1, 4.5), Vector3(0, -0.085, -2.25), M.lobby_tiles)
	blk(S, "FloorOffice", Vector3(17, 0.1, 11.5), Vector3(0, -0.085, -10.25), M.carpet)
	blk(S, "Ceiling", Vector3(17, 0.12, 16), Vector3(0, H, -8), M.ceiling_tiles)
	blk(S, "Upper", Vector3(17.4, 9.4, 16.2), Vector3(0, H + 0.12, -8.1), concrete)
	blk(S, "Parapet", Vector3(17.6, 0.35, 16.4), Vector3(0, H + 9.52, -8.1), concrete)
	# paredes exteriores (betão por fora, forro pintado por dentro)
	wall(S, "BackWall", Vector2(-8.6, -16.1), Vector2(8.6, -16.1), 0, H, concrete)
	wall(S, "SideWallL", Vector2(-8.6, 0), Vector2(-8.6, -16.1), 0, H, concrete)
	wall(S, "SideWallR", Vector2(8.6, 0), Vector2(8.6, -16.1), 0, H, concrete)
	wall(S, "FrontL", Vector2(-8.7, 0.05), Vector2(-3.0, 0.05), 0, H, concrete)
	wall(S, "FrontR", Vector2(3.0, 0.05), Vector2(8.7, 0.05), 0, H, concrete)
	wall(S, "LiningBack", Vector2(-8.48, -15.98), Vector2(8.48, -15.98), 0, H, M.wall, 0.04)
	wall(S, "LiningL", Vector2(-8.48, 0), Vector2(-8.48, -15.98), 0, H, M.wall, 0.04)
	wall(S, "LiningR", Vector2(8.48, 0), Vector2(8.48, -15.98), 0, H, M.wall, 0.04)
	wall(S, "LiningFrontL", Vector2(-8.48, -0.07), Vector2(-3.0, -0.07), 0, H, M.wall, 0.04)
	wall(S, "LiningFrontR", Vector2(3.0, -0.07), Vector2(8.48, -0.07), 0, H, M.wall, 0.04)
	# montra de vidro com duas portas de vidro ao meio
	wall(S, "GlassL", Vector2(-3.0, 0.05), Vector2(-1.05, 0.05), 0, H, M.glass, 0.04)
	wall(S, "GlassR", Vector2(1.05, 0.05), Vector2(3.0, 0.05), 0, H, M.glass, 0.04)
	wall(S, "GlassTransom", Vector2(-1.05, 0.05), Vector2(1.05, 0.05), 2.2, H, M.glass, 0.04)
	for x in [-3.0, -1.05, 1.05, 3.0]:
		blk(S, "Mullion", Vector3(0.08, H, 0.1), Vector3(x, 0, 0.05), M.metal_grey)
	blk(S, "TransomBar", Vector3(2.1, 0.08, 0.1), Vector3(0, 2.16, 0.05), M.metal_grey)
	var dl := put(S, "glass_door", Vector3(-1.0, 0, 0.05), -PI / 2); dl.name = "EntranceDoorL"
	dl.set("open_angle", 90.0); dl.set("prompt_open", "Abrir a porta de vidro"); dl.set("prompt_close", "Fechar a porta de vidro")
	var dr := put(S, "glass_door", Vector3(1.0, 0, 0.05), PI / 2); dr.name = "EntranceDoorR"
	dr.set("open_angle", -90.0); dr.set("prompt_open", "Abrir a porta de vidro"); dr.set("prompt_close", "Fechar a porta de vidro")
	# divisória receção | open space (z = -4.5), porta em x -1.62..-0.57
	wall(S, "PartitionA", Vector2(-8.48, -4.5), Vector2(-1.65, -4.5), 0, H, M.wall, 0.15)
	wall(S, "PartitionB", Vector2(-0.54, -4.5), Vector2(8.48, -4.5), 0, H, M.wall, 0.15)
	wall(S, "PartitionTop", Vector2(-1.65, -4.5), Vector2(-0.54, -4.5), 2.12, H, M.wall, 0.15)
	var d1 := put(S, "res://scenes/props/room/door_wood.tscn", Vector3(-1.62, 0, -4.5), -PI / 2); d1.name = "DoorOpenSpace"
	d1.set("open_angle", 90.0)
	# parede x = 2.5 (open space | gabinete e sala de reuniões), portas em z -6.18 e -10.48
	wall(S, "EastA", Vector2(2.5, -4.57), Vector2(2.5, -6.15), 0, H, M.wall, 0.15)
	wall(S, "EastB", Vector2(2.5, -7.26), Vector2(2.5, -10.45), 0, H, M.wall, 0.15)
	wall(S, "EastC", Vector2(2.5, -11.56), Vector2(2.5, -15.98), 0, H, M.wall, 0.15)
	wall(S, "EastTop1", Vector2(2.5, -6.15), Vector2(2.5, -7.26), 2.12, H, M.wall, 0.15)
	wall(S, "EastTop2", Vector2(2.5, -10.45), Vector2(2.5, -11.56), 2.12, H, M.wall, 0.15)
	wall(S, "SupervisorConf", Vector2(2.58, -9.0), Vector2(8.48, -9.0), 0, H, M.wall, 0.15)
	var d2 := put(S, "res://scenes/props/room/door_wood.tscn", Vector3(2.5, 0, -6.18), 0.0); d2.name = "DoorSupervisor"
	d2.set("open_angle", -90.0)
	var d3 := put(S, "res://scenes/props/room/door_wood.tscn", Vector3(2.5, 0, -10.48), 0.0); d3.name = "DoorConference"
	d3.set("open_angle", -90.0)
	var rb := GPUParticlesCollisionBox3D.new(); rb.name = "RainBlock"; rb.size = Vector3(17.6, 14, 16.6)
	S.add_child(rb); own(rb); rb.position = Vector3(0, 6.5, -8.1)

	# ---------- fachada ----------
	var F := node3(office, "Facade")
	var signb := MeshInstance3D.new(); signb.name = "SignBoard"; var bm := BoxMesh.new(); bm.size = Vector3(6.2, 1.35, 0.14); bm.material = M.black_plastic
	signb.mesh = bm; F.add_child(signb); own(signb); signb.position = Vector3(0, 3.95, 0.12)
	var lg := put(F, "logo_wall", Vector3(0, 3.95, 0.2), 0.0, 1.9); lg.name = "SignLogo"
	var sl := OmniLight3D.new(); sl.name = "SignLight"; sl.light_color = Color(0.8, 0.9, 1.0); sl.light_energy = 1.4; sl.omni_range = 5.5
	F.add_child(sl); own(sl); sl.position = Vector3(0, 3.4, 1.4)
	var styles := ["res://scenes/props/street/facade_window.tscn", "res://scenes/props/street/facade_window_lit.tscn"]
	for fl in 3:
		for x in [-6.6, -3.3, 0.0, 3.3, 6.6]:
			put(F, styles[1 if rng.randf() < 0.3 else 0], Vector3(x, 4.3 + fl * 3.0 + 0.6, 0.005))
	for x in [-6.6, -4.6, 4.6, 6.6]:
		put(F, "res://scenes/props/street/facade_window_lit.tscn", Vector3(x, 0.9, 0.155))
	var cam: Node3D = load("res://scenes/props/street/security_camera.tscn").instantiate()
	F.add_child(cam); own(cam); cam.position = Vector3(7.9, 2.9, 0.25)

	# ---------- receção ----------
	var L := node3(office, "Lobby")
	put(L, "reception_desk", Vector3(4.2, 0, -2.6))
	put(L, "office_chair", Vector3(4.2, 0, -3.5), PI)
	put(L, "crt_monitor_0", Vector3(4.8, 0.757, -2.75), PI + 0.3)
	put(L, "logo_wall", Vector3(4.2, 2.35, -4.41))
	put(L, "sofa", Vector3(-5.6, 0, -3.6))
	put(L, "plant_tall", Vector3(-7.9, 0, -3.9))
	put(L, "plant_tall", Vector3(7.9, 0, -0.6))
	put(L, "plant_small", Vector3(-3.4, 0, -0.5))
	put(L, "water_cooler", Vector3(-8.15, 0, -1.2), PI / 2)
	put(L, "poster_memory_0", Vector3(-2.6, 1.6, -4.41))
	put(L, "poster_memory_2", Vector3(-8.44, 1.6, -2.4), PI / 2)
	put(L, "wastebasket", Vector3(5.6, 0, -3.3))
	var clk: Node3D = put(L, "res://scenes/props/room/wall_clock.tscn", Vector3(0.6, 2.55, -4.41))
	clk.name = "LobbyClock"

	# ---------- open space ----------
	var O := node3(office, "OpenSpace")
	var di := 0
	for row in 3:
		for col in 2:
			var cx := -5.6 + col * 4.6
			var cz := -7.0 - row * 3.0
			var desk := node3(O, "Workstation%d" % di, Vector3(cx, 0, cz), rng.randf_range(-0.02, 0.02))
			put(desk, "desk", Vector3.ZERO)
			put(desk, "crt_monitor_%d" % (di % 4), Vector3(-0.2, 0.7575, -0.12), rng.randf_range(-0.15, 0.15))
			put(desk, "keyboard", Vector3(-0.15, 0.7575, 0.16), rng.randf_range(-0.1, 0.1))
			if rng.randf() < 0.6:
				put(desk, "desk_clutter", Vector3(0.42, 0.7575, 0.05), rng.randf_range(-0.6, 0.6))
			put(desk, "office_chair", Vector3(rng.randf_range(-0.25, 0.1), 0, 0.75 + rng.randf_range(0, 0.25)), rng.randf_range(-0.5, 0.5))
			if rng.randf() < 0.5:
				put(desk, "wastebasket", Vector3(-0.6, 0, 0.1))
			di += 1
	put(O, "server_rack", Vector3(-7.9, 0, -15.3))
	put(O, "server_rack", Vector3(-7.2, 0, -15.3))
	for i in 3:
		put(O, "filing_cabinet", Vector3(-4.6 + i * 0.5, 0, -15.6))
	put(O, "water_cooler", Vector3(-8.15, 0, -5.4), PI / 2)
	put(O, "whiteboard_0", Vector3(-8.43, 1.55, -8.5), PI / 2)
	put(O, "whiteboard_1", Vector3(-8.43, 1.55, -12.4), PI / 2)
	put(O, "whiteboard_2", Vector3(0.0, 1.55, -15.93))
	put(O, "poster_memory_1", Vector3(-6.0, 1.6, -4.59), PI)
	put(O, "poster_memory_3", Vector3(-3.4, 1.6, -4.59), PI)
	put(O, "poster_memory_0", Vector3(2.41, 1.6, -8.6), -PI / 2)
	put(O, "poster_memory_2", Vector3(2.41, 1.6, -13.6), -PI / 2)
	put(O, "plant_tall", Vector3(1.9, 0, -15.4))
	put(O, "plant_tall", Vector3(-8.0, 0, -13.9))
	put(O, "plant_small", Vector3(1.9, 0, -5.1))
	put(O, "plant_small", Vector3(-2.6, 0, -15.5))

	# ---------- gabinete do supervisor ----------
	var G := node3(office, "Supervisor")
	put(G, "desk", Vector3(6.0, 0, -7.6), PI)
	put(G, "crt_monitor_3", Vector3(6.2, 0.7575, -7.48), PI)
	put(G, "keyboard", Vector3(6.15, 0.7575, -7.76), PI)
	put(G, "desk_clutter", Vector3(5.5, 0.7575, -7.6), 2.0)
	put(G, "office_chair", Vector3(6.0, 0, -8.4), PI)
	put(G, "office_chair", Vector3(5.6, 0, -6.4), 0.2)
	put(G, "filing_cabinet", Vector3(8.1, 0, -5.2), -PI / 2)
	put(G, "filing_cabinet", Vector3(8.1, 0, -5.75), -PI / 2)
	put(G, "plant_small", Vector3(3.0, 0, -8.6))
	put(G, "poster_memory_3", Vector3(8.43, 1.6, -7.2), -PI / 2)
	var plate := Label3D.new(); plate.name = "NamePlate"; plate.text = "A. AUREL\nSupervisor de turno"
	plate.font_size = 22; plate.pixel_size = 0.0012; plate.modulate = Color(0.15, 0.12, 0.08); plate.outline_size = 0
	G.add_child(plate); own(plate); plate.position = Vector3(5.6, 0.8, -7.23); plate.rotation.y = 0.0
	var plate2 := Label3D.new(); plate2.name = "DoorSign"; plate2.text = "SUPERVISOR"
	plate2.font_size = 28; plate2.pixel_size = 0.002; plate2.modulate = Color(0.9, 0.88, 0.8); plate2.outline_size = 4
	G.add_child(plate2); own(plate2); plate2.position = Vector3(2.41, 2.35, -6.7); plate2.rotation.y = -PI / 2
	# ---------- sala de reuniões ----------
	var C := node3(office, "Conference")
	put(C, "conference_table", Vector3(5.5, 0, -12.5), PI / 2)
	for i in 3:
		var z := -11.3 - i * 1.2
		put(C, "office_chair", Vector3(4.55, 0, z), -PI / 2 + rng.randf_range(-0.3, 0.3))
		put(C, "office_chair", Vector3(6.45, 0, z), PI / 2 + rng.randf_range(-0.3, 0.3))
	put(C, "office_chair", Vector3(5.5, 0, -14.75), PI)
	put(C, "whiteboard_2", Vector3(8.43, 1.55, -12.5), -PI / 2)
	put(C, "poster_memory_1", Vector3(5.5, 1.6, -15.93))
	put(C, "plant_tall", Vector3(7.9, 0, -9.6))
	put(C, "plant_small", Vector3(3.1, 0, -15.4))
	var clk2: Node3D = put(C, "res://scenes/props/room/wall_clock.tscn", Vector3(5.5, 2.55, -9.09), PI)
	clk2.name = "ConferenceClock"
	var csign := Label3D.new(); csign.name = "DoorSign"; csign.text = "SALA DE REUNIÕES"
	csign.font_size = 28; csign.pixel_size = 0.002; csign.modulate = Color(0.9, 0.88, 0.8); csign.outline_size = 4
	C.add_child(csign); own(csign); csign.position = Vector3(2.41, 2.35, -11.0); csign.rotation.y = -PI / 2

	# ---------- teto: painéis e luzes ----------
	var Lt := node3(office, "Lights")
	for x in [-6.6, -3.6, -0.6]:
		for z in [-6.0, -9.0, -12.0, -15.0]:
			put(Lt, "ceiling_panel", Vector3(x, H, z))
	for p in [Vector3(-5.0, H, -2.2), Vector3(0.5, H, -2.2), Vector3(5.0, H, -2.2), Vector3(5.5, H, -6.8), Vector3(5.5, H, -11.0), Vector3(5.5, H, -14.0)]:
		put(Lt, "ceiling_panel", p)
	light(Lt, "LobbyLight", Vector3(0, 2.9, -2.3), 1.1, 7.5)
	light(Lt, "OpenLight1", Vector3(-5.0, 2.9, -7.5), 1.0, 6.0)
	light(Lt, "OpenLight2", Vector3(-1.0, 2.9, -7.5), 1.0, 6.0, true)
	light(Lt, "OpenLight3", Vector3(-5.0, 2.9, -13.0), 0.9, 6.0)
	light(Lt, "OpenLight4", Vector3(-1.0, 2.9, -13.0), 0.9, 6.0)
	light(Lt, "SupervisorLight", Vector3(5.5, 2.9, -6.8), 0.9, 5.0)
	light(Lt, "ConferenceLight", Vector3(5.5, 2.9, -12.5), 1.0, 6.0)

	var ps := PackedScene.new(); ps.pack(scene)
	print("office ", ResourceSaver.save(ps, "res://scenes/main.tscn"))
	quit()
