extends "prop_lib.gd"
## Adereços do Ato 2: docas, hospital, morgue e metro. As malhas ficam dentro de cada cena.
## Corre depois de act2_tex.py e de importar as texturas.
const T := "res://textures/act2/"
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
var LAY := Basis(Vector3.BACK, PI / 2) # cilindro deitado ao longo de X
var ALONG := Basis(Vector3.RIGHT, PI / 2) # cilindro deitado ao longo de Z

func _initialize() -> void:
	embed = true
	setup("act2")
	office(["metal_grey", "metal_light", "beige_plastic", "black_plastic", "white_plastic", "wood_dark", "paper", "glass", "chrome",
		"red_plastic", "blue_plastic", "led_red", "crt_screen_0", "crt_screen_2", "porcelain"])
	tiled("tile", load(T + "metro_tile.png"), 1.2, 0.35)
	tiled("quay", load("res://textures/concrete.png"), 4.0, 0.38, Color(0.62, 0.6, 0.56))
	tiled("wall_tile_hospital", load(T + "wall_hospital.png"), 1.6, 0.45)
	tiled("floor_hospital_tile", load(T + "floor_hospital.png"), 2.4, 0.3)
	tiled("floor_morgue_tile", load(T + "floor_morgue.png"), 1.6, 0.3)
	plain("wall_cream", Color(0.66, 0.68, 0.6), 0.9)
	tiled("mini_building", load("res://textures/facade_022b/facade_022b_color.png"), 0.9, 0.8, Color(0.7, 0.66, 0.6))
	(M["mini_building"] as StandardMaterial3D).emission_enabled = true
	(M["mini_building"] as StandardMaterial3D).emission_texture = load("res://textures/facade_022b/facade_022b_emission.png")
	(M["mini_building"] as StandardMaterial3D).emission_energy_multiplier = 1.4
	ResourceSaver.save(M["mini_building"], MAT + "mini_building.tres")
	plain("void", Color(0.004, 0.004, 0.005), 1.0)
	tiled("rust", load(T + "rust.png"), 2.5, 0.9)
	tiled("wood_planks", load("res://textures/wood_dark.png"), 1.2, 0.95, Color(0.86, 0.92, 0.95))
	for c in {"red": Color(0.62, 0.2, 0.15), "blue": Color(0.2, 0.36, 0.52), "green": Color(0.24, 0.42, 0.32), "sand": Color(0.72, 0.62, 0.42)}.keys():
		var col: Color = {"red": Color(0.62, 0.2, 0.15), "blue": Color(0.2, 0.36, 0.52), "green": Color(0.24, 0.42, 0.32), "sand": Color(0.72, 0.62, 0.42)}[c]
		mat("container_" + c, func(m): m.albedo_texture = load(T + "container.png"); m.albedo_color = col * 1.5; m.roughness = 0.6; m.uv1_triplanar = true; m.uv1_scale = Vector3(0.55, 0.4, 0.55))
	tiled("hull_black", load(T + "rust.png"), 5.0, 0.6, Color(0.24, 0.25, 0.28))
	(M["hull_black"] as StandardMaterial3D).cull_mode = BaseMaterial3D.CULL_DISABLED
	ResourceSaver.save(M["hull_black"], MAT + "hull_black.tres")
	tiled("hull_red", load(T + "rust.png"), 4.0, 0.75, Color(1.1, 0.62, 0.55))
	tiled("ship_white", load("res://textures/concrete.png"), 3.0, 0.6, Color(1.1, 1.08, 0.98))
	plain("crane_yellow", Color(0.72, 0.52, 0.12), 0.55)
	plain("steel_dark", Color(0.16, 0.17, 0.18), 0.5, 0.4)
	plain("rope", Color(0.5, 0.42, 0.28), 1.0)
	plain("phone_blue", Color(0.12, 0.2, 0.32), 0.45)
	plain("rubber", Color(0.05, 0.05, 0.055), 0.9)
	plain("linen", Color(0.74, 0.78, 0.74), 1.0)
	plain("blanket", Color(0.34, 0.46, 0.46), 1.0)
	plain("curtain", Color(0.4, 0.55, 0.48), 1.0)
	plain("steel", Color(0.6, 0.63, 0.64), 0.32, 0.75)
	plain("train_cream", Color(0.7, 0.66, 0.54), 0.55)
	plain("train_red", Color(0.42, 0.09, 0.08), 0.5)
	plain("train_window", Color(0.03, 0.035, 0.04), 0.08, 0.3)
	glow("lamp_ward", Color(0.82, 1.0, 0.92), 1.5)
	glow("lamp_amber", Color(1.0, 0.62, 0.24), 2.4)
	glow("lamp_alarm", Color(1.0, 0.16, 0.08), 2.4)
	mat("signs", func(m): m.albedo_texture = load(T + "signs_atlas.png"); m.roughness = 0.75)
	mat("drawer", func(m): m.albedo_texture = load(T + "drawer.png"); m.roughness = 0.42; m.metallic = 0.25)
	mat("xray", func(m): var t := load(T + "xray.png"); m.albedo_texture = t; m.emission_enabled = true; m.emission_texture = t; m.emission_energy_multiplier = 1.3)
	mat("plastic_clear", func(m): m.albedo_color = Color(0.75, 0.86, 0.88, 0.3); m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; m.roughness = 0.1)
	_docks()
	_ships()
	_hospital()
	_metro()
	var gown: CharacterLook = load("res://characters/looks/eli.tres").duplicate() # o Eli depois de acordar no hospital
	gown.outfit = CharacterLook.Outfit.GOWN
	gown.accent_color = Color(0.66, 0.74, 0.72)
	gown.top_color = Color(0.7, 0.76, 0.74)
	gown.bottom_color = Color(0.6, 0.66, 0.66)
	gown.long_sleeves = false
	gown.shoe_color = Color(0.7, 0.7, 0.66)
	ResourceSaver.save(gown, "res://characters/looks/eli_gown.tres")
	print("adereços do Ato 2: ", DirAccess.get_files_at(ProjectSettings.globalize_path(SC)).size())
	quit()

