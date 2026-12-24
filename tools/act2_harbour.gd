extends "act2_lib.gd"
## Porto de Vesper: Rua do Cais, docas, armazém 14, hospital central e, na cave, a morgue com as 411 gavetas.
## O mar fica a nascente (+X). O hospital fica em x de -31 a -7 e z de -6 a 22; a morgue por baixo, em y = -30.
const F := 0.15 ## altura dos passeios, do cais e do piso do hospital
const M := -30.0 ## piso da morgue
const TOP := 3.4 ## teto do hospital
const COLD := Color(0.84, 1.0, 0.92)
const WARM := Color(1.0, 0.74, 0.42)
var rng := RandomNumberGenerator.new()

func _initialize() -> void:
	rng.seed = 411
	start("Porto")
	var g := group(here, "Ground"); var level := here
	here = g; _ground()
	here = group(level, "Buildings"); _buildings()
	here = group(level, "Docks"); _docks()
	here = group(level, "Warehouse"); _warehouse()
	here = group(level, "Hospital"); _hospital_shell()
	var inside := group(level.get_node("Hospital"), "Interior")
	inside.set_script(load("res://scripts/shops/interior.gd"))
	inside.set("room", AABB(Vector3(-31, 0, -6), Vector3(24, 4, 28)))
	here = inside; _hospital()
	var morgue := group(level, "Morgue")
	morgue.set_script(load("res://scripts/shops/interior.gd"))
	morgue.set("room", AABB(Vector3(-33, M, 0), Vector3(31, 4, 6)))
	here = morgue; _morgue()
	_logic()
	save("res://scenes/act2/porto.tscn")

# ---------------------------------------------------------------- rua, mar e prédios

func _ground() -> void:
	slab("Road", Vector3(-4, -1, -65), Vector3(4, 0, 65), "street_asphalt_wet")
	slab("SidewalkW", Vector3(-7.4, -1, -65), Vector3(-4, F, 65), "street_pavement")
	slab("SidewalkE", Vector3(4, -1, -65), Vector3(7, F, 65), "street_pavement")
	slab("Quay", Vector3(7, -6, -65), Vector3(26, F, 65), "quay")
	slab("QuayEdge", Vector3(25.5, F, -65), Vector3(26, F + 0.14, 65), "wall_concrete")
	water(Vector3(98, -1.5, 0), Vector2(146, 300))
	sound(here, "Sea", "res://audio/act2/sea_loop.wav", Vector3(30, 0, -20), -6.0, 60.0)
	sound(here, "Sea2", "res://audio/act2/sea_loop.wav", Vector3(30, 0, 34), -6.0, 60.0).set("start_at", 7.0)
	for i in 9: # a outra margem, que ninguém sabe dizer qual é
		var h := rng.randf_range(12, 34)
		slab("FarShore", Vector3(146 + i % 3 * 5, -2, -100 + i * 23), Vector3(156 + i % 3 * 5, h, -86 + i * 23 + rng.randf_range(0, 6)), "wall_facade_022b")
	prop("lighthouse", Vector3(92, -1.5, 52))
	var beam := MeshInstance3D.new()
	beam.name = "Beam"
	beam.set_script(load("res://scripts/street/light_cone.gd"))
	beam.set("height", 70.0); beam.set("bottom_radius", 7.0); beam.set("top_radius", 0.7); beam.set("strength", 0.3); beam.set("color", Color(1, 0.85, 0.55))
	var pivot := group(here, "Beacon")
	pivot.set_script(load(S + "beacon.gd"))
	pivot.position = Vector3(92, 15.8, 52)
	pivot.rotation.y = 2.2
	pivot.add_child(beam)
	beam.rotation.x = HALF
	var birds := group(here, "Gulls")
	birds.set_script(load("res://scripts/street/birds.gd"))
	birds.set("count", 9); birds.set("height", 13.0); birds.set("radius", 15.0); birds.set("bird_seed", 41); birds.set("player_path", NodePath("../../../Player"))

## Prédio com janelas: face para +Z local. at é o meio da fachada, no chão.
func building(name_: String, at: Vector3, yaw: float, w: float, h: float, d: float, m: String, style := "facade_window", ground := "door") -> void:
	var keep := here
	here = group(keep, name_)
	here.position = at
	here.rotation.y = yaw
	slab("Core", Vector3(-w / 2, 0, -d), Vector3(w / 2, h, 0), m)
	slab("Cornice", Vector3(-w / 2 - 0.15, h - 0.35, -d), Vector3(w / 2 + 0.15, h, 0.15), "wall_concrete")
	slab("Band", Vector3(-w / 2, 3.4, 0), Vector3(w / 2, 3.55, 0.12), "wall_concrete")
	var step := 3.0 if style.ends_with("wide") else 2.4
	var cols := maxi(1, int((w - 1.2) / step))
	step = (w - 1.2) / cols
	for fl in int((h - 1.0) / 3.0):
		for c in cols:
			var x := -w / 2 + 0.6 + step * (c + 0.5)
			if fl == 0:
				if ground == "garage" and c % 2 == 0:
					put(STREET + "facade_garage", Vector3(x, 0, 0.005))
				elif ground == "door" and c == cols / 2:
					put(STREET + "facade_door", Vector3(x, 0, 0.005))
				elif ground == "door":
					put(STREET + style, Vector3(x, 0.9, 0.005))
			else:
				put(STREET + style + ("_lit" if rng.randf() < 0.18 else ""), Vector3(x, 0.9 + fl * 3.0, 0.005))
	here = keep

func _buildings() -> void:
	building("Block0", Vector3(-7, F, -53), HALF, 22, 13, 10, "wall_brick", "facade_window_tall", "garage")
	building("Block1", Vector3(-7, F, -32), HALF, 16, 16.5, 10, "wall_stacked_brick")
	building("Block2", Vector3(-7, F, -15.5), HALF, 13.5, 10.5, 10, "wall_mixed_brick", "facade_window_wide")
	building("Block3", Vector3(-7, F, 31), HALF, 14, 14, 10, "wall_stacked_brick", "facade_window", "")
	building("Block4", Vector3(-7, F, 45.5), HALF, 13, 9.5, 10, "wall_brick", "facade_window_wide", "garage")
	building("Block5", Vector3(-7, F, 58.8), HALF, 12, 16, 10, "wall_mixed_brick", "facade_window_tall")
	building("NorthEnd", Vector3(9.5, 0, -65), 0, 34, 8, 6, "wall_brick", "facade_window_wide", "garage")
	building("SouthEnd", Vector3(9.5, 0, 65), PI, 34, 8, 6, "wall_mixed_brick", "facade_window_wide", "garage")
	for z in [-48.0, -26.0, -4.0, 24.0, 44.0]:
		put(STREET + "street_lamp", Vector3(-4.4, F, z))
	for z in [-37.0, -15.0, 9.0, 33.0, 55.0]:
		put(STREET + "street_lamp", Vector3(4.4, F, z), PI)
	for z in [-22.0, 2.0, 22.0, 35.5]:
		put(STREET + "street_lamp", Vector3(25.0, F, z), PI)
	prop("metro_entrance", Vector3(-6.35, F, 31), HALF)
	lamp(Vector3(-5.6, 2.6, 31), Color(1, 0.86, 0.6), 1.1, 5.0, 0.02)
	for c in [[Vector3(-3.0, 0, -20), 0, Color(0.42, 0.06, 0.05)], [Vector3(3.0, 0, 17), 2, Color(0.62, 0.6, 0.55)], [Vector3(-3.0, 0, 50), 1, Color(0.12, 0.12, 0.13)]]:
		var car := AnimatableBody3D.new() # estacionados: ninguém volta a buscá-los
		car.name = "ParkedCar"
		car.set_script(load("res://scripts/street/car.gd"))
		car.set("model", c[1]); car.set("paint", c[2]); car.set("start", c[0]); car.set("finish", c[0] + Vector3(0, 0, 20 if c[0].x < 0 else -20)); car.set("headlights", false); car.set("engine_db", -80.0)
		here.add_child(car, true)
		car.position = c[0]
		car.process_mode = Node.PROCESS_MODE_DISABLED

