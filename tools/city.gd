extends SceneTree
## Variedade de prédios, becos com escadas de incêndio e contentores,
## lojas com montra, néons e câmaras. Corre sobre a cena base (idempotente).
const DIR := "res://scenes/props/street/"
const BLOCK := "res://scenes/props/street/block.tscn"
var rng := RandomNumberGenerator.new()
var P := {}
var scene: Node
var stats := {}

func S(k: String) -> void:
	stats[k] = stats.get(k, 0) + 1

func put(parent: Node, key: String, pos: Vector3, yaw := 0.0) -> Node3D:
	var n: Node3D = P[key].instantiate()
	parent.add_child(n)
	n.position = pos
	n.rotation.y = yaw
	return n

func block(parent: Node, name_: String, size: Vector3, pos: Vector3, m: Material) -> Node3D:
	var b: Node3D = load(BLOCK).instantiate()
	b.name = name_
	b.set("size", size); b.set("material", m)
	parent.add_child(b)
	b.position = pos
	return b

func box_mesh(parent: Node, name_: String, size: Vector3, pos: Vector3, m: Material) -> void:
	var mi := MeshInstance3D.new(); mi.name = name_
	var bm := BoxMesh.new(); bm.size = size; bm.material = m; mi.mesh = bm
	parent.add_child(mi); mi.position = pos

