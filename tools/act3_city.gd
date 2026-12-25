extends "act2_lib.gd"
## Ato 3, a Cidade Exterior. A estação de observação ocupa x de -22 a 22 e z de -32 a 0; a praça vai de z = 0 a z = 70
## e acaba num aro de betão sem nada do outro lado. Corredor em z de -17 a -14, com seis divisões à volta.
## O que muda a cada 06:47 está no grupo a3_change (metadados from e until: número de sincronizações).
const A3 := "res://scripts/act3/"
const P3 := "res://scenes/props/act3/"
const COLD := Color(0.86, 0.95, 1.0)
const RED := Color(1.0, 0.24, 0.16)
const CYAN := Color(0.5, 0.95, 1.0)
const WARM := Color(1.0, 0.72, 0.4)
const ROOF := 4.0 ## teto do corredor, gabinete, dormitórios e refeitório
const HIGH := 5.4 ## teto da observação e do Ledger
const LOW := -1.2 ## praça de baixo
const WALL := "wall_board"
const FLOOR := "floor_terrazzo_tile"
var level: Node3D

func _initialize() -> void:
	rng.seed = 949
	folders = ["act3/", "act2/", "shops/", "office/", ""]
	start("CidadeExterior")
	level = here
	here = group(level, "Shell"); _shell()
	here = group(level, "Station"); _station()
	here = group(level, "Corridor"); _corridor()
	here = group(level, "Office"); _office()
	here = group(level, "Ledger"); _ledger()
	here = group(level, "Dorm"); _dorm()
	here = group(level, "Atrium"); _atrium()
	here = group(level, "Canteen"); _canteen()
	here = group(level, "Plaza"); _plaza()
	here = group(level, "Skyline"); _skyline()
	here = group(level, "Vesper"); _vesper()
	_logic()
	save("res://scenes/act3/cidade.tscn")

# ---------------------------------------------------------------- ajudas

func p3(name_: String, pos: Vector3, yaw := 0.0, as_name := "") -> Node3D:
	return put(P3 + name_, pos, yaw, as_name)

func sign3(cell: int, pos: Vector3, yaw: float, w := 1.2, light := 0.0) -> MeshInstance3D:
	var s := board(cell, pos, yaw, w, light)
	s.set("atlas", load("res://textures/act3/signs_atlas.png"))
	return s

## Cartaz que muda de mensagem quando a cidade recomeça.
func poster3(cell: int, pos: Vector3, yaw: float, w := 0.8, from := 1) -> void:
	var s := sign3(cell, pos, yaw, w)
	s.name = "Poster"
	s.set("atlas", load("res://textures/act3/posters.png"))
	s.set("rows", 2)
	s.set("size", Vector2(w, w * 1.5))
	s.set("depth", 0.012)
	s.set_meta("cell", cell)
	s.set_meta("from", from)
	s.add_to_group("a3_poster", true)

func change(n: Node, from := 0, until := 99) -> Node:
	n.set_meta("from", from)
	n.set_meta("until", until)
	n.add_to_group("a3_change", true)
	return n

func bar(x: float, y: float, z: float, yaw := 0.0, energy := 1.1, reach := 7.0, flicker := 0.0) -> void:
	p3("light_bar", Vector3(x, y, z), yaw)
	lamp(Vector3(x, y - 0.5, z), COLD, energy, reach, flicker)

func camera(pos: Vector3, yaw: float, name_ := "Eye") -> Node3D:
	return put(STREET + "security_camera", pos, yaw, name_)

## Janela rasgada na parede: peitoril, vidro e padieira (a padieira vem do vão de wall()).
func glazing(a: Vector3, b: Vector3, sill: float, top: float, m := WALL, t := 0.3) -> void:
	var along_x := absf(b.x - a.x) > absf(b.z - a.z)
	var half := Vector3(0, 0, t / 2) if along_x else Vector3(t / 2, 0, 0)
	var thin := half * 0.06
	if sill > 0.0:
		slab("Sill", a - half, b + half + Vector3(0, sill, 0), m)
	slab("Pane", a - thin + Vector3(0, sill, 0), b + thin + Vector3(0, top, 0), "window_glass")
	var n := maxi(1, int(a.distance_to(b) / 2.6))
	for i in range(1, n):
		var c := a.lerp(b, float(i) / n)
		slab("Mullion", c - half * 0.6 - half.normalized().cross(Vector3.UP).abs() * 0.04 + Vector3(0, sill, 0), c + half * 0.6 + half.normalized().cross(Vector3.UP).abs() * 0.04 + Vector3(0, top, 0), "steel_dark")

func person(name_: String, look: int, activity: int, pos: Vector3, yaw: float, props := {}) -> Node3D:
	var from: int = props.get("eli_from", 0)
	props.erase("eli_from")
	var w := add(name_, "outer_%d" % look, activity, pos, yaw, props)
	if from > 0:
		w.set_meta("from", from)
		w.add_to_group("a3_eli", true)
	return w

# ---------------------------------------------------------------- casca do edifício

func _shell() -> void:
	slab("Floor", Vector3(-22.3, -0.6, -32.3), Vector3(22.3, 0, 0.3), FLOOR)
	# paredes de fora
	wall("North", Vector3(-22.3, 0, -32), Vector3(22.3, 0, -32), 5.6, WALL, [[-4.5, 1.5, 3.2], [11.4, 13.6, 3.0]], 0.4)
	glazing(Vector3(-4.5, 0, -32), Vector3(1.5, 0, -32), 1.0, 3.2)
	wall("West", Vector3(-22.1, 0, -32), Vector3(-22.1, 0, 0), 5.6, WALL, [[-29, -20.5, 4.6]], 0.4)
	glazing(Vector3(-22.1, 0, -29), Vector3(-22.1, 0, -20.5), 2.0, 4.6)
	wall("East", Vector3(22.1, 0, -32), Vector3(22.1, 0, 0), 5.6, WALL, [[-11, -2.5, 3.2]], 0.4)
	glazing(Vector3(22.1, 0, -11), Vector3(22.1, 0, -2.5), 0.9, 3.2)
	wall("South", Vector3(-22.3, 0, 0), Vector3(22.3, 0, 0), 5.6, WALL, [[-20, -10, 2.7], [-3, 3, 3.3], [9.5, 20.5, 3.2]], 0.4)
	glazing(Vector3(-20, 0, 0), Vector3(-10, 0, 0), 1.3, 2.7); glazing(Vector3(9.5, 0, 0), Vector3(20.5, 0, 0), 0.9, 3.2)
	# paredes de dentro
	wall("CorridorN", Vector3(-22, 0, -17), Vector3(22, 0, -17), 5.6, WALL, [[-15, -12.8, 2.7], [-2.6, -1.0, 2.5], [11.4, 13.6, 3.0]], 0.3)
	wall("CorridorS", Vector3(-22, 0, -14), Vector3(22, 0, -14), 5.6, WALL, [[-15.9, -14.3, 2.5], [-6, 6, 3.7]], 0.3)
	wall("StationE", Vector3(-6, 0, -32), Vector3(-6, 0, -17), 5.6, WALL, [[-29.5, -20.5, 3.2]], 0.3)
	glazing(Vector3(-6, 0, -29.5), Vector3(-6, 0, -20.5), 0.9, 3.2)
	wall("LedgerW", Vector3(3, 0, -32), Vector3(3, 0, -17), 5.6, "wall_board_dark", [], 0.3)
	wall("AtriumW", Vector3(-8, 0, -14), Vector3(-8, 0, 0), 9.2, WALL, [], 0.3)
	wall("AtriumE", Vector3(8, 0, -14), Vector3(8, 0, 0), 9.2, WALL, [[-8.2, -6.0, 2.7]], 0.3)
	wall("AtriumTop", Vector3(-8, 5.6, -14), Vector3(8, 5.6, -14), 3.6, WALL, [], 0.3)
	wall("AtriumFront", Vector3(-8, 5.6, 0), Vector3(8, 5.6, 0), 3.6, WALL, [], 0.4)
	# tetos, com vigas à vista
	for c in [[-22, -32, -6, -17, HIGH], [3, -32, 22, -17, HIGH], [-6, -32, 3, -17, ROOF], [-22, -17, 22, -14, ROOF], [-22, -14, -8, 0, ROOF], [8, -14, 22, 0, ROOF], [-8, -14, 8, 0, 9.2]]:
		slab("Ceiling", Vector3(c[0], c[4], c[1]), Vector3(c[2], c[4] + 0.2, c[3]), "concrete_smooth")
	for z in [-29.0, -26.0, -23.0, -20.0]:
		slab("Beam", Vector3(-22, HIGH - 0.45, z - 0.2), Vector3(-6, HIGH, z + 0.2), WALL)
	for x in [-5.0, 0.0, 5.0]:
		slab("Beam", Vector3(x - 0.25, 8.4, -14), Vector3(x + 0.25, 9.2, 0), WALL)
	# o corpo de cima, em balanço sobre a praça
	for m in [[-24, -34, -8.3, 0.0], [8.3, -34, 24, 0.0], [-8.3, -34, 8.3, -14.3]]:
		slab("Mass", Vector3(m[0], 5.6, m[1]), Vector3(m[2], 9.4, m[3]), "tower")
	slab("Mass", Vector3(-26, 9.4, -36), Vector3(26, 11.0, 2.6), WALL)
	slab("Mass", Vector3(-24, 11.0, -34), Vector3(24, 22.0, 1.4), "tower")
	slab("Mass", Vector3(-26, 22.0, -36), Vector3(26, 24.5, 3.2), WALL)
	for x in [-23.4, -8.8, 8.8, 23.4]:
		slab("Fin", Vector3(x - 0.7, 0, 0.2), Vector3(x + 0.7, 26.0, 3.6), WALL)
	sign3(28, Vector3(0, 7.4, 0.24), 0.0, 7.0, 0.5)
	rain_block(Vector3(-26, 0, -36), Vector3(26, 11, 0.2)); rain_block(Vector3(-26, 9.0, 0), Vector3(26, 11, 3.2))
	for l in [[-16.0, 2.4], [16.0, 2.4], [0.0, 2.6]]:
		p3("light_bar", Vector3(l[0], 9.4, l[1] - 1.0)); lamp(Vector3(l[0], 7.6, l[1]), COLD, 1.6, 12.0)

