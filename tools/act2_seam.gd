extends "act2_lib.gd"
## A Fenda: estação de metro inundada (z = 100), corredor sem fim (z = -100), o quarto do Eli com portas a mais
## (coordenadas do Ato 1), a sala do E-0 (x = 200) e a sala de controlo de onde se vê Vesper (x = 300).
const COLD := Color(0.8, 0.95, 1.0)
const WARM := Color(1.0, 0.72, 0.4)
const DOOR_MESH := "res://models/room_props/meshes/door_wood.res"
var level: Node3D

func _initialize() -> void:
	start("Fenda")
	for n in ["DuskLight", "Rain", "RainGround", "RainSound", "WindSound"]:
		scene.get_node(n).free()
	level = here
	_station()
	_corridor()
	_apartment()
	_e0_room()
	_control()
	_logic()
	save("res://scenes/act2/fenda.tscn")

func zone(name_: String, at: Vector3) -> void:
	here = group(level, name_)
	here.position = at

## Porta fechada numa parede: frente +Z, a origem fica no chão a meio da folha.
func door(name_: String, pos: Vector3, yaw: float, props := {}) -> StaticBody3D:
	var d := interactive("seam_door.gd", name_, pos, yaw, Vector3(1.05, 2.1, 0.12), props)
	var leaf := MeshInstance3D.new()
	leaf.name = "Mesh"
	leaf.mesh = load(DOOR_MESH)
	d.add_child(leaf)
	var frame := StandardMaterial3D.new()
	frame.albedo_color = Color(0.16, 0.12, 0.09)
	for f in [[Vector3(-0.57, 1.07, 0), Vector3(0.09, 2.14, 0.16)], [Vector3(0.57, 1.07, 0), Vector3(0.09, 2.14, 0.16)], [Vector3(0, 2.18, 0), Vector3(1.23, 0.09, 0.16)]]:
		var bm := BoxMesh.new()
		bm.size = f[1]
		bm.material = frame
		var mi := MeshInstance3D.new()
		mi.name = "Frame"
		mi.mesh = bm
		d.add_child(mi, true)
		mi.position = f[0]
	sound(d, "Creak", "res://audio/door/door_creak.wav", Vector3(0, 1.2, 0), -4.0, 20.0, false)
	return d

# ---------------------------------------------------------------- metro inundado

