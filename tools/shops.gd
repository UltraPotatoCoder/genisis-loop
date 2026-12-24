extends SceneTree
## Mobila as seis lojas da avenida e põe lá dentro quem trabalha e quem compra. Corre sobre scenes/main.tscn (idempotente).
## Coordenadas no espaço de cada loja: x para a direita de quem entra, +z para a rua (a porta está em z = 3.9), fundo em z = -3.75.
const Worker := preload("res://scripts/office/worker.gd")
const A := Worker.Activity
const H := Worker.Held
const SHOPS := "res://scenes/props/shops/"
const OFFICE := "res://scenes/props/office/"
const FLOOR := 0.03
const HALF := PI / 2
const SEAT_STOOL := 0.75
const SEAT_CAFE := 0.47
const SEAT_BENCH := 0.455
const SEAT_WAITING := 0.465
const STREET := 5.6

var scene: Node
var shop: Node3D
var room: Node3D
var people: Node3D
var hx := 0.0
var packed: PackedScene
var count := 0
var total := 0

func put(name_: String, pos: Vector3, yaw := 0.0, folder := SHOPS) -> Node3D:
	var n: Node3D = load(folder + name_ + ".tscn").instantiate()
	room.add_child(n, true)
	n.position = pos + Vector3(0, FLOOR, 0)
	n.rotation.y = yaw
	return n

func light(pos: Vector3, color: Color, energy: float, reach: float) -> void:
	var l := OmniLight3D.new()
	l.name = "Lamp"
	room.add_child(l, true)
	l.position = pos
	l.light_color = color
	l.light_energy = energy
	l.omni_range = reach
	l.omni_attenuation = 1.2
	l.distance_fade_enabled = true
	l.distance_fade_begin = 22.0
	l.distance_fade_length = 6.0

func sound(name_: String, file: String, pos: Vector3, db: float, reach: float, loop := true) -> void:
	var s := AudioStreamPlayer3D.new()
	s.set_script(load("res://scripts/shops/loop_sound.gd"))
	s.name = name_
	s.stream = load("res://audio/shops/" + file)
	room.add_child(s)
	s.position = pos
	s.volume_db = db
	s.max_distance = reach
	s.unit_size = 2.0
	s.attenuation_filter_cutoff_hz = 4000.0
	s.set("loop", loop)

## Forro das paredes: papel por cima e lambrim por baixo, por dentro das paredes do prédio. Abre-se para a montra.
func lining(wall: String, base: String, base_h: float) -> void:
	var z0 := -3.745
	var z1 := 3.745
	var x := hx - 0.005
	var am := ArrayMesh.new()
	for part in [[wall, base_h, 3.42], [base, 0.0, base_h]]:
		var y0: float = part[1] + FLOOR
		var y1: float = part[2]
		var st := SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var front := 2.5
		for q in [[Vector3(-x, 0, z0), Vector3(x, 0, z0)], [Vector3(-x, 0, z1), Vector3(-x, 0, z0)], [Vector3(x, 0, z0), Vector3(x, 0, z1)],
				[Vector3(-front, 0, z1), Vector3(-x, 0, z1)], [Vector3(x, 0, z1), Vector3(front, 0, z1)]]:
			var a: Vector3 = q[0]
			var b: Vector3 = q[1]
			if a.distance_to(b) < 0.02:
				continue
			var n := (b - a).cross(Vector3.UP).normalized() * -1.0
			n = Vector3.UP.cross(b - a).normalized() * -1.0
			var p := [a + Vector3(0, y0, 0), b + Vector3(0, y0, 0), b + Vector3(0, y1, 0), a + Vector3(0, y1, 0)]
			for k in [0, 2, 1, 0, 3, 2]:
				st.set_normal(n)
				st.set_uv(Vector2(p[k].x + p[k].z, p[k].y))
				st.add_vertex(p[k])
		st.set_material(load(wall_path(part[0])))
		st.commit(am)
	var mi := MeshInstance3D.new()
	mi.name = "Lining"
	mi.mesh = am
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	room.add_child(mi)

func wall_path(m: String) -> String:
	for d in ["shops", "office"]:
		if ResourceLoader.exists("res://materials/%s/%s.tres" % [d, m]):
			return "res://materials/%s/%s.tres" % [d, m]
	return "res://materials/%s.tres" % m

func add(name_: String, look: String, activity: int, pos: Vector3, yaw: float, props := {}) -> Node3D:
	var w: Node3D = packed.instantiate()
	w.name = name_
	people.add_child(w)
	w.position = Vector3(pos.x, FLOOR, pos.z)
	w.rotation.y = yaw
	w.set("look", load("res://characters/looks/%s.tres" % look))
	w.set("activity", activity)
	w.set("seed_offset", snappedf(count * 1.37 + 0.4, 0.01))
	w.set("view_distance", 28.0)
	count += 1
	for k in props:
		if k in ["look_at", "work_at"]: # pontos no espaço da loja
			w.set(k.replace("_at", "_point"), w.transform.affine_inverse() * (props[k] as Vector3))
		elif k in ["lines", "lines_loop_2", "lines_loop_3"]:
			var a: Array[String] = []
			a.assign(props[k])
			w.set(k, a)
		elif k == "stops": # [ponto, para onde olha, segundos]
			var r := PackedVector3Array()
			var l := PackedVector3Array()
			var t := PackedFloat32Array()
			for s in props[k]:
				r.append(Vector3(s[0].x, FLOOR, s[0].z))
				l.append(s[1] if s.size() > 1 else Vector3.ZERO)
				t.append(s[2] if s.size() > 2 else 0.0)
			w.set("route", r)
			w.set("stop_look", l)
			w.set("stop_wait", t)
			w.position = r[0]
		else:
			w.set(k, props[k])
	return w

