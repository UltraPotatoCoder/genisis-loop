extends "prop_lib.gd"
## Adereços das lojas de Vesper: café, farmácia, bar, lavandaria, tabacaria e relojoaria.
## Corre depois de shop_tex.py e de importar as texturas.
const T := "res://textures/shops/"
const G := "goods"
var rng := RandomNumberGenerator.new()

func _initialize() -> void:
	rng.seed = 647
	setup("shops")
	office(["laminate", "metal_grey", "metal_light", "beige_plastic", "black_plastic", "white_plastic", "wood_dark", "paper", "glass",
		"chrome", "mirror", "red_plastic", "coffee", "porcelain", "lens", "led_red", "leaves", "soil", "pot"])
	mat("goods", func(m): m.albedo_texture = load(T + "goods_atlas.png"); m.roughness = 0.55)
	mat("signs", func(m): m.albedo_texture = load(T + "signs_atlas.png"); m.roughness = 0.8)
	mat("signs_lit", func(m): var t := load(T + "signs_atlas.png"); m.albedo_texture = t; m.emission_enabled = true; m.emission_texture = t; m.emission_energy_multiplier = 0.55)
	mat("washer_panel", func(m): m.albedo_texture = load(T + "washer_panel.png"); m.roughness = 0.4)
	mat("jukebox", func(m): var t := load(T + "jukebox.png"); m.albedo_texture = t; m.emission_enabled = true; m.emission_texture = t; m.emission_energy_multiplier = 1.1)
	tiled("floor_cafe", load(T + "floor_cafe.png"), 1.6, 0.4)
	tiled("floor_bar", load(T + "floor_bar.png"), 1.6, 0.45)
	tiled("floor_laundry_tile", load(T + "floor_laundry.png"), 1.6, 0.35)
	tiled("floor_pharmacy_tile", load(T + "floor_pharmacy.png"), 1.6, 0.3)
	for n in ["cafe", "bar", "clock", "tobacco"]:
		tiled("wall_" + n, load(T + "wall_%s.png" % n), 1.4, 0.95)
	plain("wall_white", Color(0.8, 0.82, 0.78), 0.9)
	plain("wall_teal", Color(0.42, 0.56, 0.55), 0.9)
	plain("brass", Color(0.78, 0.58, 0.26), 0.3, 0.9)
	plain("leather_red", Color(0.36, 0.06, 0.06), 0.45)
	plain("felt_green", Color(0.06, 0.26, 0.14), 1.0)
	plain("cloth_white", Color(0.82, 0.8, 0.74), 1.0)
	plain("cloth_blue", Color(0.2, 0.28, 0.42), 1.0)
	plain("cloth_red", Color(0.46, 0.14, 0.12), 1.0)
	plain("beer", Color(0.86, 0.52, 0.1), 0.15)
	plain("foam", Color(0.95, 0.92, 0.84), 0.9)
	plain("bread", Color(0.72, 0.46, 0.2), 0.9)
	plain("cream", Color(0.9, 0.8, 0.5), 0.8)
	plain("drum", Color(0.32, 0.33, 0.35), 0.35, 0.8)
	glow("lamp_warm", Color(1.0, 0.78, 0.45), 2.6)
	glow("lamp_cold", Color(0.86, 0.95, 1.0), 1.7)
	glow("lamp_green", Color(0.3, 0.85, 0.45), 1.6)
	mat("glass_thin", func(m): m.albedo_color = Color(0.75, 0.86, 0.88, 0.16); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.roughness = 0.05; m.metallic_specular = 0.9)
	_general()
	_cafe()
	_pharmacy()
	_bar()
	_laundry()
	_tobacco()
	_clocks()
	print("adereços das lojas: ", DirAccess.get_files_at(ProjectSettings.globalize_path(SC)).size())
	quit()

# ---------------------------------------------------------------- peças comuns

## Fila de produtos numa prateleira: enche de x0 a x1 com caixas das células dadas.
func row(cells: Array, x0: float, x1: float, y: float, z: float, size: Vector3, gap := 0.012, stack := 1, missing := 0.08) -> void:
	var x := x0 + size.x / 2
	var i := rng.randi_range(0, 7)
	while x + size.x / 2 <= x1 + 0.001:
		var c: Array = cells[(i / 3) % cells.size()]
		i += 1
		if rng.randf() > missing:
			for k in stack:
				cell_box(G, size, Vector3(x, y + size.y * (k + 0.5), z + rng.randf_range(-0.012, 0.012)), c[0], c[1], Basis(Vector3.UP, rng.randf_range(-0.05, 0.05)))
		x += size.x + gap

func bottle(c: int, pos: Vector3, scl := 1.0) -> void:
	cell_cyl(G, 0.036 * scl, 0.036 * scl, 0.19 * scl, pos + Vector3(0, 0.095, 0) * scl, c, 3)
	cell_cyl(G, 0.013 * scl, 0.034 * scl, 0.05 * scl, pos + Vector3(0, 0.215, 0) * scl, 6, 7)
	cell_cyl(G, 0.012 * scl, 0.013 * scl, 0.06 * scl, pos + Vector3(0, 0.27, 0) * scl, 3, 7)