# ---------------------------------------------------------------- docas

func _docks() -> void:
	var ship := prop("cargo_ship", Vector3(33.2, -1.5, -5.8))
	ship.set_meta("note", "o AURORA nunca é descarregado")
	sound(ship, "Horn", "res://audio/act2/ship_horn.wav", Vector3(0, 13, -20), 4.0, 160.0, false)
	prop("gantry_crane", Vector3(16, F, -8))
	var load_ := prop("crane_load", Vector3(33, 4.6, -8), 0.0, "CraneLoad")
	load_.set_script(load(S + "bob.gd"))
	load_.set("hoist", true); load_.set("height", 2.6); load_.set("period", 38.0); load_.set("roll_deg", 0.6)
	for b in [[29.0, 27.0, 0.2], [29.4, 36.0, -0.15], [28.6, 50.0, 0.1]]:
		var boat := prop("fishing_boat", Vector3(b[0], -1.35, b[1]), b[2])
		boat.set_script(load(S + "bob.gd"))
		boat.set("phase", b[1]); boat.set("period", 4.6)
	for b in [[48.0, 38.0], [62.0, -30.0]]:
		var buoy := prop("buoy", Vector3(b[0], -1.6, b[1]))
		buoy.set_script(load(S + "bob.gd"))
		buoy.set("roll_deg", 7.0); buoy.set("height", 0.2)
	for z in [-34.0, -18.0, 0.0, 16.0, 26.0, 40.0, 52.0]:
		prop("bollard", Vector3(24.9, F, z))
	# parque de contentores: corredores estreitos, com um contentor aberto lá para o fundo
	var kinds := ["container_red", "container_blue", "container_green", "container_sand"]
	for s in [[11.0, -23.0, 2], [20.5, -23.0, 1], [11.0, -28.4, 3], [18.0, -28.4, 2], [21.0, -33.8, 3], [11.0, -33.8, 1], [11.0, -39.2, 2],
			[18.2, -39.2, 3], [21.0, -44.6, 1], [11.0, -50.0, 3], [18.0, -50.0, 2], [12.0, -55.8, 2], [19.5, -55.8, 3]]:
		for k in s[2]:
			prop(kinds[rng.randi() % 4], Vector3(s[0] + (rng.randf_range(-0.15, 0.15) if k else 0.0), F + k * 2.6, s[1]), 0.0 if rng.randf() < 0.5 else PI)
	prop("container_open", Vector3(12.0, F, -44.6))
	lamp(Vector3(10.6, 2.1, -44.6), WARM, 0.7, 3.4, 0.03)
	lamp(Vector3(17.0, 6.0, -42.0), WARM, 1.6, 12.0)
	lamp(Vector3(16.0, 7.0, -30.8), WARM, 1.4, 11.0)
	note("Note_Tomorrow", Vector3(9.5, F + 0.51, -44.0), 0.3, "(A letra é a tua. A data é a de amanhã.)\n\nEntraste no contentor à procura de um sítio seco. Leste isto de pé.\nAgora vais levantar os olhos e contar os riscos na chapa. São 411.\nO último foste tu que o fizeste, ainda há pouco.\nDepois vais dobrar esta folha e pousá-la no mesmo sítio, porque é assim que eu a encontro.", "note_tomorrow")
	for z in range(7): # vedação do lado da rua
		if z != 3:
			prop("fence", Vector3(7.4, F, -60.0 + z * 6.2), HALF)
			prop("fence", Vector3(7.4, F, -57.0 + z * 6.2), HALF)
	# cais: carga, redes e trabalho
	for c in [[13.0, 4.0], [14.3, 4.1], [13.6, 5.4], [18.5, 6.0], [19.8, 5.9], [22.0, -2.0]]:
		prop("crate_meridian", Vector3(c[0], F, c[1]), rng.randf_range(-0.15, 0.15))
	prop("crate_meridian", Vector3(13.6, F + 0.96, 4.1), 0.2)
	for c in [[18.0, 12.5], [20.0, 13.0]]:
		prop("pallet_sacks", Vector3(c[0], F, c[1]), rng.randf_range(-0.3, 0.3))
	for c in [[9.0, 13.0], [9.6, 13.5], [9.0, 14.1], [23.2, 9.0]]:
		prop("barrel", Vector3(c[0], F, c[1]))
	prop("forklift", Vector3(17.0, F, 1.4), 0.5)
	prop("rope_coil", Vector3(24.0, F, 14.6)); prop("rope_coil", Vector3(24.3, F, 27.5))
	prop("fishing_gear", Vector3(22.8, F, 30.6), -1.2); prop("fishing_gear", Vector3(23.4, F, 47.5), -HALF)
	put(SHOPS + "bench", Vector3(20.0, F, 24.5), HALF); put(SHOPS + "bench", Vector3(8.0, F, 20.0), HALF)
	board(9, Vector3(8.0, 2.5, 34.6), -HALF, 2.4, 0.25)
	for z in [33.7, 35.5]:
		slab("SignPost", Vector3(8.04, F, z - 0.05), Vector3(8.14, 3.1, z + 0.05), "metal_grey")
	board(10, Vector3(10.95, 4.9, -3.42), 0.0, 1.4)
	board(15, Vector3(24.6, 1.6, 31.7), -HALF, 1.0)
	slab("SignPost", Vector3(24.62, F, 31.65), Vector3(24.7, 1.9, 31.75), "metal_grey")
	var phone := active("payphone", "payphone.gd", "Payphone", Vector3(8.2, F, 27.5), -HALF, {"horn_path": NodePath("../CargoShip/Horn")})
	var ring := sound(phone, "Ring", "res://audio/act2/payphone_ring.wav", Vector3(0, 1.5, 0), 0.0, 28.0, false)
	ring.stream = load("res://audio/act2/payphone_ring.wav")
	lamp(Vector3(8.0, 2.4, 27.5), Color(0.7, 0.85, 1.0), 0.9, 4.0)

	people = group(here, "People"); view = 48.0
	add("Foreman", "town_foreman", A.STAND, Vector3(12.2, F, 1.2), -1.9, {"who": "Capataz", "held": H.FOLDER, "look_at": Vector3(20, 1, -4), "talk_time": 4.6,
		"lines": ["Quatrocentas e onze caixas. Todas para a cave do hospital.", "Vazias pesam o mesmo que cheias. Já as pesei todas.", "O AURORA está a descarregar há três anos. Ou há três dias. Pergunta ao papel."]})
	add("Docker1", "town_docker_1", A.BROWSE, Vector3(22, F, -1), 0, {"who": "Estivador", "held": H.CRATE, "carry_from": 0, "carry_to": 2, "speed": 1.0,
		"stops": [[Vector3(22.6, F, -3.4), Vector3(30, 1, -3.4), 3.0], [Vector3(18.8, F, -2.6)], [Vector3(15.6, F, 4.4), Vector3(14.4, 1, 4.4), 2.6], [Vector3(15.8, F, -1.4)], [Vector3(20.6, F, -3.0)]],
		"lines": ["Descarrego isto todos os dias. O navio continua cheio.", "Não abra. Uma vez abri. Era o meu almoço, ainda quente."]})
	add("Docker2", "town_docker_2", A.BROWSE, Vector3(21, F, 8), 0, {"who": "Estivador", "held": H.CRATE, "carry_from": 1, "carry_to": 3, "speed": 1.1,
		"stops": [[Vector3(21.4, F, 6.6)], [Vector3(20.9, F, 7.3), Vector3(19.8, 1, 6.0), 2.2], [Vector3(16.4, F, 9.2)], [Vector3(16.6, F, 12.2), Vector3(18, 1, 12.5), 2.8], [Vector3(20.0, F, 10.2)]],
		"lines": ["O guindaste desce e sobe. Nunca pousa. Olhe bem.", "São trinta e oito segundos. Conte."]})
	add("Docker3", "town_docker_3", A.STAND, Vector3(9.4, F, 11.6), -2.6, {"who": "Estivador", "held": H.CIGARETTE, "look_at": Vector3(26, 1, 14),
		"lines": ["Pausa. Estou sempre na pausa.", "O doutor do hospital veio cá abaixo escolher as caixas. Ficou muito perto. Não gostei."]})
	add("Fisherman1", "town_fisherman", A.FISH, Vector3(25.1, F, 23.6), -HALF, {"who": "Pescador", "held": H.ROD, "lines": ["Não mordem. A água repete-se, percebe?", "Conta até trinta e oito e volta a mesma onda.", "Ontem pesquei um relógio. Marcava 06:47. Deitei-o fora. Voltou."]})
	add("Fisherman2", "town_old_man", A.FISH, Vector3(25.1, F, 44.0), -HALF, {"who": "Velho", "held": H.ROD, "lines": ["Do outro lado há outra cidade. Vêem-se as luzes.", "Nunca ninguém de lá acenou."]})
	add("Sailor1", "town_sailor", A.LOUNGE, Vector3(20.0, F, 24.5), -HALF, {"who": "Marinheiro", "held": H.BEER, "seat_height": 0.455, "talk_group": "quay", "lines": ["Ainda não saímos do porto. O mar é só isto, até ali.", "Fui à proa ver. A água acaba numa linha direita."]})
	add("Smoker", "town_grey_coat", A.WALK, Vector3(6, F, 0), 0, {"who": "Homem", "route": PackedVector3Array([Vector3(6.0, F, -14), Vector3(6.0, F, 24)]), "wait_time": 4.0, "lines": ["Desculpe. Pensei que era outra pessoa. É, não é?"]})
	add("Woman", "town_red_coat", A.WALK, Vector3(-5.6, F, 0), PI, {"who": "Mulher", "route": PackedVector3Array([Vector3(-5.8, F, 27), Vector3(-5.8, F, -40)]), "wait_time": 3.0, "lines": ["O metro? Hoje não há metro. Como é que veio?"]})

