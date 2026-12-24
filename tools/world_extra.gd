extends SceneTree
## Vida e publicidade na cidade: árvores, pássaros, gatos, billboards, mupis,
## paragens de autocarro, cartazes nos becos e o vento ambiente. Idempotente.
var scene: Node
var rng := RandomNumberGenerator.new()
const SW := 0.15 # altura do passeio

func own(n: Node) -> void:
	n.owner = scene
func add(parent: Node, n: Node, name_: String, pos: Vector3, yaw := 0.0) -> Node:
	n.name = name_; parent.add_child(n); own(n)
	if n is Node3D:
		(n as Node3D).position = pos; (n as Node3D).rotation.y = yaw
	return n
func scripted(path: String, base: Node) -> Node:
	base.set_script(load(path)); return base
func T(p: String) -> Texture2D:
	return load(p)

## posição no mundo de um nó fora da árvore (soma as transformações até à raiz)
func gpos(n: Node) -> Vector3:
	var t := Transform3D()
	var c := n
	while c and c != scene:
		if c is Node3D:
			t = (c as Node3D).transform * t
		c = c.get_parent()
	return t.origin

var doors: Array = [] # [posição, meia-largura]
var taken: Array = [] # [posição, meia-largura] já ocupados no passeio

func collect_doors(n: Node) -> void:
	var f := n.scene_file_path
	if f.ends_with("facade_door.tscn") or f.ends_with("facade_garage.tscn"):
		doors.append([gpos(n), 0.9])
	elif f.ends_with("shop_front.tscn"):
		doors.append([gpos(n), 2.4])
	for c in n.get_children():
		collect_doors(c)

## desliza um objeto ao longo do passeio até não ficar à frente de portas, candeeiros nem árvores
func free_spot(pos: Vector3, along: Vector3, half: float, lo := -1e9, hi := 1e9) -> Vector3:
	for k in 41:
		var off := (k + 1) / 2 * 0.5 * (1.0 if k % 2 == 1 else -1.0)
		var p := pos + along * off
		var a := p.dot(along)
		if a - half < lo or a + half > hi:
			continue
		var ok := true
		for d in doors + taken:
			var q: Vector3 = d[0]
			var perp := (q - p) - along * (q - p).dot(along)
			if perp.length() > 4.0:
				continue # outro lado da rua
			if absf((q - p).dot(along)) < half + d[1] + 0.4:
				ok = false; break
		if ok:
			taken.append([p, half])
			return p
	print("extra sem sítio livre para ", pos)
	return pos