# ---------------------------------------------------------------- sala de observação

func _station() -> void:
	p3("wall_screen", Vector3(-14, 2.75, -31.7))
	var q := QuadMesh.new(); q.size = Vector2(6.4, 3.6)
	mesh("MainScreen", q, Vector3(-14, 2.75, -31.56))
	var q2 := QuadMesh.new(); q2.size = Vector2(2.4, 1.8)
	for s in [["SideScreenL", -19.4], ["SideScreenR", -8.6]]:
		slab("ScreenBack", Vector3(s[1] - 1.3, 1.9, -31.8), Vector3(s[1] + 1.3, 3.9, -31.62), "panel_dark")
		mesh(s[0], q2, Vector3(s[1], 2.9, -31.6))
	var tag := sign3(13, Vector3(-14, 4.95, -31.75), 0.0, 1.3, 0.9); tag.name = "ScreenSign"
	lamp(Vector3(-14, 2.9, -28.6), Color(1.0, 0.86, 0.6), 1.0, 8.0, 0.02, "ScreenGlow")
	for i in 4:
		bar(-18.6 + (i % 2) * 9.2, HIGH - 0.45, -26.0 + (i / 2) * 6.0, 0.0, 0.75, 7.5)
	bar(-14, HIGH, -18.4, 0.0, 0.7, 6.0)
	# três filas de consolas viradas para o ecrã
	var k := 0
	for row in [[-27.6, [-19.6, -17.2, -10.8, -8.4]], [-24.0, [-18.6, -9.4]], [-20.6, [-19.6, -8.4]]]:
		for x in row[1]:
			p3("console_%d" % (k % 2), Vector3(x, 0, row[0]))
			put(OFFICE + "office_chair", Vector3(x, 0, row[0] + 0.95), 0.0)
			k += 1
	var desk := interactive(A3 + "console.gd", "Console", Vector3(-14, 0, -24.4), 0.0, Vector3(1.9, 1.5, 0.95))
	var keep := here; here = desk
	p3("console_0", Vector3.ZERO)
	var c412 := sign3(15, Vector3(0, 0.45, 0.16), 0.0, 0.5); c412.set("depth", 0.02)
	lamp(Vector3(0, 1.7, 0.7), CYAN, 0.6, 2.6, 0.0, "DeskGlow")
	sound(desk, "Click", "res://audio/act3/button.wav", Vector3(0, 1, 0), -4.0, 8.0, false)
	here = keep
	put(OFFICE + "office_chair", Vector3(-12.7, 0, -23.2), 0.9)
	put(OFFICE + "water_cooler", Vector3(-21.4, 0, -18.4), HALF); put(OFFICE + "filing_cabinet", Vector3(-21.5, 0, -31.0), HALF); put(OFFICE + "filing_cabinet", Vector3(-21.5, 0, -30.3), HALF)
	put(OFFICE + "whiteboard_1", Vector3(-9.6, 0, -17.6), PI)
	p3("ledger_rack", Vector3(-6.75, 0, -31.2)); p3("ledger_rack", Vector3(-20.4, 0, -31.2))
	for i in 5:
		put(OFFICE + "filing_cabinet", Vector3(-21.55, 0, -28.4 + i * 1.6), HALF)
	put(OFFICE + "kitchen_counter", Vector3(-7.4, 0, -17.6), PI); put(OFFICE + "coffee_machine", Vector3(-7.7, 0.92, -17.55), PI); put(OFFICE + "plant_tall", Vector3(-10.8, 0, -18.0)); put(OFFICE + "plant_tall", Vector3(-17.8, 0, -18.0))
	put(OFFICE + "conference_table", Vector3(-14, 0, -30.0), 0.0); put(OFFICE + "tv_cabinet", Vector3(-20.6, 0, -29.7), HALF)
	poster3(0, Vector3(-11.4, 2.0, -17.17), PI, 1.0); poster3(3, Vector3(-16.6, 2.0, -17.17), PI, 1.0); poster3(2, Vector3(-18.6, 2.0, -17.17), PI, 1.0)
	sign3(14, Vector3(-13.9, 3.4, -17.17), PI, 1.3, 0.6)
	var clock := digital("Clock", Vector3(-14, 4.45, -17.2), PI, 0.34)
	clock.set("glow", 2.0)
	p3("loudspeaker", Vector3(-21.88, 3.0, -19.4), HALF); p3("loudspeaker", Vector3(-6.17, 3.9, -19.4), -HALF)
	# a câmara que aponta para a sala: está por cima do ecrã, no meio
	camera(Vector3(-11.6, 5.0, -31.7), 0.0, "Eye")
	sound(here, "Voice", "res://audio/act3/pa_voice.wav", Vector3(-14, 4.0, -29), -3.0, 26.0, false)
	sound(here, "Hum", "res://audio/act3/station_loop.wav", Vector3(-14, 2.5, -27), -10.0, 24.0)
	var live := Node3D.new(); live.name = "Live"; live.set_script(load(S + "live_wall.gd")); here.add_child(live)
	live.set("active_area", AABB(Vector3(-23, -1, -33), Vector3(18, 7, 17))); live.process_mode = Node.PROCESS_MODE_DISABLED
	_feed()
	people = group(here, "People"); view = 30.0
	var ops := [[-19.6, -27.6, 0, 1], [-17.2, -27.6, 1, 2], [-10.8, -27.6, 4, 1], [-8.4, -27.6, 7, 3], [-18.6, -24.0, 9, 2], [-9.4, -24.0, 3, 3], [-19.6, -20.6, 2, 4], [-8.4, -20.6, 1, 2]]
	var said := [["O 331 está a lavar os dentes. Daqui a pouco pára.", "Não converse. Eles ouvem a pausa."], ["O meu é uma rapariga da lavandaria. Dobra sempre a mesma camisa.", "Às vezes acho que ela dobra para mim."], ["Se ele se virar para a câmara, eu desvio os olhos. É mais educado."], ["Tenho o turno todo. Desde quando? Desde sempre às seis e nove."],
		["O seu ecrã é o melhor. O 412 faz coisas.", "Um colega contou-me que o 412 uma vez escolheu."], ["Escreva tudo. Se não escrever, eles não chegam a fazer."], ["Já reparou que ninguém entra de turno? Só saímos."], ["Trinta e oito segundos de chuva. Trinta e oito minutos de turno. Trinta e oito quê, de si?"]]
	for i in ops.size():
		var o: Array = ops[i]
		person("Operator%d" % i, o[2], A.TYPE, Vector3(o[0], 0, o[1] + 0.93), 0.0, {"who": "Operador", "seat_height": 0.48, "work_at": Vector3(o[0], 0.8, o[1] + 0.26), "look_at": Vector3(o[0], 1.2, o[1] - 0.3), "seed_offset": 1.0 if i < 4 else 2.0, "lines": said[i], "eli_from": o[3]})
	person("Runner", 5, A.BROWSE, Vector3(-15, 0, -22), 0, {"who": "Estafeta", "held": H.FOLDER, "stops": [[Vector3(-13.9, 0, -18.4)], [Vector3(-16.2, 0, -22.2), Vector3(-18.6, 1, -23), 3.0], [Vector3(-16.0, 0, -29.6), Vector3(-17.2, 1, -28), 3.0], [Vector3(-11.8, 0, -29.6), Vector3(-10.8, 1, -28), 3.0], [Vector3(-11.6, 0, -22.2), Vector3(-9.4, 1, -23), 3.0]],
		"lines": ["Pastas do dia. São as de ontem com a data riscada."]})
	person("Reader", 8, A.STAND, Vector3(-20.9, 0, -22.4), HALF, {"who": "Inspetora", "held": H.FOLDER, "look_at": Vector3(-24, 3, -23), "eli_from": 3, "lines": ["Está a ver aquela torre? Há lá uma janela igual a esta. Há lá alguém como eu.", "Eu aceno. Ela só acena depois."]})

func digital(name_: String, pos: Vector3, yaw: float, h: float) -> Node3D:
	var c := Node3D.new()
	c.name = name_
	c.set_script(load("res://scripts/clocks/digital_clock.gd"))
	c.set("digit_height", h)
	here.add_child(c, true)
	c.position = pos
	c.rotation.y = yaw
	slab("ClockBack", pos + Vector3(-h * 1.7, -h * 0.85, -0.03) + Vector3(sin(yaw), 0, cos(yaw)) * -0.04, pos + Vector3(h * 1.7, h * 0.85, 0.03) + Vector3(sin(yaw), 0, cos(yaw)) * -0.04, "panel_dark")
	return c

