extends SceneTree
## Funcionários do escritório e modo cinematográfico: poses, percursos, pisos visíveis, falas e barras.
var f := 0
var scene: Node
var office: Node3D
var workers: Array = []
var fails := 0

func ok(cond: bool, text: String) -> void:
	print("OK   " if cond else "FAIL ", text)
	if not cond: fails += 1

func _initialize() -> void:
	scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene

func go(local: Vector3) -> void:
	scene.get_node("Player").global_position = office.to_global(local)

func routes() -> void:
	var space := office.get_world_3d().direct_space_state
	var shape := SphereShape3D.new()
	shape.radius = 0.2
	for w in workers:
		if w.route.is_empty(): continue
		var bad := {}
		for i in w.route.size() - 1:
			for k in 41:
				var q := PhysicsShapeQueryParameters3D.new()
				q.shape = shape
				q.transform.origin = office.to_global((w.route[i] as Vector3).lerp(w.route[i + 1], k / 40.0) + Vector3.UP * 0.7)
				var ex: Array[RID] = []
				for o in workers: ex.append(o.get_rid())
				ex.append(scene.get_node("Player").get_rid())
				q.exclude = ex
				for h in space.intersect_shape(q): bad[h.collider.name] = true
		ok(bad.is_empty(), "percurso livre: %s %s" % [w.name, bad.keys()])

func poses() -> void:
	var worst := 0.0
	for w in workers:
		if not w.is_visible_in_tree() or not w._active: continue
		for side in ["L", "R"]:
			var shoe: Node3D = w.body.joint("Leg%s/Knee/Shoe" % side)
			var sole: float = w.to_local(shoe.global_transform * Vector3(0, -w.body.thigh_len - 0.07, 0)).y
			if absf(sole) > 0.14 and w.activity != 10: print("  pé ", w.name, " ", side, " ", snappedf(sole, 0.01))
			worst = maxf(worst, absf(sole)) if w.activity != 10 else worst
		if w.activity == 0:
			for side in ["L", "R"]:
				var d: float = w._hand_pos(side).distance_to(w.work_point)
				if d > 0.45: print("  mão ", w.name, " ", side, " ", snappedf(d, 0.01))
	ok(worst < 0.16, "pés no chão (desvio máximo %.2f m)" % worst)

func shown(k: int) -> int:
	var n := 0
	for w in workers:
		if w.visible and int(w.position.y / 3.4) == k: n += 1
	return n

func _process(_d: float) -> bool:
	f += 1
	if f == 3:
		office = scene.get_node("Level/Street/MeridianOffice")
		workers = get_nodes_in_group("office_workers")
		ok(workers.size() == 47, "47 funcionários (%d)" % workers.size())
		go(Vector3(-1.7, 0.1, -8.0))
	if f == 30:
		routes()
	if f == 60:
		poses()
		ok(shown(0) > 10 and shown(1) == 0 and shown(2) == 0, "no R/C só aparece o R/C (%d %d %d)" % [shown(0), shown(1), shown(2)])
		var typist = office.get_node("People/Typist1")
		var p = scene.get_node("Player")
		p.global_position = typist.global_position + typist.global_basis * Vector3(1.2, 0.1, 0.3)
		var d: Vector3 = typist.global_position + Vector3(0, 1.1, 0) - p.camera.global_position
		p.rotation.y = atan2(-d.x, -d.z)
		typist.interact(p)
		call_group("cinematics", "focus_on", typist, 4.0)
		ok(p.message_label.text.begins_with("Colega:"), "fala: " + p.message_label.text)
	if f == 199:
		root.get_node("GameState").loop_count = 3
	if f == 200:
		var p = scene.get_node("Player")
		ok(p.focus > 0.9, "plano fechado na conversa (%.2f)" % p.focus)
		var t2 = office.get_node("People/Typist1")
		ok(t2._attention > 0.0, "no 3.º loop não tira os olhos do jogador")
		t2.interact(p)
		p.conversation.choose(0)
		p.conversation.confirm()
		t2.interact(p)
		ok(p.message_label.text.contains("Estou a escrever"), "fala do 3.º loop: " + p.message_label.text)
		go(Vector3(-3.6, 3.5, -7.0))
	if f == 240:
		poses()
		ok(shown(1) > 6 and shown(0) == 0, "no 1.º andar só aparece o 1.º andar")
		go(Vector3(0.5, 6.9, -6.6))
	if f == 280:
		poses()
		ok(shown(2) > 12 and shown(1) == 0, "no 2.º andar só aparece o 2.º andar")
		var before: Vector3 = office.get_node("People/RunnerTop").position
		set_meta("b", before)
	if f == 420:
		ok(office.get_node("People/RunnerTop").position.distance_to(get_meta("b")) > 0.5, "quem anda, anda")
		root.get_node("Settings").cfg.video.cinematic = false
	if f == 560:
		var c = scene.get_node("Cinematics")
		ok(c._bars == 0.0 and not c._attributes.dof_blur_far_enabled, "modo cinematográfico desligado tira barras e desfoque")
		scene.get_node("Player").global_position = Vector3(0, 0.1, 11.5)
	if f == 600:
		ok(shown(0) == 2 and not office.get_node("People/Lecturer").visible, "da rua só se vê quem está perto dos vidros (%d %d %d)" % [shown(0), shown(1), shown(2)])
		print("falhas: ", fails)
		return true
	return false