func _warehouse() -> void:
	wall("Wall", Vector3(9, F, 38), Vector3(23, F, 38), 6.0, "wall_brick", [[13, 18, 4.2]], 0.3)
	wall("Wall", Vector3(9, F, 60), Vector3(23, F, 60), 6.0, "wall_brick", [], 0.3)
	wall("Wall", Vector3(9, F, 38), Vector3(9, F, 60), 6.0, "wall_brick", [], 0.3)
	wall("Wall", Vector3(23, F, 38), Vector3(23, F, 60), 6.0, "wall_brick", [], 0.3)
	slab("Roof", Vector3(8.7, 6.1, 37.7), Vector3(23.3, 6.4, 60.3), "rust")
	for z in [43.5, 49.0, 54.5]:
		slab("Beam", Vector3(9.1, 5.6, z - 0.12), Vector3(22.9, 6.1, z + 0.12), "metal_grey")
	rain_block(Vector3(8.7, 0, 37.7), Vector3(23.3, 9.5, 60.3))
	board(11, Vector3(15.5, 5.0, 37.84), PI, 2.4, 0.35)
	for x in [10.8, 20.8]:
		put(STREET + "facade_window_wide_lit", Vector3(x, 2.6, 37.84), PI)
	for r in [[11.5, 58.9, PI], [14.4, 58.9, PI], [17.3, 58.9, PI], [20.2, 58.9, PI], [12.0, 53.2, 0.0], [15.0, 53.2, 0.0], [12.0, 52.3, PI], [15.0, 52.3, PI], [12.0, 47.0, 0.0], [12.0, 46.1, PI]]:
		prop("file_rack", Vector3(r[0], F, r[1]), r[2])
	for c in [[21.8, 40.0], [21.8, 41.3], [20.6, 39.9], [21.7, 45.0], [21.8, 46.3], [10.2, 40.4], [10.2, 41.6]]:
		prop("crate_meridian", Vector3(c[0], F, c[1]), rng.randf_range(-0.1, 0.1))
	prop("crate_meridian", Vector3(21.7, F + 0.98, 40.7), 0.15); prop("barrel", Vector3(10.0, F, 43.0)); prop("pallet_sacks", Vector3(18.8, F, 47.6), 0.2)
	put(OFFICE + "desk", Vector3(20.2, F, 51.2), -HALF); put(OFFICE + "office_chair", Vector3(19.4, F, 51.2), -HALF); put(OFFICE + "filing_cabinet", Vector3(22.4, F, 53.4), -HALF); put(OFFICE + "crt_monitor_1", Vector3(20.4, F + 0.76, 50.85), -HALF)
	for p in [[15.5, 42.0], [18.5, 51.0], [13.5, 55.8]]:
		put(SHOPS + "pendant_green", Vector3(p[0], 6.0, p[1]))
		lamp(Vector3(p[0], 4.4, p[1]), WARM, 2.6, 11.0, 0.01)
	note("Note_Manifest", Vector3(20.1, F + 0.765, 51.55), -HALF - 0.2, "MERIDIAN RECORDS\nGuia de transporte n.º 0412\n\nOrigem: Bloco 14\nDestino: Hospital Central, cave\nConteúdo: 411 unidades, manter no frio\nFalta: 1 (segue a pé)\n\nAcesso ao elevador: a hora a que ele acorda.\n\nAssinado: E. Marsh\n(A assinatura é a tua.)", "note_manifest", 0.0, "Ler a guia")
	note("Note_Block14", Vector3(12.6, F + 1.03, 47.1), 0.2, "Processo do Bloco 14\n\nO funcionário do turno da noite insiste que o apartamento mudou de sítio. Mostrámos-lhe a planta. Disse que a planta também mudou.\nTransferido para residência vigiada.\n\nPedido de baixa: recusado. Motivo: já foi concedido ontem.", "note_block14")
	people = group(here, "People"); view = 34.0
	add("Clerk", "office_male_05", A.TYPE, Vector3(19.35, F, 51.2), -HALF, {"who": "Fiel de armazém", "seat_height": 0.48, "work_at": Vector3(20.0, F + 0.79, 51.2), "look_at": Vector3(20.5, 1.2, 50.9), "lines": ["Guia? Está aí em cima. Foi o senhor que a assinou.", "Hoje sai a última. A quatrocentos e doze vai pelo próprio pé."]})
	add("Stocker", "town_docker_2", A.BROWSE, Vector3(17, F, 45), 0, {"who": "Estivador", "held": H.CRATE, "carry_from": 0, "carry_to": 2, "stops": [[Vector3(20.3, F, 45.4), Vector3(21.6, 1, 45.4), 2.5], [Vector3(17.3, F, 45.4)], [Vector3(17.4, F, 56.6), Vector3(17.3, 1, 58.6), 3.0], [Vector3(17.2, F, 50.0)]],
		"lines": ["Arrumo-as por ordem. De manhã estão outra vez no cais.", "Está um processo com o seu nome em cada prateleira."]})
	add("Reader", "office_female_03", A.READ, Vector3(13.4, F, 56.0), PI, {"who": "Arquivista", "held": H.PAPER, "look_at": Vector3(13.4, 1.4, 58.8), "lines": ["Bloco 14, Bloco 14, Bloco 14. Só mudam as datas.", "Este aqui ainda não aconteceu."]})

