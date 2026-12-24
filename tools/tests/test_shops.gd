extends SceneTree
## Lojas da avenida: gente em todas, percursos livres, poses, portas, recortes e o que se esconde ao longe.
const SHOPS := {"AvenueW_-38_0": 5, "AvenueW_-38_1": 5, "AvenueW_-38_2": 6, "AvenueW_-38_4": 5, "AvenueE_-38_1": 3, "AvenueE_-38_2": 3}
var f := 0
var scene: Node
var player: Node3D
var fails := 0
var at := 0

func ok(cond: bool, text: String) -> void:
	print("OK   " if cond else "FAIL ", text)
	if not cond:
		fails += 1

func _initialize() -> void:
	scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene

func shop(name_: String) -> Node3D:
	return scene.get_node("Level/Street/Buildings/%s/Decor/Shop" % name_)

func check(name_: String) -> void:
	var s := shop(name_)
	var room: Node3D = s.get_node("Interior")
	var people := room.get_node("People").get_children()
	ok(room.visible and people.size() >= SHOPS[name_], "%s: %d pessoas" % [name_, people.size()])
	var space := room.get_world_3d().direct_space_state
	var ex: Array[RID] = [player.get_rid()]
	for w in people:
		ex.append(w.get_rid())
	for w in people:
		ok(w.who != "" and w.lines.size() > 0 and w.lines_loop_3.size() > 0, "%s tem nome e falas" % w.name)
		if w.route.size() > 1:
			var bad := {}
			var shape := SphereShape3D.new()
			shape.radius = 0.2
			for i in w.route.size():
				for k in 31:
					var q := PhysicsShapeQueryParameters3D.new()
					q.shape = shape
					q.transform.origin = room.to_global((w.route[i] as Vector3).lerp(w.route[(i + 1) % w.route.size()], k / 30.0) + Vector3.UP * 0.6)
					q.exclude = ex
					for h in space.intersect_shape(q):
						bad[h.collider.name] = true
			ok(bad.is_empty(), "percurso livre: %s %s" % [w.name, bad.keys()])
		elif w.seat_height <= 0.0:
			# quem está de pé não fica dentro de um móvel
			var q := PhysicsShapeQueryParameters3D.new()
			var c := CylinderShape3D.new()
			c.radius = 0.17
			c.height = 1.2
			q.shape = c
			q.transform.origin = w.global_position + Vector3.UP * 0.75
			q.exclude = ex
			var hits := space.intersect_shape(q).map(func(h): return h.collider.name)
			ok(hits.is_empty(), "%s tem espaço %s" % [w.name, hits])
		if w._active and w.seat_height <= 0.0 and w.route.is_empty():
			for side in ["L", "R"]:
				var shoe: Node3D = w.body.joint("Leg%s/Knee/Shoe" % side)
				var sole: float = w.to_local(shoe.global_transform * Vector3(0, -w.body.thigh_len - 0.07, 0)).y
				ok(absf(sole) < 0.17, "%s tem o pé %s no chão (%.2f)" % [w.name, side, sole])

func _process(_d: float) -> bool:
	f += 1
	var names := SHOPS.keys()
	if f == 3:
		player = scene.get_node("Player")
	if f >= 5 and (f - 5) % 40 == 0:
		if at < names.size():
			player.global_position = shop(names[at]).to_global(Vector3(0, 0.1, 2.9))
		at += 1
	if f >= 5 and (f - 5) % 40 == 38 and at <= names.size():
		check(names[at - 1])
	if at > names.size():
		if f == 5 + 40 * names.size() + 1:
			player.global_position = Vector3(0, 0.1, 80)
		if f == 5 + 40 * names.size() + 30:
			ok(names.all(func(n): return not shop(n).get_node("Interior").visible), "ao longe os interiores desaparecem")
			player.global_position = shop(names[4]).to_global(Vector3(1.6, 0.1, 0.6))
		if f == 5 + 40 * names.size() + 60:
			var gs := root.get_node("GameState")
			shop(names[4]).get_node("Interior/SolarStorm").interact(player)
			ok(gs.has_flag("clipping_solar") and player.reading_panel.visible, "o recorte da tempestade solar lê-se")
			var bar := shop(names[2]).get_node("Interior/People/Barman")
			bar.interact(player)
			ok(player.message_label.text.begins_with("Barman:"), "o barman fala: " + player.message_label.text)
			var smoker := shop(names[4]).get_node("Interior/People/Smoker")
			set_meta("from", smoker.global_position)
		if f == 5 + 40 * names.size() + 700:
			var smoker := shop(names[4]).get_node("Interior/People/Smoker")
			ok(smoker.global_position.distance_to(get_meta("from")) > 0.5 or smoker._leg != 0, "o cliente da tabacaria anda")
			print("lojas: %d falhas" % fails)
			quit(1 if fails else 0)
			return true
	return false
