extends "prop_lib.gd"
## Adereços e aspetos do Ato 3: sala de observação, refeitório, dormitórios, sala do Ledger, praça e torres da Cidade Exterior.
## Corre depois de act3_tex.py e de importar as texturas.
const T := "res://textures/act3/"
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
var LAY := Basis(Vector3.BACK, PI / 2) # cilindro deitado ao longo de X
var ALONG := Basis(Vector3.RIGHT, PI / 2) # cilindro deitado ao longo de Z

func _initialize() -> void:
	embed = true
	setup("act3")
	office(["metal_grey", "metal_light", "black_plastic", "white_plastic", "beige_plastic", "paper", "glass", "chrome", "red_plastic", "led_red", "mug", "books"])
	world_tiled("wall_board", "concrete_board", 2.6, 0.85, Color(0.86, 0.88, 0.88))
	world_tiled("wall_board_dark", "concrete_board", 2.6, 0.85, Color(0.5, 0.53, 0.55))
	world_tiled("floor_terrazzo_tile", "terrazzo", 2.4, 0.22, Color(0.84, 0.86, 0.87))
	world_tiled("pavement_slabs", "slabs", 4.0, 0.25, Color(0.86, 0.88, 0.9))
	tiled("concrete", load(T + "concrete_board.png"), 2.0, 0.85, Color(0.88, 0.9, 0.9))
	plain("concrete_smooth", Color(0.52, 0.55, 0.56), 0.8)
	plain("panel_dark", Color(0.1, 0.115, 0.125), 0.55, 0.2)
	plain("uniform_grey", Color(0.4, 0.43, 0.45), 1.0)
	plain("linen", Color(0.72, 0.75, 0.75), 1.0)
	plain("steel", Color(0.6, 0.63, 0.65), 0.3, 0.75)
	plain("steel_dark", Color(0.15, 0.165, 0.175), 0.45, 0.45)
	plain("soup", Color(0.42, 0.36, 0.26), 0.2)
	plain("bronze", Color(0.42, 0.32, 0.17), 0.4, 0.7)
	plain("soil", Color(0.07, 0.065, 0.06), 1.0)
	plain("leaf_grey", Color(0.24, 0.29, 0.27), 0.9)
	plain("wool_red", Color(0.42, 0.07, 0.065), 1.0)
	plain("void", Color(0.004, 0.004, 0.005), 1.0)
	glow("light_strip", Color(0.86, 0.95, 1.0), 2.2)
	glow("light_red", Color(1.0, 0.12, 0.07), 2.6)
	glow("light_cyan", Color(0.45, 0.95, 0.95), 1.6)
	mat("signs", func(m): m.albedo_texture = load(T + "signs_atlas.png"); m.roughness = 0.6)
	mat("screens", func(m): m.albedo_texture = load(T + "screens.png"); m.emission_enabled = true; m.emission_texture = load(T + "screens.png"); m.emission_energy_multiplier = 1.5; m.roughness = 0.25)
	mat("ledger_front", func(m): m.albedo_texture = load(T + "ledger_front.png"); m.emission_enabled = true; m.emission_texture = load(T + "ledger_emission.png"); m.emission_energy_multiplier = 2.4; m.roughness = 0.4)
	mat("tower", func(m): m.albedo_texture = load(T + "tower_color.png"); m.albedo_color = Color(0.78, 0.82, 0.84); m.emission_enabled = true; m.emission_texture = load(T + "tower_emission.png"); m.emission_energy_multiplier = 1.5; m.uv1_triplanar = true; m.uv1_world_triplanar = true; m.uv1_scale = Vector3.ONE / 40.0; m.uv1_triplanar_sharpness = 20.0)
	_station()
	_canteen()
	_dorm()
	_ledger()
	_plaza()
	_looks()
	print("adereços do Ato 3: ", DirAccess.get_files_at(ProjectSettings.globalize_path(SC)).size())
	quit()

func world_tiled(name: String, tex: String, meters: float, rough: float, color: Color) -> void:
	mat(name, func(m): m.albedo_texture = load(T + tex + ".png"); m.albedo_color = color; m.roughness = rough; m.uv1_triplanar = true; m.uv1_world_triplanar = true; m.uv1_scale = Vector3.ONE / meters)

func cell(m: String, o: Vector3, u: Vector3, v: Vector3, i: int, cols := 4, rows := 8) -> void:
	var s := Vector2(1.0 / cols, 1.0 / rows)
	var a := Vector2(i % cols, i / cols) * s
	quad(m, o, u, v, a + s * 0.01, a + s * 0.99)