func atlas(m: String, pos: Vector3, w: float, h: float, cell: int, u := X, v := Y) -> void:
	var a := Vector2((cell % 4) * 0.25, (cell / 4) * 0.125)
	quad(m, pos, u * (w / 2), v * (h / 2), a + Vector2(0.003, 0.002), a + Vector2(0.247, 0.123))

# ---------------------------------------------------------------- docas

func _docks() -> void:
	for c in ["red", "blue", "green", "sand"]: # contentor de 20 pés, comprido em X
		begin()
		box("container_" + c, Vector3(6.0, 2.5, 2.36), Vector3(0, 1.3, 0))
		for sx in [-1, 1]:
			for sz in [-1, 1]:
				box("steel_dark", Vector3(0.14, 2.6, 0.14), Vector3(sx * 2.98, 1.3, sz * 1.15))
		for sz in [-1, 1]:
			for y in [0.07, 2.53]:
				box("steel_dark", Vector3(6.0, 0.14, 0.1), Vector3(0, y, sz * 1.17))
		for z in [-0.7, -0.35, 0.35, 0.7]: # varões das portas
			cyl("steel", 0.022, 0.022, 2.3, Vector3(3.05, 1.3, z), 6)
		for y in [0.07, 2.53]:
			box("steel_dark", Vector3(0.12, 0.14, 2.3), Vector3(2.98, y, 0))
		atlas("signs", Vector3(-1.6, 1.75, 1.232), 1.7, 0.85, 26)
		atlas("signs", Vector3(1.6, 1.75, -1.232), 1.7, 0.85, 26, -X)
		scene("container_" + c, [[Vector3(6.1, 2.6, 2.46), Vector3(0, 1.3, 0)]])
	begin() # caixote da Meridian
	box("wood_planks", Vector3(1.1, 0.9, 1.1), Vector3(0, 0.5, 0))
	for y in [0.1, 0.9]:
		box("wood_dark", Vector3(1.16, 0.12, 1.16), Vector3(0, y, 0))
	atlas("signs", Vector3(0, 0.5, 0.556), 0.76, 0.42, 12)
	atlas("signs", Vector3(0, 0.5, -0.556), 0.76, 0.42, 12, -X)
	scene("crate_meridian", [[Vector3(1.16, 0.98, 1.16), Vector3(0, 0.49, 0)]])
	begin() # palete com sacas
	for z in [-0.45, 0, 0.45]:
		box("wood_planks", Vector3(1.2, 0.09, 0.09), Vector3(0, 0.045, z))
	for i in 5:
		box("wood_planks", Vector3(0.18, 0.025, 1.0), Vector3(-0.5 + i * 0.25, 0.1, 0))
	for y in 3:
		for i in 4:
			sphere("rope", 0.3, Vector3(-0.28 + (i % 2) * 0.56, 0.23 + y * 0.2, -0.24 + (i / 2) * 0.48), Vector3(1.0, 0.42, 0.85), 8)
	scene("pallet_sacks", [[Vector3(1.2, 0.85, 1.05), Vector3(0, 0.42, 0)]])
	begin() # bidão
	cyl("container_blue", 0.29, 0.29, 0.88, Vector3(0, 0.44, 0), 14)
	for y in [0.02, 0.3, 0.6, 0.87]:
		cyl("rust", 0.305, 0.305, 0.03, Vector3(0, y, 0), 14)
	scene("barrel", [[Vector3(0.5, 0.88, 0.5), Vector3(0, 0.44, 0)]])
	begin() # cabeço de amarração com cabo
	cyl("steel_dark", 0.2, 0.24, 0.5, Vector3(0, 0.25, 0), 12)
	cyl("steel_dark", 0.32, 0.26, 0.14, Vector3(0, 0.56, 0), 12)
	for i in 3:
		torus("rope", 0.22, 0.3, Vector3(0, 0.12 + i * 0.075, 0), Basis(), 12)
	scene("bollard", [[Vector3(0.55, 0.63, 0.55), Vector3(0, 0.31, 0)]])
	begin() # rolo de corda
	for i in 4:
		torus("rope", 0.24 - i * 0.02, 0.4 - i * 0.02, Vector3(0, 0.06 + i * 0.08, 0), Basis(), 14)
	scene("rope_coil", [], "Node3D")
	begin() # armadilhas e redes de pesca
	for i in 5:
		var at := Vector3([-0.5, 0.1, 0.62, -0.2, 0.36][i], [0.18, 0.18, 0.18, 0.54, 0.54][i], [0.0, 0.1, 0.0, 0.05, 0.02][i])
		for x in [-0.26, 0.0, 0.26]:
			box("wood_planks", Vector3(0.03, 0.34, 0.42), at + Vector3(x, 0, 0))
		for y in [-0.15, 0.15]:
			box("rope", Vector3(0.54, 0.02, 0.44), at + Vector3(0, y, 0))
	sphere("container_green", 0.5, Vector3(0.1, 0.02, 0.75), Vector3(1.5, 0.45, 0.7), 10)
	for i in 6:
		sphere("lamp_amber" if i == 0 else "red_plastic", 0.06, Vector3(-0.5 + i * 0.24, 0.2 + 0.04 * (i % 2), 0.85))
	scene("fishing_gear", [[Vector3(1.8, 0.75, 0.6), Vector3(0.06, 0.37, 0)]])
	begin() # vedação de rede: 3 m
	for x in [-1.5, 0.0, 1.5]:
		cyl("steel", 0.03, 0.03, 2.4, Vector3(x, 1.2, 0), 6)
	for y in [0.1, 2.36]:
		cyl("steel", 0.02, 0.02, 3.0, Vector3(0, y, 0), 6, LAY)
	for i in range(-7, 13): # arame cruzado, cortado pelos limites do painel
		for s in [-1.0, 1.0]:
			var x0: float = (-1.5 + float(i) * 0.25) * float(s)
			var from := clampf(x0, -1.5, 1.5)
			var to := clampf(x0 + 2.26 * float(s), -1.5, 1.5)
			if absf(to - from) > 0.05:
				var p := Vector3(from, 0.1 + absf(from - x0), 0)
				var q := Vector3(to, 0.1 + absf(to - x0), 0)
				box("steel", Vector3(0.008, p.distance_to(q), 0.008), (p + q) / 2, Basis(Vector3.BACK, -s * PI / 4))
	atlas("signs", Vector3(0, 1.5, 0.03), 0.7, 0.35, 14)
	scene("fence", [[Vector3(3.0, 2.6, 0.1), Vector3(0, 1.3, 0)]])
	begin() # telefone público 0647
	box("steel_dark", Vector3(0.09, 1.2, 0.09), Vector3(0, 0.6, -0.12))
	box("steel_dark", Vector3(0.4, 0.04, 0.4), Vector3(0, 0.02, -0.1))
	box("phone_blue", Vector3(0.62, 0.9, 0.06), Vector3(0, 1.55, -0.2))
	for sx in [-1, 1]:
		box("phone_blue", Vector3(0.04, 0.9, 0.42), Vector3(sx * 0.31, 1.55, 0))
	box("phone_blue", Vector3(0.66, 0.05, 0.46), Vector3(0, 2.02, 0))
	atlas("signs", Vector3(0, 2.17, 0.0), 0.6, 0.27, 23)
	atlas("signs", Vector3(0, 2.17, -0.02), 0.6, 0.27, 23, -X)
	box("steel", Vector3(0.3, 0.56, 0.14), Vector3(0.05, 1.5, -0.11))
	for i in 12:
		box("black_plastic", Vector3(0.032, 0.03, 0.01), Vector3(0.05 + (i % 3) * 0.044, 1.58 - (i / 3) * 0.042, -0.036))
	box("black_plastic", Vector3(0.1, 0.05, 0.01), Vector3(0.1, 1.7, -0.036))
	box("black_plastic", Vector3(0.05, 0.22, 0.05), Vector3(-0.08, 1.52, 0.0)) # auscultador
	for y in [1.42, 1.62]:
		box("black_plastic", Vector3(0.06, 0.06, 0.08), Vector3(-0.08, y, 0.0))
	for i in 7:
		box("steel", Vector3(0.012, 0.09, 0.012), Vector3(-0.08 + i * 0.012, 1.36 - sin(i * 0.5) * 0.14, 0.0), Basis(Vector3.BACK, 0.5 - i * 0.16))
	box("lamp_ward", Vector3(0.5, 0.02, 0.06), Vector3(0, 1.98, 0.02))
	scene("payphone", [[Vector3(0.68, 2.1, 0.48), Vector3(0, 1.05, 0)]])
	begin() # empilhador
	box("crane_yellow", Vector3(1.0, 0.6, 1.5), Vector3(0, 0.62, -0.2))
	box("crane_yellow", Vector3(0.9, 0.35, 0.5), Vector3(0, 1.05, -0.7))
	box("black_plastic", Vector3(0.5, 0.12, 0.45), Vector3(0, 0.98, -0.15)); box("black_plastic", Vector3(0.5, 0.5, 0.1), Vector3(0, 1.25, -0.4))
	for sx in [-1, 1]:
		for z in [-0.75, 0.55]:
			cyl("rubber", 0.27, 0.27, 0.22, Vector3(sx * 0.5, 0.27, z), 12, LAY)
			cyl("steel", 0.12, 0.12, 0.24, Vector3(sx * 0.5, 0.27, z), 8, LAY)
		box("steel_dark", Vector3(0.05, 1.2, 0.05), Vector3(sx * 0.42, 1.5, 0.35)); box("steel_dark", Vector3(0.05, 1.2, 0.05), Vector3(sx * 0.42, 1.5, -0.8))
		box("steel_dark", Vector3(0.08, 2.2, 0.1), Vector3(sx * 0.3, 1.2, 0.72)); box("steel", Vector3(0.12, 0.04, 1.1), Vector3(sx * 0.24, 0.1, 1.3))
	box("steel_dark", Vector3(0.95, 0.05, 1.25), Vector3(0, 2.1, -0.22)); box("steel_dark", Vector3(0.7, 0.35, 0.05), Vector3(0, 0.35, 0.8))
	torus("black_plastic", 0.12, 0.16, Vector3(0, 1.25, 0.25), Basis(X, 0.9), 12)
	sphere("lamp_amber", 0.07, Vector3(0, 2.18, -0.6))
	scene("forklift", [[Vector3(1.2, 1.3, 1.7), Vector3(0, 0.65, -0.15)], [Vector3(0.7, 2.2, 0.2), Vector3(0, 1.1, 0.72)]])
	begin() # grua de pórtico: vãos em X, lança por cima da água (+X)
	for sz in [-4.0, 4.0]:
		for x in [-5.0, 5.0]:
			box("crane_yellow", Vector3(0.7, 13.0, 0.7), Vector3(x, 6.9, sz))
			box("steel_dark", Vector3(1.6, 0.7, 1.0), Vector3(x, 0.4, sz))
			for k in [-0.5, 0.5]:
				cyl("steel_dark", 0.3, 0.3, 0.3, Vector3(x + k, 0.3, sz), 10, ALONG)
		box("crane_yellow", Vector3(10.0, 0.6, 0.5), Vector3(0, 6.0, sz))
		box("crane_yellow", Vector3(0.35, 9.2, 0.35), Vector3(0, 9.5, sz), Basis(Z, 0.95))
		box("crane_yellow", Vector3(30.0, 0.8, 0.6), Vector3(9.0, 13.6, sz * 0.4))
	for x in [-5.0, 5.0]:
		box("crane_yellow", Vector3(0.6, 0.7, 8.0), Vector3(x, 13.0, 0)); box("crane_yellow", Vector3(0.5, 0.5, 8.0), Vector3(x, 6.0, 0))
	for i in 13:
		box("steel_dark", Vector3(0.18, 0.18, 3.2), Vector3(-5.0 + i * 2.35, 13.4, 0))
	box("crane_yellow", Vector3(0.5, 5.0, 0.5), Vector3(4.5, 16.4, 0)) # torre e tirantes
	for sx in [-1, 1]:
		box("steel_dark", Vector3(0.1, 13.6 if sx > 0 else 10.5, 0.1), Vector3(4.5 + sx * (8.0 if sx > 0 else 4.8), 16.4, 0), Basis(Z, sx * (1.21 if sx > 0 else 1.1)))
	box("ship_white", Vector3(1.8, 1.9, 1.9), Vector3(12.5, 12.0, 0)); box("train_window", Vector3(1.85, 0.8, 1.5), Vector3(12.5, 12.0, 0))
	box("crane_yellow", Vector3(2.6, 0.5, 2.6), Vector3(17.0, 13.0, 0))
	sphere("lamp_alarm", 0.18, Vector3(4.5, 19.0, 0)); sphere("lamp_alarm", 0.18, Vector3(23.9, 14.2, 0))
	atlas("signs", Vector3(-1.0, 6.05, 4.26), 1.6, 0.56, 14)
	var legs := []
	for sz in [-4.0, 4.0]:
		for x in [-5.0, 5.0]:
			legs.append([Vector3(1.6, 13.0, 1.0), Vector3(x, 6.5, sz)])
	scene("gantry_crane", legs)

	begin() # a carga da grua: origem no fundo do contentor
	for sz in [-0.8, 0.8]:
		for x in [-1.0, 1.0]:
			box("steel_dark", Vector3(0.05, 9.0, 0.05), Vector3(x, 7.3, sz))
	box("crane_yellow", Vector3(6.0, 0.25, 2.2), Vector3(0, 2.75, 0)); box("container_red", Vector3(6.0, 2.5, 2.36), Vector3(0, 1.3, 0))
	for sx in [-1, 1]:
		box("steel_dark", Vector3(0.14, 2.6, 2.4), Vector3(sx * 2.98, 1.3, 0))
	atlas("signs", Vector3(-3.06, 1.5, 0), 1.7, 0.85, 12, Z)
	scene("crane_load", [], "Node3D")
	begin() # contentor aberto, com quem lá dormiu
	for z in [-1.16, 1.16]:
		box("container_sand", Vector3(6.0, 2.5, 0.05), Vector3(0, 1.3, z))
	for y in [0.08, 2.55]:
		box("container_sand", Vector3(6.0, 0.06, 2.3), Vector3(0, y, 0))
	box("container_sand", Vector3(0.05, 2.5, 2.3), Vector3(-2.97, 1.3, 0))
	for sz in [-1, 1]:
		box("steel_dark", Vector3(0.14, 2.6, 0.14), Vector3(2.98, 1.3, sz * 1.15)); box("container_sand", Vector3(1.15, 2.4, 0.05), Vector3(3.3, 1.3, sz * 1.6), Basis(Y, -sz * 0.95))
	box("steel_dark", Vector3(0.14, 0.14, 2.4), Vector3(2.98, 2.54, 0))
	box("blanket", Vector3(1.8, 0.08, 0.75), Vector3(-1.9, 0.15, -0.65)); box("linen", Vector3(0.4, 0.1, 0.5), Vector3(-2.6, 0.22, -0.65)); box("wood_planks", Vector3(0.5, 0.4, 0.5), Vector3(-2.5, 0.31, 0.6))
	for i in 411: # riscos na chapa do fundo
		var c := i % 5
		var g := i / 5
		var o := Vector3(-2.944, 2.25 - (g / 14) * 0.29, -0.95 + (g % 14) * 0.14)
		if c < 4:
			box("linen", Vector3(0.004, 0.16, 0.007), o + Vector3(0, 0, c * 0.022))
		else:
			box("linen", Vector3(0.004, 0.15, 0.007), o + Vector3(0.001, 0, 0.033), Basis(X, 0.75))
	scene("container_open", [[Vector3(6.0, 2.6, 0.12), Vector3(0, 1.3, -1.17)], [Vector3(6.0, 2.6, 0.12), Vector3(0, 1.3, 1.17)], [Vector3(0.12, 2.6, 2.4), Vector3(-2.97, 1.3, 0)],
		[Vector3(6.0, 0.11, 2.3), Vector3(0, 0.055, 0)], [Vector3(6.0, 0.1, 2.3), Vector3(0, 2.56, 0)], [Vector3(0.5, 0.5, 0.5), Vector3(-2.5, 0.3, 0.6)]])
	begin() # estante de arquivo do armazém
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			box("steel_dark", Vector3(0.05, 2.7, 0.05), Vector3(sx * 1.2, 1.35, sz * 0.32))
	for y in [0.2, 1.0, 1.8, 2.6]:
		box("wood_planks", Vector3(2.45, 0.04, 0.7), Vector3(0, y, 0))
	for y in [0.22, 1.02, 1.82]:
		for i in 4:
			if (i + int(y * 5)) % 5 != 2:
				var h := 0.42 + 0.06 * ((i * 7 + int(y)) % 3)
				box("wood_planks" if i % 2 else "beige_plastic", Vector3(0.5, h, 0.56), Vector3(-0.9 + i * 0.6, y + h / 2, 0.0), Basis(Y, 0.06 * ((i % 3) - 1)))
				atlas("signs", Vector3(-0.9 + i * 0.6, y + h / 2, 0.292), 0.4, 0.2, 13)
	scene("file_rack", [[Vector3(2.5, 2.7, 0.72), Vector3(0, 1.35, 0)]])
	begin() # farol
	cyl("ship_white", 2.2, 3.2, 16.0, Vector3(0, 8.0, 0), 16); cyl("container_red", 2.47, 2.75, 4.0, Vector3(0, 8.0, 0), 16)
	cyl("rust", 5.0, 7.0, 3.0, Vector3(0, -0.5, 0), 12); cyl("steel_dark", 2.8, 2.8, 0.3, Vector3(0, 16.1, 0), 16); cyl("lamp_amber", 1.2, 1.2, 1.8, Vector3(0, 17.2, 0), 10); cyl("container_red", 0.2, 1.9, 1.4, Vector3(0, 18.8, 0), 12)
	scene("lighthouse", [], "Node3D")