func _station() -> void:
	zone("Station", Vector3(0, 0, 100))
	slab("Platform", Vector3(-28, -2, 0), Vector3(28, 0, 7), "floor_morgue_tile")
	slab("Edge", Vector3(-28, 0, 0), Vector3(28, 0.02, 0.45), "crane_yellow")
	slab("TrackBed", Vector3(-28, -2.4, -5), Vector3(28, -1.9, 0), "quay")
	wall("Wall", Vector3(-28, 0, 7.1), Vector3(28, 0, 7.1), 4.4, "tile")
	wall("Wall", Vector3(-28, -2, -5.1), Vector3(28, -2, -5.1), 6.4, "tile")
	wall("End", Vector3(-28.1, -2, -5), Vector3(-28.1, -2, 7), 6.4, "tile")
	wall("End", Vector3(28.1, -2, -5), Vector3(28.1, -2, 7), 6.4, "tile")
	slab("Ceiling", Vector3(-28, 4.4, -5), Vector3(28, 4.6, 7), "wall_concrete")
	for x in [-28.0, 28.0]: # túneis tapados pela água e pelo escuro
		slab("Tunnel", Vector3(x - 0.03, -2, -4.6), Vector3(x + 0.03, 3.0, -0.4), "void")
	for i in 7:
		var x := -24.0 + i * 8.0
		slab("Column", Vector3(x - 0.3, 0, 1.2), Vector3(x + 0.3, 4.4, 1.8), "tile")
		slab("Beam", Vector3(x - 0.2, 4.0, -5), Vector3(x + 0.2, 4.4, 7), "wall_concrete")
		board(16, Vector3(x, 2.5, 1.81), 0.0, 0.56)
		if i < 6:
			put(SHOPS + "fluorescent", Vector3(x + 4, 4.4, 3.8))
			if i != 2 and i != 4:
				lamp(Vector3(x + 4, 3.9, 3.8), Color(0.75, 0.95, 0.85), 1.8, 9.0, 0.08 if i in [1, 5] else 0.01)
	water(Vector3(0, 0.055, 1.0), Vector2(56, 12), {"wave_height": 0.022, "opacity": 0.82, "scale": 0.9, "deep": Color(0.02, 0.05, 0.05), "crest": Color(0.12, 0.2, 0.18)}, 1.0)
	prop("metro_car", Vector3(-14.5, -1.55, -2.5))
	var wreck := prop("metro_car", Vector3(8.0, -2.0, -2.4), 0.09)
	wreck.rotation.z = -0.11
	for x in [-20.0, -4.0, 12.0]:
		put(SHOPS + "bench", Vector3(x, 0, 6.5), PI)
		board(16, Vector3(x, 2.4, 6.99), PI, 1.8, 0.15)
	poster(2, Vector3(-16.2, 1.7, 6.99), PI, 0.9); poster(3, Vector3(-8.0, 1.7, 6.99), PI, 0.8); poster(0, Vector3(8.0, 1.7, 6.99), PI, 0.9); poster(3, Vector3(16.5, 1.7, 6.99), PI, 0.8)
	for z in [2.2, 3.7, 5.2]:
		prop("turnstile", Vector3(-25.2, 0, z))
	slab("Grille", Vector3(-27.9, 0, 2.0), Vector3(-27.8, 3.0, 5.4), "garage_shutter")
	board(19, Vector3(-27.78, 3.3, 3.7), HALF, 1.6, 0.8); board(17, Vector3(27.98, 2.75, 3.6), -HALF, 1.3, 0.9); board(27, Vector3(14.0, 3.5, 1.9), 0.0, 1.0)
	prop("emergency_light", Vector3(27.98, 3.3, 3.6), -HALF); lamp(Vector3(26.8, 3.0, 3.6), WARM, 1.0, 5.5)
	# a Fenda abre-se no teto e na parede do outro lado da linha
	rift(Vector3(-2, 4.37, -1.6), Vector2(17, 3.6), Vector3(HALF, 0, 0.1), {"energy": 1.3}); rift(Vector3(17, 1.8, -4.98), Vector2(12, 3.4), Vector3.ZERO)
	lamp(Vector3(-2, 3.4, -1.4), COLD, 2.2, 10.0, 0.03); lamp(Vector3(17, 2.0, -3.6), COLD, 1.8, 9.0, 0.03)
	board(18, Vector3(-2.0, 3.0, -4.98), 0.0, 0.9, 0.5); board(18, Vector3(22.0, 3.6, -4.98), 0.0, 0.9, 0.5)
	sound(here, "Drip", "res://audio/act2/metro_loop.wav", Vector3(0, 3, 2), 0.0, 70.0); sound(here, "Buzz", "res://audio/act2/seam_loop.wav", Vector3(-2, 4, -1.5), -8.0, 26.0); sound(here, "Buzz2", "res://audio/act2/seam_loop.wav", Vector3(17, 2, -4.5), -8.0, 22.0)
	var clock := Node3D.new(); clock.name = "Clock"; clock.set_script(load("res://scripts/clocks/analog_clock.gd")); clock.set("radius", 0.36)
	here.add_child(clock); clock.position = Vector3(-4.0, 3.35, 6.99); clock.rotation.y = PI
	var tape := active("tape_recorder", "seam_door.gd", "Tape", Vector3(-4.3, 0.46, 6.45), PI + 0.25, {"open_prompt": "Ouvir a gravação"})
	sound(tape, "Voice", "res://audio/act2/voicemail.wav", Vector3.ZERO, 2.0, 18.0, false)
	lamp(Vector3(-4.3, 1.6, 6.0), WARM, 0.7, 2.8)
	note("Note_Fragment", Vector3(12.3, 0.47, 6.45), 2.8, "(Meia folha, rasgada. A letra é a tua, mais nova.)\n\nI kept the one memory I couldn't survive.\n\nGuardei a única memória a que não podia sobreviver.", "note_fragment")
	people = group(here, "People"); view = 60.0
	var other := add("OtherEli", "eli", A.STAND, Vector3(21.5, 0.0, 4.2), -HALF, {"who": "", "look_at": Vector3(30, 1.5, 4)})
	other.set("prompt", "...")
	door("Exit", Vector3(27.96, 0, 3.6), -HALF, {"open_prompt": "Sair da estação"})