func frame_shelf(wood: String, w: float, h: float, depth: float, levels: Array) -> void:
	box(wood, Vector3(w, h, 0.03), Vector3(0, h / 2, -depth / 2 + 0.015))
	for sx in [-1, 1]:
		box(wood, Vector3(0.035, h, depth), Vector3(sx * (w / 2 - 0.0175), h / 2, 0))
	for y in levels:
		box(wood, Vector3(w - 0.07, 0.025, depth - 0.03), Vector3(0, y - 0.0125, 0.015))
	box(wood, Vector3(w, 0.03, depth), Vector3(0, h - 0.015, 0))

func _general() -> void:
	# caixa registadora
	begin()
	box("beige_plastic", Vector3(0.38, 0.11, 0.4), Vector3(0, 0.055, 0))
	box("beige_plastic", Vector3(0.36, 0.14, 0.2), Vector3(0, 0.17, -0.09), Basis(Vector3.RIGHT, -0.45))
	box("black_plastic", Vector3(0.3, 0.012, 0.13), Vector3(0, 0.125, 0.1))
	for i in 12:
		box("white_plastic", Vector3(0.028, 0.016, 0.026), Vector3(-0.12 + (i % 4) * 0.05, 0.138, 0.06 + (i / 4) * 0.036))
	box("black_plastic", Vector3(0.22, 0.09, 0.05), Vector3(0, 0.3, -0.1))
	quad("led_red", Vector3(0, 0.3, -0.127), Vector3(-0.07, 0, 0), Vector3(0, 0.02, 0))
	box("paper", Vector3(0.06, 0.08, 0.004), Vector3(0.12, 0.27, -0.03), Basis(Vector3.RIGHT, -0.4))
	scene("cash_register", [[Vector3(0.38, 0.32, 0.4), Vector3(0, 0.16, 0)]])
	# candeeiro de teto: a origem é o ponto do teto
	for v in [["pendant_warm", "lamp_warm", "leather_red"], ["pendant_green", "lamp_warm", "felt_green"]]:
		begin()
		cyl("black_plastic", 0.006, 0.006, 0.9, Vector3(0, -0.45, 0), 4)
		cyl(v[2], 0.05, 0.19, 0.16, Vector3(0, -0.95, 0), 12)
		cyl(v[1], 0.05, 0.05, 0.05, Vector3(0, -1.02, 0), 8)
		scene(v[0], [], "Node3D")
	# lâmpada fluorescente
	begin()
	box("white_plastic", Vector3(1.25, 0.05, 0.16), Vector3(0, -0.025, 0))
	for sz in [-1, 1]:
		cyl("lamp_cold", 0.018, 0.018, 1.16, Vector3(0, -0.066, sz * 0.045), 6, Basis(Vector3.BACK, PI / 2))
	scene("fluorescent", [], "Node3D")
	# cartazes emoldurados
	for i in 8:
		begin()
		box("wood_dark", Vector3(0.84, 0.84, 0.03), Vector3(0, 0, 0.015))
		var uv := Vector2((i % 4) * 0.25, (i / 4) * 0.5)
		quad("signs", Vector3(0, 0, 0.032), Vector3(0.38, 0, 0), Vector3(0, 0.38, 0), uv + Vector2(0.002, 0.004), uv + Vector2(0.248, 0.496))
		scene("sign_%d" % i, [], "Node3D")

func counter(name: String, w: float, body: String, top: String, h := 1.05, trim := "") -> void:
	begin()
	box(body, Vector3(w, h - 0.05, 0.5), Vector3(0, (h - 0.05) / 2, 0))
	box(top, Vector3(w, 0.05, 0.64), Vector3(0, h - 0.025, 0.02))
	box("black_plastic", Vector3(w, 0.09, 0.02), Vector3(0, 0.045, 0.255))
	for i in int(w / 0.6):
		box(top, Vector3(0.5, h - 0.35, 0.015), Vector3(-w / 2 + 0.3 + i * 0.6, h / 2 + 0.02, 0.256))
	if trim != "":
		cyl(trim, 0.02, 0.02, w, Vector3(0, 0.2, 0.36), 8, Basis(Vector3.BACK, PI / 2))
		for sx in [-1, 1]:
			box(trim, Vector3(0.02, 0.02, 0.12), Vector3(sx * (w / 2 - 0.15), 0.2, 0.3))
	scene(name, [[Vector3(w, h, 0.64), Vector3(0, h / 2, 0.02)]])

# ---------------------------------------------------------------- café