# ---------------------------------------------------------------- sala de observação

func _station() -> void:
	for k in 2: # consola (frente do operador em +Z, ecrãs virados para +Z): 1.8 m de largura
		begin()
		box("concrete", Vector3(1.8, 0.72, 0.5), Vector3(0, 0.36, -0.12))
		box("panel_dark", Vector3(1.8, 0.05, 0.86), Vector3(0, 0.75, 0.05))
		var tilt := Basis(X, 0.42)
		box("panel_dark", Vector3(1.76, 0.03, 0.34), Vector3(0, 0.83, -0.22), tilt)
		for i in 26:
			var p := Vector3(-0.78 + (i % 13) * 0.13, 0.006, -0.07 + (i / 13) * 0.11)
			box(["light_cyan", "metal_light", "red_plastic", "white_plastic", "metal_light", "light_red"][(i * 5 + k * 3) % 6], Vector3(0.06, 0.022, 0.05), Vector3(0, 0.845, -0.22) + tilt * p, tilt)
		for sx in [-1, 1]:
			box("panel_dark", Vector3(0.62, 0.46, 0.3), Vector3(sx * 0.42, 1.15, -0.3), Basis(Y, -sx * 0.12))
			var b := Basis(Y, -sx * 0.12)
			cell("screens", Vector3(sx * 0.42, 1.15, -0.3) + b * Vector3(0, 0, 0.152), b * X * 0.27, Y * 0.2, (k * 2 + (1 if sx > 0 else 0)) % 4, 2, 2)
		box("black_plastic", Vector3(0.46, 0.025, 0.16), Vector3(0, 0.79, 0.24)); cyl("mug", 0.04, 0.036, 0.09, Vector3(0.62, 0.82, 0.22), 8)
		cyl("steel_dark", 0.008, 0.012, 0.32, Vector3(-0.62, 0.93, 0.02), 6, Basis(X, 0.4)); sphere("black_plastic", 0.03, Vector3(-0.62, 1.08, 0.09), Vector3.ONE, 8)
		scene("console_%d" % k, [[Vector3(1.8, 0.78, 0.86), Vector3(0, 0.39, 0.05)], [Vector3(1.5, 0.62, 0.34), Vector3(0, 1.08, -0.3)]])
	begin() # moldura do ecrã grande: 6.4 x 3.6 (o ecrã é posto pelo nível)
	for sx in [-1, 1]:
		box("panel_dark", Vector3(0.18, 3.96, 0.3), Vector3(sx * 3.29, 0, 0.0)); box("light_strip", Vector3(0.03, 3.6, 0.02), Vector3(sx * 3.42, 0, 0.12))
	for sy in [-1, 1]:
		box("panel_dark", Vector3(6.76, 0.18, 0.3), Vector3(0, sy * 1.89, 0.0))
	box("panel_dark", Vector3(6.6, 3.7, 0.06), Vector3(0, 0, -0.1)); box("light_red", Vector3(0.06, 0.06, 0.02), Vector3(3.29, -1.89, 0.155))
	scene("wall_screen", [[Vector3(6.8, 4.0, 0.3), Vector3.ZERO]])
	begin() # altifalante de parede em coluna
	box("panel_dark", Vector3(0.24, 0.7, 0.16), Vector3(0, 0, 0.08))
	for i in 6:
		box("metal_grey", Vector3(0.18, 0.012, 0.01), Vector3(0, -0.26 + i * 0.1, 0.163))
	box("light_red", Vector3(0.02, 0.02, 0.01), Vector3(0.08, 0.31, 0.163))
	scene("loudspeaker", [], "Node3D")
	begin() # luz de teto: régua embutida, origem no teto
	box("panel_dark", Vector3(2.4, 0.08, 0.26), Vector3(0, -0.04, 0)); box("light_strip", Vector3(2.3, 0.02, 0.16), Vector3(0, -0.085, 0))
	scene("light_bar", [], "Node3D")
	begin() # pasta com o guião do Aurel
	box("panel_dark", Vector3(0.26, 0.02, 0.34), Vector3(0, 0.01, 0)); box("paper", Vector3(0.23, 0.012, 0.31), Vector3(0, 0.026, 0)); box("steel", Vector3(0.1, 0.015, 0.03), Vector3(0, 0.035, -0.14))
	scene("script_folder", [], "Node3D")
	begin() # despertador igual ao do Eli, mas cinzento (o mostrador é um DigitalClock)
	box("panel_dark", Vector3(0.2, 0.085, 0.09), Vector3(0, 0.0425, 0)); box("steel_dark", Vector3(0.17, 0.055, 0.004), Vector3(0, 0.045, 0.045)); box("red_plastic", Vector3(0.05, 0.012, 0.03), Vector3(0, 0.09, 0))
	scene("alarm_clock", [], "Node3D", "", func(root): _digits(root, Vector3(0, 0.045, 0.048), 0.034, Color(1.0, 0.12, 0.05)))
	begin() # placa de bronze: 2.4 x 1.2
	box("bronze", Vector3(2.5, 1.3, 0.06), Vector3(0, 0, 0.03)); cell("signs", Vector3(0, 0, 0.064), X * 1.18, Y * 0.59, 5)
	for sx in [-1, 1]:
		for sy in [-1, 1]:
			sphere("steel_dark", 0.025, Vector3(sx * 1.2, sy * 0.6, 0.06), Vector3.ONE, 6)
	scene("plaque", [], "Node3D")
	begin() # torniquete
	box("steel", Vector3(0.24, 0.95, 1.1), Vector3(0, 0.475, 0)); box("light_cyan", Vector3(0.1, 0.01, 0.3), Vector3(0, 0.956, 0.25))
	for i in 3:
		cyl("chrome", 0.018, 0.018, 0.5, Vector3(0.36, 0.8, 0) + Basis(X, i * TAU / 3) * Vector3(0, 0.0, 0) , 6, LAY * Basis(X, 0.25 * (i - 1)))
	scene("turnstile", [[Vector3(0.26, 0.98, 1.1), Vector3(0, 0.49, 0)]])