# ---------------------------------------------------------------- corredor

func _corridor() -> void:
	zone("Corridor", Vector3(0, 0, -100))
	here.set_script(load(S + "corridor.gd"))
	var root := here
	slab("Floor", Vector3(-34, -0.2, -1.2), Vector3(34, 0, 1.2), "carpet")
	wall("Wall", Vector3(-34, 0, -1.26), Vector3(34, 0, -1.26), 2.9, "wall", [], 0.12)
	wall("Wall", Vector3(-34, 0, 1.26), Vector3(34, 0, 1.26), 2.9, "wall", [], 0.12)
	for x in [-34.0, 34.0]:
		slab("Dark", Vector3(x - 0.1, 0, -1.2), Vector3(x + 0.1, 2.9, 1.2), "void")
	var ceil := group(root, "Ceiling")
	for i in range(-9, 8):
		here = ceil
		var c := slab("Tile", Vector3(i * 4, 2.7, -1.2), Vector3(i * 4 + 4, 2.85, 1.2), "ceiling_tiles")
		here = c
		put(OFFICE + "ceiling_panel", Vector3(0, -0.005, 0))
		here = root
		lamp(Vector3(i * 4 + 2, 2.4, 0), Color(0.95, 0.96, 0.8), 0.55, 3.6)
		door("Locked", Vector3(i * 4 + 0.9, 0, -1.2), 0.0, {"locked_text": "Trancada. Do outro lado, alguém também experimenta a maçaneta."}).get_node("Creak").free()
		door("Locked", Vector3(i * 4 + 2.9, 0, 1.2), PI, {"locked_text": "Trancada."}).get_node("Creak").free()
		board(27, Vector3(i * 4 + 2.6, 1.75, -1.19), 0.0, 0.5)
	sound(root, "Hum", "res://audio/act2/hospital_loop.wav", Vector3(0, 2.4, 0), -14.0, 60.0)
	sound(root, "Creak", "res://audio/door/door_creak.wav", Vector3.ZERO, 0.0, 30.0, false)
	# a saída, que só aparece atrás de quem já desistiu de andar em frente; por cima falta uma placa do teto
	var cap := group(root, "EndCap")
	here = cap
	slab("CapWall", Vector3(-0.15, 0, -1.2), Vector3(0, 2.7, 1.2), "wall")
	door("Way", Vector3(0.03, 0, 0), HALF, {"open_prompt": "Abrir a porta"})
	board(28, Vector3(0.0, 2.42, 0), HALF, 0.7, 0.7)
	for q in [[0.0, 1.5, -1.2, 1.2], [2.7, 4.0, -1.2, 1.2], [1.5, 2.7, -1.2, -0.6], [1.5, 2.7, 0.6, 1.2]]:
		slab("CapCeiling", Vector3(q[0], 2.7, q[2]), Vector3(q[1], 2.85, q[3]), "ceiling_tiles")
	for w in [[Vector3(-1.5, 2.85, -2.6), Vector3(6, 5.6, -2.5)], [Vector3(-1.5, 2.85, 2.5), Vector3(6, 5.6, 2.6)], [Vector3(-1.6, 2.85, -2.6), Vector3(-1.5, 5.6, 2.6)], [Vector3(6, 2.85, -2.6), Vector3(6.1, 5.6, 2.6)], [Vector3(-1.6, 5.6, -2.6), Vector3(6.1, 5.7, 2.6)]]:
		slab("RoomAbove", w[0], w[1], "wall_cream")
	lamp(Vector3(2.4, 5.0, 0), COLD, 3.0, 5.5)
	put(OFFICE + "crt_monitor_0", Vector3(0.6, 3.6, -1.9), 0.0); put(OFFICE + "crt_monitor_2", Vector3(1.6, 3.6, -1.9), 0.0); slab("Shelf", Vector3(0, 3.55, -2.4), Vector3(2.4, 3.6, -1.6), "metal_grey")
	var figure := Node3D.new() # imóvel de propósito: nem respira
	figure.name = "Watcher"
	figure.set_script(load("res://scripts/humanoid.gd"))
	figure.set("look", load("res://characters/looks/office_supervisor.tres"))
	cap.add_child(figure); figure.position = Vector3(3.05, 2.85, 0); figure.rotation = Vector3(0.12, HALF, 0)
	here = root