func open_shop(building: String, floor_mat: String, light_color: Color, energy: float) -> void:
	shop = scene.get_node("Level/Street/Buildings/%s/Decor/Shop" % building)
	var fl := shop.get_node("Floor")
	hx = fl.get("size").x / 2.0
	fl.set("material", load(wall_path(floor_mat)))
	if light_color.b > 0.9: # lojas frias: teto falso de escritório
		shop.get_node("Ceiling").set("material", load("res://materials/office/ceiling_tiles.tres"))
	# as gotas são compridas: a caixa que pára a chuva sobe para dentro do prédio, senão furam o teto
	var block := shop.get_node("RainBlock") as GPUParticlesCollisionBox3D
	block.size.y = 6.0
	block.position.y = 3.0
	room = shop.get_node("Interior")
	for c in room.get_children():
		room.remove_child(c)
		c.free()
	room.set_script(load("res://scripts/shops/interior.gd"))
	room.set("room", AABB(Vector3(-hx, -0.5, -3.75), Vector3(hx * 2, 4.0, 7.5)))
	people = Node3D.new()
	people.name = "People"
	room.add_child(people)
	var l: OmniLight3D = shop.get_node("Light")
	l.light_color = light_color
	l.light_energy = energy
	l.omni_range = maxf(6.5, hx + 2.5)
	l.distance_fade_enabled = true
	l.distance_fade_begin = 34.0
	l.distance_fade_length = 8.0
	sound("Bell", "door_bell.wav", Vector3(0, 2.7, 3.5), -16.0, 9.0, false)

func close_shop() -> void:
	total += people.get_child_count()
	_own(room)

func _own(n: Node) -> void:
	n.owner = scene
	if n.scene_file_path != "":
		return
	for c in n.get_children():
		_own(c)

func _initialize() -> void:
	packed = load("res://scenes/characters/office_worker.tscn")
	scene = load("res://scenes/main.tscn").instantiate()
	cafe()
	pharmacy()
	bar()
	laundry()
	tobacco()
	clocks()
	_quiet_rain()
	var ps := PackedScene.new()
	ps.pack(scene)
	print("shops ", total, " pessoas ", ResourceSaver.save(ps, "res://scenes/main.tscn"))
	quit()

## A chuva também fica abafada dentro das lojas.
func _quiet_rain() -> void:
	var areas: Array[AABB] = [AABB(Vector3(7.0, -1, 3.0), Vector3(16.0, 13, 17.0))]
	for b in scene.get_node("Level/Street/Buildings").get_children():
		var s := b.get_node_or_null("Decor/Shop") as Node3D
		if s:
			var t: Transform3D = b.transform * (b.get_node("Decor") as Node3D).transform
			var h: float = s.get_node("Floor").get("size").x / 2.0
			areas.append(t * AABB(Vector3(-h, -1, -3.8), Vector3(h * 2, 5, 7.6)))
	scene.get_node("RainSound").set("extra_areas", areas)

func table(pos: Vector3, chairs: Array) -> void:
	put("cafe_table", pos, 0.0, OFFICE)
	for yaw in chairs: # yaw da cadeira: de costas para fora, virada para a mesa
		put("cafe_chair", pos + Vector3(sin(yaw), 0, cos(yaw)) * 0.72, yaw, OFFICE)

func seat_at(pos: Vector3, yaw: float) -> Vector3:
	return pos + Vector3(sin(yaw), 0, cos(yaw)) * 0.72

# ---------------------------------------------------------------- lojas