func _digits(root: Node, pos: Vector3, h: float, color: Color) -> void:
	var c := Node3D.new()
	c.name = "Digits"
	c.set_script(load("res://scripts/clocks/digital_clock.gd"))
	c.set("digit_height", h)
	c.set("lit_color", color)
	c.position = pos
	root.add_child(c)

# ---------------------------------------------------------------- refeitório

func _canteen() -> void:
	begin() # mesa comprida de betão com dois bancos (ao longo de X, 3.2 m)
	box("concrete_smooth", Vector3(3.2, 0.08, 0.8), Vector3(0, 0.72, 0))
	for sx in [-1, 1]:
		box("concrete", Vector3(0.18, 0.68, 0.6), Vector3(sx * 1.2, 0.34, 0))
		for sz in [-1, 1]:
			box("concrete", Vector3(0.18, 0.4, 0.26), Vector3(sx * 1.2, 0.2, sz * 0.72))
	for sz in [-1, 1]:
		box("concrete_smooth", Vector3(3.2, 0.06, 0.34), Vector3(0, 0.43, sz * 0.72))
	scene("canteen_table", [[Vector3(3.2, 0.76, 0.8), Vector3(0, 0.38, 0)], [Vector3(3.2, 0.46, 0.34), Vector3(0, 0.23, 0.72)], [Vector3(3.2, 0.46, 0.34), Vector3(0, 0.23, -0.72)]])
	begin() # tabuleiro: a mesma sopa, o mesmo pão, a mesma colher
	box("metal_light", Vector3(0.4, 0.014, 0.28), Vector3(0, 0.007, 0)); cyl("white_plastic", 0.085, 0.055, 0.05, Vector3(-0.08, 0.04, 0), 12); cyl("soup", 0.074, 0.074, 0.006, Vector3(-0.08, 0.06, 0), 12)
	box("beige_plastic", Vector3(0.09, 0.04, 0.06), Vector3(0.1, 0.034, -0.05)); cyl("white_plastic", 0.03, 0.026, 0.07, Vector3(0.12, 0.05, 0.06), 8); box("steel", Vector3(0.016, 0.004, 0.15), Vector3(0.03, 0.018, 0.02))
	scene("tray", [], "Node3D")
	begin() # balcão de servir: 4.4 m, cliente em +Z
	box("concrete", Vector3(4.4, 0.86, 0.7), Vector3(0, 0.43, 0)); box("steel", Vector3(4.44, 0.05, 0.78), Vector3(0, 0.89, 0)); box("steel", Vector3(4.4, 0.03, 0.26), Vector3(0, 0.84, 0.52))
	for i in 4:
		cyl("steel_dark", 0.2, 0.2, 0.03, Vector3(-1.6 + i * 0.8, 0.92, -0.05), 14); cyl("soup", 0.17, 0.17, 0.006, Vector3(-1.6 + i * 0.8, 0.937, -0.05), 14)
	for sx in [-1, 1]:
		cyl("steel", 0.02, 0.02, 0.6, Vector3(sx * 2.1, 1.2, 0.2), 6)
	box("glass", Vector3(4.2, 0.36, 0.015), Vector3(0, 1.36, 0.24), Basis(X, -0.3)); box("steel", Vector3(4.3, 0.04, 0.3), Vector3(0, 1.52, 0.1))
	cyl("steel", 0.15, 0.15, 0.5, Vector3(1.75, 1.16, -0.1), 14); box("black_plastic", Vector3(0.04, 0.08, 0.06), Vector3(1.75, 1.02, 0.07))
	cell("signs", Vector3(-1.1, 0.5, 0.353), X * 0.36, Y * 0.18, 20); cell("signs", Vector3(1.1, 0.5, 0.353), X * 0.36, Y * 0.18, 21)
	scene("canteen_counter", [[Vector3(4.44, 1.56, 0.78), Vector3(0, 0.78, 0)]])
	begin() # pilha de tabuleiros com rodas
	box("steel", Vector3(0.5, 0.05, 0.42), Vector3(0, 0.12, 0))
	for i in 14:
		box("metal_light", Vector3(0.4, 0.014, 0.28), Vector3(0.004 * (i % 3), 0.16 + i * 0.03, 0.004 * (i % 2)))
	for sx in [-1, 1]:
		cyl("steel", 0.015, 0.015, 0.85, Vector3(sx * 0.24, 0.5, -0.19), 6); cyl("black_plastic", 0.04, 0.04, 0.03, Vector3(sx * 0.2, 0.05, 0.15), 8, LAY)
	scene("tray_stack", [[Vector3(0.52, 0.9, 0.44), Vector3(0, 0.45, 0)]])