# ---------------------------------------------------------------- hospital

func _hospital_shell() -> void:
	wall("Front", Vector3(-7.1, F, -6.2), Vector3(-7.1, F, 22.2), TOP + 0.2, "wall_concrete", [[6.4, 9.6, 2.7]], 0.2)
	wall("Side", Vector3(-31.2, F, -6.1), Vector3(-7, F, -6.1), TOP + 0.2, "wall_concrete")
	wall("Side", Vector3(-31.2, F, 22.1), Vector3(-7, F, 22.1), TOP + 0.2, "wall_concrete")
	wall("Back", Vector3(-31.3, F, -6.2), Vector3(-31.3, F, 22.2), TOP + 0.2, "wall_concrete")
	slab("Floor", Vector3(-31.2, -0.5, -6), Vector3(-7.0, F, 22), "floor_hospital_tile")
	slab("Ceiling", Vector3(-31.2, TOP, -6), Vector3(-7.2, TOP + 0.15, 22), "ceiling_tiles")
	slab("Upper", Vector3(-31.2, TOP + 0.2, -6.2), Vector3(-7.0, 16.0, 22.2), "wall_concrete")
	slab("Cornice", Vector3(-31.2, 15.6, -6.4), Vector3(-6.8, 16.1, 22.4), "wall_concrete")
	slab("Canopy", Vector3(-7.0, 2.95, 5.6), Vector3(-4.7, 3.2, 10.4), "metal_grey")
	for z in [5.8, 10.2]:
		slab("CanopyPost", Vector3(-4.9, F, z - 0.05), Vector3(-4.8, 2.95, z + 0.05), "metal_grey")
	for fl in 4:
		for i in 9:
			var z := -4.4 + i * 3.1
			put(STREET + "facade_window_wide" + ("_lit" if rng.randf() < 0.35 else ""), Vector3(-6.995, 4.5 + fl * 2.85, z), HALF)
	for z in [-3.6, 2.4, 13.4, 18.6]:
		put(STREET + "facade_window_wide_lit", Vector3(-6.995, F + 0.9, z), HALF)
	board(0, Vector3(-6.95, 5.1 - 1.2, 8.0), HALF, 3.4, 0.7).set("size", Vector2(3.4, 1.35))
	board(1, Vector3(-4.66, 3.32, 8.0), HALF, 1.4, 1.0).set("size", Vector2(2.6, 0.5))
	var cross := put(SHOPS + "green_cross", Vector3(-6.6, 8.4, 14.8), HALF)
	cross.name = "Cross"
	rain_block(Vector3(-31.4, 0, -6.4), Vector3(-6.9, 9.5, 22.4)); rain_block(Vector3(-7, 2.9, 5.6), Vector3(-4.7, 9.5, 10.4))
	lamp(Vector3(-5.7, 2.7, 8.0), COLD, 1.4, 7.0)
	var leaf := put(OFFICE + "glass_door", Vector3(-7.1, F, 9.02)); leaf.set("open_angle", 95.0); leaf.set("start_open", true); leaf.name = "DoorL"
	leaf = put(OFFICE + "glass_door", Vector3(-7.1, F, 6.98), PI); leaf.set("open_angle", -95.0); leaf.set("start_open", true); leaf.name = "DoorR"
	for z in [6.68, 9.32]:
		slab("DoorSide", Vector3(-7.14, F, z - 0.28), Vector3(-7.06, 2.4, z + 0.28), "glass")
	slab("DoorTop", Vector3(-7.14, 2.35, 6.4), Vector3(-7.06, 2.85, 9.6), "metal_grey")

## Parede de hospital: azulejo até ao peito e tinta creme por cima.
func ward_wall(a: Vector3, b: Vector3, gaps := [], t := 0.16) -> void:
	var low := []
	for g in gaps:
		low.append([g[0], g[1], 1.35])
	wall("Tiles", a, b, 1.35, "wall_tile_hospital", low, t)
	var up := []
	for g in gaps:
		up.append([g[0], g[1], g[2] - 1.35])
	wall("Paint", a + Vector3(0, 1.35, 0), b + Vector3(0, 1.35, 0), TOP - F - 1.35, "wall_cream", up, t - 0.02)

func ceiling_light(x: float, z: float, energy := 1.0, reach := 6.5, flicker := 0.0) -> void:
	put(SHOPS + "fluorescent", Vector3(x, TOP, z))
	lamp(Vector3(x, TOP - 0.35, z), COLD, energy, reach, flicker)