# ---------------------------------------------------------------- o quarto com portas a mais

func _apartment() -> void:
	here = group(level, "ExtraDoors")
	here.set_script(load(S + "extra_doors.gd"))
	var root := here
	var src: Node = load("res://scenes/main.tscn").instantiate()
	var apt: Node3D = src.get_node("Level/Apartment").duplicate()
	src.free()
	apt.name = "Apartment"
	_strip_owner(apt)
	for n in ["Structure/Door", "Structure/UpperFloors", "Structure/SideBlockA", "Structure/SideBlockB", "Furniture/Decor/Poster4", "Furniture/Note_Desk"]:
		apt.get_node(n).free()
	root.add_child(apt)
	for d in [[Vector3(-7.22, 0.15, 7.45), -HALF], [Vector3(-10.45, 0.15, 2.02), 0.0], [Vector3(-8.2, 0.15, 8.97), PI], [Vector3(-12.96, 0.15, 6.35), HALF]]:
		door("Door%d" % here.find_children("Door?", "StaticBody3D", false, false).size(), d[0], d[1])
	slab("Outside", Vector3(-6.96, 0, 6.8), Vector3(-6.9, 2.6, 8.1), "void")
	var night := slab("Night", Vector3(-2.1, -4, -3), Vector3(-2.0, 9, 13), "void")
	night.set("material", material("void"))
	rift(Vector3(-2.2, 2.4, 4.4), Vector2(9, 4.2), Vector3(0, -HALF, 0)); lamp(Vector3(-4.6, 2.2, 4.3), COLD, 2.4, 7.0, 0.03)
	board(18, Vector3(-2.25, 0.9, 2.6), -HALF, 0.8, 0.6)
	var n := note("Note_Mara", Vector3(-12.45, 0.945, 7.85), HALF + 0.2, "", "mara_note_2", 0.0, "Ler a nota da Mara")
	n.set("awareness_gain", 2.0)
	var scratch := Label3D.new() # um número sem explicação
	scratch.name = "Scratched"; scratch.text = "8 214 903 117"; scratch.font = load("res://fonts/LiberationSerif-Italic.ttf"); scratch.font_size = 96; scratch.pixel_size = 0.0014; scratch.modulate = Color(0.09, 0.07, 0.05); scratch.outline_size = 0; scratch.shaded = true
	root.add_child(scratch); scratch.position = Vector3(-10.2, 2.35, 8.985); scratch.rotation = Vector3(0, PI, 0.06)
	lamp(Vector3(-12.3, 1.5, 7.7), WARM, 0.8, 2.6)
	people = group(root, "Sleeper"); view = 30.0
	add("InBed", "eli", A.LIE, Vector3(-11.93, 0.15, 2.75), -HALF, {"who": "", "seat_height": 0.6, "lines": ["(És tu. Dormes. Faltam nove minutos para as 06:47.)"]}).set("prompt", "Olhar")
	here = people
	prop("hospital_blanket", Vector3(-11.93, 0.15, 2.75), -HALF)
	here = root
	sound(root, "Buzz", "res://audio/act2/seam_loop.wav", Vector3(-4, 2, 4.3), -10.0, 14.0)

func _strip_owner(n: Node) -> void:
	for c in n.get_children():
		if n.scene_file_path == "" or c.owner == null:
			c.owner = null
			_strip_owner(c)

# ---------------------------------------------------------------- E-0