# ---------------------------------------------------------------- dormitórios

func _dorm() -> void:
	begin() # beliche de betão: cabeceira em +Z, colchões a 0.5 e a 1.65
	for y in [0.0, 1.15]:
		box("concrete", Vector3(1.0, 0.16, 2.1), Vector3(0, y + 0.3, 0)); box("linen", Vector3(0.86, 0.12, 1.94), Vector3(0, y + 0.44, 0)); box("uniform_grey", Vector3(0.88, 0.05, 1.3), Vector3(0, y + 0.5, -0.3)); box("linen", Vector3(0.5, 0.09, 0.32), Vector3(0, y + 0.54, 0.76))
	for sz in [-1, 1]:
		box("concrete", Vector3(1.0, 2.2, 0.12), Vector3(0, 1.1, sz * 1.08))
	for i in 5:
		cyl("steel", 0.012, 0.012, 0.36, Vector3(0.56, 0.3 + i * 0.3, -0.75), 6, ALONG)
	for z in [-0.93, -0.57]:
		cyl("steel", 0.015, 0.015, 1.6, Vector3(0.56, 0.85, z), 6)
	scene("bunk", [[Vector3(1.0, 0.52, 2.1), Vector3(0, 0.26, 0)], [Vector3(1.0, 0.24, 2.1), Vector3(0, 1.5, 0)], [Vector3(1.0, 2.2, 0.12), Vector3(0, 1.1, 1.08)], [Vector3(1.0, 2.2, 0.12), Vector3(0, 1.1, -1.08)]])
	begin() # manta sobre quem dorme no beliche de baixo
	var folds: Array = []
	for q in [[-1.0, 0.44, 0.44], [-0.96, 0.62, 0.76], [-0.6, 0.62, 0.8], [-0.05, 0.63, 0.88], [0.24, 0.63, 0.88], [0.3, 0.6, 0.84]]:
		var row: Array = []
		for k in [[-0.47, 0], [-0.44, 1], [-0.24, 2], [0.0, 3], [0.24, 2], [0.44, 1], [0.47, 0]]:
			row.append(Vector3(k[0], [0.42, q[1], q[2] - 0.035, q[2]][k[1]], q[0]))
		folds.append(row)
	loft("uniform_grey", folds, 0.6)
	scene("bunk_blanket", [], "Node3D")
	for k in 2: # fila de 4 cacifos (o segundo tem um aberto e vazio)
		begin()
		for i in 4:
			var x := -0.63 + i * 0.42
			box("steel_dark", Vector3(0.42, 1.9, 0.03), Vector3(x, 1.0, -0.22)); box("steel_dark", Vector3(0.02, 1.9, 0.45), Vector3(x - 0.2, 1.0, 0)); box("steel_dark", Vector3(0.02, 1.9, 0.45), Vector3(x + 0.2, 1.0, 0))
			if k == 1 and i == 1:
				box("metal_grey", Vector3(0.38, 1.84, 0.02), Vector3(x - 0.36, 1.0, 0.36), Basis(Y, -1.1)); box("steel", Vector3(0.36, 0.02, 0.4), Vector3(x, 1.6, 0)); cyl("chrome", 0.01, 0.01, 0.36, Vector3(x, 1.5, 0), 6, LAY)
				box("uniform_grey", Vector3(0.3, 0.8, 0.1), Vector3(x + 0.02, 1.08, -0.1)); box("panel_dark", Vector3(0.11, 0.07, 0.26), Vector3(x - 0.07, 0.12, 0)); box("panel_dark", Vector3(0.11, 0.07, 0.26), Vector3(x + 0.07, 0.12, 0))
			else:
				box("metal_grey", Vector3(0.38, 1.84, 0.02), Vector3(x, 1.0, 0.22)); box("chrome", Vector3(0.02, 0.1, 0.03), Vector3(x + 0.13, 1.0, 0.24))
				for v in 4:
					box("steel_dark", Vector3(0.2, 0.012, 0.004), Vector3(x, 1.66 + v * 0.04, 0.232))
		box("steel_dark", Vector3(1.7, 0.05, 0.48), Vector3(0, 1.96, 0)); box("concrete", Vector3(1.7, 0.08, 0.48), Vector3(0, 0.04, 0))
		scene("lockers_%d" % k, [[Vector3(1.7, 2.0, 0.48), Vector3(0, 1.0, 0)]])
	begin() # crachá antigo do Aurel
	box("white_plastic", Vector3(0.128, 0.066, 0.004), Vector3.ZERO); cell("signs", Vector3(0, 0, 0.0025), X * 0.062, Y * 0.031, 12); box("wool_red", Vector3(0.012, 0.18, 0.002), Vector3(0, 0.12, 0))
	scene("badge", [[Vector3(0.3, 0.4, 0.16), Vector3(0, 0.05, 0)]])