# ---------------------------------------------------------------- navios

## Secção de casco na posição z: meia-largura no convés e no fundo, altura do convés.
func _hull(z: float, top: float, mid: float, deck: float, keel: float) -> Array:
	var p := []
	for q in [[-top, deck], [-lerpf(top, mid, 0.5), lerpf(deck, keel, 0.45)], [-mid, lerpf(deck, keel, 0.75)], [-mid * 0.45, keel], [mid * 0.45, keel],
			[mid, lerpf(deck, keel, 0.75)], [lerpf(top, mid, 0.5), lerpf(deck, keel, 0.45)], [top, deck]]:
		p.append(Vector3(q[0], q[1], z))
	return p

func _ships() -> void:
	begin() # cargueiro AURORA: 48 m ao longo de Z, linha de água em y = 0, proa em +Z
	var st := [[-24.0, 3.6, 2.2, 5.6, -0.5], [-22.0, 5.2, 4.4, 5.2, -2.0], [-12.0, 5.8, 5.4, 4.6, -2.4], [10.0, 5.8, 5.4, 4.6, -2.4], [17.0, 5.0, 3.6, 5.4, -2.2], [22.0, 2.6, 0.9, 6.6, -1.6], [24.4, 0.15, 0.08, 7.4, 0.6]]
	var sec := []
	var red := []
	for s in st:
		sec.append(_hull(s[0], s[1], s[2], s[3], s[4]))
		var r := _hull(s[0], s[1], s[2], s[3], s[4])
		var low := []
		for q in r: # faixa vermelha junto à água, um pouco por fora
			if (q as Vector3).y < 1.6 or absf(q.x) >= s[1] - 0.001:
				low.append(Vector3(q.x * 1.004, minf(q.y, 0.9), q.z))
		red.append(low)
	loft("hull_black", sec)
	var stern: Array = sec[0]
	quad("hull_black", Vector3(0, 2.5, -24.0), Vector3(-3.2, 0, 0), Vector3(0, 3.0, 0))
	for i in st.size() - 1: # convés
		var a: Array = st[i]
		var b: Array = st[i + 1]
		var dy := -0.7
		loft("rust", [[Vector3(-a[1], a[3] + dy, a[0]), Vector3(a[1], a[3] + dy, a[0])], [Vector3(-b[1], b[3] + dy, b[0]), Vector3(b[1], b[3] + dy, b[0])]])
		loft("hull_black", [[Vector3(-b[1], b[3], b[0]), Vector3(-b[1], b[3] + dy, b[0])], [Vector3(-a[1], a[3], a[0]), Vector3(-a[1], a[3] + dy, a[0])]])
		loft("hull_black", [[Vector3(a[1], a[3], a[0]), Vector3(a[1], a[3] + dy, a[0])], [Vector3(b[1], b[3], b[0]), Vector3(b[1], b[3] + dy, b[0])]])
	for sx in [-1, 1]:
		box("hull_red", Vector3(0.08, 1.2, 22.0), Vector3(sx * 5.68, 0.3, -1.0), Basis(Z, sx * 0.03))
	box("ship_white", Vector3(8.6, 3.0, 7.0), Vector3(0, 5.8, -17.5)) # castelo da popa
	box("ship_white", Vector3(7.8, 2.7, 6.0), Vector3(0, 8.6, -17.6)); box("ship_white", Vector3(9.6, 2.5, 4.0), Vector3(0, 11.2, -17.0))
	for y in [6.2, 8.8]:
		for sx in [-1, 1]:
			for i in 4:
				cyl("lamp_amber" if (i + int(y)) % 3 == 0 else "train_window", 0.24, 0.24, 0.06, Vector3(sx * (4.3 if y < 8 else 3.9), y, -19.6 + i * 1.4), 10, LAY)
	box("train_window", Vector3(9.7, 0.9, 3.6), Vector3(0, 11.5, -16.9)); box("steel_dark", Vector3(10.0, 0.15, 4.6), Vector3(0, 12.5, -17.0))
	cyl("hull_red", 1.0, 1.2, 4.0, Vector3(0, 12.4, -20.2), 14); cyl("steel_dark", 1.02, 1.05, 0.8, Vector3(0, 14.3, -20.2), 14)
	cyl("steel_dark", 0.08, 0.12, 5.0, Vector3(0, 15.0, -16.8), 6); sphere("lamp_alarm", 0.16, Vector3(0, 17.5, -16.8))
	var k := 0 # contentores que ninguém descarrega
	for z in [-9.0, -5.6, -2.2, 1.2, 4.6, 8.0, 11.4]:
		for x in [-2.6]:
			for h in [2, 3, 0, 3, 2, 3, 2][k]:
				var c: String = ["red", "blue", "sand", "green", "blue", "red"][(k * 2 + h) % 6]
				box("container_" + c, Vector3(9.4, 2.5, 2.8), Vector3(0, 5.15 + h * 2.55, z))
				box("steel_dark", Vector3(0.12, 2.52, 2.84), Vector3(0, 5.15 + h * 2.55, z))
		k += 1
	cyl("crane_yellow", 0.16, 0.24, 8.0, Vector3(0, 9.0, 17.0), 8); cyl("steel_dark", 0.05, 0.05, 6.0, Vector3(0, 6.6, 20.4), 6, Basis(X, 0.5))
	for sx in [-1, 1]:
		atlas("signs", Vector3(sx * 5.86, 3.6, 6.8), 5.0, 1.5, 24, -Z * sx, Y)
	scene("cargo_ship", [[Vector3(11.4, 8.0, 40.0), Vector3(0, 2.0, -3.0)]])
	begin() # barco de pesca: 7 m
	var s2 := []
	for s in [[-3.5, 1.0, 0.7, 0.9, -0.3], [-1.5, 1.25, 0.9, 0.8, -0.5], [1.5, 1.15, 0.7, 0.95, -0.5], [3.2, 0.4, 0.15, 1.3, -0.2], [3.7, 0.05, 0.04, 1.45, 0.4]]:
		s2.append(_hull(s[0], s[1], s[2], s[3], s[4]))
	loft("container_green", s2)
	quad("container_green", Vector3(0, 0.35, -3.5), Vector3(-0.95, 0, 0), Vector3(0, 0.55, 0))
	loft("wood_planks", [[Vector3(-1.0, 0.45, -3.5), Vector3(1.0, 0.45, -3.5)], [Vector3(-1.15, 0.45, 0), Vector3(1.15, 0.45, 0)], [Vector3(-0.4, 0.6, 3.1), Vector3(0.4, 0.6, 3.1)]])
	box("ship_white", Vector3(1.3, 1.5, 1.5), Vector3(0, 1.2, 0.3)); box("train_window", Vector3(1.34, 0.5, 1.2), Vector3(0, 1.55, 0.35)); box("container_red", Vector3(1.6, 0.08, 1.9), Vector3(0, 1.99, 0.3))
	cyl("wood_dark", 0.04, 0.05, 2.4, Vector3(0, 3.1, 0.2), 6); sphere("lamp_amber", 0.09, Vector3(0, 4.3, 0.2))
	scene("fishing_boat", [[Vector3(2.4, 1.6, 7.0), Vector3(0, 0.4, 0)]])
	begin() # boia luminosa
	cyl("hull_red", 0.5, 0.7, 0.8, Vector3(0, 0.1, 0), 12); cyl("crane_yellow", 0.12, 0.4, 1.6, Vector3(0, 1.3, 0), 6); sphere("lamp_alarm", 0.16, Vector3(0, 2.2, 0))
	scene("buoy", [], "Node3D")