## A avenida de Vesper em miniatura de cenário, num mundo só dela, para o ecrã da sala.
func _feed() -> void:
	var keep := here
	var vp := SubViewport.new()
	vp.name = "Feed"
	vp.set_script(load(A3 + "feed.gd"))
	vp.own_world_3d = true
	vp.size = Vector2i(512, 288)
	here.add_child(vp)
	var w := Node3D.new(); w.name = "World"; vp.add_child(w)
	var we := WorldEnvironment.new(); we.name = "Air"
	var e: Environment = load("res://environments/vesper_dusk.tres").duplicate()
	e.volumetric_fog_enabled = false; e.ssao_enabled = false; e.fog_density = 0.008
	we.environment = e; w.add_child(we)
	var sun := DirectionalLight3D.new(); sun.name = "Dusk"; sun.rotation = Vector3(-0.9, 0.6, 0); sun.light_energy = 0.35; sun.light_color = Color(1, 0.8, 0.5); w.add_child(sun)
	here = w
	slab("Road", Vector3(-4, -1, -70), Vector3(4, 0, 30), "street_asphalt_wet")
	for sx in [-1, 1]:
		slab("Walk", Vector3(4 if sx > 0 else -7, -1, -70), Vector3(7 if sx > 0 else -4, 0.15, 30), "street_pavement")
		for i in 6:
			building("B%d%d" % [sx + 1, i], Vector3(sx * 7, 0.15, -62 + i * 16), -sx * HALF, 15.5, 9 + rng.randi() % 6, 6, ["wall_brick", "wall_mixed_brick", "wall_stacked_brick"][i % 3], ["facade_window", "facade_window_tall"][i % 2])
	for z in [-48.0, -32.0, -16.0, 0.0, 14.0]:
		put(STREET + "street_lamp", Vector3(4.4, 0.15, z), PI); put(STREET + "street_lamp", Vector3(-4.4, 0.15, z - 8.0))
	var eli := Node3D.new(); eli.name = "Subject"; eli.set_script(load("res://scripts/humanoid.gd")); eli.set("look", load("res://characters/looks/eli.tres")); w.add_child(eli); eli.position = Vector3(5.6, 0.15, 6)
	var cam := Camera3D.new(); cam.name = "Camera"; cam.fov = 46; cam.current = true; w.add_child(cam); cam.position = Vector3(3.4, 5.6, -10)
	var sc: Array[NodePath] = [NodePath("../MainScreen"), NodePath("../SideScreenL"), NodePath("../SideScreenR")]
	vp.set("screens", sc); vp.set("active_area", AABB(Vector3(-23, -1, -33), Vector3(30, 7, 20)))
	here = keep

# ---------------------------------------------------------------- corredor

func _corridor() -> void:
	for i in 7:
		bar(-19.5 + i * 6.5, ROOF, -15.5, 0.0, 0.85, 5.5, 0.04 if i == 5 else 0.0)
	sign3(0, Vector3(-13.9, 3.15, -16.83), 0.0, 1.7, 0.35); sign3(4, Vector3(-1.8, 2.95, -16.83), 0.0, 1.5, 0.35); sign3(1, Vector3(12.5, 3.45, -16.83), 0.0, 1.5, 0.35); sign3(3, Vector3(-15.1, 2.95, -14.17), PI, 1.5, 0.35)
	sign3(8, Vector3(-9.5, 2.3, -16.83), 0.0, 1.3); sign3(9, Vector3(8.0, 2.3, -16.83), 0.0, 1.3); sign3(11, Vector3(-7.2, 2.3, -14.17), PI, 1.3)
	poster3(0, Vector3(5.6, 1.9, -16.83), 0.0, 1.0); poster3(1, Vector3(-18.4, 1.9, -16.83), 0.0, 1.0); poster3(2, Vector3(16.4, 1.9, -16.83), 0.0, 1.0, 2); poster3(3, Vector3(10.0, 1.9, -14.17), PI, 1.0, 1); poster3(1, Vector3(-10.4, 1.9, -14.17), PI, 1.0, 2)
	p3("bench", Vector3(-20.9, 0, -15.5), HALF); change(p3("bench", Vector3(20.9, 0, -15.5), HALF), 0, 1)
	camera(Vector3(-21.7, 3.4, -15.5), HALF, "EyeW"); camera(Vector3(21.7, 3.4, -15.5), -HALF, "EyeE")
	p3("loudspeaker", Vector3(9.2, 2.9, -16.83)); p3("loudspeaker", Vector3(-6.9, 2.9, -16.83))
	put(OFFICE + "filing_cabinet", Vector3(18.4, 0, -14.5), PI); put(OFFICE + "filing_cabinet", Vector3(19.1, 0, -14.5), PI); p3("tray_stack", Vector3(17.2, 0, -14.6), PI)
	# a porta a mais: aparece no topo do corredor depois da primeira sincronização
	var extra := group(here, "ExtraDoor"); var keep := here; here = extra
	change(extra, 1)
	put("res://scenes/props/room/door_wood", Vector3(21.86, 0, -15.0), 0.0)
	sign3(31, Vector3(21.86, 2.5, -15.5), -HALF, 0.7); lamp(Vector3(21.5, 0.25, -15.5), WARM, 1.2, 3.0)
	interactive(S + "seam_door.gd", "Knock", Vector3(21.6, 0, -15.5), -HALF, Vector3(1.2, 2.2, 0.3), {"open_prompt": "Bater à porta", "locked_text": "(Do outro lado, alguém bate também. O mesmo número de vezes.)"})
	here = keep
	people = group(here, "People"); view = 34.0
	person("Trolley", 1, A.BROWSE, Vector3(10, 0, -15.5), 0, {"who": "Contínua", "held": H.BOX, "speed": 1.0, "stops": [[Vector3(16, 0, -15.9), Vector3(17.2, 1, -14.6), 2.0], [Vector3(-19, 0, -15.9), Vector3(-20, 1, -15.5), 2.0]], "talk_time": 3.4, "lines": ["Boa noite, operador. Cuidado com o degrau.", "Boa noite, operador. Cuidado com o degrau.", "Boa noite, operador. Não há degrau nenhum."], "eli_from": 4})
	person("Pacer", 4, A.WALK, Vector3(0, 0, -15.1), 0, {"who": "Supervisor de piso", "held": H.FOLDER, "route": PackedVector3Array([Vector3(-18, 0, -15.0), Vector3(19, 0, -15.0)]), "wait_time": 2.0, "eli_from": 3, "lines": ["Duzentos e doze passos para lá. Duzentos e doze para cá.", "O senhor deu duzentos e onze. Volte atrás e dê o que falta."]})
	person("Mopper", 9, A.MOP, Vector3(3.4, 0, -14.9), 0.4, {"who": "Limpeza", "held": H.MOP, "lines": ["Limpo as pegadas de quem ainda não passou.", "As suas são as que custam mais a sair."]})

# ---------------------------------------------------------------- gabinete do Aurel

func _office() -> void:
	slab("Carpet", Vector3(-4.6, 0, -30.2), Vector3(1.6, 0.015, -23.4), "carpet")
	slab("DeskTop", Vector3(-2.7, 0.7, -27.45), Vector3(-0.3, 0.765, -26.55), "panel_dark")
	for x in [-2.6, -0.6]:
		slab("DeskLeg", Vector3(x, 0, -27.35), Vector3(x + 0.2, 0.7, -26.65), WALL)
	put(OFFICE + "crt_monitor_3", Vector3(-0.7, 0.76, -26.9), PI + 0.3); put(OFFICE + "keyboard", Vector3(-0.8, 0.77, -27.25), PI)
	p3("script_folder", Vector3(-1.75, 0.765, -27.2), PI); p3("alarm_clock", Vector3(-2.3, 0.765, -26.9), PI - 0.25)
	put(OFFICE + "office_chair", Vector3(-1.5, 0, -27.95), PI, "AurelChair")
	put(OFFICE + "armchair", Vector3(-2.8, 0, -24.0), 0.0); put(OFFICE + "armchair", Vector3(-0.3, 0, -24.0), 0.0); put(OFFICE + "coffee_table", Vector3(-1.55, 0, -22.4), 0.0)
	put(OFFICE + "bookshelf", Vector3(2.62, 0, -30.4), -HALF); put(OFFICE + "bookshelf", Vector3(2.62, 0, -29.2), -HALF); put(OFFICE + "filing_cabinet", Vector3(2.5, 0, -27.8), -HALF); put(OFFICE + "filing_cabinet", Vector3(2.5, 0, -27.1), -HALF); put(OFFICE + "plant_tall", Vector3(2.3, 0, -18.2)); put(OFFICE + "floor_lamp", Vector3(-5.2, 0, -31.2)); put(OFFICE + "tv_cabinet", Vector3(2.45, 0, -22.4), -HALF)
	put(OFFICE + "wastebasket", Vector3(-0.2, 0, -27.7))
	bar(-1.5, ROOF, -26.0, 0.0, 0.7, 6.5); bar(-1.5, ROOF, -20.0, 0.0, 0.6, 6.0); lamp(Vector3(-5.0, 1.7, -30.9), WARM, 0.8, 4.0)
	poster3(2, Vector3(2.83, 1.9, -25.0), -HALF, 0.9, 2); poster3(0, Vector3(-4.4, 1.9, -17.17), PI, 0.9, 1)
	var wc := Node3D.new(); wc.name = "WallClock"; wc.set_script(load("res://scripts/clocks/analog_clock.gd")); wc.set("radius", 0.26); here.add_child(wc); wc.position = Vector3(1.2, 2.7, -17.2); wc.rotation.y = PI
	camera(Vector3(2.7, 3.4, -31.6), -0.7, "Eye")
	note("Note_Dilation", Vector3(-1.62, 0.445, -22.4), 0.2, "Para o operador que vier a seguir\n\n1 dia em Vesper = 38 minutos de Cidade Exterior.\n38 minutos nossos = cerca de 63 anos na pilha.\n\nO sujeito do turno já deu 412 voltas.\n\nNão fazer esta conta em voz alta ao pé dele.\nNão fazer esta conta.", "note_dilation", 0.0, "Ler a folha")
	note("Note_Script", Vector3(-1.3, 0.77, -26.62), PI - 0.2, "GUIÃO DO SUPERVISOR\n(ler devagar, olhar em frente)\n\n1. Bom dia, Eli. Não olhe já para trás.\n2. Vesper é uma experiência comportamental. (virar a página)\n3. O senhor ofereceu-se.\n4. Se ele perguntar quem escreveu isto, passar à página seguinte.\n\n(Na margem, à mão, com a tua letra:)\nEu também perguntei.", "note_script", 0.0, "Ler o guião")
	people = here; view = 26.0
	var common := {"script_path": A3 + "aurel.gd", "who": "Aurel", "talk_time": 5.0, "other_look": load("res://characters/looks/eli.tres")}
	var a := common.duplicate(); a.merge({"held": H.PAPER, "seat_height": 0.48, "look_at": Vector3(-1.6, 1.4, -20)})
	add("Aurel", "office_supervisor", A.READ, Vector3(-1.5, 0, -27.95), PI, a)
	var b := common.duplicate(); b.merge({"look_at": Vector3(-2.5, 1.6, -40)})
	add("AurelStanding", "office_supervisor", A.STAND, Vector3(-2.9, 0, -31.0), 0.0, b)
	interactive(S + "seam_door.gd", "Chair", Vector3(-1.5, 0, -27.95), PI, Vector3(0.7, 1.1, 0.7), {"open_prompt": "Sentar-te na cadeira do Aurel"})