# ---------------------------------------------------------------- Ledger

func _ledger() -> void:
	begin() # estante do Ledger: 1 x 3.6 m, luzes em +Z
	box("panel_dark", Vector3(1.0, 3.6, 0.8), Vector3(0, 1.8, 0))
	for y in [0.9, 2.7]:
		quad("ledger_front", Vector3(0, y, 0.405), X * 0.46, Y * 0.88); quad("ledger_front", Vector3(0, y, -0.405), -X * 0.46, Y * 0.88)
	scene("ledger_rack", [[Vector3(1.0, 3.6, 0.8), Vector3(0, 1.8, 0)]])
	begin() # terminal: pedestal com ecrã inclinado
	box("concrete", Vector3(0.9, 0.95, 0.5), Vector3(0, 0.475, 0)); box("panel_dark", Vector3(1.0, 0.05, 0.6), Vector3(0, 0.97, 0))
	var b := Basis(X, -0.24)
	box("panel_dark", Vector3(0.96, 0.74, 0.08), Vector3(0, 1.38, -0.1), b); cell("screens", Vector3(0, 1.38, -0.1) + b * Vector3(0, 0, 0.043), b * X * 0.45, b * Y * 0.33, 0, 2, 2)
	box("black_plastic", Vector3(0.5, 0.02, 0.18), Vector3(0, 1.0, 0.16))
	scene("terminal", [[Vector3(1.0, 1.75, 0.6), Vector3(0, 0.87, 0)]])
	begin() # porta de betão: folha 2.2 x 3, origem ao centro do chão, sem puxador
	box("concrete", Vector3(2.2, 3.0, 0.24), Vector3(0, 1.5, 0))
	for sz in [-1, 1]:
		for y in [0.75, 2.25]:
			box("concrete_smooth", Vector3(1.9, 0.03, 0.02), Vector3(0, y, sz * 0.125))
	scene("slab_door", [[Vector3(2.2, 3.0, 0.24), Vector3(0, 1.5, 0)]])
	begin() # corte geral: caixa num pilar, com a alavanca para cima
	box("concrete", Vector3(0.5, 1.5, 0.4), Vector3(0, 0.75, 0)); box("panel_dark", Vector3(0.42, 0.6, 0.12), Vector3(0, 1.25, 0.22)); box("steel", Vector3(0.05, 0.34, 0.04), Vector3(0, 1.36, 0.31), Basis(X, 0.35)); box("red_plastic", Vector3(0.16, 0.05, 0.05), Vector3(0, 1.53, 0.37)); box("light_red", Vector3(0.03, 0.03, 0.01), Vector3(0.15, 1.48, 0.285))
	scene("breaker", [[Vector3(0.6, 1.7, 0.6), Vector3(0, 0.85, 0.05)]])
	begin() # aro em volta da porta
	for sx in [-1, 1]:
		box("steel_dark", Vector3(0.24, 3.2, 0.5), Vector3(sx * 1.2, 1.6, 0))
	box("steel_dark", Vector3(2.64, 0.24, 0.5), Vector3(0, 3.1, 0))
	scene("slab_frame", [[Vector3(0.24, 3.2, 0.5), Vector3(-1.2, 1.6, 0)], [Vector3(0.24, 3.2, 0.5), Vector3(1.2, 1.6, 0)]])