func cafe() -> void:
	open_shop("AvenueW_-38_0", "floor_cafe", Color(1.0, 0.82, 0.58), 0.8)
	lining("wall_cafe", "wood_dark", 1.0)
	put("cafe_counter", Vector3(-2.68, 0, -2.0))
	put("cafe_counter", Vector3(-1.48, 0, -2.0))
	put("pastry_case", Vector3(-0.28, 0, -2.0))
	put("espresso_machine", Vector3(-2.75, 1.05, -2.0), PI)
	put("cash_register", Vector3(-1.05, 1.05, -2.05), PI)
	put("cafe_shelf", Vector3(-1.9, 1.35, -3.58))
	put("sign_0", Vector3(0.0, 2.0, -3.73))
	put("fridge", Vector3(2.7, 0, -3.35), 0.0, OFFICE)
	put("plant_tall", Vector3(2.85, 0, 3.25), 0.0, OFFICE)
	var tables := [Vector3(-2.2, 0, 0.35), Vector3(2.25, 0, -0.6), Vector3(2.2, 0, 1.65), Vector3(-2.15, 0, 2.45)]
	for i in tables.size():
		var t: Vector3 = tables[i]
		table(t, [HALF, -HALF] if i != 1 else [0.0, PI])
		put("cafe_setting", t + Vector3(-0.1, 0.76, -0.1), i * 1.3)
		put("pendant_warm", Vector3(t.x, 3.38 - FLOOR, t.z))
	light(Vector3(-1.4, 2.4, -2.2), Color(1.0, 0.75, 0.45), 0.7, 3.6)
	light(Vector3(2.2, 2.2, 0.5), Color(1.0, 0.72, 0.42), 0.6, 3.4)
	light(Vector3(-2.2, 2.2, 1.4), Color(1.0, 0.72, 0.42), 0.6, 3.4)
	sound("Ambience", "cafe_loop.wav", Vector3(-1.5, 1.2, -2.4), -14.0, 12.0)
	add("Barista", "town_barista", A.WIPE, Vector3(-1.75, 0, -2.68), PI, {"held": H.CLOTH, "work_at": Vector3(-1.75, 1.08, -2.12), "look_at": Vector3(0.4, 1.5, 2.0),
		"who": "Empregada", "lines": ["O costume? Já está a sair.", "O senhor pede sempre o mesmo. À mesma hora."],
		"lines_loop_2": ["O costume. Já o tirei antes de o senhor entrar.", "Hoje o bolo é de ontem. Ontem também era."],
		"lines_loop_3": ["Está quente. Está sempre quente. Eu nunca o tirei da máquina."]})
	var t0: Vector3 = tables[0]
	add("Friend1", "town_red_coat", A.CHAT, seat_at(t0, HALF), HALF, {"held": H.MUG, "seat_height": SEAT_CAFE, "talk_group": "cafe", "work_at": t0 + Vector3(0.3, 0.8, 0),
		"who": "Cliente", "lines": ["Estávamos a falar de um sonho que ela teve.", "Era uma rua como esta. Mas do lado errado."],
		"lines_loop_2": ["Ela contou-me o sonho outra vez. Mudou só uma palavra."], "lines_loop_3": ["No sonho entrava alguém e fazia-nos perguntas. Era o senhor."]})
	add("Friend2", "town_green_knit", A.CHAT, seat_at(t0, -HALF), -HALF, {"held": H.MUG, "seat_height": SEAT_CAFE, "talk_group": "cafe", "work_at": t0 + Vector3(-0.3, 0.8, 0),
		"who": "Cliente", "lines": ["Não olhe já, mas a chuva parou. Não, afinal não.", "Conta-lhe. Conta-lhe do sonho."],
		"lines_loop_2": ["Já reparou que a chuva também respira?"], "lines_loop_3": ["Trinta e oito segundos. Conte comigo."]})
	var t2: Vector3 = tables[2]
	add("Reader", "town_old_man", A.READ, seat_at(t2, HALF), HALF, {"held": H.PAPER, "seat_height": SEAT_CAFE, "look_at": Vector3(-1.0, 1.4, 4.0),
		"who": "Reformado", "lines": ["Tempestade solar. Outra vez. Leio isto todas as manhãs.", "O jornal é de hoje. Vi a data. Não me peça para a ver outra vez."],
		"lines_loop_2": ["A data mudou. A notícia não."], "lines_loop_3": ["Página quatro: 'Homem interrompe leitura no café'. Olhe a fotografia."]})
	add("Regular", "town_grey_coat", A.BROWSE, Vector3(1.2, 0, STREET), 0.0, {"held": H.MUG, "speed": 1.0, "carry_from": 2, "carry_to": 4, "stops": [
		[Vector3(1.6, 0, STREET), Vector3(8, 1.4, 6.5), 9.0], [Vector3(0.1, 0, 4.6)], [Vector3(-0.75, 0, -1.2), Vector3(-1.0, 1.15, -2.0), 9.0],
		[Vector3(0.35, 0, 0.2)], [Vector3(0.75, 0, 2.7), Vector3(2.0, 1.5, 4.6), 12.0], [Vector3(-0.1, 0, 4.6)]],
		"who": "Homem com pressa", "lines": ["Um café e vou-me embora. Tenho de estar no escritório às 06:47.", "Não posso ficar. Volto já."],
		"lines_loop_2": ["Eu já saí daqui. Tenho quase a certeza."], "lines_loop_3": ["Saio pela porta e entro pela porta. Já experimentou sair?"]})
	close_shop()