func _initialize() -> void:
	rng.seed = 2026
	scene = load("res://scenes/main.tscn").instantiate()
	var street := scene.get_node("Level/Street")
	for n in ["StreetLife", "Ads", "Traffic"]:
		if street.has_node(n): street.get_node(n).free()
	if scene.has_node("WindSound"): scene.get_node("WindSound").free()
	collect_doors(scene)
	doors.append([Vector3(7.0, 0.15, 11.5), 2.2]) # entrada do escritório
	doors.append([Vector3(-7.0, 0.15, 7.9), 1.3]) # porta do prédio do Eli (Level/Apartment/Structure/Door)
	doors.append([Vector3(-7.0, 0.15, 4.2), 1.0]) # janela do quarto do Eli
	doors.append([Vector3(7.0, 0.15, 34.0), 1.8]) # entrada do metro (tools/act2_gate.gd)
	for l in street.get_node("StreetLamps").get_children():
		taken.append([gpos(l), 0.3])
	print("extra doors ", doors.size())
	var life := Node3D.new(); add(street, life, "StreetLife", Vector3.ZERO)
	var ads := Node3D.new(); add(street, ads, "Ads", Vector3.ZERO)

	# ---------- vento ----------
	var wind := scripted("res://scripts/ambient_wind.gd", AudioStreamPlayer.new())
	wind.set("stream", load("res://audio/ambience/ambient_wind_loop.wav"))
	add(scene, wind, "WindSound", Vector3.ZERO)
	wind.set("player_path", NodePath("../Player"))

	# o relógio do quarto do Eli faz tiquetaque
	var wc := scene.get_node_or_null("Level/Apartment/Furniture/Decor/WallClock")
	if wc: wc.set("tick_sound", true)

	# ---------- árvores (poucas: continua a ser cidade) ----------
	var trees := Node3D.new(); add(life, trees, "Trees", Vector3.ZERO)
	var tpos := [Vector3(4.7, SW, -54), Vector3(4.7, SW, -26), Vector3(4.7, SW, 25.5), Vector3(4.7, SW, 66),
		Vector3(-4.7, SW, -60), Vector3(-4.7, SW, -31), Vector3(-4.7, SW, 12.5), Vector3(-4.7, SW, 57),
		Vector3(-32, SW, -37.35), Vector3(32, SW, -46.65), Vector3(-32, SW, 46.65), Vector3(32, SW, 37.35)]
	var i := 0
	for p in tpos:
		var t := scripted("res://scripts/street/street_tree.gd", StaticBody3D.new())
		t.set("tree_seed", 100 + i); t.set("height", rng.randf_range(4.8, 6.4))
		t.set("leaf_tint", Color(0.7, 0.82, 0.6).lerp(Color(0.85, 0.8, 0.5), rng.randf() * 0.5))
		var along_t := Vector3(0, 0, 1) if absf(p.x) < 6.0 else Vector3(1, 0, 0)
		add(trees, t, "Tree%d" % i, free_spot(p, along_t, 0.6), rng.randf() * TAU); i += 1

	# ---------- pássaros ----------
	for k in 2:
		var b := scripted("res://scripts/street/birds.gd", Node3D.new())
		b.set("bird_seed", 7 + k * 31); b.set("count", 9 if k == 0 else 6)
		b.set("height", 15.0 if k == 0 else 19.0); b.set("radius", 16.0 if k == 0 else 22.0)
		b.set("speed", 7.0 if k == 0 else 9.0)
		add(life, b, "Birds%d" % k, Vector3.ZERO)
		b.set("player_path", NodePath("../../../../Player"))

	# ---------- becos (para gatos e cartazes) ----------
	var alleys := find_alleys(street.get_node("Buildings"))
	print("extra alleys ", alleys.size())

	# ---------- gatos ----------
	var routes: Array[PackedVector3Array] = []
	for a in alleys:
		var n: Vector3 = a.n  # para a rua
		var along: Vector3 = a.along
		var mouth: Vector3 = a.mouth
		for dir in [-1.0, 1.0]:
			var r := PackedVector3Array()
			var walk: Vector3 = mouth + n * 1.3
			r.append(walk + along * dir * rng.randf_range(10.0, 16.0))
			r.append(walk)
			r.append(mouth - n * 1.5)
			r.append(mouth - n * 6.5)
			routes.append(r)
	var furs := [Color(0.06, 0.05, 0.05), Color(0.55, 0.3, 0.12), Color(0.35, 0.35, 0.36)]
	for k in 3:
		var c := scripted("res://scripts/street/cat.gd", Node3D.new())
		c.set("fur", furs[k]); c.set("cat_seed", 11 + k * 7); c.set("routes", routes)
		c.set("run_speed", rng.randf_range(3.6, 4.6))
		add(life, c, "Cat%d" % k, Vector3(0, -50, 0))
		c.set("player_path", NodePath("../../../../Player"))

	# ---------- billboards com luzes nos telhados baixos ----------
	var bbs := [
		["AvenueE_-84_0", "bb_meridian_0", -PI / 2, Vector2(7, 3.5)],
		["AvenueW_-84_0", "bb_somnol", PI / 2, Vector2(7, 3.5)],
		["AvenueE_46_1", "bb_aurora", -PI / 2, Vector2(7, 3.5)],
		["AvenueE_-38_2", "bb_meridian_1", -PI / 2, Vector2(7, 3.5)],
		["AvenueW_-38_4", "bb_novacola", PI / 2, Vector2(7, 3.5)],
		["Cross42_S_4_0", "bb_radio", PI, Vector2(6, 3)],
		["Cross-42_N_-64_0", "bb_halcyon", 0.0, Vector2(7, 3.5)],
	]
	var blds := street.get_node("Buildings")
	for d in bbs:
		if not blds.has_node(d[0]):
			print("extra missing ", d[0]); continue
		var b: Node3D = blds.get_node(d[0])
		var sz: Vector3 = b.get("size")
		var top := b.position.y + sz.y
		var fwd := Basis(Vector3.UP, d[2]) * Vector3(0, 0, 1) # direção para onde o anúncio olha
		var depth: float = sz.x if absf(fwd.x) > 0.5 else sz.z
		var pos := b.position + fwd * (depth / 2.0 - 1.2)
		pos.y = top
		var bb := scripted("res://scripts/street/billboard.gd", Node3D.new())
		bb.set("ad", T("res://textures/ads/%s.png" % d[1])); bb.set("size", d[3])
		bb.set("flicker", d[1] == "bb_somnol" or d[1] == "bb_meridian_1")
		add(ads, bb, "Billboard_" + d[1], pos, d[2])

	# ---------- mupis com luz por trás ----------
	var mp := [
		[Vector3(4.75, SW, -6.0), PI / 2, "ads/mupi_somnol", "office/poster_memory_0"],
		[Vector3(-4.75, SW, -18.0), PI / 2, "office/poster_memory_4", "ads/mupi_novacola"],
		[Vector3(-4.75, SW, 6.0), PI / 2, "ads/mupi_bus", "office/poster_memory_1"],
		[Vector3(4.75, SW, 31.0), PI / 2, "office/poster_memory_5", "ads/mupi_somnol"],
		[Vector3(4.75, SW, -66.0), PI / 2, "ads/mupi_novacola", "office/poster_memory_2"],
		[Vector3(-4.75, SW, 64.0), PI / 2, "office/poster_memory_7", "ads/mupi_bus"],
		[Vector3(-18.0, SW, -37.65), 0.0, "office/poster_memory_3", "ads/mupi_novacola"],
		[Vector3(18.0, SW, 37.65), 0.0, "ads/mupi_somnol", "office/poster_memory_6"],
		[Vector3(-30.0, SW, 46.35), 0.0, "office/poster_memory_0", "ads/mupi_bus"],
	]
	i = 0
	for m in mp:
		var mu := scripted("res://scripts/street/mupi.gd", StaticBody3D.new())
		mu.set("ad_front", T("res://textures/%s.png" % m[2])); mu.set("ad_back", T("res://textures/%s.png" % m[3]))
		var along_m := Vector3(0, 0, 1) if absf(m[0].x) < 6.0 else Vector3(1, 0, 0)
		add(ads, mu, "Mupi%d" % i, free_spot(m[0], along_m, 0.75), m[1]); i += 1

	# ---------- paragens de autocarro ----------
	var stops := [[Vector3(4.7, SW, -18.0), -PI / 2, "ads/mupi_bus", "office/poster_memory_6", "AV. CENTRAL · NORTE"],
		[Vector3(-4.75, SW, 28.0), PI / 2, "office/poster_memory_1", "ads/mupi_novacola", "AV. CENTRAL · SUL"]]
	i = 0
	for s in stops:
		var bs := scripted("res://scripts/street/bus_stop.gd", StaticBody3D.new())
		bs.set("ad", T("res://textures/%s.png" % s[2])); bs.set("ad_back", T("res://textures/%s.png" % s[3]))
		bs.set("stop_name", s[4])
		# o poste fica numa das pontas: o centro do conjunto desloca-se 0.25 para esse lado
		var pole_dir := 1.0 if s[1] < 0.0 else -1.0
		var c0: Vector3 = s[0] + Vector3(0, 0, 0.25 * pole_dir)
		var c1 := free_spot(c0, Vector3(0, 0, 1), 2.4)
		add(ads, bs, "BusStop%d" % i, c1 - Vector3(0, 0, 0.25 * pole_dir), s[1]); i += 1

	# ---------- cartazes colados nas paredes dos becos ----------
	var posters := ["office/poster_memory_0", "office/poster_memory_1", "office/poster_memory_2", "office/poster_memory_3",
		"office/poster_memory_4", "office/poster_memory_5", "office/poster_memory_6", "office/poster_memory_7",
		"ads/mupi_somnol", "ads/mupi_novacola", "ads/mupi_bus"]
	var pmats := {}
	var wall_posters := Node3D.new(); add(ads, wall_posters, "AlleyPosters", Vector3.ZERO)
	i = 0
	for a in alleys:
		if rng.randf() < 0.25:
			continue
		for side in [a.face1, a.face2]:
			var cnt := rng.randi_range(1, 3)
			var start := rng.randf_range(0.6, 2.2)
			for k in cnt:
				var key: String = posters[rng.randi_range(0, posters.size() - 1)]
				if not pmats.has(key):
					var pm := StandardMaterial3D.new(); pm.albedo_texture = T("res://textures/%s.png" % key); pm.roughness = 0.85
					pmats[key] = pm
				var q := QuadMesh.new(); q.size = Vector2(0.62, 0.93); q.material = pmats[key]
				var mi := MeshInstance3D.new(); mi.mesh = q
				var p: Vector3 = side.p - a.n * (start + k * 0.72) + Vector3(0, rng.randf_range(1.45, 1.75), 0) + side.out * (0.012 + k * 0.002)
				add(wall_posters, mi, "Poster%d" % i, p, side.yaw); i += 1
				mi.rotate_object_local(Vector3.FORWARD, rng.randf_range(-0.05, 0.05))

	# ---------- trânsito: carros feitos à mão a circular ----------
	var traffic := scripted("res://scripts/street/traffic.gd", Node3D.new())
	add(street, traffic, "Traffic", Vector3.ZERO)
	var zones: Array[AABB] = [AABB(Vector3(-4.5, -2, -46.5), Vector3(9, 6, 9)), AABB(Vector3(-4.5, -2, 37.5), Vector3(9, 6, 9))]
	traffic.set("crossing_zones", zones)
	var paints := [Color(0.42, 0.06, 0.05), Color(0.1, 0.16, 0.3), Color(0.62, 0.6, 0.55), Color(0.12, 0.12, 0.13),
		Color(0.2, 0.3, 0.22), Color(0.55, 0.45, 0.2), Color(0.75, 0.74, 0.7), Color(0.3, 0.12, 0.25)]
	# [início, fim, número de carros]  (circulação pela direita)
	var lanes := [
		[Vector3(-2, 0, -86), Vector3(-2, 0, 86), 2], [Vector3(2, 0, 86), Vector3(2, 0, -86), 1],
		[Vector3(-64, 0, -40), Vector3(64, 0, -40), 1], [Vector3(64, 0, -44), Vector3(-64, 0, -44), 0],
		[Vector3(-64, 0, 44), Vector3(64, 0, 44), 0], [Vector3(64, 0, 40), Vector3(-64, 0, 40), 1]]
	i = 0
	for ln in lanes:
		var n_cars: int = ln[2]
		for k in n_cars:
			var car := scripted("res://scripts/street/car.gd", AnimatableBody3D.new())
			var r := rng.randf()
			car.set("model", 0 if r < 0.5 else (1 if r < 0.82 else 2))
			car.set("paint", paints[rng.randi_range(0, paints.size() - 1)])
			car.set("start", ln[0]); car.set("finish", ln[1])
			car.set("cruise", rng.randf_range(7.5, 10.5))
			car.set("start_offset", fposmod((float(k) + rng.randf_range(0.0, 0.4)) / float(n_cars), 1.0))
			add(traffic, car, "Car%d" % i, ln[0]); i += 1
			car.set("player_path", NodePath("../../../../Player"))

	var ps := PackedScene.new(); ps.pack(scene)
	print("extra ", ResourceSaver.save(ps, "res://scenes/main.tscn"))
	quit()