# ---------------------------------------------------------------- praça

func _plaza() -> void:
	begin() # banco: um bloco e a sua sombra
	box("concrete", Vector3(2.2, 0.16, 0.6), Vector3(0, 0.38, 0)); box("panel_dark", Vector3(1.8, 0.3, 0.4), Vector3(0, 0.15, 0))
	scene("bench", [[Vector3(2.2, 0.46, 0.6), Vector3(0, 0.23, 0)]])
	begin() # canteiro com uma árvore podada em cubo
	box("concrete", Vector3(1.8, 0.6, 1.8), Vector3(0, 0.3, 0)); box("soil", Vector3(1.6, 0.04, 1.6), Vector3(0, 0.6, 0)); cyl("steel_dark", 0.05, 0.08, 2.0, Vector3(0, 1.6, 0), 7)
	box("leaf_grey", Vector3(1.5, 1.5, 1.5), Vector3(0, 3.1, 0))
	for i in 26:
		var p := Vector3(sin(i * 2.4), sin(i * 1.7 + 1.0), cos(i * 3.1)) * 0.74
		box("leaf_grey", Vector3.ONE * (0.22 + 0.12 * absf(sin(i * 5.0))), Vector3(0, 3.1, 0) + p, Basis(Vector3(1, 1, 0).normalized(), i))
	scene("cube_tree", [[Vector3(1.8, 0.62, 1.8), Vector3(0, 0.31, 0)], [Vector3(0.2, 2.0, 0.2), Vector3(0, 1.6, 0)]])
	begin() # poste de luz: lâmina de betão com a luz a meio
	box("concrete", Vector3(0.3, 6.0, 0.5), Vector3(0, 3.0, 0)); box("concrete", Vector3(0.3, 0.3, 1.9), Vector3(0, 5.85, 0.9)); box("light_strip", Vector3(0.18, 0.02, 1.2), Vector3(0, 5.69, 1.1))
	scene("lamp_blade", [[Vector3(0.3, 6.0, 0.5), Vector3(0, 3.0, 0)]])
	begin() # torre do relógio: quatro lâminas e uma caixa (os mostradores vêm do nível)
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			box("concrete", Vector3(0.7, 13.0, 0.7), Vector3(sx * 1.25, 6.5, sz * 1.25))
	box("concrete", Vector3(3.8, 3.6, 3.8), Vector3(0, 12.2, 0)); box("concrete", Vector3(4.6, 0.5, 4.6), Vector3(0, 0.25, 0)); box("steel_dark", Vector3(0.12, 9.0, 0.12), Vector3(0, 6.0, 0)); sphere("steel_dark", 0.55, Vector3(0, 1.7, 0), Vector3.ONE, 12)
	scene("clock_tower", [[Vector3(4.6, 0.5, 4.6), Vector3(0, 0.25, 0)], [Vector3(3.2, 6, 3.2), Vector3(0, 3, 0)]])
	begin() # estátua: um homem de pé com as mãos atrás das costas, sem cara
	box("concrete", Vector3(2.0, 1.4, 2.0), Vector3(0, 0.7, 0)); var g := "concrete_smooth"
	for sx in [-1, 1]:
		box(g, Vector3(0.32, 1.7, 0.36), Vector3(sx * 0.21, 2.25, 0)); box(g, Vector3(0.24, 1.2, 0.3), Vector3(sx * 0.56, 3.75, 0.1), Basis(Z, sx * 0.1) * Basis(X, 0.3))
	box(g, Vector3(0.9, 1.45, 0.46), Vector3(0, 3.8, 0)); box(g, Vector3(0.24, 0.22, 0.24), Vector3(0, 4.62, 0)); box(g, Vector3(0.46, 0.6, 0.5), Vector3(0, 5.0, 0)); cell("signs", Vector3(0, 0.8, 1.005), X * 0.6, Y * 0.3, 15)
	scene("statue", [[Vector3(2.0, 1.4, 2.0), Vector3(0, 0.7, 0)]])
	begin() # poste com altifalantes e câmara
	cyl("steel_dark", 0.06, 0.08, 5.0, Vector3(0, 2.5, 0), 8)
	for i in 4:
		var bb := Basis(Y, i * PI / 2)
		cyl("metal_grey", 0.26, 0.05, 0.4, Vector3(0, 4.7, 0) + bb * Vector3(0, 0, 0.3), 12, bb * ALONG); cyl("panel_dark", 0.22, 0.22, 0.01, Vector3(0, 4.7, 0) + bb * Vector3(0, 0, 0.485), 12, bb * ALONG)
	scene("speaker_pole", [[Vector3(0.2, 5.0, 0.2), Vector3(0, 2.5, 0)]])
	begin() # abrigo de elétrico que nunca chega
	box("concrete", Vector3(5.0, 0.3, 2.2), Vector3(0, 2.75, 0)); box("concrete", Vector3(4.6, 2.6, 0.22), Vector3(0, 1.3, -0.9)); box("concrete", Vector3(3.6, 0.12, 0.5), Vector3(0, 0.44, -0.5)); box("light_strip", Vector3(3.6, 0.03, 0.1), Vector3(0, 2.58, 0.2))
	for sx in [-1, 1]:
		box("panel_dark", Vector3(0.14, 0.4, 0.4), Vector3(sx * 1.5, 0.2, -0.5))
	scene("shelter", [[Vector3(5.0, 0.3, 2.2), Vector3(0, 2.75, 0)], [Vector3(4.6, 2.6, 0.22), Vector3(0, 1.3, -0.9)], [Vector3(3.6, 0.5, 0.5), Vector3(0, 0.25, -0.5)]])
	begin() # quiosque de senhas
	box("concrete", Vector3(1.6, 2.4, 1.6), Vector3(0, 1.2, 0)); box("panel_dark", Vector3(1.2, 0.8, 0.02), Vector3(0, 1.45, 0.805)); box("concrete", Vector3(2.0, 0.2, 2.0), Vector3(0, 2.5, 0)); box("steel", Vector3(1.3, 0.05, 0.3), Vector3(0, 1.02, 0.9)); cell("screens", Vector3(0, 1.5, 0.82), X * 0.36, Y * 0.27, 2, 2, 2)
	scene("kiosk", [[Vector3(1.6, 2.6, 1.6), Vector3(0, 1.3, 0)]])
	begin() # telecabine de carga que passa por cima da praça
	box("concrete_smooth", Vector3(2.2, 1.6, 3.6), Vector3(0, -1.6, 0)); box("light_strip", Vector3(2.22, 0.2, 3.0), Vector3(0, -1.3, 0)); box("steel_dark", Vector3(0.14, 1.0, 0.14), Vector3(0, -0.4, 0)); box("steel_dark", Vector3(0.3, 0.24, 1.2), Vector3.ZERO)
	scene("cable_car", [], "Node3D")
	# torres: três formas, em escala real, para o horizonte e para o fundo da praça
	begin()
	box("tower", Vector3(16, 62, 14), Vector3(0, 31, 0)); box("concrete", Vector3(18, 3, 16), Vector3(0, 60, 0))
	for sx in [-1, 1]:
		box("concrete", Vector3(1.6, 66, 1.6), Vector3(sx * 8.4, 33, 7.4)); box("concrete", Vector3(1.6, 66, 1.6), Vector3(sx * 8.4, 33, -7.4))
	scene("tower_0", [], "Node3D")
	begin()
	for i in 5:
		box("tower", Vector3(22 - i * 2.4, 9.5, 18 - i * 2.0), Vector3((i % 2) * 1.6, 4.75 + i * 11.0, 0)); box("concrete", Vector3(24 - i * 2.4, 1.5, 20 - i * 2.0), Vector3((i % 2) * 1.6, 10.25 + i * 11.0, 0))
	scene("tower_1", [], "Node3D")
	begin()
	box("tower", Vector3(9, 48, 24), Vector3(-7, 24, 0)); box("tower", Vector3(9, 70, 24), Vector3(7, 35, 0))
	for y in [16.0, 32.0, 44.0]:
		box("concrete", Vector3(8, 3.4, 8), Vector3(0, y, 0))
	scene("tower_2", [], "Node3D")
	begin() # moldura no fim da praça, onde a cidade acaba
	for sx in [-1, 1]:
		box("concrete", Vector3(1.6, 9.0, 2.0), Vector3(sx * 4.2, 4.5, 0))
	box("concrete", Vector3(10.0, 1.8, 2.0), Vector3(0, 9.6, 0)); cell("signs", Vector3(0, 9.6, -1.01), -X * 1.4, Y * 0.7, 7)
	scene("end_gate", [[Vector3(1.6, 9.0, 2.0), Vector3(-4.2, 4.5, 0)], [Vector3(1.6, 9.0, 2.0), Vector3(4.2, 4.5, 0)]])