# ---------------------------------------------------------------- hospital

func _hospital() -> void:
	begin() # cama: cabeceira em +Z, colchão a 0.62 m
	for sx in [-1, 1]:
		for z in [-0.85, 0.85]:
			cyl("steel", 0.02, 0.02, 0.42, Vector3(sx * 0.38, 0.27, z), 6); cyl("rubber", 0.05, 0.05, 0.04, Vector3(sx * 0.38, 0.05, z), 8, LAY)
		cyl("steel", 0.015, 0.015, 0.9, Vector3(sx * 0.46, 0.8, 0.25), 6, ALONG)
		for z in [-0.18, 0.25, 0.68]:
			cyl("steel", 0.012, 0.012, 0.3, Vector3(sx * 0.46, 0.65, z), 5)
	box("steel", Vector3(0.92, 0.06, 2.02), Vector3(0, 0.47, 0)); box("linen", Vector3(0.88, 0.13, 1.96), Vector3(0, 0.555, 0))
	box("white_plastic", Vector3(0.92, 0.55, 0.04), Vector3(0, 0.72, 1.03)); box("white_plastic", Vector3(0.92, 0.38, 0.04), Vector3(0, 0.62, -1.03))
	box("linen", Vector3(0.56, 0.09, 0.34), Vector3(0, 0.655, 0.78))
	box("paper", Vector3(0.22, 0.3, 0.012), Vector3(0, 0.62, -1.058))
	scene("hospital_bed", [[Vector3(0.94, 0.62, 2.08), Vector3(0, 0.31, 0)]])
	begin() # manta sobre quem está deitado (assenta na cama)
	var folds: Array = []
	for q in [[-1.05, 0.45, 0.45], [-1.03, 0.74, 0.86], [-0.9, 0.76, 0.99], [-0.68, 0.74, 0.93], [-0.35, 0.73, 0.91], [-0.05, 0.76, 1.02], [0.24, 0.77, 1.02], [0.27, 0.73, 0.98]]:
		var row: Array = []
		for k in [[-0.485, 0.0], [-0.455, 1.0], [-0.25, 2.0], [0.0, 3.0], [0.25, 2.0], [0.455, 1.0], [0.485, 0.0]]:
			var y: float = [0.45, q[1], q[2] - 0.035, q[2]][int(k[1])]
			row.append(Vector3(k[0], y, q[0]))
		folds.append(row)
	loft("blanket", folds, 0.6)
	scene("hospital_blanket", [], "Node3D")
	begin() # suporte de soro
	for i in 4:
		box("steel", Vector3(0.28, 0.025, 0.03), Vector3(sin(i * PI / 2), 0, cos(i * PI / 2)) * 0.14 + Vector3(0, 0.05, 0), Basis(Y, i * PI / 2 + PI / 2))
	cyl("steel", 0.012, 0.015, 1.9, Vector3(0, 0.98, 0), 6); box("steel", Vector3(0.3, 0.015, 0.015), Vector3(0, 1.9, 0))
	box("plastic_clear", Vector3(0.12, 0.2, 0.04), Vector3(0.12, 1.76, 0)); box("paper", Vector3(0.08, 0.06, 0.042), Vector3(0.12, 1.78, 0))
	box("plastic_clear", Vector3(0.008, 0.9, 0.008), Vector3(0.12, 1.24, 0.0))
	scene("iv_stand", [], "Node3D")
	begin() # monitor cardíaco com rodas
	box("beige_plastic", Vector3(0.4, 0.5, 0.36), Vector3(0, 0.55, 0)); cyl("steel", 0.02, 0.02, 0.3, Vector3(0, 0.92, 0), 6)
	box("beige_plastic", Vector3(0.4, 0.32, 0.3), Vector3(0, 1.18, 0)); quad("crt_screen_2", Vector3(-0.03, 1.19, 0.152), X * 0.14, Y * 0.11)
	for i in 3:
		cyl("black_plastic", 0.015, 0.015, 0.02, Vector3(0.155, 1.28 - i * 0.07, 0.155), 8, ALONG)
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			cyl("steel", 0.012, 0.012, 0.3, Vector3(sx * 0.17, 0.17, sz * 0.15), 5); cyl("rubber", 0.035, 0.035, 0.03, Vector3(sx * 0.17, 0.035, sz * 0.15), 8, LAY)
	scene("heart_monitor", [[Vector3(0.42, 1.34, 0.36), Vector3(0, 0.67, 0)]])
	begin() # cortina de enfermaria: 2.2 m ao longo de Z
	cyl("steel", 0.015, 0.015, 2.2, Vector3(0, 2.25, 0), 6, ALONG)
	for i in 14:
		box("curtain", Vector3(0.012, 1.8, 0.115), Vector3(0.03 * (1 if i % 2 == 0 else -1) * 0.5, 1.33, -1.0 + i * 0.105), Basis(Y, 0.55 if i % 2 == 0 else -0.55))
	for sz in [-1.08, 1.08]:
		cyl("steel", 0.012, 0.012, 1.0, Vector3(0, 2.75, sz), 5)
	scene("ward_curtain", [[Vector3(0.08, 2.2, 1.5), Vector3(0, 1.1, -0.25)]])
	begin() # cadeira de rodas (frente -Z, assento 0.5)
	box("rubber", Vector3(0.44, 0.04, 0.42), Vector3(0, 0.48, 0)); box("rubber", Vector3(0.44, 0.46, 0.03), Vector3(0, 0.74, 0.22), Basis(X, 0.12))
	for sx in [-1, 1]:
		torus("rubber", 0.27, 0.31, Vector3(sx * 0.28, 0.31, 0.12), LAY, 18); torus("steel", 0.23, 0.245, Vector3(sx * 0.32, 0.31, 0.12), LAY, 18)
		for i in 6:
			box("steel", Vector3(0.006, 0.54, 0.006), Vector3(sx * 0.28, 0.31, 0.12), Basis(X, i * PI / 6))
		cyl("rubber", 0.07, 0.07, 0.03, Vector3(sx * 0.24, 0.07, -0.32), 8, LAY); box("steel", Vector3(0.02, 0.02, 0.5), Vector3(sx * 0.25, 0.7, 0.0)); box("black_plastic", Vector3(0.05, 0.03, 0.3), Vector3(sx * 0.25, 0.72, -0.03))
		box("steel", Vector3(0.02, 0.4, 0.02), Vector3(sx * 0.22, 0.3, -0.26), Basis(X, -0.35)); box("steel", Vector3(0.12, 0.015, 0.14), Vector3(sx * 0.12, 0.12, -0.42)); box("steel", Vector3(0.02, 0.02, 0.14), Vector3(sx * 0.22, 0.98, 0.3))
	scene("wheelchair", [[Vector3(0.62, 0.95, 0.7), Vector3(0, 0.48, 0)]])
	begin() # carrinho de enfermagem
	for y in [0.2, 0.55, 0.88]:
		box("steel", Vector3(0.7, 0.02, 0.42), Vector3(0, y, 0))
	for sx in [-1, 1]:
		for sz in [-1, 1]:
			cyl("steel", 0.012, 0.012, 0.9, Vector3(sx * 0.33, 0.48, sz * 0.19), 5); cyl("rubber", 0.04, 0.04, 0.03, Vector3(sx * 0.33, 0.04, sz * 0.19), 8, LAY)
	box("linen", Vector3(0.3, 0.12, 0.3), Vector3(-0.15, 0.27, 0)); box("linen", Vector3(0.26, 0.05, 0.2), Vector3(0.16, 0.915, 0.03)); box("red_plastic", Vector3(0.14, 0.12, 0.12), Vector3(0.2, 0.62, 0))
	for i in 5:
		cyl("plastic_clear" if i % 2 else "white_plastic", 0.025, 0.025, 0.1, Vector3(-0.28 + i * 0.07, 0.94, -0.08), 8)
	scene("nurse_cart", [[Vector3(0.72, 0.98, 0.44), Vector3(0, 0.49, 0)]])
	begin() # negatoscópio com as radiografias do Eli 411 e do Eli 412
	box("white_plastic", Vector3(1.3, 0.72, 0.08), Vector3(0, 0, 0.04)); quad("xray", Vector3(0, 0, 0.082), X * 0.6, Y * 0.31)
	scene("xray_box", [], "Node3D")
	begin() # mesa de autópsia
	box("steel", Vector3(0.78, 0.05, 2.1), Vector3(0, 0.86, 0)); box("steel", Vector3(0.4, 0.8, 0.6), Vector3(0, 0.42, 0))
	for sx in [-1, 1]:
		box("steel", Vector3(0.03, 0.07, 2.1), Vector3(sx * 0.39, 0.91, 0))
	for sz in [-1, 1]:
		box("steel", Vector3(0.78, 0.07, 0.03), Vector3(0, 0.91, sz * 1.04))
	cyl("steel_dark", 0.05, 0.05, 0.01, Vector3(0, 0.888, -0.7), 10); box("steel", Vector3(0.3, 0.06, 0.12), Vector3(0, 0.915, 0.8))
	scene("autopsy_table", [[Vector3(0.82, 0.95, 2.1), Vector3(0, 0.47, 0)]])
	begin() # candeeiro cirúrgico: origem no teto
	cyl("steel", 0.03, 0.03, 0.7, Vector3(0, -0.35, 0), 8); cyl("white_plastic", 0.12, 0.4, 0.16, Vector3(0, -0.76, 0), 16)
	for i in 6:
		cyl("lamp_ward", 0.07, 0.07, 0.02, Vector3(cos(i * TAU / 6) * 0.24, -0.845, sin(i * TAU / 6) * 0.24), 8)
	scene("surgical_lamp", [], "Node3D")
	begin() # tabuleiro da gaveta 412 aberta: sai da parede em +Z
	box("steel", Vector3(0.62, 0.03, 1.9), Vector3(0, 0.0, 0.95)); box("linen", Vector3(0.58, 0.02, 1.7), Vector3(0, 0.025, 0.95)); box("linen", Vector3(0.36, 0.07, 0.24), Vector3(0, 0.06, 0.25))
	for sx in [-1, 1]:
		box("steel", Vector3(0.02, 0.1, 1.9), Vector3(sx * 0.31, 0.03, 0.95))
	quad("drawer", Vector3(0, 0.06, 1.915), X * 0.36, Y * 0.27); quad("steel", Vector3(0, 0.06, 1.91), -X * 0.36, Y * 0.27)
	box("steel_dark", Vector3(0.7, 0.5, 0.02), Vector3(0, 0.06, 0.012))
	scene("drawer_open", [[Vector3(0.7, 0.55, 1.95), Vector3(0, 0.06, 0.96)]])
	begin() # teclado numérico do elevador
	box("steel_dark", Vector3(0.16, 0.26, 0.03), Vector3(0, 0, 0.015)); box("led_red", Vector3(0.1, 0.035, 0.004), Vector3(0, 0.09, 0.031))
	for i in 12:
		box("steel", Vector3(0.032, 0.032, 0.012), Vector3(-0.042 + (i % 3) * 0.042, 0.035 - (i / 3) * 0.042, 0.034))
	scene("keypad", [[Vector3(0.3, 0.4, 0.12), Vector3(0, 0, 0.05)]])