func _cafe() -> void:
	counter("cafe_counter", 1.2, "leather_red", "wood_dark")
	begin() # vitrina de bolos
	box("wood_dark", Vector3(1.2, 0.7, 0.55), Vector3(0, 0.35, 0))
	box("chrome", Vector3(1.2, 0.03, 0.6), Vector3(0, 1.19, 0))
	for y in [0.72, 0.95]:
		box("chrome", Vector3(1.16, 0.012, 0.46), Vector3(0, y, -0.01))
		for i in 7:
			var x := -0.48 + i * 0.16
			if y < 0.9:
				cyl("bread", 0.055, 0.045, 0.045, Vector3(x, y + 0.03, 0.08), 8)
				cyl("cream", 0.045, 0.045, 0.01, Vector3(x, y + 0.055, 0.08), 8)
				cyl("bread", 0.055, 0.045, 0.045, Vector3(x, y + 0.03, -0.08), 8)
			else:
				box("bread" if i % 3 else "coffee", Vector3(0.1, 0.07, 0.14), Vector3(x, y + 0.042, 0.02), Basis(Vector3.UP, 0.2 * (i % 3)))
	box("glass_thin", Vector3(1.2, 0.48, 0.008), Vector3(0, 0.95, 0.27))
	for sx in [-1, 1]:
		box("glass_thin", Vector3(0.008, 0.48, 0.54), Vector3(sx * 0.596, 0.95, 0))
	box("lamp_warm", Vector3(1.1, 0.012, 0.02), Vector3(0, 1.165, 0.23))
	scene("pastry_case", [[Vector3(1.2, 1.2, 0.6), Vector3(0, 0.6, 0)]])
	begin() # máquina de café expresso
	box("chrome", Vector3(0.75, 0.1, 0.5), Vector3(0, 0.05, 0))
	box("red_plastic", Vector3(0.75, 0.3, 0.3), Vector3(0, 0.36, -0.08))
	box("chrome", Vector3(0.77, 0.03, 0.44), Vector3(0, 0.52, -0.02))
	box("chrome", Vector3(0.7, 0.16, 0.06), Vector3(0, 0.18, -0.2))
	for x in [-0.2, 0.2]:
		cyl("chrome", 0.04, 0.045, 0.06, Vector3(x, 0.25, 0.1), 10)
		box("black_plastic", Vector3(0.025, 0.025, 0.15), Vector3(x, 0.235, 0.2))
		cyl("porcelain", 0.035, 0.026, 0.05, Vector3(x, 0.125, 0.1), 8)
	for i in 6:
		cyl("porcelain", 0.035, 0.026, 0.05, Vector3(-0.28 + i * 0.11, 0.56, -0.02), 8)
	cyl("chrome", 0.008, 0.008, 0.2, Vector3(0.35, 0.2, 0.12), 6, Basis(Vector3.RIGHT, 0.3))
	scene("espresso_machine", [[Vector3(0.77, 0.56, 0.5), Vector3(0, 0.28, 0)]])
	begin() # armário atrás do balcão: chá, café e chávenas
	frame_shelf("wood_dark", 1.6, 1.2, 0.28, [0.05, 0.4, 0.78])
	row([[7, 4], [1, 7], [6, 4]], -0.75, 0.75, 0.05, 0.02, Vector3(0.12, 0.2, 0.09))
	row([[1, 7], [7, 4]], -0.75, 0.0, 0.4, 0.02, Vector3(0.11, 0.24, 0.09))
	for i in 7:
		cyl("porcelain", 0.04, 0.03, 0.06, Vector3(0.07 + i * 0.1, 0.43, 0.02), 8)
	for i in 14:
		cyl("porcelain", 0.04, 0.03, 0.06, Vector3(-0.68 + i * 0.105, 0.81, 0.02), 8)
	scene("cafe_shelf", [], "Node3D")
	begin() # pratos e chávena na mesa
	cyl("porcelain", 0.07, 0.05, 0.012, Vector3(0, 0.006, 0), 10)
	cyl("porcelain", 0.036, 0.026, 0.05, Vector3(0, 0.037, 0), 8)
	cyl("coffee", 0.031, 0.031, 0.004, Vector3(0, 0.058, 0), 8)
	cyl("porcelain", 0.09, 0.07, 0.014, Vector3(0.22, 0.007, 0.05), 10)
	cyl("bread", 0.05, 0.042, 0.04, Vector3(0.22, 0.034, 0.05), 8)
	scene("cafe_setting", [], "Node3D")

# ---------------------------------------------------------------- farmácia