# ---------------------------------------------------------------- fardas da Cidade Exterior

func _looks() -> void:
	var L := CharacterLook
	var skins := [Color(0.86, 0.7, 0.6), Color(0.64, 0.46, 0.35), Color(0.45, 0.33, 0.26), Color(0.88, 0.77, 0.68)]
	var hairs := [Color(0.1, 0.09, 0.08), Color(0.5, 0.49, 0.48), Color(0.26, 0.18, 0.12), Color(0.68, 0.66, 0.63)]
	for i in 10:
		var l := CharacterLook.new()
		var female := i % 2 == 1
		l.body_type = L.BodyType.FEMALE if female else L.BodyType.MALE
		l.height = 0.98 + 0.012 * (i % 5)
		l.face_texture = load("res://textures/faces/face_%s_0%d.png" % ["female" if female else "male", i % 3 + 1])
		l.skin_color = skins[i % 4]
		l.hair = [L.Hair.SHORT, L.Hair.SHORT, L.Hair.CAP, L.Hair.LONG, L.Hair.BALD][i % 5]
		l.hair_color = Color(0.2, 0.22, 0.24) if i % 5 == 2 else hairs[(i * 3) % 4]
		l.top_texture = load("res://textures/clothes/fabric_plain.png")
		l.bottom_texture = l.top_texture
		var tone := 0.36 + 0.05 * (i % 3)
		l.top_color = Color(tone, tone * 1.06, tone * 1.1)
		l.bottom_color = Color(0.17, 0.185, 0.2)
		l.shoe_color = Color(0.06, 0.06, 0.065)
		l.outfit = [L.Outfit.LANYARD, L.Outfit.LANYARD, L.Outfit.CASUAL, L.Outfit.COAT, L.Outfit.LANYARD, L.Outfit.APRON, L.Outfit.VEST, L.Outfit.LANYARD, L.Outfit.COAT, L.Outfit.CASUAL][i]
		l.accent_color = [Color(0.5, 0.08, 0.07), Color(0.5, 0.08, 0.07), Color.BLACK, Color(0.7, 0.73, 0.74), Color(0.5, 0.08, 0.07), Color(0.62, 0.65, 0.66), Color(0.52, 0.08, 0.07), Color(0.5, 0.08, 0.07), Color(0.3, 0.33, 0.35), Color.BLACK][i]
		ResourceSaver.save(l, "res://characters/looks/outer_%d.tres" % i)
	var eli: CharacterLook = load("res://characters/looks/eli.tres").duplicate() # o Eli de farda, para o turno da noite
	eli.top_texture = load("res://textures/clothes/fabric_plain.png")
	eli.bottom_texture = eli.top_texture
	eli.top_color = Color(0.4, 0.43, 0.45)
	eli.bottom_color = Color(0.17, 0.185, 0.2)
	eli.outfit = L.Outfit.LANYARD
	eli.accent_color = Color(0.5, 0.08, 0.07)
	eli.long_sleeves = true
	ResourceSaver.save(eli, "res://characters/looks/outer_eli.tres")