# ---------------------------------------------------------------- Ledger

func _ledger() -> void:
	slab("DarkFloor", Vector3(3.15, 0, -31.8), Vector3(21.9, 0.01, -17.15), "panel_dark")
	for w in [[Vector3(3.16, 0, -31.8), Vector3(3.2, HIGH, -17.15)], [Vector3(21.86, 0, -31.8), Vector3(21.9, HIGH, -17.15)], [Vector3(3.15, 0, -31.8), Vector3(11.3, HIGH, -31.76)], [Vector3(13.7, 0, -31.8), Vector3(21.9, HIGH, -31.76)], [Vector3(11.3, 3.2, -31.8), Vector3(13.7, HIGH, -31.76)]]:
		slab("Lining", w[0], w[1], "wall_board_dark")
	var i := 0
	for z in [-19.6, -22.4, -25.2, -28.0, -30.6]:
		for x in [4.2, 5.2, 6.2, 7.2, 8.2, 9.2, 15.8, 16.8, 17.8, 18.8, 19.8, 20.8]:
			p3("ledger_rack", Vector3(x, 0, z), 0.0); i += 1
	for z in [-18.2, -21.0, -23.8, -26.6, -29.3]:
		lamp(Vector3(7.0, 2.6, z), CYAN, 0.6, 5.0); lamp(Vector3(18.2, 2.6, z), CYAN, 0.6, 5.0, 0.02 if z < -28 else 0.0)
	for z in [-19.0, -23.0]:
		p3("light_bar", Vector3(12.5, HIGH, z), HALF)
		lamp(Vector3(12.5, 4.4, z), COLD, 0.8, 7.0)
	active_at("terminal", A3 + "terminal.gd", "Terminal", Vector3(12.5, 0.01, -26.4), 0.0)
	lamp(Vector3(12.5, 1.9, -25.4), CYAN, 0.9, 3.4)
	# a porta L1
	p3("slab_frame", Vector3(12.5, 0, -31.7)); active_at("slab_door", A3 + "slab_door.gd", "DoorL1", Vector3(12.5, 0.01, -31.62), 0.0, {"open_prompt": "L1", "signal_only": true, "slide": Vector3(0, -3.1, 0), "seconds": 2.6})
	sound(here.get_node("DoorL1"), "Slide", "res://audio/act3/door_slab.wav", Vector3(0, 1.5, 0.4), 2.0, 24.0, false)
	var l1 := sign3(6, Vector3(0, 2.1, 0.125), 0.0, 1.3); here.remove_child(l1); here.get_node("DoorL1").add_child(l1); l1.position = Vector3(0, 2.1, 0.13)
	slab("Beyond", Vector3(11.3, 0, -33.4), Vector3(13.7, 3.2, -33.3), "void"); slab("BeyondSide", Vector3(11.2, 0, -33.4), Vector3(11.35, 3.2, -31.9), "void"); slab("BeyondSide", Vector3(13.65, 0, -33.4), Vector3(13.8, 3.2, -31.9), "void"); slab("BeyondTop", Vector3(11.2, 3.0, -33.4), Vector3(13.8, 3.2, -31.9), "void"); slab("BeyondFloor", Vector3(11.2, -0.4, -33.4), Vector3(13.8, 0, -32), "void")
	lamp(Vector3(12.5, 3.6, -30.4), RED, 1.0, 5.0)
	camera(Vector3(15.4, 4.2, -31.6), -0.3, "EyeA"); camera(Vector3(9.6, 4.2, -31.6), 0.3, "EyeB")
	# a entrada, com crachá
	active_at("slab_door", A3 + "slab_door.gd", "Entrance", Vector3(12.5, 0, -17.32), 0.0, {"needs_flag": "badge_87", "open_prompt": "Ledger", "locked_text": "Só com crachá. O leitor pisca 412 e apaga-se."})
	sound(here.get_node("Entrance"), "Slide", "res://audio/act3/door_slab.wav", Vector3(0, 1.5, 0.4), 0.0, 22.0, false)
	p3("slab_frame", Vector3(12.5, 0, -16.98)); slab("Reader", Vector3(14.0, 1.15, -16.85), Vector3(14.2, 1.45, -16.78), "panel_dark"); slab("ReaderLight", Vector3(14.06, 1.36, -16.78), Vector3(14.14, 1.4, -16.77), "light_red")
	sound(here, "Hum", "res://audio/act3/ledger_loop.wav", Vector3(12.5, 2, -25), -4.0, 26.0)
	people = group(here, "People"); view = 24.0
	person("Keeper1", 8, A.FILE, Vector3(9.2, 0, -27.0), 0.0, {"who": "Arquivista", "work_at": Vector3(9.2, 1.15, -27.5), "look_at": Vector3(9.2, 1.2, -28), "lines": ["Está tudo aqui. O que fez, o que vai fazer. A diferença são trinta e oito segundos.", "Procurei a minha gaveta. Tem o seu nome."], "eli_from": 1})
	person("Keeper2", 3, A.READ, Vector3(16.8, 0, -23.8), HALF, {"who": "Arquivista", "held": H.PAPER, "look_at": Vector3(12, 1.5, -24), "lines": ["Originais: zero. Já conferi. Volto a conferir todos os dias.", "Alguém tinha de estar a ver isto. Não diz quem."], "eli_from": 2})
	person("Keeper3", 6, A.BROWSE, Vector3(18, 0, -21), 0, {"who": "Técnico", "held": H.BOX, "stops": [[Vector3(14.4, 0, -21.0)], [Vector3(19.8, 0, -21.0), Vector3(19.8, 1, -22), 5.0], [Vector3(16.6, 0, -21.0), Vector3(16.6, 1, -19), 5.0]], "lines": ["Troco a luz vermelha pela azul. Outra fica vermelha. É alguém a acordar."], "eli_from": 2})

func active_at(name_: String, script: String, as_name: String, pos: Vector3, yaw: float, props := {}) -> Node3D:
	var n := p3(name_, pos, yaw, as_name)
	n.set_script(load(script))
	for k in props:
		n.set(k, props[k])
	return n

# ---------------------------------------------------------------- dormitórios

func bunk(x: float, z: float, yaw: float, number := -1) -> void:
	p3("bunk", Vector3(x, 0, z), yaw)
	var head := Vector3(sin(yaw), 0, cos(yaw))
	var wall_x := x + head.x * 1.32
	slab("Shelf", Vector3(wall_x - 0.14, 0.72, z - 0.75), Vector3(wall_x + 0.14, 0.78, z - 0.55), "concrete_smooth")
	p3("alarm_clock", Vector3(wall_x, 0.78, z - 0.65), yaw + PI)
	if number >= 0:
		sign3(number, Vector3(x - head.x * 1.15, 1.75, z), yaw + PI, 0.5)

func sleeper(name_: String, look: int, x: float, z: float, yaw: float, top := false, lines := [], from := 0) -> void:
	var y := 1.15 if top else 0.0
	p3("bunk_blanket", Vector3(x, y, z), yaw)
	person(name_, look, A.LIE, Vector3(x, y, z), yaw, {"who": "Operador a dormir", "seat_height": 0.5, "seed_offset": 1.0, "lines": lines, "eli_from": from})