func pharmacy() -> void:
	open_shop("AvenueW_-38_1", "floor_pharmacy_tile", Color(0.86, 0.95, 1.0), 0.9)
	lining("wall_white", "wall_teal", 1.1)
	for i in 4:
		put("pharmacy_counter", Vector3(-2.4 + i * 1.2, 0, -1.8))
	for i in 5:
		put("pharmacy_shelf_%d" % (i % 2), Vector3(-2.9 + i * 1.22, 0, -3.56))
	for i in 3:
		put("pharmacy_shelf_%d" % ((i + 1) % 2), Vector3(-hx + 0.18, 0, -0.35 + i * 1.22), HALF)
	put("pharmacy_shelf_0", Vector3(hx - 0.18, 0, -0.6), -HALF)
	put("pharmacy_island", Vector3(-2.05, 0, 0.95), HALF)
	put("pharmacy_island", Vector3(1.75, 0, 0.75), HALF)
	put("waiting_chairs", Vector3(hx - 0.35, 0, 1.35), -HALF)
	put("weighing_scale", Vector3(-hx + 0.35, 0, 3.2), HALF)
	put("cash_register", Vector3(0.75, 1.05, -1.85), PI)
	put("sign_3", Vector3(hx - 0.02, 1.95, 1.35), -HALF)
	put("green_cross", Vector3(3.6, 2.5, -3.73))
	put("water_cooler", Vector3(hx - 0.3, 0, 2.95), -HALF, OFFICE)
	for z in [-2.4, 0.4, 2.6]:
		for x in [-2.0, 2.0]:
			put("fluorescent", Vector3(x, 3.41 - FLOOR, z))
	light(Vector3(-2.2, 2.7, 0.6), Color(0.85, 0.95, 1.0), 0.8, 4.4)
	light(Vector3(2.2, 2.7, -1.6), Color(0.85, 0.95, 1.0), 0.8, 4.4)
	add("Pharmacist", "town_pharmacist", A.SERVE, Vector3(-1.2, 0, -2.6), PI, {"talk_group": "farmacia", "held": H.BOX, "work_at": Vector3(-1.2, 1.08, -2.0), "look_at": Vector3(-1.2, 1.5, 0.5),
		"who": "Farmacêutico", "lines": ["O senhor Marsh. O SOMNOL do costume?", "Um comprimido à noite. Se acordar às 06:47, está a funcionar."],
		"lines_loop_2": ["Já lhe vendi esta caixa. O senhor ainda não a abriu.", "Diz aqui: não tomar mais de quatrocentas."],
		"lines_loop_3": ["Não posso dar-lhe nada para isso. O senhor não está a dormir."]})
	add("Assistant", "town_pharmacist_2", A.FILE, Vector3(1.95, 0, -2.85), 0.0, {"work_at": Vector3(1.95, 1.35, -3.36), "who": "Ajudante",
		"lines": ["Estou a contar caixas. São sempre as mesmas.", "Falta uma de MEMORIL. Deve ter-se esquecido alguém."],
		"lines_loop_2": ["Contei-as ontem. Dão quatrocentas e onze."], "lines_loop_3": ["Quatrocentas e doze. Ontem faltava uma."]})
	add("Patient", "town_old_woman", A.CHAT, Vector3(-1.15, 0, -0.95), 0.0, {"talk_group": "farmacia", "look_at": Vector3(-1.2, 1.5, -2.6), "who": "Senhora",
		"lines": ["É para o meu marido. Não consegue dormir desde a tempestade.", "Ele diz que a nossa porta estava do outro lado."],
		"lines_loop_2": ["O meu marido diz que já vim cá hoje. Que disparate."], "lines_loop_3": ["Qual marido?"]})
	add("Waiting", "town_drunk", A.LOUNGE, Vector3(hx - 0.42, 0, 0.8), HALF, {"seat_height": SEAT_WAITING, "look_point": Vector3(0, 1.2, -2.0), "who": "Homem à espera",
		"lines": ["Tirei a senha. Quarenta e sete.", "Estão no seis. Estão sempre no seis."],
		"lines_loop_2": ["Seis. Quarenta e sete. Está a ver?"], "lines_loop_3": ["Se chamarem o meu número, não responda."]})
	add("Shopper", "town_red_coat", A.BROWSE, Vector3(-1.4, 0, STREET), 0.0, {"held": H.BAG, "speed": 1.05, "carry_from": 5, "carry_to": 0, "stops": [
		[Vector3(-2.2, 0, STREET), Vector3(-8, 1.4, 6.0), 8.0], [Vector3(0.0, 0, 4.7)], [Vector3(-0.35, 0, 2.5)],
		[Vector3(-1.05, 0, 0.9), Vector3(-1.75, 1.1, 0.9), 8.0], [Vector3(0.2, 0, -0.4)], [Vector3(0.75, 0, -1.0), Vector3(0.75, 1.2, -1.9), 7.0],
		[Vector3(0.15, 0, 1.4)], [Vector3(0.0, 0, 4.7)]],
		"who": "Cliente", "lines": ["Só vim buscar pensos. Não me lembro onde me cortei.", "Desculpe, estava à minha frente? Parecia que sim."],
		"lines_loop_2": ["Compro isto todos os dias. Em casa não há nenhuma caixa."], "lines_loop_3": ["O corte já sarou. Não faz mal. Compro na mesma."]})
	close_shop()