func bed(pos: Vector3, yaw: float, look := "", who := "", lines := []) -> void:
	prop("hospital_bed", pos, yaw)
	if look == "":
		return
	prop("hospital_blanket", pos, yaw)
	add("Patient" + str(count), look, A.LIE, pos, yaw, {"who": who, "seat_height": 0.62, "lines": lines, "talk_time": 4.4})

func _hospital() -> void:
	people = group(here, "People"); view = 30.0
	sound(here, "Hum", "res://audio/act2/hospital_loop.wav", Vector3(-19, 2, 9), -10.0, 30.0)
	# forro das paredes de fora
	ward_wall(Vector3(-7.24, F, -6), Vector3(-7.24, F, 22), [[6.4, 9.6, 2.7]], 0.08)
	ward_wall(Vector3(-31.16, F, -6), Vector3(-31.16, F, 22), [], 0.08)
	ward_wall(Vector3(-31.2, F, -5.96), Vector3(-7.2, F, -5.96), [[-19.6, -18.0, 2.35]], 0.08)
	ward_wall(Vector3(-31.2, F, 21.96), Vector3(-7.2, F, 21.96), [], 0.08)
	# divisões
	ward_wall(Vector3(-17, F, -6), Vector3(-17, F, 22), [[6.4, 9.6, 2.5]])
	ward_wall(Vector3(-20, F, -6), Vector3(-20, F, 22), [[1.0, 2.2, 2.2], [13.0, 15.0, 2.3]])
	ward_wall(Vector3(-31.2, F, 5.9), Vector3(-20, F, 5.9))
	ward_wall(Vector3(-17, F, 0), Vector3(-7.2, F, 0), [[-12.0, -10.8, 2.2]])
	ward_wall(Vector3(-17, F, 16.1), Vector3(-7.2, F, 16.1), [[-13.0, -11.8, 2.2]])
	for l in [[-10, 4], [-14.4, 4], [-10, 8], [-14.4, 12], [-10, 12]]:
		ceiling_light(l[0], l[1], 0.9)
	ceiling_light(-18.5, -3.5, 0.8, 5.5, 0.05)
	ceiling_light(-18.5, 5.5, 0.7, 5.5); ceiling_light(-18.5, 11.5, 0.7, 5.5, 0.02); ceiling_light(-18.5, 18.5, 0.7, 5.5)
	ceiling_light(-28.5, 9.5, 0.8); ceiling_light(-23.0, 9.5, 0.7); ceiling_light(-28.5, 18.0, 0.8, 6.5, 0.02); ceiling_light(-23.0, 18.0, 0.7)
	ceiling_light(-12, -3, 0.9)

	# --- receção
	put(OFFICE + "reception_desk", Vector3(-14.9, F, 3.0), HALF)
	put(OFFICE + "crt_monitor_0", Vector3(-15.0, F + 0.8, 2.2), -HALF + 0.3); put(OFFICE + "office_chair", Vector3(-15.9, F, 3.0), -HALF)
	put(OFFICE + "filing_cabinet", Vector3(-16.6, F, 0.9), HALF); put(OFFICE + "filing_cabinet", Vector3(-16.6, F, 1.5), HALF)
	board(6, Vector3(-16.9, 2.65, 3.0), HALF, 1.8, 0.3); board(21, Vector3(-16.9, 1.9, 5.3), HALF, 0.8); board(22, Vector3(-10.6, 2.2, 15.99), PI, 0.9)
	poster(0, Vector3(-14.2, 1.75, 15.99), PI, 0.8); poster(1, Vector3(-9.0, 1.7, 0.1), 0.0, 0.7); poster(3, Vector3(-7.33, 1.7, 11.2), -HALF, 0.6); poster(2, Vector3(-16.9, 1.7, 11.0), HALF, 0.7)
	for x in [-15.6, -9.0]:
		put(SHOPS + "waiting_chairs", Vector3(x, F, 15.6), PI)
	put(SHOPS + "waiting_chairs", Vector3(-12.6, F, 11.0), PI); put(SHOPS + "waiting_chairs", Vector3(-10.8, F, 11.0), PI); put(SHOPS + "waiting_chairs", Vector3(-12.6, F, 11.75), 0.0)
	put(OFFICE + "vending_machine", Vector3(-7.8, F, 14.0), -HALF); put(OFFICE + "plant_tall", Vector3(-7.8, F, 4.6)); put(OFFICE + "water_cooler", Vector3(-16.6, F, 14.6), HALF)
	prop("wheelchair", Vector3(-8.0, F, 1.6), 2.4)
	var clock := Node3D.new(); clock.name = "Clock"; clock.set_script(load("res://scripts/clocks/analog_clock.gd")); clock.set("radius", 0.24)
	here.add_child(clock); clock.position = Vector3(-16.9, 2.6, 8.0 - 2.6); clock.rotation.y = HALF
	add("Receptionist", "town_nurse_1", A.TYPE, Vector3(-15.85, F, 3.0), -HALF, {"who": "Rececionista", "seat_height": 0.48, "work_at": Vector3(-15.2, F + 0.82, 2.6), "look_at": Vector3(-15.0, 1.2, 2.2), "talk_time": 4.4,
		"lines": ["Nome? ... Marsh. O senhor já deu entrada. Ainda agora.", "O Dr. Reed está à sua espera. Segunda porta do corredor.", "A cave é só para pessoal. O elevador pede um código. Não me pergunte, mudam-no todas as manhãs às 06:47."]})
	add("Waiting1", "town_old_woman", A.LOUNGE, Vector3(-15.2, F, 15.55), 0.0, {"who": "Senhora", "seat_height": 0.465, "lines": ["Tenho a senha 412. Vão na 411 desde que cheguei.", "O senhor sente-se. Isto passa. Passa sempre pelo mesmo sítio."]})
	add("Waiting2", "town_student", A.READ, Vector3(-9.4, F, 15.55), 0.0, {"who": "Rapariga", "held": H.PAPER, "seat_height": 0.465, "lines": ["O meu irmão está aí dentro. Os dois.", "Dizem que a minha rua tem duas versões. Eu só me lembro de três."]})
	add("Waiting3", "male_02", A.SLEEP, Vector3(-12.2, F, 11.0), 0.0, {"who": "Homem", "seat_height": 0.465, "lines": ["(Dorme. Os olhos mexem-se ao mesmo tempo que os teus.)"]})
	add("Waiting4", "female_02", A.LOUNGE, Vector3(-13.0, F, 11.75), PI, {"who": "Mulher", "seat_height": 0.465, "lines": ["Foi uma tempestade solar. Vinha no jornal. Vem sempre."]})
	add("Cleaner", "town_cleaner", A.MOP, Vector3(-18.4, F, 17.6), 0.2, {"who": "Empregada de limpeza", "held": H.MOP, "lines": ["Limpo este corredor de uma ponta à outra. Quando acabo, ainda não comecei.", "Na cave não limpo. Lá em baixo ninguém suja nada."]})
	add("Nurse", "town_nurse_2", A.BROWSE, Vector3(-18.5, F, 9), 0, {"who": "Enfermeira", "held": H.FOLDER, "stops": [[Vector3(-18.0, F, 8.0), Vector3(-10, 1, 8), 1.5], [Vector3(-18.2, F, 14.0)], [Vector3(-22.0, F, 14.0)], [Vector3(-27.6, F, 17.0), Vector3(-29.5, 1, 16.5), 4.0], [Vector3(-26.0, F, 14.0)], [Vector3(-22.6, F, 9.6), Vector3(-21.4, 1, 9.0), 4.0], [Vector3(-22.4, F, 14.0)], [Vector3(-18.2, F, 13.8)]],
		"lines": ["Cama 2? Essa é a sua. Fizemo-la de lavado.", "Por favor não acorde ninguém. Se acordarem, temos de começar outra vez."]})

	# --- enfermaria
	board(2, Vector3(-19.9, 2.62, 14.0), HALF, 1.4)
	bed(Vector3(-30.0, F, 8.2), -HALF, "town_patient_1", "Cama 1", ["Ouvi-te chegar ontem. Também trazias essa cara.", "Eles dizem infeção. A minha febre tem hora marcada."])
	bed(Vector3(-30.0, F, 12.0), -HALF)
	bed(Vector3(-30.0, F, 16.2), -HALF, "town_patient_2", "Cama 3", ["Tenho duas mães. Uma delas deixou de vir.", "Quando ela fechou os olhos, a outra continuou a frase."])
	bed(Vector3(-30.0, F, 20.2), -HALF, "town_patient_3", "Cama 4", ["(Mexe os lábios. Está a dizer o boletim do tempo.)"])
	bed(Vector3(-21.3, F, 8.0), HALF, "town_patient_1", "Cama 5", ["Conta as gavetas por mim. Eu parei na oitenta e sete."])
	bed(Vector3(-21.3, F, 11.0), HALF)
	bed(Vector3(-21.3, F, 17.2), HALF, "town_patient_3", "Cama 7", ["Trinta e oito. Trinta e oito. Trinta e oito.", "Agora chove."])
	bed(Vector3(-21.3, F, 20.2), HALF, "town_patient_2", "Cama 8", ["O doutor cheira a nada. Já reparaste?"])
	for z in [10.1, 14.1, 18.2]:
		prop("ward_curtain", Vector3(-29.9, F, z), HALF)
	for p in [[-30.8, 9.1], [-30.8, 17.2], [-20.5, 16.2]]:
		prop("iv_stand", Vector3(p[0], F, p[1]))
	prop("heart_monitor", Vector3(-30.7, F, 13.0), HALF); prop("heart_monitor", Vector3(-30.7, F, 21.2), HALF); prop("nurse_cart", Vector3(-25.6, F, 21.3)); prop("wheelchair", Vector3(-25.0, F, 7.0), 0.6)
	board(29, Vector3(-31.1, 2.2, 12.0), HALF, 0.6)

	# --- gabinete do Dr. Reed
	board(4, Vector3(-19.9, 1.75, 2.9), HALF, 0.9)
	put(OFFICE + "desk", Vector3(-27.4, F, 0.6), -HALF); put(OFFICE + "office_chair", Vector3(-28.3, F, 0.6), -HALF); put(OFFICE + "crt_monitor_2", Vector3(-27.3, F + 0.76, 0.1), -HALF)
	put(OFFICE + "armchair", Vector3(-25.2, F, 0.6), -HALF); put(OFFICE + "bookshelf", Vector3(-29.6, F, -5.6)); put(OFFICE + "bookshelf", Vector3(-28.4, F, -5.6)); put(OFFICE + "filing_cabinet", Vector3(-30.7, F, 4.9), HALF); put(OFFICE + "rug", Vector3(-26, F, 0.6)); put(OFFICE + "floor_lamp", Vector3(-30.5, F, -2.2)); put(OFFICE + "plant_tall", Vector3(-20.8, F, -5.2))
	prop("xray_box", Vector3(-24.6, 1.75, -5.9)); lamp(Vector3(-24.6, 1.75, -5.2), Color(0.7, 0.88, 1.0), 0.7, 3.2)
	prop("hospital_bed", Vector3(-22.4, F, -4.6), HALF)
	lamp(Vector3(-27.0, 2.4, 0.8), WARM, 1.1, 6.5)
	note("Note_Chart", Vector3(-27.45, F + 0.765, 0.95), -HALF + 0.15, "PROCESSO 412\nMARSH, Eli. 34 anos.\n\nQueixas: ruas a dobrar, minutos em falta, a sensação de já ter estado nesta consulta.\nDiagnóstico: infeção neural (ver processos 001 a 411).\nTratamento: descanso, chuva, rotina.\nPrognóstico: volta amanhã.\n\nNota à margem: não o deixar contar.", "note_chart", 0.0, "Ler o processo")
	add("Reed", "town_reed", A.STAND, Vector3(-24.0, F, 2.4), -HALF, {"script_path": S + "reed.gd", "who": "Dr. Reed", "held": H.NONE, "talk_time": 5.0, "look_at": Vector3(-19, 1.6, 1.6),
		"lines": ["Eli. Ainda bem. Desta vez veio pelo seu pé.", "O que sente tem nome. É uma infeção neural. Espalhou-se por toda a gente, por isso ninguém dá por ela.", "Descanse. Não desça à cave. Não é por si, é pelos outros.",
		"Vesper é uma prisão, sabe? Para um homem que a quis desligar. ... Eu disse isto em voz alta?", "Está tudo bem. Respire quando eu respiro."]})

	# --- sala de calma: o programa da Meridian
	board(5, Vector3(-12.4, 2.6, 15.99), PI, 1.2)
	put(OFFICE + "tv_cabinet", Vector3(-12.2, F, 21.5), PI); put(OFFICE + "rug", Vector3(-12.2, F, 19.2)); put(OFFICE + "plant_tall", Vector3(-16.4, F, 21.4)); put(OFFICE + "floor_lamp", Vector3(-7.9, F, 21.4))
	for x in [-14.2, -12.2, -10.2]:
		put(OFFICE + "armchair", Vector3(x, F, 18.3), PI)
	poster(0, Vector3(-16.9, 1.75, 19.0), HALF, 0.9); poster(0, Vector3(-7.33, 1.75, 19.0), -HALF, 0.9)
	lamp(Vector3(-12.2, 2.2, 19.6), Color(1.0, 0.6, 0.3), 1.3, 6.5)
	add("Calm1", "town_green_knit", A.SLEEP, Vector3(-14.2, F, 18.35), PI, {"who": "Homem", "seat_height": 0.44, "lines": ["(Sorri de olhos fechados.) Aqui a minha casa está sempre no mesmo sítio."]})
	add("Calm2", "female_03", A.LOUNGE, Vector3(-10.2, F, 18.35), PI, {"who": "Mulher", "seat_height": 0.44, "lines": ["Fechamos os olhos e eles vêem por nós. É tão mais leve.", "Entrei por dez minutos. Que ano é?"]})

	# --- sala de exames
	prop("hospital_bed", Vector3(-15.8, F, -3.4), 0.0); prop("nurse_cart", Vector3(-13.6, F, -5.5)); prop("xray_box", Vector3(-11.0, 1.7, -5.9)); put(OFFICE + "bath_sinks", Vector3(-8.6, F, -5.6)); prop("iv_stand", Vector3(-16.5, F, -1.4)); put(OFFICE + "filing_cabinet", Vector3(-7.7, F, -1.0), -HALF); prop("hospital_bed", Vector3(-7.9, F, -3.2), PI)
	add("Tech", "town_pharmacist_2", A.FILE, Vector3(-8.5, F, -1.0), -HALF, {"who": "Técnica", "work_at": Vector3(-7.9, 1.0, -1.0), "look_at": Vector3(-7.7, 1.1, -1.0), "lines": ["As duas radiografias são suas. A segunda ainda não a tirámos.", "Repare no 411. É o mesmo osso, a mesma fratura. Só a data é que não."]})
	note("Note_Exam", Vector3(-13.45, F + 0.945, -5.47), 0.3, "Para todo o pessoal\n\nSe o doente perguntar há quanto tempo está cá, respondam \"desde hoje de manhã\". É verdade todos os dias.\n\nNão usar a palavra gaveta.", "note_exam")

	# --- elevador
	slab("LiftFrame", Vector3(-19.75, F, -6.08), Vector3(-17.85, 2.55, -6.0), "metal_grey")
	for x in [-19.2, -18.4]:
		slab("LiftLeaf", Vector3(x - 0.39, F, -6.0), Vector3(x + 0.39, 2.35, -5.96), "steel")
	board(7, Vector3(-18.8, 2.75, -5.9), 0.0, 1.1, 0.4); board(3, Vector3(-17.1, 2.1, -3.8), -HALF, 1.0)
	var lift := interactive("lift.gd", "Lift", Vector3(-18.8, F, -5.95), 0.0, Vector3(1.6, 2.3, 0.12), {"target_path": NodePath("../../../../MorgueSpawn"), "needs_flag": "lift_unlocked", "go_prompt": "Descer à cave", "arrive_text": "Está mais frio. Cheira a papel."})
	sound(lift, "Ride", "res://audio/act2/elevator.wav", Vector3(0, 1.5, 0.5), -2.0, 20.0, false)
	active("keypad", "keypad.gd", "Keypad", Vector3(-17.55, 1.4, -5.92), 0.0)