func _dorm() -> void:
	for i in 3:
		bar(-15, ROOF, -11.6 + i * 4.4, HALF, 0.55, 6.5, 0.03 if i == 1 else 0.0)
	for i in 5:
		bunk(-20.6, -12.2 + i * 2.5, -HALF)
	for i in 4:
		bunk(-9.5, -9.7 + i * 2.5, HALF, [-1, -1, 25, -1][i])
	sleeper("Sleep1", 0, -20.6, -12.2, -HALF, false, ["(Diz, a dormir: «...e para amanhã, chuva.»)"], 1); sleeper("Sleep2", 4, -20.6, -9.7, -HALF, true, ["(Respira ao mesmo tempo que os outros.)"], 2); sleeper("Sleep3", 2, -20.6, -4.7, -HALF, false, ["(Tem os olhos abertos. Está a dormir.)"], 2)
	sleeper("Sleep4", 6, -9.5, -9.7, HALF, false, ["(Mexe a mão como quem carrega num botão.)"], 1); sleeper("Sleep5", 7, -9.5, -4.7, HALF, true, ["(Sussurra o teu nome. O outro.)"], 3)
	p3("lockers_0", Vector3(-19.8, 0, -13.62)); p3("lockers_0", Vector3(-18.0, 0, -13.62)); p3("lockers_1", Vector3(-12.6, 0, -13.62)); p3("lockers_0", Vector3(-10.85, 0, -13.62))
	sign3(24, Vector3(-12.81, 2.17, -13.4), 0.0, 0.42)
	active_at("badge", S + "seam_door.gd", "Badge", Vector3(-12.72, 1.3, -13.42), 0.0, {"open_prompt": "Levar o crachá"})
	lamp(Vector3(-12.8, 1.7, -12.9), COLD, 0.5, 1.8)
	# a tua cama
	var bed := interactive(S + "seam_door.gd", "Bed412", Vector3(-9.5, 0, -2.2), HALF, Vector3(1.04, 0.66, 2.06), {"open_prompt": "Deitar-te"})
	var tag := sign3(15, Vector3.ZERO, 0.0, 0.5); here.remove_child(tag); bed.add_child(tag); tag.position = Vector3(0, 1.75, -1.15); tag.rotation.y = PI
	lamp(Vector3(-10.6, 1.6, -2.2), WARM, 0.5, 2.4)
	for z in [-9.0, -4.6]:
		p3("bench", Vector3(-15, 0, z), HALF)
	put(OFFICE + "bath_sinks", Vector3(-15.0, 0, -0.55), PI); put(OFFICE + "bath_sinks", Vector3(-17.4, 0, -0.55), PI); put(OFFICE + "bath_sinks", Vector3(-12.6, 0, -0.55), PI)
	put(SHOPS + "folding_table", Vector3(-17.4, 0, -9.6), HALF); put(SHOPS + "laundry_basket", Vector3(-17.4, 0, -11.2)); put(SHOPS + "laundry_basket", Vector3(-18.7, 0, -6.0)); put(SHOPS + "laundry_basket", Vector3(-12.2, 0, -7.0)); put(SHOPS + "folding_table", Vector3(-12.6, 0, -9.6), HALF)
	put(OFFICE + "water_cooler", Vector3(-8.5, 0, -11.9), -HALF);
	poster3(1, Vector3(-16.9, 1.9, -13.83), 0.0, 0.8); poster3(1, Vector3(-21.88, 1.8, -7.3), HALF, 0.7, 2); poster3(3, Vector3(-8.17, 1.9, -12.3), -HALF, 0.8)
	camera(Vector3(-21.8, 3.4, -13.6), 0.8, "Eye"); p3("loudspeaker", Vector3(-8.17, 3.2, -11.2), -HALF)
	digital("Clock", Vector3(-15.1, 3.2, -13.82), 0.0, 0.2)
	# a cama 413 aparece depois da primeira sincronização; Mara deixou lá um papel
	var more := group(here, "Bed413"); var keep := here; here = more; change(more, 1)
	p3("bunk", Vector3(-15, 0, -6.8), 0.0); sign3(26, Vector3(-15, 1.75, -7.95), PI, 0.5)
	note("Note_Mara5", Vector3(-15.2, 0.56, -7.4), 0.4, "Eli,\n\nHá aqui uma cama feita e ainda não é para ti. Não durmas em nenhuma.\nNesta cidade não me deixam entrar, mas a chuva é a mesma, e por isso eu também cá estou, um bocadinho.\nSe eles te disserem que te ofereceste, pergunta-lhes a que horas.\nEu lembro-me de ti de antes. Não sei de qual antes.\n\n- M.", "mara_note_5")
	here = keep
	people = group(here, "Awake"); view = 26.0
	person("Dresser", 9, A.STAND, Vector3(-17.6, 0, -12.7), 0.0, {"who": "Operador", "look_at": Vector3(-18, 1.5, -14), "lines": ["Visto-me, trabalho trinta e oito minutos, dispo-me. O resto não me lembro de haver."], "eli_from": 1})
	person("Sitter", 3, A.LOUNGE, Vector3(-15.0, 0, -4.2), HALF, {"who": "Operadora", "held": H.MUG, "seat_height": 0.46, "lines": ["Sonhei com uma avenida. Havia um café. Não me deixaram pagar.", "O senhor também sonha com chuva? Aqui só há essa."], "eli_from": 3})
	person("Folder", 1, A.FOLD, Vector3(-19.2, 0, -7.2), HALF, {"who": "Operadora", "held": H.CLOTH, "work_at": Vector3(-19.75, 0.72, -7.2), "look_at": Vector3(-20, 0.7, -7.2), "lines": ["O canto do lençol dobra-se assim. Se ficar mal, a noite recomeça."], "eli_from": 2})

# ---------------------------------------------------------------- átrio

func _atrium() -> void:
	p3("plaque", Vector3(-7.84, 2.0, -7.0), HALF)
	for z in [-7.6, -6.4]:
		slab("PlaqueLight", Vector3(-7.6, 0.0, z - 0.1), Vector3(-7.4, 0.12, z + 0.1), "light_strip")
	lamp(Vector3(-6.8, 1.0, -7.0), WARM, 0.9, 3.6)
	put(OFFICE + "reception_desk", Vector3(4.4, 0, -9.4), -HALF); put(OFFICE + "office_chair", Vector3(5.4, 0, -9.4), HALF); put(OFFICE + "crt_monitor_0", Vector3(4.5, 0.8, -8.6), HALF)
	for i in 4:
		p3("turnstile", Vector3(-2.3 + i * 1.5, 0, -2.4))
	p3("bench", Vector3(-7.0, 0, -11.4), HALF); p3("bench", Vector3(-7.0, 0, -2.6), HALF); p3("cube_tree", Vector3(-6.4, 0, -13.0 + 0.4)); p3("cube_tree", Vector3(6.6, 0, -1.4)); p3("bench", Vector3(7.2, 0, -4.2), HALF)
	var clock := Node3D.new(); clock.name = "GreatClock"; clock.set_script(load("res://scripts/clocks/analog_clock.gd")); clock.set("radius", 1.15); here.add_child(clock); clock.position = Vector3(0, 6.6, -13.8)
	sign3(16, Vector3(7.83, 5.4, -7.1), -HALF, 3.4, 0.4); sign3(2, Vector3(7.83, 3.15, -7.1), -HALF, 1.5, 0.35); sign3(22, Vector3(0, 3.75, -0.22), PI, 1.5, 0.5); sign3(9, Vector3(-7.83, 3.1, -11.6), HALF, 1.4)
	for x in [-2.5, 2.5]:
		p3("light_bar", Vector3(x, 9.2, -7.0), HALF); p3("light_bar", Vector3(x, 9.2, -11.0), HALF); p3("light_bar", Vector3(x, 9.2, -3.0), HALF)
	lamp(Vector3(0, 7.6, -7), COLD, 2.2, 13.0); lamp(Vector3(0, 3.4, -3.0), COLD, 0.9, 7.0); lamp(Vector3(0, 3.4, -11.0), COLD, 0.9, 7.0)
	poster3(0, Vector3(-7.83, 5.6, -7.0), HALF, 2.6, 2)
	camera(Vector3(-7.7, 4.6, -13.6), 0.8, "EyeA"); camera(Vector3(7.7, 4.6, -0.5), PI + 0.8, "EyeB")
	p3("loudspeaker", Vector3(7.83, 2.6, -12.4), -HALF)
	for z in [-10.6, -8.2]:
		put(SHOPS + "waiting_chairs", Vector3(0.6, 0, z), -HALF)
	put(SHOPS + "magazine_rack", Vector3(7.5, 0, -10.9), -HALF); put(OFFICE + "vending_machine", Vector3(7.4, 0, -12.9), -HALF); put(OFFICE + "water_cooler", Vector3(-7.5, 0, -9.6), HALF); p3("kiosk", Vector3(-5.2, 0, -1.4), PI); put(OFFICE + "plant_tall", Vector3(3.3, 0, -11.6))
	# no terceiro dia, o quarto do Eli está no meio do átrio
	var room := group(here, "EliRoom"); var keep := here; here = room; change(room, 3)
	put(PROPS_F + "bed", Vector3(-3.4, 0, -6.6), HALF); put(PROPS_F + "nightstand", Vector3(-4.6, 0, -5.2), HALF); put(PROPS_F + "table_lamp", Vector3(-4.6, 0.62, -5.2)); put("res://scenes/props/room/wardrobe_90s", Vector3(-6.4, 0, -4.6), HALF); put(PROPS_F + "desk", Vector3(0.6, 0, -5.8), 0.0)
	lamp(Vector3(-4.6, 1.5, -5.2), WARM, 1.6, 5.0)
	here = keep
	people = group(here, "People"); view = 34.0
	person("Reception", 7, A.TYPE, Vector3(5.35, 0, -9.4), HALF, {"who": "Receção", "seat_height": 0.48, "work_at": Vector3(4.75, 0.82, -9.2), "look_at": Vector3(4.5, 1.2, -8.7), "eli_from": 4, "lines": ["Bem-vindo à Cidade Exterior. Exterior a quê? Não vem no formulário.", "Assinou a entrada ontem. E anteontem. A assinatura é que vai ficando mais nova.", "%USER%? Não. Aqui diz Marsh. Desculpe, estava a ler a linha de cima."]})
	for i in 3: # entram três pessoas, sempre três, sempre no mesmo passo
		person("Trio%d" % i, [0, 4, 6][i], A.BROWSE, Vector3(-1.5 + i * 1.5, 0, 6), 0, {"who": "Operador", "held": [H.FOLDER, H.NONE, H.BOX][i], "speed": 1.1, "seed_offset": 3.0, "eli_from": 2 + i % 2, "stops": [[Vector3(-1.55 + i * 1.5, 0, 9.0)], [Vector3(-1.55 + i * 1.5, 0, -5.0)], [Vector3(-1.5 + i * 1.5, 0, -12.6), Vector3(-1.5 + i * 1.5, 1.5, -20), 4.0], [Vector3(-1.55 + i * 1.5, 0, -5.0)]],
			"lines": [["Entramos os três. Saímos os três. Nunca contámos melhor do que isso."], ["Não pare entre nós. Fica-se com a voz de outro."], ["Hoje éramos para ser quatro."]][i]})
	person("Guard", 9, A.STAND, Vector3(3.6, 0, -1.2), PI, {"who": "Guarda", "look_at": Vector3(0, 1.6, 6), "lines": ["Pode sair. A praça é grande e acaba.", "Quem sai volta sempre pela mesma porta, a dizer que não chegou a sair."], "eli_from": 3})
	person("Waiting1", 1, A.READ, Vector3(0.6, 0, -10.6), -HALF, {"who": "Mulher à espera", "held": H.PAPER, "seat_height": 0.465, "lines": ["Tenho a senha 413. Ainda não começaram a chamar por essa."], "eli_from": 2})
	person("Waiting2", 8, A.LOUNGE, Vector3(0.6, 0, -8.2), -HALF, {"who": "Mulher à espera", "seat_height": 0.465, "lines": ["Venho entregar uma reclamação. Já a entreguei. Venho entregar outra vez."], "eli_from": 1})
	person("PlaqueReader", 5, A.STAND, Vector3(-6.2, 0, -5.1), 2.3, {"who": "Mulher", "look_at": Vector3(-7.8, 2.0, -6.6), "lines": ["Dia 949. O primeiro caso foi muito antes. Então o que é que andava a correr antes de o ligarem?", "Está mal escrito. GENISIS. Ninguém emenda."]})