func _pharmacy() -> void:
	counter("pharmacy_counter", 1.2, "white_plastic", "laminate")
	for v in 2: # estante de parede
		begin()
		frame_shelf("white_plastic", 1.2, 2.2, 0.32, [0.12, 0.5, 0.86, 1.22, 1.58, 1.9])
		var y := [0.12, 0.5, 0.86, 1.22, 1.58, 1.9]
		for i in y.size():
			var tall := (i + v) % 3 == 0
			var cells := [[0, 0], [1, 0], [2, 0], [3, 0]] if (i + v) % 2 == 0 else [[4, 0], [5, 0], [6, 0], [7, 0]]
			if i % 3 == 1:
				cells = [[0, 1], [1, 1], [2, 1], [5, 1]] if v == 0 else [[3, 1], [4, 1], [6, 1], [7, 1]]
			row(cells, -0.56, 0.56, y[i], 0.06, Vector3(0.085, 0.17 if tall else 0.1, 0.06), 0.01, 1 if tall else 2)
		for k in 6:
			box("lamp_green", Vector3(0.1, 0.012, 0.004), Vector3(-0.5 + k * 0.2, 2.185, 0.162))
		scene("pharmacy_shelf_%d" % v, [[Vector3(1.2, 2.2, 0.32), Vector3(0, 1.1, 0)]])
	begin() # expositor de ilha
	box("white_plastic", Vector3(1.3, 0.14, 0.7), Vector3(0, 0.07, 0))
	box("white_plastic", Vector3(1.3, 1.3, 0.05), Vector3(0, 0.75, 0))
	for sz in [-1, 1]:
		for k in 3:
			var y := 0.2 + k * 0.4
			box("white_plastic", Vector3(1.28, 0.025, 0.3), Vector3(0, y, sz * 0.18))
			var cells := [[4, 1], [3, 1], [6, 1]] if k == 0 else ([[5, 0], [2, 0], [7, 1]] if k == 1 else [[0, 1], [5, 1], [2, 1]])
			row(cells, -0.6, 0.6, y + 0.0125, sz * 0.2, Vector3(0.09, 0.2 if k == 0 else 0.14, 0.08), 0.02)
	scene("pharmacy_island", [[Vector3(1.3, 1.4, 0.7), Vector3(0, 0.7, 0)]])
	begin() # balança
	box("metal_light", Vector3(0.4, 0.08, 0.5), Vector3(0, 0.04, 0.05))
	box("black_plastic", Vector3(0.34, 0.01, 0.34), Vector3(0, 0.085, 0.08))
	box("metal_light", Vector3(0.1, 1.5, 0.08), Vector3(0, 0.8, -0.18))
	cyl("white_plastic", 0.19, 0.19, 0.09, Vector3(0, 1.6, -0.16), 16, Basis(Vector3.RIGHT, PI / 2))
	box("led_red", Vector3(0.008, 0.13, 0.004), Vector3(0.02, 1.64, -0.11), Basis(Vector3.BACK, -0.4))
	scene("weighing_scale", [[Vector3(0.4, 1.8, 0.5), Vector3(0, 0.9, 0)]])
	begin() # cruz luminosa
	box("lamp_green", Vector3(0.16, 0.5, 0.04), Vector3(0, 0, 0.02))
	box("lamp_green", Vector3(0.5, 0.16, 0.04), Vector3(0, 0, 0.02))
	scene("green_cross", [], "Node3D")
	begin() # cadeiras de espera (3 lugares)
	for i in 3:
		var x := (i - 1) * 0.56
		box("cloth_blue", Vector3(0.48, 0.05, 0.46), Vector3(x, 0.44, 0.02))
		box("cloth_blue", Vector3(0.48, 0.42, 0.04), Vector3(x, 0.7, -0.22), Basis(Vector3.RIGHT, -0.14))
	box("metal_grey", Vector3(1.66, 0.05, 0.05), Vector3(0, 0.39, 0))
	for sx in [-1, 1]:
		box("metal_grey", Vector3(0.05, 0.38, 0.05), Vector3(sx * 0.6, 0.2, 0))
		box("metal_grey", Vector3(0.05, 0.03, 0.5), Vector3(sx * 0.6, 0.015, 0))
	scene("waiting_chairs", [[Vector3(1.66, 0.46, 0.5), Vector3(0, 0.23, 0)], [Vector3(1.66, 0.5, 0.08), Vector3(0, 0.7, -0.24)]])

# ---------------------------------------------------------------- bar