# ---------------------------------------------------------------- morgue

func _morgue() -> void:
	slab("Floor", Vector3(-33.2, M - 0.4, -0.2), Vector3(-1.8, M, 6.2), "floor_morgue_tile")
	slab("Ceiling", Vector3(-33.2, M + 3.9, -0.2), Vector3(-1.8, M + 4.2, 6.2), "wall_concrete")
	wall("Wall", Vector3(-33.2, M, -0.12), Vector3(-1.8, M, -0.12), 3.9, "wall_cream")
	wall("Wall", Vector3(-33.2, M, 6.12), Vector3(-1.8, M, 6.12), 3.9, "wall_cream")
	wall("End", Vector3(-33.12, M, 0), Vector3(-33.12, M, 6), 3.9, "wall_tile_hospital")
	wall("Part", Vector3(-6.9, M, 0), Vector3(-6.9, M, 6), 3.9, "wall_tile_hospital", [[2.0, 4.0, 2.6]])
	wall("LiftWall", Vector3(-1.9, M, 0), Vector3(-1.9, M, 6), 3.9, "wall_tile_hospital")
	for w in [["DrawersA", Vector3(-33.0, M, 0.0), 0.0, 34, 6, 1], ["DrawersB", Vector3(-7.02, M, 6.0), PI, 34, 6, 205], ["DrawersC", Vector3(-33.0, M, 5.4), HALF, 1, 3, 409]]:
		var d := StaticBody3D.new()
		d.name = w[0]
		d.set_script(load(S + "drawer_wall.gd"))
		here.add_child(d)
		d.position = w[1]; d.rotation.y = w[2]
		d.set("columns", w[3]); d.set("rows", w[4]); d.set("first_number", w[5])
		sound(d, "Slide", "res://audio/act2/drawer.wav", Vector3.ZERO, -2.0, 22.0, false)
	here.get_node("DrawersC").set("base_height", 0.6)
	var bed_ := active("drawer_open", "drawer_412.gd", "Drawer412", Vector3(-33.0, M + 0.85, 2.9), HALF)
	var tag := Label3D.new(); tag.name = "Number"; tag.text = "412"; tag.font = load("res://fonts/LiberationSans-Bold.ttf"); tag.font_size = 64; tag.pixel_size = 0.0016; tag.modulate = Color(0.5, 0.05, 0.04); tag.outline_size = 0
	bed_.add_child(tag); tag.position = Vector3(0, 0.115, 1.93)
	for i in 5:
		put(SHOPS + "fluorescent", Vector3(-30.5 + i * 5.2, M + 3.9, 3.0))
		lamp(Vector3(-30.5 + i * 5.2, M + 3.4, 3.0), COLD, 1.25 if i else 0.9, 6.5, 0.04 if i in [1, 3] else 0.0)
	lamp(Vector3(-31.6, M + 2.2, 2.9), Color(1.0, 0.85, 0.6), 0.9, 3.5)
	sound(here, "Hum", "res://audio/act2/hospital_loop.wav", Vector3(-20, M + 3, 3), -12.0, 26.0)
	# antecâmara
	put(SHOPS + "fluorescent", Vector3(-4.4, M + 3.9, 3.0)); lamp(Vector3(-4.4, M + 3.4, 3.0), COLD, 1.1, 5.5, 0.02)
	prop("autopsy_table", Vector3(-4.6, M, 1.3), HALF); prop("surgical_lamp", Vector3(-4.6, M + 3.9, 1.3)); prop("nurse_cart", Vector3(-6.3, M, 0.7), HALF); put(OFFICE + "bath_sinks", Vector3(-4.4, M, 5.7), PI); put(OFFICE + "filing_cabinet", Vector3(-6.4, M, 5.4), HALF)
	board(20, Vector3(-6.78, M + 2.9, 3.0), HALF, 1.1); board(3, Vector3(-3.4, M + 2.3, 0.0), 0.0, 1.0); board(22, Vector3(-33.0, M + 3.1, 2.9), HALF, 1.0)
	note("Note_Morgue", Vector3(-4.75, M + 0.905, 1.25), 1.2, "Registo do depósito\n\n001 a 411: MARSH, Eli. Causa: descobriu.\n087: saiu pelo próprio pé. Não procurar.\n412: a caminho.\n\n(A última linha ainda está húmida.)", "note_morgue")
	for x in [2.6, 3.4]:
		slab("LiftLeaf", Vector3(-2.04, M, x - 0.39), Vector3(-2.0, M + 2.3, x + 0.39), "steel")
	board(7, Vector3(-2.0, M + 2.65, 3.0), -HALF, 1.0, 0.4)
	var lift := interactive("lift.gd", "LiftUp", Vector3(-2.05, M, 3.0), -HALF, Vector3(1.6, 2.3, 0.12), {"target_path": NodePath("../../../HospitalSpawn"), "go_prompt": "Subir ao piso 0"})
	sound(lift, "Ride", "res://audio/act2/elevator.wav", Vector3(0, 1.5, 0.5), -2.0, 20.0, false)

