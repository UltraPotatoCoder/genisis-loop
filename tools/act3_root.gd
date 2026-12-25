extends "act2_lib.gd"
## Ato 3, L1: uma rua em que o lado esquerdo é Vesper e o direito é a Cidade Exterior. Vai de z = 6 a z = -52, sem chuva.
const A3 := "res://scripts/act3/"
const P3 := "res://scenes/props/act3/"
const COLD := Color(0.8, 0.93, 1.0)
const WARM := Color(1.0, 0.72, 0.4)
var level: Node3D

func _initialize() -> void:
	rng.seed = 1
	folders = ["act3/", "act2/", "shops/", "office/", ""]
	start("Raiz")
	for n in ["Rain", "RainGround", "RainSound", "WindSound", "DuskLight"]:
		scene.get_node(n).free()
	level = here
	slab("Road", Vector3(-4, -1, -46), Vector3(4, 0, 8), "street_asphalt_wet")
	slab("WalkV", Vector3(-7, -1, -46), Vector3(-4, 0.15, 8), "street_pavement"); slab("WalkO", Vector3(4, -1, -46), Vector3(7, 0.15, 8), "pavement_slabs")
	slab("Floor", Vector3(-16, -1, -64), Vector3(16, 0, -46), "floor_terrazzo_tile")
	slab("Behind", Vector3(-7, -1, 8), Vector3(7, 14, 8.4), "void")
	var kinds := [["wall_brick", "facade_window"], ["wall_mixed_brick", "facade_window_tall"], ["wall_stacked_brick", "facade_window_wide"]]
	for i in 4: # à esquerda Vesper, à direita a mesma rua em betão, com a mesma altura
		var z := 1.0 - i * 13.4
		var h: float = [10.5, 13.0, 9.0, 14.0][i]
		building("V%d" % i, Vector3(-7, 0.15, z), HALF, 13, h, 6, kinds[i % 3][0], kinds[i % 3][1])
		slab("O%d" % i, Vector3(7, 0.15, z - 6.5), Vector3(13, h, z + 6.5), "tower"); slab("OBase", Vector3(6.7, 0.15, z - 6.5), Vector3(7, 3.4, z + 6.5), "wall_board")
		for k in 3:
			slab("OFin", Vector3(6.4, 0.15, z - 5.8 + k * 5.6), Vector3(7.2, h + 0.8, z - 5.2 + k * 5.6), "wall_board")
	# as luzes por ordem de apagar: do princípio da rua até à sala
	for i in 6:
		var z := 3.0 - i * 9.0
		put(STREET + "street_lamp", Vector3(-4.4, 0.15, z), 0.0); lit(Vector3(-3.2, 4.0, z), WARM, 2.0, 9.0)
		put(P3 + "lamp_blade", Vector3(4.9, 0.15, z), -HALF); lit(Vector3(3.6, 5.0, z), COLD, 1.7, 9.0)
	# a sala sem paredes
	slab("Back", Vector3(-16, 0, -64), Vector3(16, 9, -63.4), "wall_board_dark")
	var counter := board(27, Vector3(0, 6.4, -63.36), 0.0, 6.4, 0.35); counter.name = "Counter"; counter.set("atlas", load("res://textures/act3/signs_atlas.png"))
	put(P3 + "wall_screen", Vector3(0, 2.6, -63.2)); var q := QuadMesh.new(); q.size = Vector2(6.4, 3.6); mesh("Screen", q, Vector3(0, 2.6, -63.06))
	var live := Node3D.new(); live.name = "Live"; live.set_script(load(S + "live_wall.gd")); here.add_child(live); live.position = Vector3(0, 0, -55)
	var sc: Array[NodePath] = [NodePath("../Screen")]; live.set("screens", sc); live.set("active_area", AABB(Vector3(-16, -1, -9), Vector3(32, 7, 22)))
	var plinth := interactive(S + "seam_door.gd", "Plinth", Vector3(0, 0, -56), 0.0, Vector3(1.0, 1.35, 1.0), {"open_prompt": "Pousar o pombo"})
	var keep := here; here = plinth; slab("Stone", Vector3(-0.4, 0, -0.4), Vector3(0.4, 1.05, 0.4), "wall_board"); here = keep
	var bird := put("res://scenes/props/interactive/pigeon", Vector3(0, 1.05, -56), 0.6, "Bird"); bird.set_script(null)
	(bird.get_child(bird.get_child_count() - 1) as CollisionShape3D).disabled = true
	lit(Vector3(0, 3.4, -55.4), COLD, 1.5, 6.0)
	put("res://scenes/props/furniture/nightstand", Vector3(-2.6, 0, -57.2), 0.5)
	var radio := Node3D.new(); radio.name = "Radio"; here.add_child(radio); radio.position = Vector3(-2.6, 0.62, -57.2); radio.rotation.y = 0.5
	here = radio; put("res://scenes/props/furniture/radio", Vector3.ZERO); here = keep
	sound(radio, "Report", "res://audio/act3/report.wav", Vector3.ZERO, 0.0, 26.0, false)
	put("res://scenes/props/furniture/bed", Vector3(-7.4, 0, -57.0), HALF); put(P3 + "bunk", Vector3(7.4, 0, -57.0), HALF)
	lit(Vector3(-5.4, 2.2, -56.0), WARM, 1.4, 6.0); lit(Vector3(5.4, 2.6, -56.0), COLD, 1.4, 6.0)
	# gaveta 413, num bloco só para ela, do lado de quem chega
	slab("DrawerBlock", Vector3(3.0, 0, -53.6), Vector3(4.4, 1.5, -52.4), "wall_tile_hospital")
	var d := put("res://scenes/props/act2/drawer_open", Vector3(3.0, 0.85, -53.0), -HALF, "Drawer413"); d.set_script(load(S + "seam_door.gd")); d.set("open_prompt", "Ler a ficha da gaveta 413")
	var tag := Label3D.new(); tag.name = "Number"; tag.text = "413"; tag.font = load("res://fonts/LiberationSans-Bold.ttf"); tag.font_size = 64; tag.pixel_size = 0.0016; tag.modulate = Color(0.5, 0.05, 0.04); tag.outline_size = 0; d.add_child(tag); tag.position = Vector3(0, 0.115, 1.93)
	sound(here, "Slide", "res://audio/act2/drawer.wav", Vector3(3, 1, -53), 0.0, 24.0, false)
	var b := put(P3 + "breaker", Vector3(4.6, 0, -60.4), -0.5, "Breaker"); b.set_script(load(S + "seam_door.gd")); b.set("open_prompt", "Deixar apagar")
	lit(Vector3(4.0, 2.2, -59.4), Color(1.0, 0.3, 0.2), 0.8, 3.6)
	people = group(here, "People"); view = 90.0
	var mara := add("Mara", "mara", A.STAND, Vector3(-3.4, 0, -53.6), PI + 0.9, {"who": "Mara", "look_at": Vector3(0, 1.4, -48), "talk_time": 5.0, "lines": ["Pára um bocadinho. Ouve. Não está a chover.", "Trouxeste-o este caminho todo? Eu nunca lhe consegui tocar.", "Pousa-o ali."]})
	mara.add_to_group("anchor", true)
	interactive(S + "seam_door.gd", "Hand", Vector3(-3.4, 0, -53.6), 0.0, Vector3(1.0, 1.9, 1.0), {"open_prompt": "Dar a mão à Mara"})
	lit(Vector3(-2.6, 2.6, -52.2), WARM, 1.1, 5.0)
	sound(here, "Heart", "res://audio/act3/heart_loop.wav", Vector3(0, 1.5, -54), 0.0, 60.0)
	marker("Spawn", Vector3(0, 0.03, 5.0), 0.0)
	var m := manager({}); m.set_script(load(A3 + "act3_level.gd")); m.set("loops", false); m.set("start_hour", 6); m.set("start_minute", 47); m.set("time_scale", 0.0001); m.set("fall_height", -3.0); m.set("rain_path", NodePath())
	scene.move_child(m, 1)
	var e: Environment = load("res://environments/vesper_dusk.tres").duplicate()
	e.background_color = Color(0.012, 0.014, 0.018); e.ambient_light_color = Color(0.5, 0.52, 0.56); e.ambient_light_energy = 0.3; e.fog_light_color = Color(0.03, 0.035, 0.045); e.fog_density = 0.012
	scene.get_node("WorldEnvironment").set("environment", e)
	var story := Node.new(); story.name = "Story"; story.set_script(load(A3 + "raiz_story.gd")); scene.add_child(story)
	scene.set_meta("places", [["L1", Rect2(-8, -46, 16, 54)]])
	scene.set_meta("spots", [["Princípio da rua", NodePath("Spawn")], ["Sala sem paredes", Vector3(0, 0.05, -47), Vector3(0, 2, -60)]])
	save("res://scenes/act3/raiz.tscn")

func lit(pos: Vector3, color: Color, energy: float, reach: float) -> void:
	var l := lamp(pos, color, energy, reach)
	l.distance_fade_enabled = false
	l.add_to_group("a3_light", true)