func _bar() -> void:
	counter("bar_counter", 1.2, "wood_dark", "wood_dark", 1.1, "brass")
	begin() # prateleiras com garrafas e espelho
	box("wood_dark", Vector3(2.4, 2.5, 0.04), Vector3(0, 1.25, -0.16))
	quad("mirror", Vector3(0, 1.7, -0.135), Vector3(1.1, 0, 0), Vector3(0, 0.62, 0))
	box("wood_dark", Vector3(2.4, 0.9, 0.36), Vector3(0, 0.45, 0))
	box("wood_dark", Vector3(2.44, 0.04, 0.4), Vector3(0, 0.92, 0.01))
	box("wood_dark", Vector3(2.44, 0.1, 0.36), Vector3(0, 2.46, 0))
	for sx in [-1, 1]:
		box("wood_dark", Vector3(0.07, 1.54, 0.32), Vector3(sx * 1.17, 1.7, 0))
	for y in [1.33, 1.75, 2.12]:
		box("wood_dark", Vector3(2.28, 0.022, 0.2), Vector3(0, y - 0.011, -0.05))
		box("lamp_warm", Vector3(2.2, 0.006, 0.01), Vector3(0, y - 0.026, 0.04))
	for y in [0.94, 1.33, 1.75, 2.12]:
		var x := -1.05
		while x < 1.08:
			if rng.randf() > 0.1:
				bottle(rng.randi_range(0, 7), Vector3(x, y, -0.03 + rng.randf_range(-0.02, 0.02)), rng.randf_range(0.86, 1.02))
			x += rng.randf_range(0.1, 0.14)
	scene("bar_back", [[Vector3(2.44, 2.5, 0.4), Vector3(0, 1.25, 0)]])
	begin() # banco alto
	cyl("leather_red", 0.18, 0.17, 0.07, Vector3(0, 0.715, 0), 12)
	cyl("brass", 0.185, 0.185, 0.02, Vector3(0, 0.675, 0), 12)
	cyl("metal_grey", 0.028, 0.028, 0.66, Vector3(0, 0.34, 0), 8)
	cyl("metal_grey", 0.18, 0.2, 0.025, Vector3(0, 0.0125, 0), 12)
	torus("metal_grey", 0.15, 0.175, Vector3(0, 0.25, 0), Basis(), 12)
	scene("bar_stool", [[Vector3(0.36, 0.75, 0.36), Vector3(0, 0.375, 0)]])
	begin() # torneiras de cerveja
	box("brass", Vector3(0.5, 0.05, 0.12), Vector3(0, 0.36, 0))
	for sx in [-1, 1]:
		cyl("brass", 0.025, 0.03, 0.36, Vector3(sx * 0.18, 0.18, 0), 8)
	for i in 3:
		var x := -0.15 + i * 0.15
		cyl("brass", 0.01, 0.01, 0.1, Vector3(x, 0.33, 0.08), 6, Basis(Vector3.RIGHT, 0.5))
		cell_box(G, Vector3(0.035, 0.14, 0.035), Vector3(x, 0.45, 0), [7, 3, 6][i], [3, 7, 3][i])
	box("metal_grey", Vector3(0.5, 0.015, 0.2), Vector3(0, 0.008, 0.08))
	scene("beer_taps", [], "Node3D")
	begin() # caneca de cerveja
	cyl("beer", 0.036, 0.032, 0.11, Vector3(0, 0.06, 0), 8)
	cyl("foam", 0.037, 0.037, 0.02, Vector3(0, 0.125, 0), 8)
	cyl("glass_thin", 0.041, 0.036, 0.15, Vector3(0, 0.075, 0), 8)
	box("glass_thin", Vector3(0.012, 0.08, 0.04), Vector3(0, 0.075, 0.055))
	scene("beer_mug", [], "Node3D")
	begin() # copos a secar
	for i in 10:
		cyl("glass_thin", 0.03, 0.026, 0.11, Vector3(-0.16 + (i % 5) * 0.08, 0.06, (i / 5) * 0.08), 8)
	box("metal_grey", Vector3(0.44, 0.008, 0.2), Vector3(0, 0.004, 0.04))
	scene("glasses", [], "Node3D")
	begin() # jukebox
	box("wood_dark", Vector3(0.86, 1.2, 0.5), Vector3(0, 0.6, 0))
	cyl("wood_dark", 0.43, 0.43, 0.5, Vector3(0, 1.2, 0), 16, Basis(Vector3.RIGHT, PI / 2))
	quad("jukebox", Vector3(0, 0.9, 0.254), Vector3(0.37, 0, 0), Vector3(0, 0.62, 0))
	for sx in [-1, 1]:
		cyl("lamp_warm", 0.022, 0.022, 1.1, Vector3(sx * 0.4, 0.65, 0.25), 6)
	scene("jukebox", [[Vector3(0.9, 1.6, 0.52), Vector3(0, 0.8, 0)]])
	begin() # mesa de bilhar
	box("wood_dark", Vector3(2.1, 0.18, 1.2), Vector3(0, 0.74, 0))
	box("felt_green", Vector3(1.9, 0.02, 1.0), Vector3(0, 0.835, 0))
	for sz in [-1, 1]:
		box("wood_dark", Vector3(2.1, 0.06, 0.1), Vector3(0, 0.86, sz * 0.55))
		for sx in [-1, 1]:
			box("wood_dark", Vector3(0.14, 0.66, 0.14), Vector3(sx * 0.9, 0.33, sz * 0.45))
	for sx in [-1, 1]:
		box("wood_dark", Vector3(0.1, 0.06, 1.2), Vector3(sx * 1.0, 0.86, 0))
	for sx in [-1, 0, 1]:
		for sz in [-1, 1]:
			cyl("black_plastic", 0.05, 0.05, 0.012, Vector3(sx * 0.93, 0.842, sz * 0.48), 10)
	for b in [["foam", -0.5, 0.05], ["red_plastic", 0.3, 0.1], ["brass", 0.42, -0.18], ["cloth_blue", 0.55, 0.22], ["black_plastic", 0.1, -0.3], ["red_plastic", -0.2, 0.32], ["lamp_warm", 0.7, 0.02]]:
		sphere(b[0], 0.028, Vector3(b[1], 0.873, b[2]), Vector3.ONE, 8)
	scene("pool_table", [[Vector3(2.1, 0.88, 1.2), Vector3(0, 0.44, 0)]])
	begin() # tacos na parede
	box("wood_dark", Vector3(0.7, 0.08, 0.05), Vector3(0, 1.5, 0.025))
	box("wood_dark", Vector3(0.7, 0.06, 0.08), Vector3(0, 0.55, 0.04))
	for i in 4:
		cyl("bread", 0.007, 0.014, 1.4, Vector3(-0.24 + i * 0.16, 1.28, 0.05), 6)
	scene("cue_rack", [], "Node3D")
	begin() # alvo de dardos
	box("wood_dark", Vector3(0.6, 0.6, 0.03), Vector3(0, 0, 0.015))
	for r in [[0.23, "black_plastic"], [0.19, "cream"], [0.13, "cloth_red"], [0.09, "cream"], [0.03, "red_plastic"]]:
		cyl(r[1], r[0], r[0], 0.02, Vector3(0, 0, 0.04 + 0.003 * (0.25 - r[0]) * 20), 16, Basis(Vector3.RIGHT, PI / 2))
	for p in [Vector3(0.05, 0.03, 0.12), Vector3(-0.08, -0.05, 0.12), Vector3(0.01, 0.1, 0.12)]:
		cyl("metal_grey", 0.006, 0.004, 0.12, p, 5, Basis(Vector3.RIGHT, PI / 2))
	scene("dartboard", [], "Node3D")