func _e0_room() -> void:
	zone("FirstEli", Vector3(200, 0, 0))
	slab("Floor", Vector3(-7, -0.2, -6), Vector3(7, 0, 6), "quay")
	for w in [[Vector3(-7, 0, -6.1), Vector3(7, 5, -6)], [Vector3(-7, 0, 6), Vector3(7, 5, 6.1)], [Vector3(-7.1, 0, -6), Vector3(-7, 5, 6)], [Vector3(7, 0, -6), Vector3(7.1, 5, 6)], [Vector3(-7, 5, -6), Vector3(7, 5.1, 6)]]:
		slab("Dark", w[0], w[1], "wall_concrete")
	put(OFFICE + "cafe_table", Vector3(0, 0, -1.6)); put(OFFICE + "cafe_chair", Vector3(0, 0, -0.75))
	put(SHOPS + "pendant_warm", Vector3(0, 3.6, -1.6)); lamp(Vector3(0, 2.4, -1.6), WARM, 2.6, 6.0, 0.01)
	slab("Wire", Vector3(-0.006, 3.5, -1.606), Vector3(0.006, 5, -1.594), "black_plastic")
	prop("tape_recorder", Vector3(0.25, 0.76, -1.75), 0.4)
	people = group(here, "People"); view = 30.0
	var e0 := add("E0Body", "eli", A.LOUNGE, Vector3(0, 0, -0.75), 0.0, {"who": "E-0", "seat_height": 0.46, "look_at": Vector3(0, 1.2, -3)})
	e0.collision_layer = 0
	interactive("seam_door.gd", "E0", Vector3(0, 0, -0.75), 0.0, Vector3(0.62, 1.45, 0.6), {"open_prompt": "Falar"})
	var chair := active_office("cafe_chair", "Chair", Vector3(0, 0, -2.5), PI, "Sentar-te")
	chair.set("open_prompt", "Sentar-te (parar de olhar)")
	door("LastDoor", Vector3(0, 0, -5.96), 0.0, {"open_prompt": "Abrir a porta (continuar)"})
	var sign_ := board(18, Vector3(0, 2.6, -5.98), 0.0, 0.7, 0.9)
	sign_.name = "L3"
	lamp(Vector3(0, 2.8, -5.0), COLD, 1.4, 4.5, 0.02)
	rift(Vector3(-4.6, 2.2, -5.97), Vector2(4.2, 2.4), Vector3.ZERO, {"energy": 1.0}); rift(Vector3(6.97, 2.6, 0.5), Vector2(6, 2.2), Vector3(0, -HALF, 0), {"energy": 0.8})
	sound(here, "Buzz", "res://audio/act2/seam_loop.wav", Vector3(0, 2, -4), -9.0, 18.0)

func active_office(prop_name: String, as_name: String, pos: Vector3, yaw: float, prompt: String) -> Node3D:
	var n := put(OFFICE + prop_name, pos, yaw, as_name)
	n.set_script(load(S + "seam_door.gd"))
	n.set("open_prompt", prompt)
	return n

# ---------------------------------------------------------------- sala de controlo