func bar() -> void:
	open_shop("AvenueW_-38_2", "floor_bar", Color(1.0, 0.55, 0.3), 0.5)
	lining("wall_bar", "wood_dark", 1.15)
	for i in 4:
		put("bar_counter", Vector3(-3.85 + i * 1.2, 0, -1.75))
	put("bar_back", Vector3(-3.2, 0, -3.54))
	put("bar_back", Vector3(-0.72, 0, -3.54))
	put("beer_taps", Vector3(-2.05, 1.1, -1.8), PI)
	put("cash_register", Vector3(-0.25, 1.1, -1.85), PI)
	put("glasses", Vector3(-3.95, 1.1, -1.85))
	for i in 5:
		put("bar_stool", Vector3(-3.9 + i * 0.88, 0, -1.08))
	put("beer_mug", Vector3(-3.02, 1.1, -1.55))
	put("jukebox", Vector3(1.55, 0, -3.45))
	put("pool_table", Vector3(2.75, 0, 0.1), HALF)
	put("pendant_green", Vector3(2.75, 3.38 - FLOOR, -0.4))
	put("pendant_green", Vector3(2.75, 3.38 - FLOOR, 0.6))
	put("cue_rack", Vector3(hx - 0.02, 0, 0.1), -HALF)
	put("sign_1", Vector3(3.4, 2.1, -3.73))
	put("dartboard", Vector3(-hx + 0.02, 1.7, 2.9), HALF)
	put("poster_memory_4", Vector3(-hx + 0.02, 1.75, 0.4), HALF, OFFICE)
	var t1 := Vector3(-2.75, 0, 1.35)
	table(t1, [0.0, PI])
	put("beer_mug", t1 + Vector3(0.2, 0.76, 0.05))
	table(Vector3(3.55, 0, 3.0), [HALF, -HALF])
	for x in [-3.4, -1.6]:
		put("pendant_warm", Vector3(x, 3.38 - FLOOR, -1.6))
	put("pendant_warm", Vector3(t1.x, 3.38 - FLOOR, t1.z))
	light(Vector3(-2.4, 2.1, -1.9), Color(1.0, 0.6, 0.28), 0.9, 4.0)
	light(Vector3(2.75, 2.1, 0.1), Color(1.0, 0.82, 0.5), 1.0, 3.2)
	light(Vector3(-2.7, 2.0, 1.4), Color(1.0, 0.55, 0.28), 0.6, 2.8)
	light(Vector3(1.55, 1.1, -2.7), Color(1.0, 0.35, 0.2), 0.7, 2.4)
	sound("Jukebox", "jukebox_waltz.wav", Vector3(1.55, 1.0, -3.2), -13.0, 14.0)
	add("Barman", "town_barman", A.WIPE, Vector3(-1.55, 0, -2.45), PI, {"held": H.BEER, "work_at": Vector3(-1.55, 1.12, -1.9), "look_at": Vector3(0.2, 1.5, 3.0),
		"who": "Barman", "lines": ["Turno da noite, não é? Vê-se logo.", "Este copo não fica limpo. Já lhe disse isso?"],
		"lines_loop_2": ["O copo continua sujo. O mesmo sítio, a mesma mancha.", "A conta de ontem ainda está aberta. Também diz Marsh."],
		"lines_loop_3": ["Fecho quando alguém sair. Ainda não saiu ninguém."]})
	var stool := func(i: int) -> Vector3: return Vector3(-3.9 + i * 0.88, 0, -1.08)
	add("Drinker1", "town_docker_2", A.CHAT, stool.call(0), 0.0, {"held": H.BEER, "seat_height": SEAT_STOOL, "foot_height": 0.26, "talk_group": "bar", "work_point": Vector3(0, 1.14, -0.42), "look_at": Vector3(-1.5, 1.6, -2.4),
		"who": "Estivador", "lines": ["Venho do porto. Aquele barco não descarrega há semanas.", "Ninguém sabe o que lá vem. Ninguém pergunta."],
		"lines_loop_2": ["O barco? Que barco? ...Ah. Esse barco."], "lines_loop_3": ["O metro das docas voltou a andar. Só para um lado."]})
	add("Drinker2", "town_student", A.CHAT, stool.call(1), 0.0, {"held": H.BEER, "seat_height": SEAT_STOOL, "foot_height": 0.26, "talk_group": "bar", "work_point": Vector3(0, 1.14, -0.42), "look_at": Vector3(-1.5, 1.6, -2.4),
		"who": "Estudante", "lines": ["Esta música não acaba. Já reparou?", "Dura 38 segundos. Contei pelas moedas."],
		"lines_loop_2": ["Pus outra moeda. Tocou a mesma."], "lines_loop_3": ["Tirei a ficha da parede. Ouça."]})
	add("Sleeper", "town_grey_coat", A.SLEEP, stool.call(4), 0.0, {"seat_height": SEAT_STOOL, "foot_height": 0.26, "work_point": Vector3(0, 1.12, -0.44),
		"who": "Homem a dormir", "lines": ["Mmh... mais cinco minutos.", "...despertador... já vou..."], "lines_loop_3": ["(Diz o teu nome a dormir.)"]})
	add("PoolPlayer", "town_sailor", A.CUE, Vector3(2.65, 0, 1.75), 0.0, {"held": H.CUE, "who": "Marinheiro",
		"lines": ["Shh. Só me falta a preta.", "Falta-me sempre a preta."], "lines_loop_2": ["Acertei-lhe ontem. Hoje está outra vez na mesa."], "lines_loop_3": ["Não há nenhuma jogada possível. Já as fiz todas."]})
	add("PoolRival", "town_fisherman", A.STAND, Vector3(1.6, 0, -0.75), -2.3, {"held": H.CUE, "look_at": Vector3(2.75, 0.9, 0.2), "who": "Pescador",
		"lines": ["Ele demora. Nunca mais é a minha vez.", "No cais ainda é pior. Lá nem o mar se mexe."], "lines_loop_2": ["Ainda não é a minha vez."], "lines_loop_3": ["Não jogo há quatrocentas e onze noites."]})
	add("TableDrinker", "town_drunk", A.COFFEE, seat_at(t1, 0.0), 0.0, {"held": H.BEER, "seat_height": SEAT_CAFE, "work_point": Vector3(0, 0.82, -0.42), "look_at": t1 + Vector3(0, 1.1, -0.8), "who": "Cliente",
		"lines": ["Sente-se. Essa cadeira é sua.", "Guardo-a para um amigo. Trabalha à noite."], "lines_loop_2": ["Ele disse que vinha. Tem o seu casaco."], "lines_loop_3": ["Sentou-se finalmente. ...Não. Continua em pé."]})
	close_shop()