# ---------------------------------------------------------------- lavandaria

func _laundry() -> void:
	# máquinas: o tambor é um nó à parte (washer.gd roda-o)
	begin()
	for i in 6:
		var a := TAU * i / 6
		box(["cloth_white", "cloth_blue", "cloth_red"][i % 3], Vector3(0.16, 0.12, 0.12), Vector3(cos(a) * 0.12, sin(a) * 0.12, 0.02), Basis(Vector3.BACK, a + 0.4))
	cyl("drum", 0.22, 0.22, 0.02, Vector3(0, 0, -0.08), 14, Basis(Vector3.RIGHT, PI / 2))
	for i in 3:
		box("drum", Vector3(0.04, 0.42, 0.05), Vector3(0, 0, -0.05), Basis(Vector3.BACK, PI * i / 3))
	var drum := commit("washer_drum")
	begin()
	_washer_body(0.0)
	var with_drum := func(root: Node3D) -> void:
		var d := MeshInstance3D.new()
		d.name = "Drum"
		d.mesh = drum
		d.position = Vector3(0, 0.46, 0.27)
		root.add_child(d)
	scene("washer", [[Vector3(0.7, 1.0, 0.7), Vector3(0, 0.5, 0)]], "StaticBody3D", "res://scripts/shops/washer.gd", with_drum)
	begin()
	_washer_body(0.0)
	_washer_body(0.95)
	var with_drums := func(root: Node3D) -> void:
		for k in 2:
			var d := MeshInstance3D.new()
			d.name = "Drum%d" % k
			d.mesh = drum
			d.position = Vector3(0, 0.46 + k * 0.95, 0.27)
			root.add_child(d)
	scene("dryer_stack", [[Vector3(0.7, 1.95, 0.7), Vector3(0, 0.975, 0)]], "StaticBody3D", "res://scripts/shops/washer.gd", with_drums)
	begin() # cesto com roupa
	for sx in [-1, 1]:
		box("beige_plastic", Vector3(0.02, 0.3, 0.42), Vector3(sx * 0.3, 0.15, 0), Basis(Vector3.BACK, -sx * 0.1))
		box("beige_plastic", Vector3(0.6, 0.3, 0.02), Vector3(0, 0.15, sx * 0.21), Basis(Vector3.RIGHT, sx * 0.1))
	box("beige_plastic", Vector3(0.56, 0.02, 0.4), Vector3(0, 0.01, 0))
	for i in 6:
		sphere(["cloth_white", "cloth_blue", "cloth_red"][i % 3], 0.13, Vector3(-0.17 + (i % 3) * 0.17, 0.24 + 0.03 * (i % 2), -0.08 + (i / 3) * 0.16), Vector3(1.1, 0.7, 0.9), 7)
	scene("laundry_basket", [[Vector3(0.62, 0.34, 0.44), Vector3(0, 0.17, 0)]])
	begin() # mesa de dobrar com pilhas de roupa
	box("laminate", Vector3(1.8, 0.05, 0.75), Vector3(0, 0.88, 0))
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			box("metal_grey", Vector3(0.05, 0.86, 0.05), Vector3(sx * 0.82, 0.43, sz * 0.3))
	box("laminate", Vector3(1.6, 0.03, 0.6), Vector3(0, 0.25, 0))
	for i in 3:
		for k in 4 - i:
			box(["cloth_white", "cloth_blue", "cloth_red"][(i + k) % 3], Vector3(0.3, 0.04, 0.26), Vector3(-0.68 + i * 0.36, 0.926 + k * 0.042, -0.14), Basis(Vector3.UP, 0.06 * (k - 1)))
	scene("folding_table", [[Vector3(1.8, 0.92, 0.75), Vector3(0, 0.46, 0)]])
	begin() # banco corrido
	box("wood_dark", Vector3(1.8, 0.05, 0.4), Vector3(0, 0.43, 0))
	for sx in [-1, 1]:
		box("metal_grey", Vector3(0.05, 0.42, 0.36), Vector3(sx * 0.75, 0.21, 0))
	scene("bench", [[Vector3(1.8, 0.46, 0.4), Vector3(0, 0.23, 0)]])
	begin() # prateleira de detergentes
	frame_shelf("white_plastic", 1.5, 0.8, 0.26, [0.03, 0.4])
	row([[0, 4], [1, 4], [2, 4], [3, 4]], -0.7, 0.7, 0.03, 0.02, Vector3(0.14, 0.26, 0.1))
	row([[2, 4], [0, 4], [3, 4], [1, 4]], -0.7, 0.7, 0.4, 0.02, Vector3(0.14, 0.26, 0.1))
	scene("detergent_shelf", [], "Node3D")