# ---------------------------------------------------------------- lógica

func _logic() -> void:
	marker("Spawn", Vector3(-4.9, F + 0.03, 31.0), -HALF)
	marker("MorgueSpawn", Vector3(-3.0, M + 0.03, 3.0), HALF)
	marker("HospitalSpawn", Vector3(-18.8, F + 0.03, -4.6), PI)
	marker("WardSpawn", Vector3(-28.0, F + 0.03, 12.0), -HALF)
	manager({"card_title": "ATO 2", "card_text": "Porto de Vesper", "start_hour": 9, "start_minute": 12, "fall_height": -1.7}).set("fall_text", "A água devolve-te ao cais. Nem estás molhado.")
	scene.move_child(scene.get_node("LoopManager"), scene.get_node("Level").get_index() + 1)
	here = group(scene, "AfterWard") # só depois de acordar como doente
	people = here; view = 30.0
	var mara := add("Mara", "mara", A.STAND, Vector3(-24.0, F, 14.6), HALF, {"who": "Mara", "look_at": Vector3(-29, 1.5, 12), "talk_time": 5.4,
		"lines": ["Eli. Olha para mim. Só para mim.", "Eles têm todos a tua cara, não têm? A mim não ma conseguem pôr.", "Estiveste fora uma hora. Ou o dia inteiro. O teu relógio diz outra coisa.", "O metro abriu, em frente ao cais. Linha 3. Eli, nunca houve linha 3.", "Vai. Eu encontro-te. Já te encontrei, só ainda não aconteceu."]})
	mara.add_to_group("anchor", true)
	note("Note_Mara2", Vector3(-20.55, F + 0.62 + 0.03, 11.0), HALF, "Eli,\n\nSe acordares aqui e eu não estiver, não acredites na ficha. Fui eu que te calcei.\nConto os riscos por ti: 412.\nLembro-me de um laboratório. Lembro-me de te dizer adeus num sítio onde nunca estive.\nSegue a água até ao metro.\n\n- M.", "mara_note_2")
	var gate := interactive("travel_door.gd", "MetroGate", Vector3(-6.7, F, 31.0), HALF, Vector3(1.9, 2.4, 1.36), {"target_scene": "res://scenes/act2/fenda.tscn", "needs_flag": "act2_awake", "open_prompt": "Descer para a Linha 3",
		"closed_text": "A grade fechou-se atrás de ti. Atrás dela já não há escadas.", "card_title": "A FENDA", "card_text": "Linha 3"})
	here = gate
	here = group(gate, "Shutter")
	slab("Grille", Vector3(-1.05, 0, 0.62), Vector3(1.05, 2.45, 0.66), "garage_shutter")
	board(19, Vector3(0, 1.5, 0.66), 0.0, 1.1, 0.8)
	here = gate
	lamp(Vector3(0, 1.9, 0.5), COLD, 2.0, 5.0, 0.04, "Light")
	var story := Node.new()
	story.name = "Story"
	story.set_script(load(S + "harbour_story.gd"))
	story.set("drawer_path", NodePath("../Level/Morgue/Drawer412")); story.set("ward_spawn", NodePath("../WardSpawn")); story.set("morgue_spawn", NodePath("../MorgueSpawn"))
	var after: Array[NodePath] = [NodePath("../AfterWard/Mara"), NodePath("../AfterWard/Note_Mara2")]
	story.set("after_nodes", after)
	story.set("morgue_area", AABB(Vector3(-33.2, M - 0.5, 0), Vector3(26, 5, 6)))
	scene.add_child(story)
	var hit := AudioStreamPlayer.new(); hit.name = "StareHit"; hit.stream = load("res://audio/act2/stare_hit.wav"); hit.volume_db = -4.0; story.add_child(hit)
	var rs := scene.get_node("RainSound")
	rs.set("door_path", NodePath()); rs.set("room_area", AABB(Vector3(-33.5, M - 1, -0.5), Vector3(32, 6, 7)))
	var areas: Array[AABB] = [AABB(Vector3(-31.2, -1, -6), Vector3(24, 6, 28)), AABB(Vector3(9, -1, 38), Vector3(14, 8, 22))]
	rs.set("extra_areas", areas)
	(scene.get_node("RainGround") as Node3D).position = Vector3(20, F - 0.5, 0)
	scene.set_meta("places", [["Morgue", Rect2(-33.2, -0.2, 26.3, 6.4), -32.0, -20.0], ["Hospital Central", Rect2(-31.2, -6, 24, 28), -1.0, 5.0], ["Armazém 14", Rect2(9, 38, 14, 22)], ["Parque de contentores", Rect2(8, -62, 17, 41)], ["Cais 14", Rect2(8, -20, 18, 45)], ["Rua do Cais", Rect2(-7, -65, 14, 130)]])
	scene.set_meta("spots", [["Saída do metro (início)", NodePath("Spawn")], ["Telefone 0647", Vector3(6.9, 0.2, 27.5), Vector3(8.2, 1.5, 27.5)], ["Cais e grua", Vector3(11, 0.2, 12), Vector3(30, 5, -8)], ["Contentor aberto", Vector3(16.6, 0.2, -44.6), Vector3(10, 1.2, -44.6)], ["Armazém 14", Vector3(15.5, 0.2, 40), Vector3(15.5, 1.5, 50)],
		["Hospital: entrada", Vector3(-3.5, 0.1, 8), Vector3(-10, 1.8, 8)], ["Hospital: receção", Vector3(-9, 0.2, 7), Vector3(-15, 1.4, 3)], ["Enfermaria", NodePath("WardSpawn")], ["Dr. Reed", Vector3(-20.8, 0.2, 1.6), Vector3(-25, 1.5, 1.6)], ["Elevador", NodePath("HospitalSpawn")], ["Morgue", NodePath("MorgueSpawn")], ["Gaveta 412", Vector3(-29.4, M + 0.05, 2.9), Vector3(-33, M + 1, 2.9)], ["Mara (depois de acordar)", Vector3(-25.5, 0.2, 14.2), Vector3(-24, 1.5, 14.6)], ["Vista aérea (a voar)", Vector3(2, 26, 34), Vector3(18, 0, -5), true]])