func laundry() -> void:
	open_shop("AvenueW_-38_4", "floor_laundry_tile", Color(0.88, 0.97, 1.0), 0.9)
	lining("wall_white", "bath_wall", 1.3)
	for i in 8:
		var w := put("washer", Vector3(-3.9 + i * 0.76, 0, -3.36))
		w.set("phase", fposmod(i * 11.3, 38.0))
		w.set("running", not i in [2, 5])
	for i in 4:
		var d := put("dryer_stack", Vector3(-hx + 0.38, 0, -2.2 + i * 0.78), HALF)
		d.set("phase", fposmod(i * 7.7 + 5.0, 38.0))
	put("folding_table", Vector3(2.6, 0, 0.0))
	put("bench", Vector3(-1.6, 0, -0.35))
	put("bench", Vector3(-3.0, 0, 3.3))
	put("detergent_shelf", Vector3(hx - 0.15, 1.15, -1.4), -HALF)
	put("vending_machine", Vector3(hx - 0.42, 0, 1.6), -HALF, OFFICE)
	put("laundry_basket", Vector3(3.9, 0, 0.1), 0.2)
	put("laundry_basket", Vector3(-3.05, 0, -2.4), 0.4)
	put("laundry_basket", Vector3(2.7, 0, -2.6), -0.2)
	put("sign_2", Vector3(3.1, 2.1, -3.73))
	put("sign_7", Vector3(hx - 0.02, 2.2, 0.3), -HALF)
	for z in [-2.2, 0.4, 2.6]:
		for x in [-3.0, 0.0, 3.0]:
			put("fluorescent", Vector3(x, 3.41 - FLOOR, z))
	light(Vector3(-3.0, 2.7, -1.0), Color(0.85, 0.96, 1.0), 0.8, 4.8)
	light(Vector3(3.0, 2.7, -0.6), Color(0.85, 0.96, 1.0), 0.8, 4.8)
	sound("Machines", "washers_loop.wav", Vector3(-1.0, 0.8, -3.0), -13.0, 13.0)
	add("Laundress", "town_laundress", A.FOLD, Vector3(2.6, 0, 0.72), 0.0, {"held": H.CLOTH, "work_point": Vector3(0, 0.93, -0.42), "who": "Dona da lavandaria",
		"lines": ["As camisas da Meridian saem sempre com o mesmo nome no colarinho.", "Marsh. Todas elas."],
		"lines_loop_2": ["Já dobrei esta. Tenho a certeza de que já dobrei esta."], "lines_loop_3": ["Quatrocentas e doze camisas. Um só homem. Como é que consegue?"]})
	add("Watcher", "town_old_man", A.AUDIENCE, Vector3(-2.1, 0, -0.42), 0.0, {"seat_height": SEAT_BENCH, "look_at": Vector3(-1.6, 0.5, -3.0), "who": "Homem no banco",
		"lines": ["Gosto de ver rodar.", "Se olhar tempo suficiente, começa a rodar para o outro lado."], "lines_loop_2": ["Está a ver? Outro lado."], "lines_loop_3": ["A minha roupa não está lá dentro. Não sei de quem é."]})
	add("Reader", "town_student", A.READ, Vector3(-1.15, 0, -0.42), 0.0, {"seat_height": SEAT_BENCH, "held": H.PAPER, "look_at": Vector3(1.0, 1.4, 1.5), "who": "Estudante",
		"lines": ["Faltam 38 segundos.", "Já faltavam 38 segundos quando me sentei."], "lines_loop_2": ["Li esta página ontem. Hoje tem mais uma linha."], "lines_loop_3": ["A linha nova diz: 'e ele voltou a perguntar'."]})
	add("Loader", "town_green_knit", A.BROWSE, Vector3(1.1, 0, -2.2), 0.0, {"held": H.CLOTH, "speed": 0.95, "carry_from": 0, "carry_to": 2, "stops": [
		[Vector3(2.65, 0, -1.9), Vector3(2.7, 0.3, -2.6), 6.0], [Vector3(0.9, 0, -2.1)], [Vector3(-0.1, 0, -2.45), Vector3(-0.1, 0.55, -3.1), 9.0],
		[Vector3(0.9, 0, -2.1)], [Vector3(1.05, 0, 2.4), Vector3(0.8, 1.4, 6.0), 9.0], [Vector3(0.95, 0, -1.8)]],
		"who": "Cliente", "lines": ["Perdi uma meia. Encontrei três.", "Esta não é minha. Esta também não."], "lines_loop_2": ["Quanto mais lavo, mais roupa há."], "lines_loop_3": ["Encontrei um casaco. Tem um pombo no bolso. Tinha."]})
	add("Cleaner", "town_cleaner", A.MOP, Vector3(-3.7, 0, 1.6), 0.6, {"held": H.MOP, "who": "Empregado",
		"lines": ["Cuidado, está molhado.", "Vem de baixo. Limpo e volta a subir."], "lines_loop_2": ["Sabe a sal. Aqui, tão longe do porto."], "lines_loop_3": ["Isto não é água da chuva."]})
	close_shop()