func _control() -> void:
	zone("Control", Vector3(300, 0, 0))
	here.set_script(load(S + "live_wall.gd"))
	slab("Floor", Vector3(-7, -0.2, -5), Vector3(7, 0, 7), "wall_concrete")
	for w in [[Vector3(-7, 0, -5.2), Vector3(7, 5, -5)], [Vector3(-7, 0, 7), Vector3(7, 5, 7.2)], [Vector3(-7.2, 0, -5), Vector3(-7, 5, 7)], [Vector3(7, 0, -5), Vector3(7.2, 5, 7)], [Vector3(-7, 5, -5), Vector3(7, 5.2, 7)]]:
		slab("Wall", w[0], w[1], "ship_white")
	for x in [-7.0, -3.5, 3.5, 6.7]:
		slab("Rib", Vector3(x, 0, -5), Vector3(x + 0.3, 5, -4.7), "wall_concrete")
	var paths: Array[NodePath] = []
	var q := QuadMesh.new()
	q.size = Vector2(1.44, 1.08)
	for r in 3:
		for c in 4:
			var p := Vector3(-2.4 + c * 1.6, 1.55 + r * 1.22, -4.86)
			var b := BoxMesh.new()
			b.size = Vector3(1.56, 1.18, 0.24)
			mesh("Bezel", b, p + Vector3(0, 0, -0.125), material("black_plastic"))
			var s := mesh("Screen%d" % (r * 4 + c), q, p + Vector3(0, 0, 0.002))
			paths.append(NodePath(String(s.name)))
	here.set("screens", paths)
	here.set("active_area", AABB(Vector3(-7, -1, -5), Vector3(14, 6, 12)))
	board(30, Vector3(-5.2, 3.9, -4.98), 0.0, 1.9, 0.8); board(31, Vector3(5.3, 3.9, -4.98), 0.0, 1.9, 0.8)
	for x in [-2.6, 0.0, 2.6]:
		put(OFFICE + "desk", Vector3(x, 0, -3.2), 0.0); put(OFFICE + "keyboard", Vector3(x, 0.77, -3.05), 0.0)
		if x != 0.0:
			put(OFFICE + "office_chair", Vector3(x, 0, -2.2), 0.7 * signf(x))
	put(OFFICE + "office_chair", Vector3(1.0, 0, -1.6), 2.6); put(OFFICE + "server_rack", Vector3(-6.5, 0, -2.0), HALF); put(OFFICE + "server_rack", Vector3(-6.5, 0, -1.1), HALF); put(OFFICE + "server_rack", Vector3(-6.5, 0, -0.2), HALF)
	# Vesper em cima de uma mesa: a avenida, o porto, o hospital
	slab("ModelTable", Vector3(-3.2, 0, 1.6), Vector3(3.2, 0.78, 5.0), "metal_grey")
	slab("ModelGround", Vector3(-3.1, 0.78, 1.7), Vector3(1.7, 0.8, 4.9), "quay"); slab("ModelRoad", Vector3(-3.1, 0.8, 3.1), Vector3(1.7, 0.804, 3.4), "street_asphalt_wet"); slab("ModelSea", Vector3(1.7, 0.78, 1.7), Vector3(3.1, 0.785, 4.9), "train_window")
	var rng := RandomNumberGenerator.new(); rng.seed = 647
	for side in [-1, 1]:
		for i in 13:
			var h := rng.randf_range(0.14, 0.46)
			var d := rng.randf_range(0.3, 0.42)
			var x := -2.95 + i * 0.35
			var z0 := 3.52 if side > 0 else 2.98 - d
			slab("Mini", Vector3(x, 0.8, z0), Vector3(x + 0.28, 0.8 + h, z0 + d), "mini_building")
			slab("Mini", Vector3(x, 0.8, z0 + side * 0.72), Vector3(x + 0.27, 0.8 + rng.randf_range(0.2, 0.6), z0 + side * 0.72 + d), "mini_building")
	for i in 9:
		var g := SphereMesh.new(); g.radius = 0.014; g.height = 0.028; g.radial_segments = 6; g.rings = 3
		mesh("MiniLamp", g, Vector3(-2.9 + i * 0.55, 0.9, 3.07 if i % 2 else 3.43), material("lamp_amber"))
	var ship := mesh("MiniShip", (load(PROPS + "cargo_ship.tscn").instantiate().get_node("Mesh") as MeshInstance3D).mesh, Vector3(2.15, 0.79, 3.0)); ship.scale = Vector3.ONE * 0.022
	var crane := mesh("MiniCrane", (load(PROPS + "gantry_crane.tscn").instantiate().get_node("Mesh") as MeshInstance3D).mesh, Vector3(1.5, 0.8, 2.9)); crane.scale = Vector3.ONE * 0.022
	lamp(Vector3(-0.8, 1.7, 3.2), WARM, 0.8, 2.6, 0.0, "ModelGlow")
	var glass := BoxMesh.new(); glass.size = Vector3(6.4, 0.8, 3.4)
	mesh("ModelGlass", glass, Vector3(0, 1.18, 3.3), material("glass_thin"))
	for p in [[-4.5, 0.0], [4.5, 0.0], [0.0, 0.0], [-4.5, 5.6], [4.5, 5.6]]:
		put(OFFICE + "ceiling_panel", Vector3(p[0], 5.0, p[1])); lamp(Vector3(p[0], 4.4, p[1]), COLD, 1.1, 7.0)
	var spk := put(OFFICE + "wall_speaker", Vector3(0, 4.65, -4.98)); spk.name = "Speaker"
	interactive("seam_door.gd", "Console", Vector3(0, 0, -4.9), 0.0, Vector3(6.4, 4.4, 0.2), {"open_prompt": "Tocar no ecrã"})
	sound(here, "Hum", "res://audio/act2/hospital_loop.wav", Vector3(0, 3, -4), -14.0, 24.0)

# ---------------------------------------------------------------- lógica

func env(background: Color, ambient: Color, energy: float, fog: Color, density: float) -> Environment:
	var e: Environment = load("res://environments/vesper_dusk.tres").duplicate()
	e.background_color = background
	e.ambient_light_color = ambient
	e.ambient_light_energy = energy
	e.fog_light_color = fog
	e.fog_density = density
	return e