# ---------------------------------------------------------------- metro

func _metro() -> void:
	begin() # carruagem: 14 m ao longo de X, portas para +Z
	box("train_cream", Vector3(14.0, 1.5, 2.5), Vector3(0, 2.55, 0)); box("train_red", Vector3(14.02, 1.1, 2.52), Vector3(0, 1.25, 0)); box("steel_dark", Vector3(13.4, 0.5, 2.2), Vector3(0, 0.45, 0))
	cyl("train_cream", 1.25, 1.25, 14.0, Vector3(0, 3.2, 0), 16, LAY * Basis.from_scale(Vector3(0.3, 1, 1)))
	for sz in [-1, 1]:
		for i in 6:
			var x := -5.9 + i * 2.36
			if i in [1, 4]:
				for k in [-0.36, 0.36]:
					box("train_red", Vector3(0.7, 2.1, 0.03), Vector3(x + k, 1.85, sz * 1.265)); box("train_window", Vector3(0.46, 0.8, 0.035), Vector3(x + k, 2.3, sz * 1.27))
			else:
				box("train_window", Vector3(1.6, 0.85, 0.03), Vector3(x, 2.35, sz * 1.255)); box("steel", Vector3(1.7, 0.04, 0.04), Vector3(x, 1.9, sz * 1.26))
	for sx in [-1, 1]:
		box("train_window", Vector3(0.03, 0.9, 1.7), Vector3(sx * 7.0, 2.4, 0)); atlas("signs", Vector3(sx * 7.03, 3.1, 0), 1.0, 0.36, 16, -Z * sx)
		for sz in [-0.8, 0.8]:
			cyl("lamp_amber" if sx < 0 else "steel", 0.13, 0.13, 0.04, Vector3(sx * 7.02, 1.1, sz), 10, LAY)
	scene("metro_car", [[Vector3(14.0, 3.5, 2.5), Vector3(0, 1.75, 0)]])
	begin() # entrada do metro: 3.4 m de frente, encostada a um prédio (frente +Z)
	for sx in [-1, 1]:
		box("steel_dark", Vector3(0.2, 2.9, 1.2), Vector3(sx * 1.6, 1.45, 0)); box("tile", Vector3(0.5, 2.5, 0.1), Vector3(sx * 1.25, 1.25, 0.48))
	box("steel_dark", Vector3(3.4, 0.2, 1.4), Vector3(0, 2.95, 0.05)); box("steel_dark", Vector3(3.2, 0.5, 0.12), Vector3(0, 2.62, 0.58))
	box("tile", Vector3(3.0, 2.9, 0.08), Vector3(0, 1.45, -0.52)); box("tile", Vector3(3.0, 0.04, 1.1), Vector3(0, 0.02, 0))
	atlas("signs", Vector3(0, 2.62, 0.645), 1.0, 0.46, 8); atlas("signs", Vector3(-1.0, 2.62, 0.645), 0.9, 0.42, 16); atlas("signs", Vector3(1.0, 2.62, 0.645), 0.9, 0.42, 16)
	# escada a descer, pintada em perspetiva sobre um fundo sem luz: os degraus afastam-se até à altura do peito
	box("void", Vector3(2.0, 2.5, 0.02), Vector3(0, 1.25, -0.46))
	for i in 9:
		var k := 1.0 - pow(0.74, i)
		var y := 0.05 + k * 0.92
		var w := 1.96 - k * 1.25
		var depth := -0.447 + 0.001 * i
		box("tile" if i < 3 else ("steel_dark" if i < 7 else "rubber"), Vector3(w, 0.075 * pow(0.76, i), 0.004), Vector3(0, y, depth))
	for sx in [-1, 1]: # corrimãos a convergir
		var from := Vector3(sx * 0.98, 1.0, -0.44)
		var to := Vector3(sx * 0.36, 1.12, -0.44)
		box("steel", Vector3(from.distance_to(to), 0.028, 0.01), (from + to) / 2, Basis(Vector3.BACK, atan2(to.y - from.y, to.x - from.x)))
	cyl("steel_dark", 0.05, 0.05, 1.2, Vector3(1.75, 3.6, 0.4), 6); cyl("lamp_alarm", 0.42, 0.42, 0.1, Vector3(1.75, 4.4, 0.4), 20, ALONG)
	atlas("signs", Vector3(1.75, 4.4, 0.455), 0.62, 0.32, 8)
	scene("metro_entrance", [[Vector3(0.7, 2.9, 1.2), Vector3(-1.35, 1.45, 0)], [Vector3(0.7, 2.9, 1.2), Vector3(1.35, 1.45, 0)], [Vector3(3.2, 2.9, 0.2), Vector3(0, 1.45, -0.5)], [Vector3(3.4, 0.3, 1.4), Vector3(0, 2.95, 0)]])
	begin() # gravador de cassetes com a mensagem do Elias
	box("black_plastic", Vector3(0.26, 0.07, 0.2), Vector3(0, 0.035, 0)); box("steel", Vector3(0.2, 0.01, 0.1), Vector3(0, 0.073, -0.03)); box("plastic_clear", Vector3(0.12, 0.012, 0.07), Vector3(-0.02, 0.078, -0.03))
	for i in 5:
		box("steel_dark" if i else "red_plastic", Vector3(0.032, 0.018, 0.03), Vector3(-0.08 + i * 0.04, 0.076, 0.07))
	box("led_red", Vector3(0.012, 0.008, 0.012), Vector3(0.11, 0.075, 0.03))
	scene("tape_recorder", [[Vector3(0.4, 0.2, 0.3), Vector3(0, 0.1, 0)]])
	begin() # torniquete
	box("steel", Vector3(0.28, 1.0, 1.1), Vector3(0, 0.5, 0)); box("steel_dark", Vector3(0.3, 0.05, 1.12), Vector3(0, 1.02, 0)); box("lamp_alarm", Vector3(0.12, 0.012, 0.12), Vector3(0, 1.05, 0.4))
	for i in 3:
		cyl("chrome", 0.018, 0.018, 0.5, Vector3(0.36, 0.86, 0) + Vector3(0, cos(i * TAU / 3), sin(i * TAU / 3)) * 0.12, 6, LAY * Basis(X, 0.0))
	scene("turnstile", [[Vector3(0.34, 1.05, 1.12), Vector3(0, 0.52, 0)], [Vector3(0.5, 0.5, 0.2), Vector3(0.4, 0.8, 0)]])
	begin() # luz de emergência de parede (frente +Z)
	box("steel_dark", Vector3(0.36, 0.16, 0.1), Vector3(0, 0, 0.05)); box("lamp_amber", Vector3(0.3, 0.1, 0.03), Vector3(0, 0, 0.11))
	scene("emergency_light", [], "Node3D")