func tobacco() -> void:
	open_shop("AvenueE_-38_1", "floor_wood", Color(1.0, 0.78, 0.5), 0.75)
	lining("wall_tobacco", "wood_dark", 1.0)
	for i in 3:
		put("tobacco_counter", Vector3(-2.35 + i * 1.2, 0, -1.75))
	put("tobacco_wall", Vector3(-1.85, 0.95, -3.62))
	put("tobacco_wall", Vector3(0.4, 0.95, -3.62))
	put("cash_register", Vector3(0.05, 1.05, -1.8), PI)
	put("lottery_box", Vector3(-1.2, 1.05, -1.65))
	put("magazine_rack", Vector3(-hx + 0.23, 0, 0.3), HALF)
	put("magazine_rack", Vector3(-hx + 0.23, 0, 1.75), HALF)
	put("newspaper_stack", Vector3(hx - 0.28, 0, 0.6), -HALF)
	put("postcard_stand", Vector3(2.2, 0, 2.6), 0.4)
	put("sign_4", Vector3(hx - 0.02, 2.0, -1.4), -HALF)
	put("sign_6", Vector3(hx - 0.02, 1.95, 0.6), -HALF)
	put("pendant_warm", Vector3(-1.2, 3.38 - FLOOR, -1.5))
	put("pendant_warm", Vector3(0.6, 3.38 - FLOOR, 1.2))
	light(Vector3(-1.0, 2.2, -2.2), Color(1.0, 0.75, 0.45), 0.8, 3.6)
	light(Vector3(-0.6, 2.3, 1.2), Color(1.0, 0.75, 0.45), 0.6, 3.8)
	add("Tobacconist", "town_tobacconist", A.READ, Vector3(-1.15, 0, -2.5), PI, {"held": H.PAPER, "look_at": Vector3(0.0, 1.5, 2.5), "who": "Dono da tabacaria",
		"lines": ["Leve um jornal. É o de hoje. É sempre o de hoje.", "Lotaria? Saiu o 412. Sai sempre."],
		"lines_loop_2": ["O camião dos jornais não veio. Estavam cá à porta na mesma."], "lines_loop_3": ["Vendi-lhe este jornal quatrocentas e onze vezes. Nunca o leu até ao fim."]})
	add("Browser", "town_clerk", A.READ, Vector3(-1.95, 0, 1.0), HALF, {"held": H.PAPER, "look_at": Vector3(-3.0, 1.2, 1.0), "who": "Cliente",
		"lines": ["Estou só a ver. Não vou comprar.", "Esta revista tem uma fotografia da minha rua. Com uma porta a mais."],
		"lines_loop_2": ["Agora tem duas portas a mais."], "lines_loop_3": ["Na fotografia há um homem à minha frente, a ler por cima do meu ombro."]})
	add("Smoker", "town_docker_3", A.BROWSE, Vector3(1.0, 0, STREET), 0.0, {"held": H.BOX, "speed": 1.1, "carry_from": 2, "carry_to": 0, "stops": [
		[Vector3(1.6, 0, STREET + 0.2), Vector3(4.0, 1.5, 9.0), 12.0], [Vector3(0.0, 0, 4.7)], [Vector3(0.0, 0, -0.95), Vector3(0.0, 1.15, -1.8), 7.0],
		[Vector3(0.55, 0, 0.6)], [Vector3(1.65, 0, 0.95), Vector3(2.75, 0.5, 0.7), 5.0], [Vector3(0.0, 0, 2.8)], [Vector3(0.0, 0, 4.7)]],
		"who": "Estivador", "lines": ["Um maço de DOCAS. O último, prometo.", "Deixei de fumar ontem. E anteontem."],
		"lines_loop_2": ["O maço está sempre cheio de manhã. Poupa-se."], "lines_loop_3": ["Vá ao cais. Há lá um telefone que toca para si."]})
	note("SolarStorm", Vector3(hx - 0.3, 0.53, 0.62), "Diário de Vesper", "clipping_solar",
		"DIÁRIO DE VESPER\n\nTEMPESTADE SOLAR PREOCUPA\n\nOs cientistas culpam uma tempestade solar invulgar pelos relatos de desorientação em todo o mundo. Os especialistas pedem à população que mantenha a calma.\n\n(A data do artigo não é a data do jornal. O jornal é de hoje. O artigo é de amanhã.)")
	note("FirstCase", Vector3(-hx + 0.36, 0.72, 0.3), "Recorte antigo", "clipping_first_case",
		"3 de novembro de 2031\n\nUm funcionário da Meridian disse à polícia que o seu apartamento, no Bloco 14, «ontem ficava do outro lado das escadas». Os vizinhos confirmaram que o apartamento não mudou de sítio. Os médicos falam em excesso de trabalho.\n\nO homem não quis dizer mais nada.\n\n(Bloco 14. É a tua morada.)")
	close_shop()

## Recorte legível pousado num móvel.
func note(name_: String, pos: Vector3, prompt: String, flag: String, text: String) -> void:
	var n := StaticBody3D.new()
	n.name = name_
	n.set_script(load("res://scripts/note.gd"))
	n.set("prompt", prompt)
	n.set("flag", flag)
	n.set("text", text)
	room.add_child(n)
	n.position = pos
	var mi := MeshInstance3D.new()
	mi.name = "Mesh"
	var bm := BoxMesh.new()
	bm.size = Vector3(0.24, 0.006, 0.3)
	bm.material = load("res://materials/paper_note.tres")
	mi.mesh = bm
	mi.rotation.y = 0.35
	n.add_child(mi)
	var cs := CollisionShape3D.new()
	cs.name = "Shape"
	var bs := BoxShape3D.new()
	bs.size = Vector3(0.36, 0.16, 0.36)
	cs.shape = bs
	n.add_child(cs)