func _initialize() -> void:
	rng.seed = 90210
	for k in ["facade_window", "facade_window_lit", "facade_window_tall", "facade_window_tall_lit", "facade_window_wide", "facade_window_wide_lit",
			"facade_door", "facade_garage", "shop_front", "dumpster", "water_tank", "security_camera", "neon_sign", "fire_escape"]:
		P[k] = load(DIR + k + ".tscn")
	var concrete: Material = load("res://materials/wall_concrete.tres")
	var plaster: Material = load("res://materials/ceiling_plaster.tres")
	scene = load("res://scenes/main.tscn").instantiate()
	var blds: Array = []
	for b in scene.get_node("Level/Street/Buildings").get_children():
		if String(b.name).begins_with("BlockCore"):
			continue
		for c in b.get_children():
			if c.name == "Decor":
				b.remove_child(c); c.free()
		var p: Vector3 = b.position
		var avenue := String(b.name).begins_with("Avenue")
		var n := Vector3(-signf(p.x), 0, 0) if avenue else Vector3(0, 0, signf(42.0 * signf(p.z) - p.z))
		blds.append({"b": b, "avenue": avenue, "n": n, "axis": 2 if avenue else 0})

	# --- becos: alarga intervalos pequenos entre prédios vizinhos para ~4.6 m
	var groups := {}
	for d in blds:
		var key := "%s_%d_%d" % [d.avenue, int(d.n.x), int(d.n.z)]
		if not d.avenue:
			key += "_%d" % int(signf(d.b.position.z))
		groups[key] = groups.get(key, []) + [d]
	var alleys: Array = []
	for key in groups:
		var g: Array = groups[key]
		g.sort_custom(func(a, c): return a.b.position[a.axis] < c.b.position[c.axis])
		for i in g.size() - 1:
			var d1: Dictionary = g[i]; var d2: Dictionary = g[i + 1]
			var ax: int = d1.axis
			var s1: Vector3 = d1.b.get("size"); var s2: Vector3 = d2.b.get("size")
			var gap: float = (d2.b.position[ax] - s2[ax] / 2) - (d1.b.position[ax] + s1[ax] / 2)
			if gap <= 0.0 or gap > 5.0:
				continue
			var need := maxf(0.0, 4.6 - gap)
			if s1[ax] - need / 2 < 6.0 or s2[ax] - need / 2 < 6.0:
				continue
			s1[ax] -= need / 2; s2[ax] -= need / 2
			d1.b.set("size", s1); d2.b.set("size", s2)
			var p1: Vector3 = d1.b.position; p1[ax] -= need / 4; d1.b.position = p1
			var p2: Vector3 = d2.b.position; p2[ax] += need / 4; d2.b.position = p2
			alleys.append([d1, d2])
			S("alleys")

	# --- tipos e alturas
	var shop_names := [["neon_cafe"], ["neon_farmacia"], ["neon_bar"], ["neon_lavandaria"], ["neon_tabacaria"], ["neon_relojoaria"]]
	for sn in shop_names:
		P[sn[0]] = load(DIR + "neon/" + sn[0] + ".tscn")
	var shop_i := 0
	for d in blds:
		var b: Node3D = d.b
		var size: Vector3 = b.get("size")
		var along: float = size[d.axis]
		var r := rng.randf()
		var kind := "mid"
		if r < 0.2: kind = "tall"
		elif r < 0.4: kind = "low"
		var shop := false
		if d.avenue and absf(b.position.z) < 45.0 and along >= 6.5 and shop_i < shop_names.size() and rng.randf() < 0.75:
			shop = true
			if kind == "low": kind = "mid"
		var h := rng.randf_range(8.5, 15.0)
		if kind == "tall": h = rng.randf_range(18.0, 26.0)
		elif kind == "low": h = rng.randf_range(4.6, 7.2)
		size.y = h
		b.set("size", size)
		d["kind"] = kind; d["h"] = h; d["shop"] = shop
		d["style"] = ["std", "tall", "wide"][rng.randi_range(0, 2)]
		d["floors"] = int((h - 1.5) / 3.0)
		if shop:
			d["shop_name"] = shop_names[shop_i]; shop_i += 1
		S(kind)

	# --- decoração
	for d in blds:
		var b: Node3D = d.b
		var size: Vector3 = b.get("size")
		var n: Vector3 = d.n
		var yaw := atan2(n.x, n.z)
		var hw: float = size[d.axis] / 2.0
		var hd: float = (size.x if d.axis == 2 else size.z) / 2.0
		var h: float = d.h
		var lift := 3.5 if d.shop else 0.0
		var fr := Node3D.new(); fr.name = "Decor"; b.add_child(fr)
		fr.rotation.y = yaw
		fr.position = Vector3(0, -lift, 0)
		d["frame"] = fr; d["hw"] = hw; d["hd"] = hd
		var m: Material = b.get("material")
		if d.shop:
			size.y = h - lift
			b.set("size", size)
			b.position.y = 0.15 + lift
		# janelas da fachada
		var style: String = d.style
		var key := "facade_window" if style == "std" else "facade_window_" + style
		var spacing := 3.0 if style == "wide" else 2.4
		var cols := maxi(1, int((2 * hw - 1.4) / spacing))
		var step := (2 * hw - 1.4) / cols
		var floors: int = d.floors
		var sill := 0.9 if style != "tall" else 0.7
		for fl in range(1, floors):
			for ci in cols:
				var x := -hw + 0.7 + step * (ci + 0.5)
				var k2 := key + ("_lit" if rng.randf() < 0.22 else "")
				put(fr, k2, Vector3(x, sill + fl * 3.0, hd + 0.005)); S("windows")
		# rés-do-chão
		if d.shop:
			_shop(d, fr, m, concrete, plaster)
		elif d.kind == "low":
			var ng := maxi(1, int((2 * hw - 1.6) / 3.6))
			var gstep := (2 * hw - 1.6) / (ng + 1)
			for gi in ng:
				put(fr, "facade_garage", Vector3(-hw + 0.8 + gstep * (gi + 0.5), 0, hd + 0.005)); S("garages")
			put(fr, "facade_door", Vector3(hw - 0.8 - gstep * 0.5, 0, hd + 0.005)); S("doors")
		else:
			var door_col := rng.randi_range(0, cols - 1)
			for ci in cols:
				var x := -hw + 0.7 + step * (ci + 0.5)
				put(fr, "facade_door" if ci == door_col else key, Vector3(x, 0.0 if ci == door_col else sill, hd + 0.005))
		# cornija, faixa por cima do rés-do-chão, recuo e depósito no telhado
		if d.kind != "low":
			box_mesh(fr, "Cornice", Vector3(2 * hw + 0.3, 0.35, 2 * hd + 0.3), Vector3(0, h - 0.17, 0), concrete)
			box_mesh(fr, "Band", Vector3(2 * hw + 0.1, 0.15, 0.15), Vector3(0, 3.45, hd + 0.07), concrete)
		else:
			box_mesh(fr, "Parapet", Vector3(2 * hw + 0.1, 0.5, 2 * hd + 0.1), Vector3(0, h + 0.25, 0), concrete)
		if d.kind == "tall" and hw > 3.0 and hd > 3.0:
			var top := block(fr, "Setback", Vector3(2 * hw - 2.0, rng.randf_range(3.0, 6.0), 2 * hd - 2.5), Vector3(0, h, -0.6), m)
			S("setbacks")
		elif d.kind != "low" and rng.randf() < 0.4:
			put(fr, "water_tank", Vector3(rng.randf_range(-hw + 1.5, hw - 1.5), h, rng.randf_range(-hd + 1.5, hd - 1.5)), rng.randf() * TAU)
			S("tanks")
		# janelas laterais nas esquinas viradas para ruas transversais
		if d.avenue:
			for rz in [-42.0, 42.0]:
				for sgn in [-1.0, 1.0]:
					var e: float = b.position.z + sgn * hw
					if absf(e - rz) < 9.0 and signf(rz - b.position.z) == sgn:
						# lado do frame: converter direção do mundo (0,0,sgn) para o frame
						var local := fr.basis.inverse() * Vector3(0, 0, sgn)
						var sx := signf(local.x)
						var scols := maxi(1, int((2 * hd - 1.4) / 2.4))
						var sstep := (2 * hd - 1.4) / scols
						for fl in range(1, floors):
							for ci in scols:
								var z := -hd + 0.7 + sstep * (ci + 0.5)
								put(fr, "facade_window" + ("_lit" if rng.randf() < 0.22 else ""), Vector3(sx * (hw + 0.005), 0.9 + fl * 3.0, z), sx * PI / 2)
		# câmara de vigilância num canto da fachada
		if rng.randf() < 0.4:
			var sx := -1.0 if rng.randf() < 0.5 else 1.0
			put(fr, "security_camera", Vector3(sx * (hw - 0.35), 4.0 if not d.shop else 4.3, hd + 0.01), sx * deg_to_rad(30))
			S("cameras")
		# a decoração do prédio pertence à cena
	# --- becos: escadas de incêndio e contentores
	for a in alleys:
		var d1: Dictionary = a[0]; var d2: Dictionary = a[1]
		var fe_d: Dictionary = d1 if d1.floors >= d2.floors else d2
		var other: Dictionary = d2 if fe_d == d1 else d1
		# lado do beco no frame de cada prédio
		var ax: int = d1.axis
		var dir_world := Vector3.ZERO
		dir_world[ax] = 1.0 if fe_d == d1 else -1.0
		var fe_side := signf((fe_d.frame.basis.inverse() * dir_world).x)
		var ot_side := -signf((other.frame.basis.inverse() * dir_world).x) * -1.0
		ot_side = signf((other.frame.basis.inverse() * (-dir_world)).x)
		var hd: float = fe_d.hd; var hw: float = fe_d.hw
		var levels: int = fe_d.floors - 1
		if levels >= 1 and 2 * hd >= 6.4:
			var fe: Node3D = P["fire_escape"].instantiate()
			fe.set("levels", levels)
			fe_d.frame.add_child(fe)
			var total := 1.2 * 2 + 3.6
			if fe_side > 0:
				fe.position = Vector3(hw, fe_d.frame.position.y * -1.0 * 0.0, hd - 0.4)
				fe.rotation.y = PI / 2
			else:
				fe.position = Vector3(-hw, 0, hd - 0.4 - total)
				fe.rotation.y = -PI / 2
			fe.position.y = 0.0
			S("fire_escapes")
		var ohw: float = other.hw; var ohd: float = other.hd
		var ndump := 1 + int(rng.randf() < 0.6)
		for i in ndump:
			var z := ohd - 2.2 - i * 2.2
			put(other.frame, "dumpster", Vector3(ot_side * (ohw + 0.62), 0, z), ot_side * PI / 2 + PI + rng.randf_range(-0.08, 0.08))
			S("dumpsters")
	# donos
	for d in blds:
		_own_all(d.frame, scene)
	var ps := PackedScene.new(); ps.pack(scene)
	print(stats)
	print("main ", ResourceSaver.save(ps, "res://scenes/main.tscn"))
	quit()