const PROPS_F := "res://scenes/props/furniture/"

# ---------------------------------------------------------------- refeitório

func _canteen() -> void:
	p3("canteen_counter", Vector3(15.4, 0, -11.8)); p3("tray_stack", Vector3(12.4, 0, -11.4), 0.4)
	put(OFFICE + "fridge", Vector3(20.9, 0, -13.4)); put(OFFICE + "kitchen_counter", Vector3(18.8, 0, -13.5)); put(OFFICE + "kitchen_sink", Vector3(11.0, 0, -13.5)); put(OFFICE + "vending_machine", Vector3(21.4, 0, -12.0), -HALF)
	var n := 0
	for z in [-8.3, -5.2, -2.1]:
		for x in [12.4, 17.8]:
			var t := p3("canteen_table", Vector3(x, 0, z))
			for sx in [-0.9, 0.0, 0.9]:
				p3("tray", Vector3(x + sx, 0.76, z + 0.18)); p3("tray", Vector3(x + sx, 0.76, z - 0.18), PI)
			n += 1
	for x in [11.5, 15.5, 19.5]:
		bar(x, ROOF, -8.6, 0.0, 0.75, 6.0); bar(x, ROOF, -3.2, 0.0, 0.65, 6.0)
	bar(15.4, ROOF, -12.6, 0.0, 0.8, 5.0)
	poster3(2, Vector3(8.17, 1.9, -11.0), HALF, 0.9); poster3(1, Vector3(8.17, 1.9, -3.4), HALF, 0.9, 2); sign3(29, Vector3(15.4, 3.1, -13.83), 0.0, 1.6, 0.35)
	digital("Clock", Vector3(19.6, 3.0, -13.82), 0.0, 0.2); camera(Vector3(21.7, 3.4, -13.6), -0.8, "Eye"); p3("loudspeaker", Vector3(8.17, 3.0, -9.6), HALF)
	sound(here, "Rain", "res://audio/act3/city_loop.wav", Vector3(15, 2, 1), -10.0, 18.0)
	people = group(here, "People"); view = 28.0
	person("Cook1", 5, A.SERVE, Vector3(14.6, 0, -12.8), PI, {"who": "Cozinheira", "work_at": Vector3(14.6, 0.95, -12.0), "look_at": Vector3(14.6, 1.4, -10), "lines": ["Sopa. É a mesma. Não é da mesma receita, é a mesma sopa.", "Coma. Daqui a bocado volta a ter fome da mesma maneira."], "eli_from": 4})
	person("Cook2", 2, A.WIPE, Vector3(17.0, 0, -12.8), PI, {"who": "Cozinheiro", "held": H.CLOTH, "work_at": Vector3(17.0, 0.93, -12.1), "look_at": Vector3(17, 0.9, -12), "lines": ["Noventa e quatro tigelas. Nunca se partiu nenhuma. Experimente."], "eli_from": 3})
	# comem todos ao mesmo tempo, a mesma colherada
	var eat := [[11.5, -8.3, 1, 0], [12.4, -8.3, -1, 1], [13.3, -8.3, 1, 7], [16.9, -8.3, -1, 4], [18.7, -8.3, 1, 3], [11.5, -5.2, -1, 9], [13.3, -5.2, 1, 6], [17.8, -5.2, 1, 1], [16.9, -5.2, -1, 8], [18.7, -5.2, -1, 0], [17.8, -2.1, 1, 7]]
	var talk := [["Trinta e oito colheres. Depois toca."], ["Não olhe para a janela. A chuva repete-se e uma pessoa começa a contar."], ["Sentei-me ao seu lado ontem. O senhor disse exatamente isto."], ["%USER%, passas-me o pão? ... Desculpe. Não sei a quem estava a falar."], ["Lá em baixo o café é melhor. Vi num ecrã."],
		["Estou à espera que alguém entorne. Ninguém entorna."], ["Repare: levamos todos o copo à boca ao mesmo tempo. Só se nota de fora."], ["Diz-se que há um homem que olhou para a câmara. Diz-se baixo."], ["Se eu parar de comer, eles param?"], ["Não tenho fome. Tenho horário."], ["Este lugar é o seu. Eu só o guardo quente."]]
	for i in eat.size():
		var e: Array = eat[i]
		var z: float = e[1] + e[2] * 0.72
		person("Eater%d" % i, e[3], A.COFFEE, Vector3(e[0], 0, z), 0.0 if e[2] > 0 else PI, {"who": "Operador" if e[3] % 2 == 0 else "Operadora", "held": H.MUG, "seat_height": 0.46, "seed_offset": 1.0, "work_at": Vector3(e[0], 0.8, e[1] + e[2] * 0.24), "look_at": Vector3(e[0], 0.9, e[1]), "lines": talk[i], "eli_from": 1 + i % 4})
	for i in 3: # a fila do balcão
		person("Queue%d" % i, [6, 1, 4][i], A.BROWSE, Vector3(12, 0, -10.4), 0, {"who": "Operador", "held": H.BOX, "carry_from": 1, "carry_to": 3, "speed": 1.0, "eli_from": 2, "stops": rotate_stops([[Vector3(9.4, 0, -9.9)], [Vector3(13.4, 0, -10.5), Vector3(13.4, 1, -12), 3.0], [Vector3(16.6, 0, -10.5), Vector3(16.6, 1, -12), 4.0], [Vector3(20.6, 0, -10.0)], [Vector3(20.8, 0, -4.0), Vector3(23, 1.5, -4.0), 5.0], [Vector3(15.1, 0, -6.8)]], i * 2),
			"lines": ["A fila anda. Eu é que não."]})
	person("Watcher", 8, A.STAND, Vector3(20.9, 0, -1.4), -HALF, {"who": "Mulher à janela", "held": H.MUG, "look_at": Vector3(26, 1.6, -4), "lines": ["Há uma gota que escorre sempre por ali. Agora.", "A torre em frente está mais perto do que ontem. Diga que não está."], "eli_from": 4})

func rotate_stops(stops: Array, by: int) -> Array:
	return stops.slice(by) + stops.slice(0, by)

# ---------------------------------------------------------------- praça