func clocks() -> void:
	open_shop("AvenueE_-38_2", "floor_wood", Color(1.0, 0.84, 0.6), 0.75)
	lining("wall_clock", "wood_dark", 0.95)
	for x in [-1.45, 0.0, 1.45]:
		put("watch_case", Vector3(x, 0, -1.7))
	put("cash_register", Vector3(2.55, 0.79, -1.7), PI)
	put("nightstand", Vector3(2.55, 0, -1.7), 0.0, "res://scenes/props/furniture/")
	for i in 3:
		put("grandfather_clock", Vector3(-hx + 0.2, 0, -0.6 + i * 1.25), HALF)
	put("watch_bench", Vector3(hx - 0.34, 0, 0.7), -HALF)
	put("cafe_chair", Vector3(hx - 0.98, 0, 0.7), -HALF, OFFICE)
	put("sign_5", Vector3(hx - 0.02, 2.05, 0.7), -HALF)
	put("rug", Vector3(-0.4, 0, 1.3), 0.0, OFFICE)
	var faces := ["face_home", "face_station", "face_meridian"]
	var spots := [[-3.1, 2.5, 0.2], [-2.4, 1.75, 0.15], [-1.65, 2.55, 0.17], [-0.9, 1.85, 0.24], [-0.1, 2.65, 0.15], [0.55, 2.0, 0.17], [1.25, 2.6, 0.2], [1.9, 1.8, 0.15], [2.6, 2.45, 0.24]]
	for i in spots.size():
		var c := Node3D.new()
		c.name = "WallClock%d" % i
		c.set_script(load("res://scripts/clocks/analog_clock.gd"))
		c.set("radius", spots[i][2])
		c.set("face_texture", load("res://textures/clocks/%s.png" % faces[i % 3]))
		c.set("rim_color", [Color(0.36, 0.2, 0.1), Color(0.12, 0.11, 0.1), Color(0.6, 0.45, 0.2)][(i * 2 + i / 3) % 3])
		c.set("tick_sound", i % 4 == 0)
		room.add_child(c)
		c.position = Vector3(spots[i][0], spots[i][1], -3.74)
	put("pendant_warm", Vector3(0, 3.38 - FLOOR, -1.4))
	put("pendant_warm", Vector3(0, 3.38 - FLOOR, 1.4))
	light(Vector3(0, 2.3, -2.4), Color(1.0, 0.8, 0.52), 0.9, 4.2)
	light(Vector3(hx - 0.7, 1.5, 0.7), Color(1.0, 0.85, 0.6), 0.7, 2.6)
	light(Vector3(-hx + 1.2, 2.2, 0.8), Color(1.0, 0.75, 0.45), 0.6, 3.2)
	add("Watchmaker", "town_watchmaker", A.REPAIR, Vector3(hx - 0.94, 0, 0.7), -HALF, {"seat_height": SEAT_CAFE, "work_at": Vector3(hx - 0.42, 0.82, 0.7), "who": "Relojoeiro",
		"lines": ["Todos certos ao segundo. É isso que me preocupa.", "Um relógio devia atrasar-se. É assim que se sabe que está vivo."],
		"lines_loop_2": ["O seu despertador? 06:47. Não o consigo pôr noutra hora."], "lines_loop_3": ["Parei-os todos ontem à noite. Nenhum quis ficar parado."]})
	add("Seller", "town_clerk", A.WIPE, Vector3(-0.35, 0, -2.45), PI, {"held": H.CLOTH, "work_at": Vector3(-0.35, 1.06, -1.85), "look_at": Vector3(0.0, 1.5, 3.0), "who": "Vendedora",
		"lines": ["Posso ajudar? Temos horas para todos os gostos.", "Este avança trinta e oito segundos e volta atrás. É uma edição limitada."],
		"lines_loop_2": ["Experimente. ...Fica-lhe tão bem como ontem."], "lines_loop_3": ["Que horas são? Por favor. Os clientes nunca me dizem."]})
	add("Customer", "town_grey_coat", A.BROWSE, Vector3(-0.8, 0, 1.6), 0.0, {"speed": 0.8, "stops": [
		[Vector3(-2.55, 0, 0.1), Vector3(-3.8, 1.7, 0.1), 11.0], [Vector3(-1.5, 0, 0.0)], [Vector3(-1.4, 0, -0.95), Vector3(-1.4, 0.95, -1.7), 9.0],
		[Vector3(0.9, 0, -0.9), Vector3(1.2, 2.2, -3.7), 8.0], [Vector3(0.6, 0, 1.6), Vector3(0.6, 1.5, 6.0), 6.0], [Vector3(-1.6, 0, 1.4)]],
		"who": "Cliente", "lines": ["Procuro um relógio que não faça barulho à noite.", "O meu parou às 06:47. O outro também."],
		"lines_loop_2": ["Estão todos a dizer a mesma coisa. Não ouve?"], "lines_loop_3": ["Batem ao mesmo tempo que o meu coração. Ponha a mão. ...Está a ver? Nada."]})
	close_shop()