func _logic() -> void:
	marker("Spawn", Vector3(-23.4, 0.03, 103.7), -HALF)
	marker("CorridorSpawn", Vector3(0, 0.03, -100), -HALF)
	marker("ApartmentSpawn", Vector3(-10.4, 0.2, 5.4), -HALF * 0.9)
	marker("E0Spawn", Vector3(200, 0.03, 4.4), 0.0)
	marker("ControlSpawn", Vector3(300, 0.03, 0.6), 0.0)
	manager({"card_title": "", "start_hour": 6, "start_minute": 31, "fall_height": -1.0}).set("fall_text", "A água está à temperatura do teu corpo.")
	scene.move_child(scene.get_node("LoopManager"), 1)
	var doors := level.get_node("ExtraDoors")
	doors.set("level_path", NodePath("../../LoopManager")); doors.set("spawn_path", NodePath("../../ApartmentSpawn")); doors.set("next_path", NodePath("../../E0Spawn")); doors.set("note_path", NodePath("Note_Mara"))
	var dp: Array[NodePath] = [NodePath("Door0"), NodePath("Door1"), NodePath("Door2"), NodePath("Door3")]
	doors.set("door_paths", dp)
	var ch: Array[NodePath] = [NodePath("Scratched"), NodePath("Sleeper")]
	doors.set("changes", ch)
	var story := Node.new()
	story.name = "Story"
	story.set_script(load(S + "seam_story.gd"))
	var paths := {"tape_path": "Station/Tape", "station_door": "Station/Exit", "corridor_door": "Corridor/EndCap/Way", "e0_path": "FirstEli/E0", "chair_path": "FirstEli/Chair",
		"last_door": "FirstEli/LastDoor", "other_eli": "Station/People/OtherEli", "console_path": "Control/Console"}
	for k in paths:
		story.set(k, NodePath("../Level/" + paths[k]))
	story.set("corridor_spawn", NodePath("../CorridorSpawn")); story.set("apartment_spawn", NodePath("../ApartmentSpawn")); story.set("control_spawn", NodePath("../ControlSpawn"))
	var envs: Array[Environment] = [env(Color(0.01, 0.02, 0.02), Color(0.4, 0.55, 0.5), 0.55, Color(0.06, 0.12, 0.1), 0.012), env(Color.BLACK, Color(0.45, 0.45, 0.36), 0.2, Color(0.0, 0.0, 0.0), 0.075),
		env(Color.BLACK, Color(0.42, 0.4, 0.46), 0.45, Color(0.1, 0.1, 0.12), 0.002), env(Color.BLACK, Color(0.3, 0.34, 0.4), 0.16, Color.BLACK, 0.04), env(Color(0.5, 0.56, 0.6), Color(0.62, 0.7, 0.76), 0.5, Color(0.6, 0.68, 0.72), 0.002)]
	story.set("environments", envs)
	var zones: Array[AABB] = [AABB(Vector3(-30, -4, 94), Vector3(60, 10, 14)), AABB(Vector3(-36, -2, -103), Vector3(72, 9, 6)), AABB(Vector3(-14, -1, 1), Vector3(13, 5, 10)), AABB(Vector3(192, -1, -7), Vector3(16, 7, 14)), AABB(Vector3(292, -1, -6), Vector3(16, 7, 14))]
	story.set("zones", zones)
	scene.get_node("WorldEnvironment").set("environment", envs[0])
	scene.add_child(story)
	var hit := AudioStreamPlayer.new(); hit.name = "StareHit"; hit.stream = load("res://audio/act2/stare_hit.wav"); hit.volume_db = -5.0; story.add_child(hit)
	scene.set_meta("places", [["Bloco 14", Rect2(-30, 94, 60, 14)], ["O teu quarto", Rect2(-14, 1, 7, 9)]])
	scene.set_meta("spots", [["Metro inundado (início)", NodePath("Spawn")], ["Gravação", Vector3(-4.3, 0.05, 104.6), Vector3(-4.3, 0.5, 106.4)], ["Corredor", NodePath("CorridorSpawn")], ["Quarto com portas a mais", NodePath("ApartmentSpawn")], ["E-0", NodePath("E0Spawn")], ["Sala de controlo", NodePath("ControlSpawn")]])