func _plaza() -> void:
	slab("Ground", Vector3(-34, -3, 0.2), Vector3(34, 0, 34), "pavement_slabs")
	for i in 4:
		slab("Step", Vector3(-34, -3, 34 + i * 1.0), Vector3(34, -0.3 * (i + 1), 35 + i * 1.0), "pavement_slabs")
	slab("GroundLow", Vector3(-34, -3, 38), Vector3(34, LOW, 70), "pavement_slabs")
	slab("Base", Vector3(-30, -40, 4), Vector3(30, -3, 66), WALL)
	for sx in [-1, 1]: # guarda de betão a toda a volta
		slab("Parapet", Vector3(minf(sx * 33.4, sx * 34), 0, 3.6), Vector3(maxf(sx * 33.4, sx * 34), 1.2, 34), WALL)
		slab("Parapet", Vector3(minf(sx * 33.4, sx * 34), LOW, 34), Vector3(maxf(sx * 33.4, sx * 34), 1.2, 70), WALL)
		slab("SideWall", Vector3(minf(sx * 24.0, sx * 34), 0, 0.2), Vector3(maxf(sx * 24.0, sx * 34), 6.0, 3.6), WALL)
		slab("ParapetEnd", Vector3(minf(sx * 5.0, sx * 34), LOW, 69.4), Vector3(maxf(sx * 5.0, sx * 34), 0.4, 70), WALL)
	slab("Lip", Vector3(-5, -3, 70), Vector3(5, LOW, 73), "pavement_slabs")
	p3("clock_tower", Vector3(-15, 0, 19))
	for r in 4:
		var c := Node3D.new(); c.name = "TowerClock"; c.set_script(load("res://scripts/clocks/analog_clock.gd")); c.set("radius", 1.45); here.add_child(c, true)
		c.position = Vector3(-15, 12.2, 19) + Vector3(sin(r * HALF), 0, cos(r * HALF)) * 1.93; c.rotation.y = r * HALF
	# a estátua: primeiro olha para a cidade, depois para a estação, depois só fica a base
	change(p3("statue", Vector3(0, 0, 17), 0.0, "StatueA"), 0, 1); change(p3("statue", Vector3(0, 0, 17), PI, "StatueB"), 1, 3)
	var empty := group(here, "Plinth"); var keep := here; here = empty; change(empty, 3)
	slab("Plinth", Vector3(-1, 0, 16), Vector3(1, 1.4, 18), WALL); sign3(26, Vector3(0, 0.8, 15.97), PI, 0.8); here = keep
	for z in [8.0, 14.0, 20.0, 26.0]:
		for sx in [-1, 1]:
			p3("lamp_blade", Vector3(sx * 7.5, 0, z), -sx * HALF); lamp(Vector3(sx * 6.4, 5.2, z), COLD, 1.5, 9.0)
	for z in [46.0, 60.0]:
		for sx in [-1, 1]:
			p3("lamp_blade", Vector3(sx * 9.0, LOW, z), -sx * HALF); lamp(Vector3(sx * 7.9, LOW + 5.2, z), COLD, 1.5, 10.0)
	for z in [10.5, 17.0, 23.5]:
		for x in [-22.0, 14.0, 21.0]:
			p3("cube_tree", Vector3(x, 0, z))
	# bancos em linha; depois da segunda sincronização estão todos virados para a porta da estação
	var lined := group(here, "BenchesA"); var turned := group(here, "BenchesB")
	change(lined, 0, 2); change(turned, 2)
	for z in [10.0, 13.5, 20.5, 24.0, 27.5]:
		for x in [-11.0, 11.0]:
			here = lined; p3("bench", Vector3(x, 0, z), HALF)
			here = turned; p3("bench", Vector3(x, 0, z), atan2(-x, -z))
	here = keep
	for q in [[-19.0, 0.0, 6.0], [19.0, 0.0, 6.0], [-24.0, 0.0, 30.0], [24.0, 0.0, 30.0], [-16.0, LOW, 52.0], [16.0, LOW, 52.0]]:
		p3("speaker_pole", Vector3(q[0], q[1], q[2])); camera(Vector3(q[0], q[1] + 3.4, q[2] - 0.12), PI if q[2] > 20.0 else 0.0, "Eye")
	p3("kiosk", Vector3(17.5, 0, 12.5), -HALF); p3("shelter", Vector3(30.2, 0, 20.0), -HALF); p3("shelter", Vector3(-30.2, 0, 20.0), HALF)
	sign3(17, Vector3(-33.36, 2.4, 12.0), HALF, 2.4); sign3(18, Vector3(33.36, 2.4, 12.0), -HALF, 2.4); sign3(19, Vector3(17.5, 3.0, 11.6), PI, 1.4)
	for x in [-33.38, 33.38]:
		slab("SignWall", Vector3(x - 0.3, 0, 10.6), Vector3(x + 0.3, 3.2, 13.4), WALL)
	for i in 2:
		var car := p3("cable_car", Vector3(0, 15, 44)); car.set_script(load(A3 + "glide.gd")); car.set("from", Vector3(-95, 15.0 + i * 3, 44 + i * 8) * Vector3(1 - 2 * i, 1, 1)); car.set("to", Vector3(95, 15.0 + i * 3, 44 + i * 8) * Vector3(1 - 2 * i, 1, 1)); car.set("phase", i * 0.5); car.rotation.y = HALF
	for i in 2:
		slab("Cable", Vector3(-95, 15.1 + i * 3, 43.95 + i * 8), Vector3(95, 15.16 + i * 3, 44.05 + i * 8), "steel_dark")
	# praça de baixo: canteiros, bancos em grelha e o fim da cidade
	for z in [44.0, 51.0, 58.0]:
		for x in [-24.0, -13.0, 13.0, 24.0]:
			p3("cube_tree", Vector3(x, LOW, z))
		for x in [-18.5, 18.5]:
			p3("bench", Vector3(x, LOW, z))
	p3("end_gate", Vector3(0, LOW, 68.0)); rift(Vector3(0, LOW + 4.6, 72.6), Vector2(8.4, 9.2), Vector3(0, PI, 0), {"energy": 1.3, "width": 0.42})
	lamp(Vector3(0, LOW + 4.0, 69.5), CYAN, 2.4, 13.0, 0.05)
	sound(here, "Rift", "res://audio/act2/seam_loop.wav", Vector3(0, 1, 71), -4.0, 26.0); sound(here, "City", "res://audio/act3/city_loop.wav", Vector3(0, 6, 20), -2.0, 90.0)
	_crowd()

func _crowd() -> void:
	people = group(here, "People"); view = 52.0
	# a formação das seis e nove: nove pessoas em grelha, viradas para a estação, a fazer a mesma ginástica de nada
	for i in 9:
		person("Rank%d" % i, i % 10, A.STAND, Vector3(-4.0 + (i % 3) * 4.0, LOW, 44.0 + (i / 3) * 3.4), 0.0, {"who": "Cidadão", "seed_offset": 5.0, "look_at": Vector3(-4.0 + (i % 3) * 4.0, 3.0, 20), "eli_from": 1 + i % 3, "lines": [["Estamos à espera que nos digam que já podemos esperar.", "Há um lugar vago na grelha. É o seu, não é?", "Se der um passo ao lado, eu também dou. Experimente depois."][i % 3]]})
	# filas de gente que cruza a praça sempre em ângulo reto
	var routes := [
		[[-28, 7], [-28, 30], [-5.4, 30], [-5.4, 7]], [[28, 30], [28, 7.5], [5.4, 7.5], [5.4, 30]], [[-9.2, 5], [-9.2, 31], [9.2, 31], [9.2, 5]], [[24.8, 5.2], [-24.8, 5.2], [-24.8, 27.0], [24.8, 27.0]],
		[[3.2, 31.0], [3.2, 6.0], [-3.2, 6.0], [-3.2, 31.0]], [[-18.4, 8.6], [-18.4, 25.6], [-26.0, 25.6], [-26.0, 8.6]]]
	for r in routes.size():
		for k in 2:
			var stops := []
			for q in routes[r]:
				stops.append([Vector3(q[0], 0, q[1])])
			person("Walker%d%d" % [r, k], (r * 3 + k * 5) % 10, A.BROWSE, Vector3.ZERO, 0, {"who": "Transeunte", "held": [H.FOLDER, H.NONE, H.PAPER, H.BOX, H.NONE, H.BAG][(r + k) % 6], "speed": 1.35, "seed_offset": float(r), "eli_from": 1 + (r + k) % 4, "stops": rotate_stops(stops, k * 2),
				"lines": [[["Não corto caminho. Já ninguém corta."], ["Vou para a estação. Venho da estação."], ["Conhece-me? Faz essa cara todos os dias."], ["Não pare aqui no meio. É onde se cai."], ["Moro na torre que está a olhar para nós."], ["São seis e tal. São sempre seis e tal."]][r][0]]})
	# trabalho
	person("Gardener", 6, A.REPAIR, Vector3(12.7, 0, 17.0), -HALF, {"who": "Jardineiro", "work_at": Vector3(13.2, 1.1, 17.0), "look_at": Vector3(14, 2.4, 17), "lines": ["Cada folha tem de dar para o cubo. As que não dão, não chegam a nascer.", "Cresceu uma torta uma vez. Fizeram a praça de novo."]})
	person("Gardener2", 2, A.MOP, Vector3(-21.0, 0, 15.2), 0.6, {"who": "Varredora", "held": H.MOP, "lines": ["Varro a chuva. Em trinta e oito segundos está igual.", "Antes havia aqui um banco. Ou vai haver."]})
	person("Kiosk", 7, A.STAND, Vector3(15.6, 0, 12.5), -HALF, {"who": "Senhora do quiosque", "held": H.PAPER, "look_at": Vector3(17.4, 1.5, 12.5), "lines": ["A máquina diz o que vou fazer a seguir. É cómodo.", "Diz que vou falar consigo. Pronto."], "eli_from": 3})
	person("KioskQueue1", 4, A.STAND, Vector3(14.6, 0, 12.5), -HALF, {"who": "Homem na fila", "seed_offset": 2.0, "look_at": Vector3(16, 1.5, 12.5), "lines": ["Já sei o que me vai sair. Venho na mesma."], "eli_from": 2})
	person("KioskQueue2", 1, A.STAND, Vector3(13.6, 0, 12.5), -HALF, {"who": "Mulher na fila", "seed_offset": 2.0, "look_at": Vector3(16, 1.5, 12.5), "lines": ["O homem à minha frente tem a nuca do meu marido."], "eli_from": 3})
	for i in 3:
		person("TramWait%d" % i, [8, 0, 5][i], [A.LOUNGE, A.READ, A.LOUNGE][i], Vector3(30.62, 0, 18.9 + i * 1.1), HALF, {"who": "À espera", "held": [H.NONE, H.PAPER, H.MUG][i], "seat_height": 0.5, "eli_from": 1 + i, "lines": [["O elétrico passa às 06:48."], ["Leio o horário. Só tem uma linha."], ["Nunca vi carris. Mas o abrigo é bom."]][i]})
	for i in 2:
		person("TramWaitB%d" % i, [3, 6][i], A.LOUNGE, Vector3(-30.62, 0, 19.4 + i * 1.3), -HALF, {"who": "À espera", "seat_height": 0.5, "talk_group": "shelter", "eli_from": 2, "lines": [["Do outro lado da praça há dois como nós, sentados ao contrário."], ["Se eles se levantarem, levantamo-nos."]][i]})
	person("Carrier1", 9, A.BROWSE, Vector3(20, 0, 8), 0, {"who": "Carregador", "held": H.CRATE, "carry_from": 0, "carry_to": 2, "stops": [[Vector3(26, 0, 6.5), Vector3(28, 1, 5), 3.0], [Vector3(12.0, 0, 6.6)], [Vector3(11.4, 0, 28.8), Vector3(12, 1, 32), 3.0], [Vector3(25.6, 0, 28.6)]], "lines": ["São peças da praça. Montamo-la enquanto anda."]})
	person("Inspector", 8, A.READ, Vector3(-11.6, 0, 19.0), HALF, {"who": "Relojoeiro municipal", "held": H.FOLDER, "look_at": Vector3(-15, 9, 19), "lines": ["O relógio está certo. O tempo é que faz trinta e oito minutos e volta.", "Pediram-me que o acertasse para as 06:48. Não tem esse número."]})
	person("Edge", 3, A.STAND, Vector3(3.2, LOW, 65.4), PI, {"who": "Mulher junto ao fim", "look_at": Vector3(0, 2, 74), "lines": ["Acaba aqui. Do outro lado há uma sala com um ecrã.", "Vi-o chegar. Vejo-o chegar sempre desse lado."], "eli_from": 4})