## Becos: intervalos de 3–6.5 m entre prédios vizinhos do mesmo lado da rua.
func find_alleys(blds: Node) -> Array:
	var groups := {}
	for b in blds.get_children():
		var nm := String(b.name)
		if nm.begins_with("BlockCore") or not (nm.begins_with("Avenue") or nm.begins_with("Cross")):
			continue
		var key := nm.substr(0, nm.rfind("_"))
		groups[key] = groups.get(key, []) + [b]
	var out := []
	for key in groups:
		var g: Array = groups[key]
		var avenue := String(key).begins_with("Avenue")
		var ax := 2 if avenue else 0
		g.sort_custom(func(a, c): return a.position[ax] < c.position[ax])
		for j in g.size() - 1:
			var b1: Node3D = g[j]; var b2: Node3D = g[j + 1]
			var s1: Vector3 = b1.get("size"); var s2: Vector3 = b2.get("size")
			var e1: float = b1.position[ax] + s1[ax] / 2.0
			var e2: float = b2.position[ax] - s2[ax] / 2.0
			var gap := e2 - e1
			if gap < 3.0 or gap > 6.5:
				continue
			var n: Vector3
			var facade: float
			if avenue:
				n = Vector3(-signf(b1.position.x), 0, 0)
				facade = b1.position.x + n.x * s1.x / 2.0
			else:
				var roadz := -42.0 if String(key).begins_with("Cross-42") else 42.0
				n = Vector3(0, 0, signf(roadz - b1.position.z))
				facade = b1.position.z + n.z * s1.z / 2.0
			var along := Vector3(0, 0, 1) if avenue else Vector3(1, 0, 0)
			var mid := (e1 + e2) / 2.0
			var mouth := Vector3(facade, SW, mid) if avenue else Vector3(mid, SW, facade)
			# faces laterais dos dois prédios viradas para dentro do beco
			var f1p := mouth - along * (gap / 2.0)
			var f2p := mouth + along * (gap / 2.0)
			var yaw1 := 0.0 if avenue else PI / 2   # face de b1 olha para +along
			var yaw2 := PI if avenue else -PI / 2
			out.append({"n": n, "along": along, "mouth": mouth, "gap": gap,
				"face1": {"p": f1p, "yaw": yaw1, "out": along}, "face2": {"p": f2p, "yaw": yaw2, "out": -along}})
	return out