func _washer_body(y: float) -> void:
	box("white_plastic", Vector3(0.7, 0.2, 0.7), Vector3(0, y + 0.1, 0))
	box("white_plastic", Vector3(0.7, 0.24, 0.7), Vector3(0, y + 0.82, 0))
	for sx in [-1, 1]:
		box("white_plastic", Vector3(0.13, 0.5, 0.7), Vector3(sx * 0.285, y + 0.45, 0))
	box("drum", Vector3(0.44, 0.5, 0.02), Vector3(0, y + 0.45, 0.14))
	quad("washer_panel", Vector3(0, y + 0.83, 0.352), Vector3(0.32, 0, 0), Vector3(0, 0.075, 0))
	torus("chrome", 0.2, 0.26, Vector3(0, y + 0.46, 0.36), Basis(Vector3.RIGHT, PI / 2), 16)
	cyl("glass_thin", 0.21, 0.21, 0.01, Vector3(0, y + 0.46, 0.365), 16, Basis(Vector3.RIGHT, PI / 2))
	# cantos entre a porta redonda e o corpo
	for sx in [-1, 1]:
		for sy in [-1, 1]:
			box("white_plastic", Vector3(0.16, 0.16, 0.02), Vector3(sx * 0.21, y + 0.46 + sy * 0.21, 0.345), Basis(Vector3.BACK, PI / 4))
	box("chrome", Vector3(0.03, 0.08, 0.03), Vector3(0.245, y + 0.46, 0.38))

# ---------------------------------------------------------------- tabacaria

func _tobacco() -> void:
	begin() # parede de tabaco
	frame_shelf("wood_dark", 2.2, 1.5, 0.22, [0.04, 0.28, 0.52, 0.76, 1.0, 1.24])
	for k in 6:
		row([[(k * 3) % 8, 2], [(k * 3 + 1) % 8, 2], [(k * 3 + 2) % 8, 2], [(k * 3 + 5) % 8, 2]], -1.05, 1.05, 0.04 + k * 0.24, 0.02, Vector3(0.062, 0.09, 0.05), 0.008, 2, 0.05)
	scene("tobacco_wall", [], "Node3D")
	begin() # expositor de revistas (inclinado)
	box("wood_dark", Vector3(1.4, 1.75, 0.05), Vector3(0, 0.88, -0.17))
	for sx in [-1, 1]:
		box("wood_dark", Vector3(0.04, 1.75, 0.38), Vector3(sx * 0.69, 0.88, 0))
	for k in 4:
		var y := 0.3 + k * 0.4
		var z := 0.1 - k * 0.06
		box("wood_dark", Vector3(1.34, 0.05, 0.1), Vector3(0, y - 0.03, z + 0.03))
		for i in 6:
			cell_box(G, Vector3(0.2, 0.28, 0.02), Vector3(-0.55 + i * 0.22, y + 0.14, z - 0.01), (i * 3 + k * 5) % 8, 5, Basis(Vector3.RIGHT, -0.22))
	scene("magazine_rack", [[Vector3(1.4, 1.75, 0.42), Vector3(0, 0.88, 0)]])
	begin() # jornais empilhados num banco
	box("wood_dark", Vector3(1.3, 0.4, 0.5), Vector3(0, 0.2, 0))
	for i in 3:
		for k in 3 + i % 2:
			cell_box(G, Vector3(0.36, 0.025, 0.42), Vector3(-0.42 + i * 0.42, 0.415 + k * 0.026, 0), [0, 1, 2][i], 6, Basis(Vector3.UP, 0.05 * (k - 1)))
	scene("newspaper_stack", [[Vector3(1.3, 0.5, 0.5), Vector3(0, 0.25, 0)]])
	begin() # expositor rotativo de postais
	cyl("metal_grey", 0.2, 0.22, 0.03, Vector3(0, 0.015, 0), 12)
	cyl("metal_grey", 0.015, 0.015, 1.7, Vector3(0, 0.85, 0), 6)
	for k in 4:
		for i in 4:
			var b := Basis(Vector3.UP, i * PI / 2)
			for j in 2:
				cell_box(G, Vector3(0.16, 0.12, 0.008), Vector3(0, 0.75 + k * 0.24, 0) + b * Vector3(-0.09 + j * 0.18, 0, 0.18), 5, 6, b * Basis(Vector3.RIGHT, -0.15))
			box("metal_grey", Vector3(0.38, 0.01, 0.03), Vector3(0, 0.68 + k * 0.24, 0) + b * Vector3(0, 0, 0.18), b)
	scene("postcard_stand", [[Vector3(0.4, 1.7, 0.4), Vector3(0, 0.85, 0)]])
	begin() # lotaria e pastilhas em cima do balcão
	box("glass_thin", Vector3(0.36, 0.3, 0.2), Vector3(0, 0.15, 0))
	for i in 3:
		cell_box(G, Vector3(0.1, 0.1, 0.004), Vector3(-0.11 + i * 0.11, 0.2, 0.09), 4, 6)
	row([[4, 7], [3, 7], [5, 7]], -0.17, 0.17, 0.0, 0.04, Vector3(0.05, 0.03, 0.03), 0.006, 3, 0.0)
	scene("lottery_box", [], "Node3D")
	counter("tobacco_counter", 1.2, "wood_dark", "laminate")

# ---------------------------------------------------------------- relojoaria