# ---------------------------------------------------------------- horizonte

func _skyline() -> void:
	var near := [["tower_1", -58, 24, 0.0], ["tower_0", 56, 30, 0.2], ["tower_2", -52, 66, HALF], ["tower_1", 60, 74, PI]]
	for t in near:
		var n := p3(t[0], Vector3(t[1], -22, t[2]), t[3]); n.add_to_group("a3_closer", true)
	for t in [["tower_0", -30, 118, 0.0], ["tower_2", 14, 128, 0.0], ["tower_1", 52, 116, 0.4], ["tower_0", -78, 104, 0.3], ["tower_2", 92, 44, HALF], ["tower_0", -92, 48, 0.1], ["tower_1", -84, -8, 0.0], ["tower_0", 78, -6, 0.0], ["tower_2", -56, -48, 0.3], ["tower_1", 4, -82, 0.0], ["tower_0", -30, -88, 0.0], ["tower_2", 46, -70, 0.2]]:
		p3(t[0], Vector3(t[1], -24, t[2]), t[3])

# ---------------------------------------------------------------- Vesper a entrar na Cidade Exterior

func _vesper() -> void:
	var keep := here
	var one := group(keep, "First"); here = one; change(one, 1) # um candeeiro que não é daqui
	put(STREET + "street_lamp", Vector3(4.6, 0, 12.4), PI); lamp(Vector3(3.4, 3.9, 12.4), WARM, 2.0, 8.0)
	var two := group(keep, "Second"); here = two; change(two, 2) # um bocado da avenida encostado à praça
	slab("Asphalt", Vector3(26.0, -0.05, 5.0), Vector3(32.4, 0.012, 16.0), "street_asphalt_wet")
	building("Bloco14", Vector3(33.3, 0, 10.4), -HALF, 11, 13, 6, "wall_brick", "facade_window")
	put(STREET + "street_lamp", Vector3(26.4, 0, 8.0), 0.0); lamp(Vector3(27.6, 3.9, 8.0), WARM, 2.0, 9.0)
	var car := AnimatableBody3D.new(); car.name = "ParkedCar"; car.set_script(load("res://scripts/street/car.gd")); car.set("model", 0); car.set("paint", Color(0.42, 0.06, 0.05)); car.set("start", Vector3(29.4, 0.02, 12)); car.set("finish", Vector3(29.4, 0.02, 32)); car.set("headlights", false); car.set("engine_db", -80.0); here.add_child(car, true); car.position = Vector3(29.4, 0.02, 12); car.process_mode = Node.PROCESS_MODE_DISABLED
	sign3(31, Vector3(32.95, 3.0, 10.4), -HALF, 1.2)
	var three := group(keep, "Third"); here = three; change(three, 3) # a avenida atravessa a praça e a estação já não está sozinha
	slab("Asphalt", Vector3(-4, -0.05, 4.0), Vector3(4, 0.014, 15.8), "street_asphalt_wet"); slab("Asphalt", Vector3(-4, -0.05, 18.2), Vector3(4, 0.014, 34), "street_asphalt_wet")
	building("Cafe", Vector3(-33.3, 0, 11.0), HALF, 14, 11, 6, "wall_stacked_brick", "facade_window_tall")
	building("Lavandaria", Vector3(-33.3, 0, 28.0), HALF, 11, 15, 6, "wall_mixed_brick", "facade_window_wide")
	put(STREET + "neon/neon_cafe", Vector3(-33.1, 3.6, 11.0), HALF)
	for z in [8.0, 24.0]:
		put(STREET + "street_lamp", Vector3(-4.6, 0, z), 0.0); lamp(Vector3(-3.4, 3.9, z), WARM, 1.8, 8.0)
	put(STREET + "dumpster", Vector3(-31.8, 0, 20.0) + Vector3(1.0, 0, 3.4), HALF)
	people = three; view = 40.0
	var mara := add("Mara", "mara", A.STAND, Vector3(-28.6, 0, 11.0), -HALF, {"who": "Mara", "look_at": Vector3(-10, 1.5, 11), "talk_time": 5.4, "lines": ["Não me perguntes como. Fui comprar pão e a rua tinha crescido.", "Isto é frio. As pessoas aqui andam em linhas. Já reparaste que tu também?", "O homem do gabinete, o que lê. Olha-lhe para a cara até ela se cansar.", "Não te digo que acordes, nem que fiques. Só te digo que sou eu."]})
	mara.add_to_group("anchor", true)
	here = keep

# ---------------------------------------------------------------- lógica

func _logic() -> void:
	marker("Spawn", Vector3(-14, 0.03, -19.0), 0.0); marker("PlazaBack", Vector3(0, 0.03, 26.0), 0.0)
	var m := manager({})
	m.set_script(load(A3 + "act3_level.gd"))
	m.set("card_title", "ATO 3"); m.set("card_text", "A Cidade Exterior"); m.set("start_hour", 6); m.set("start_minute", 9); m.set("fall_height", -5.0); m.set("fall_text", "Cais para cima. Voltas a estar na praça.")
	scene.move_child(m, scene.get_node("Level").get_index() + 1)
	var we := scene.get_node("WorldEnvironment")
	var e: Environment = load("res://environments/vesper_dusk.tres").duplicate()
	e.background_color = Color(0.5, 0.56, 0.6); e.ambient_light_color = Color(0.62, 0.7, 0.76); e.ambient_light_energy = 0.4
	e.fog_light_color = Color(0.5, 0.56, 0.6); e.fog_density = 0.0085; e.volumetric_fog_albedo = Color(0.8, 0.88, 0.94); e.volumetric_fog_density = 0.004; e.adjustment_saturation = 0.8
	we.set("environment", e)
	var sun := scene.get_node("DuskLight") as DirectionalLight3D
	sun.light_color = Color(0.78, 0.88, 0.96); sun.light_energy = 0.45; sun.rotation = Vector3(-1.05, 0.5, 0)
	(scene.get_node("RainGround") as Node3D).position = Vector3(0, -0.5, 20)
	var rs := scene.get_node("RainSound")
	rs.set("door_path", NodePath()); rs.set("room_area", AABB(Vector3(3, -1, -33), Vector3(20, 8, 16)))
	var areas: Array[AABB] = [AABB(Vector3(-22.3, -1, -32.3), Vector3(44.6, 10, 32.3))]
	rs.set("extra_areas", areas)
	var w := Node.new(); w.name = "Watcher"; w.set_script(load(A3 + "watcher.gd")); scene.add_child(w)
	for s in [["Voice", "pa_voice", -9.0], ["Chime", "pa_chime", -12.0], ["Whisper", "whisper_loop", -9.0], ["Glitch", "glitch", -8.0], ["Alarm", "sync_alarm", -7.0]]:
		var a := AudioStreamPlayer.new(); a.name = s[0]; a.stream = load("res://audio/act3/%s.wav" % s[1]); a.volume_db = s[2]; w.add_child(a)
	w.set("voice_path", NodePath("Voice")); w.set("chime_path", NodePath("Chime")); w.set("whisper_path", NodePath("Whisper")); w.set("glitch_path", NodePath("Glitch"))
	var story := Node.new(); story.name = "Story"; story.set_script(load(A3 + "city_story.gd")); scene.add_child(story)
	scene.set_meta("places", [["Sala de observação", Rect2(-22, -32, 16, 15)], ["Gabinete do Supervisor", Rect2(-6, -32, 9, 15)], ["Ledger", Rect2(3, -32, 19, 14.6)], ["Dormitórios", Rect2(-22, -13.8, 14, 13.8)], ["Refeitório", Rect2(8.2, -13.8, 13.8, 13.8)], ["Átrio", Rect2(-7.8, -13.8, 15.6, 13.8)], ["Praça", Rect2(-34, 1, 68, 60)], ["O fim da cidade", Rect2(-6, 62, 12, 10)]])
	scene.set_meta("spots", [["Posto 412 (início)", NodePath("Spawn")], ["Gabinete do Aurel", Vector3(-1.8, 0.05, -21.0), Vector3(-1.5, 1.3, -28)], ["Porta do Ledger", Vector3(12.5, 0.05, -15.2), Vector3(12.5, 1.5, -18)], ["Terminal do Ledger", Vector3(12.5, 0.05, -23.6), Vector3(12.5, 1.4, -26.4)], ["Dormitórios", Vector3(-15.1, 0.05, -12.4), Vector3(-15, 1.2, -4)], ["Cacifo 87", Vector3(-12.7, 0.05, -11.8), Vector3(-12.7, 1.4, -13.6)], ["Cama 412", Vector3(-12.4, 0.05, -2.2), Vector3(-9.5, 0.6, -2.2)],
		["Átrio e placa", Vector3(-3.6, 0.05, -7), Vector3(-7.8, 2, -7)], ["Refeitório", Vector3(9.6, 0.05, -7), Vector3(17, 1.2, -6)], ["Praça", Vector3(0, 0.05, 6), Vector3(0, 2, 30)], ["Fim da cidade", Vector3(0, LOW + 0.05, 62), Vector3(0, 2, 72)], ["Vista aérea (a voar)", Vector3(24, 24, 52), Vector3(-6, 2, 8), true]])