func _own_all(n: Node, o: Node) -> void:
	n.owner = o
	if n.scene_file_path != "":
		return
	for c in n.get_children():
		_own_all(c, o)

func _shop(d: Dictionary, fr: Node3D, m: Material, concrete: Material, plaster: Material) -> void:
	var hw: float = d.hw; var hd: float = d.hd
	var shop := Node3D.new(); shop.name = "Shop"; fr.add_child(shop)
	var H := 3.5; var t := 0.25; var sw := 5.0
	block(shop, "WallBack", Vector3(2 * hw, H, t), Vector3(0, 0, -hd + t / 2), m)
	block(shop, "WallLeft", Vector3(t, H, 2 * hd), Vector3(-hw + t / 2, 0, 0), m)
	block(shop, "WallRight", Vector3(t, H, 2 * hd), Vector3(hw - t / 2, 0, 0), m)
	var side := hw - sw / 2
	block(shop, "FrontLeft", Vector3(side, H, t), Vector3(-hw + side / 2, 0, hd - t / 2), m)
	block(shop, "FrontRight", Vector3(side, H, t), Vector3(hw - side / 2, 0, hd - t / 2), m)
	block(shop, "Lintel", Vector3(sw, 0.5, t), Vector3(0, 3.0, hd - t / 2), m)
	block(shop, "Floor", Vector3(2 * hw - 0.5, 0.03, 2 * hd - 0.5), Vector3(0, 0, 0), concrete)
	block(shop, "Ceiling", Vector3(2 * hw - 0.5, 0.06, 2 * hd - 0.5), Vector3(0, H - 0.08, 0), plaster)
	put(shop, "shop_front", Vector3(0, 0, hd - t / 2))
	var interior := Node3D.new(); interior.name = "Interior"; shop.add_child(interior)
	var l := OmniLight3D.new(); l.name = "Light"; l.position = Vector3(0, 3.0, -0.5)
	l.light_color = Color(1, 0.85, 0.6); l.light_energy = 0.9; l.omni_range = 7.0
	shop.add_child(l)
	var rc := GPUParticlesCollisionBox3D.new(); rc.name = "RainBlock"
	rc.size = Vector3(2 * hw, H, 2 * hd); rc.position = Vector3(0, H / 2, 0)
	shop.add_child(rc)
	var sign: Node3D = put(shop, d.shop_name[0], Vector3(0, 2.95, hd + 0.16))
	sign.set("flicker", rng.randf() < 0.5)
	S("shops")