func _clocks() -> void:
	begin() # vitrina de balcão com relógios de pulso
	box("wood_dark", Vector3(1.4, 0.72, 0.55), Vector3(0, 0.36, 0))
	box("cloth_red", Vector3(1.32, 0.02, 0.47), Vector3(0, 0.73, 0))
	for i in 8:
		for j in 2:
			var p := Vector3(-0.56 + i * 0.16, 0.755, -0.11 + j * 0.2)
			cyl("brass" if (i + j) % 2 else "chrome", 0.024, 0.024, 0.012, p + Vector3(0, 0.012, 0), 10)
			cyl("foam", 0.019, 0.019, 0.014, p + Vector3(0, 0.013, 0), 10)
			box("leather_red" if i % 3 == 0 else "black_plastic", Vector3(0.022, 0.01, 0.13), p)
	for sx in [-1, 1]:
		box("glass_thin", Vector3(0.008, 0.3, 0.52), Vector3(sx * 0.695, 0.87, 0))
	box("glass_thin", Vector3(1.4, 0.3, 0.008), Vector3(0, 0.87, 0.27))
	box("glass_thin", Vector3(1.4, 0.012, 0.55), Vector3(0, 1.02, 0))
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			box("brass", Vector3(0.014, 0.3, 0.014), Vector3(sx * 0.692, 0.87, sz * 0.268))
	box("lamp_warm", Vector3(1.3, 0.008, 0.012), Vector3(0, 1.008, 0.24))
	scene("watch_case", [[Vector3(1.4, 1.03, 0.55), Vector3(0, 0.515, 0)]])
	begin() # relógio de caixa alta (o mostrador é um AnalogClock)
	box("wood_dark", Vector3(0.56, 0.4, 0.34), Vector3(0, 0.2, 0))
	box("wood_dark", Vector3(0.44, 1.1, 0.28), Vector3(0, 0.95, 0))
	box("wood_dark", Vector3(0.54, 0.5, 0.32), Vector3(0, 1.72, 0))
	cyl("wood_dark", 0.2, 0.27, 0.12, Vector3(0, 2.02, 0), 4, Basis(Vector3.UP, PI / 4))
	quad("drum", Vector3(0, 0.95, 0.142), Vector3(0.15, 0, 0), Vector3(0, 0.45, 0))
	var face := func(root: Node3D) -> void:
		var clock := Node3D.new()
		clock.name = "Clock"
		clock.set_script(load("res://scripts/clocks/analog_clock.gd"))
		clock.set("radius", 0.2)
		clock.set("depth", 0.02)
		clock.set("rim_color", Color(0.5, 0.36, 0.15))
		clock.set("tick_sound", true)
		clock.position = Vector3(0, 1.72, 0.16)
		root.add_child(clock)
		var pend := Node3D.new()
		pend.name = "Pendulum"
		pend.position = Vector3(0, 1.36, 0.16)
		root.add_child(pend)
		var rod := MeshInstance3D.new()
		rod.name = "Rod"
		var bm := BoxMesh.new()
		bm.size = Vector3(0.012, 0.62, 0.006)
		bm.material = M["brass"]
		rod.mesh = bm
		rod.position.y = -0.31
		pend.add_child(rod)
		var disc := MeshInstance3D.new()
		disc.name = "Disc"
		var cm := CylinderMesh.new()
		cm.top_radius = 0.075
		cm.bottom_radius = 0.075
		cm.height = 0.015
		cm.radial_segments = 14
		cm.material = M["brass"]
		disc.mesh = cm
		disc.rotation.x = PI / 2
		disc.position.y = -0.64
		pend.add_child(disc)
	scene("grandfather_clock", [[Vector3(0.56, 2.05, 0.34), Vector3(0, 1.02, 0)]], "StaticBody3D", "res://scripts/shops/pendulum.gd", face)
	begin() # bancada do relojoeiro
	box("wood_dark", Vector3(1.3, 0.05, 0.6), Vector3(0, 0.76, 0))
	for sx in [-1, 1]:
		box("wood_dark", Vector3(0.3, 0.74, 0.55), Vector3(sx * 0.48, 0.37, 0))
		for k in 3:
			box("wood_dark", Vector3(0.26, 0.2, 0.02), Vector3(sx * 0.48, 0.14 + k * 0.23, 0.282))
			sphere("brass", 0.014, Vector3(sx * 0.48, 0.14 + k * 0.23, 0.3), Vector3.ONE, 6)
	box("felt_green", Vector3(0.5, 0.008, 0.34), Vector3(0, 0.789, 0.08))
	for i in 9:
		cyl("brass" if i % 2 else "chrome", 0.012 + 0.004 * (i % 3), 0.012 + 0.004 * (i % 3), 0.006, Vector3(-0.18 + (i % 5) * 0.08, 0.797, 0.0 + (i / 5) * 0.1), 8)
	box("metal_light", Vector3(0.12, 0.004, 0.006), Vector3(0.1, 0.797, 0.18), Basis(Vector3.UP, 0.5))
	cyl("brass", 0.05, 0.06, 0.02, Vector3(-0.48, 0.795, -0.15), 10)
	cyl("brass", 0.008, 0.008, 0.36, Vector3(-0.48, 0.97, -0.15), 6)
	cyl("brass", 0.008, 0.008, 0.26, Vector3(-0.37, 1.14, -0.1), 6, Basis(Vector3.BACK, PI / 2 + 0.2))
	cyl("felt_green", 0.03, 0.08, 0.09, Vector3(-0.24, 1.09, -0.06), 10)
	cyl("lamp_warm", 0.03, 0.03, 0.02, Vector3(-0.24, 1.05, -0.06), 8)
	scene("watch_bench", [[Vector3(1.3, 0.79, 0.6), Vector3(0, 0.395, 0)]])
