extends "test_act2.gd"
## Ato 3 jogado a andar e a carregar em E.
## godot --headless --path . --script tools/tests/test_act3.gd --fixed-fps 60 -- turno|caminho|ordem|corpo|raiz|ficar|fins1|fins2|segredo
const CITY := "res://scenes/act3/cidade.tscn"
const ROOT := "res://scenes/act3/raiz.tscn"
const MENU := "res://scenes/menu/main_menu.tscn"

func _run(part: String) -> void:
	Archive.path = "user://arquivo_teste_%s.cfg" % part # o arquivo verdadeiro do jogador não se mexe
	Archive.erase()
	await super(part)
	Archive.erase()

func city(flags := []) -> Node:
	for f in ["a3_shift", "a3_sync", "a3_told", "a3_aurel", "badge_87", "took_pigeon", "a3_stops", "a3_back"]:
		gs.flags.erase(f)
	for f in flags:
		gs.flags[f] = true
	change_scene_to_file(CITY)
	await arrive(CITY)
	node("Watcher").enabled = false
	return node("Story")

func at(x: float, z: float, y := 0.05) -> void:
	player.global_position = Vector3(x, y, z)
	player.velocity = Vector3.ZERO
	await wait(0.3)

## Responde com a primeira opção assim que lhe perguntarem alguma coisa.
func _reply_later() -> void:
	if await until(func() -> bool: return player.conversation.active(), 24.0, "espera por uma resposta"):
		player.conversation.choose(0)

func has(f: String) -> bool:
	return gs.has_flag(f)

func until(cond: Callable, limit: float, label: String) -> bool:
	var t := 0.0
	while t < limit:
		if cond.call():
			ok(true, label)
			return true
		await wait(0.2)
		t += 0.2
	ok(false, label)
	return false

## Deixa o final correr depressa e confirma onde acaba.
func finish(id: String, scene_path := MENU) -> void:
	var before := Archive.endings()
	var e := current_scene.get_node_or_null("Ending")
	ok(e != null and e.id == id, "começa o final " + id)
	if e == null:
		return
	e.speed = 12.0
	var limit := Time.get_ticks_msec() + 30000
	while Time.get_ticks_msec() < limit and not (current_scene and current_scene.scene_file_path == scene_path):
		await process_frame
		OS.delay_msec(1)
	ok(current_scene and current_scene.scene_file_path == scene_path, "%s acaba em %s" % [id, scene_path.get_file()])
	ok(Archive.endings() == (1 if id == "apagamento" else before + 1), "final guardado: %d" % Archive.endings())

func _turno() -> void:
	await city()
	var story := node("Story")
	ok(node("LoopManager").game_seconds() < 6 * 3600 + 11 * 60, "são 06:09 à chegada")
	await walk([[-14.0, -22.9]])
	if not await use("Level/Station/Console", 1.0):
		return
	var console := node("Level/Station/Console")
	for i in 3:
		if not await until(func() -> bool: return console.is_asking(), 16.0, "pergunta %d" % (i + 1)):
			return
		ok(player.locked, "o jogador está preso à consola")
		console.choose(i)
	await until(func() -> bool: return has("a3_shift"), 30.0, "acaba o turno")
	ok(story._mirrored and node("Level/Station/Live")._viewport != null, "o ecrã mostra o jogador")
	var extra: Node3D = node("Level/Corridor/ExtraDoor")
	ok(not extra.visible, "a porta a mais ainda não existe")
	var pos := player.global_position
	await until(func() -> bool: return node("LoopManager").syncing, 20.0, "tocam os despertadores")
	ok(node("Level/Station/People/Operator0").process_mode == Node.PROCESS_MODE_DISABLED, "ninguém se mexe")
	await until(func() -> bool: return has("a3_sync"), 9.0, "a cidade recomeça")
	ok(pos.distance_to(player.global_position) < 0.2, "o jogador fica no mesmo sítio")
	ok(node("LoopManager").game_seconds() < 6 * 3600 + 11 * 60, "voltam a ser 06:09")
	ok(extra.visible, "apareceu uma porta a mais")

func _caminho() -> void:
	var story: Node = await city(["a3_shift", "a3_sync"])
	node("LoopManager").loops = false
	await walk([[-14, -18.4], [-13.9, -15.6], [-1.8, -15.6], [-1.8, -20.6], [-3.4, -25.0], [-1.6, -25.9]])
	await use("Level/Office/Aurel", 1.2)
	_reply_later()
	await until(func() -> bool: return has("a3_told"), 24.0, "o Aurel lê o guião")
	await use("Level/Office/Note_Script", 0.0)
	close_note()
	ok(has("note_script"), "guião lido")
	await walk([[-3.4, -24.6], [-1.8, -20.6], [-1.8, -15.6], [-15.1, -15.6], [-15.1, -12.0], [-12.8, -12.3]])
	await use("Level/Dorm/Badge", 0.0)
	ok(has("badge_87"), "leva o crachá 87")
	await walk([[-15.1, -12.0], [-15.1, -15.6], [-1.8, -15.6], [-1.8, -20.6], [-3.4, -25.0], [-1.6, -25.9]])
	await use("Level/Office/Aurel", 1.2)
	_reply_later()
	await until(func() -> bool: return has("a3_aurel"), 34.0, "o Aurel conta quem é")
	await wait(2.5)
	ok(node("Level/Office/Chair").visible and not node("Level/Office/Aurel").visible, "a cadeira fica livre")
	await walk([[-3.4, -24.6], [-1.8, -20.6], [-1.8, -15.6], [4.26, -15.6]], 0.25)
	await until(func() -> bool: return story._rewound, 2.0, "houve um déjà-vu no corredor")
	await until(func() -> bool: return not node("Watcher").busy and not player.locked, 4.0, "o tempo volta a andar")
	ok(player.global_position.x < 2.0, "voltou atrás no corredor")
	if player.global_position.z < -16.8:
		await walk([[-1.8, -20.6], [-1.8, -15.6]])
	await walk([[12.5, -15.6]])
	await use("Level/Ledger/Entrance", 1.4)
	await wait(2.4)
	await walk([[12.5, -19], [12.5, -25.2]])
	await use("Level/Ledger/Terminal", 1.3)
	var term := node("Level/Ledger/Terminal")
	ok(term.is_open() and term.press("NÃO") and term.press("CONTINUAR"), "o terminal pergunta se queres guardar")
	ok(term.press("SAIR") and not term.is_open() and not player.locked, "sai do terminal")
	await walk([[10.9, -25.0], [10.9, -28.6], [12.5, -30.2]])
	await use("Level/Ledger/DoorL1", 1.0)
	ok("L1" in player.message_label.text and story.ending == "", "a porta L1 não cede")
	gs.flags["took_pigeon"] = true
	await use("Level/Ledger/DoorL1", 1.0)
	if await arrive(ROOT):
		ok(has("took_pigeon"), "o pombo chega à última rua")

func _ordem() -> void:
	var story: Node = await city(["a3_shift", "a3_sync"])
	node("LoopManager").syncs = 3
	story._changes(3)
	await at(0, 4)
	var people := node("Level/Plaza/People").get_children()
	var same: bool = people.all(func(p: Node) -> bool: return p.look == people[0].look)
	ok(same and people.size() == 36, "%d pessoas iguais em duas alas" % people.size())
	ok(not current_scene.has_node("Level/Atrium/People/Trio1"), "ninguém anda no meio das alas")
	ok(await walk([[0, 15.0], [1.7, 17.0], [0, 20], [0, 33], [0, 41.0]]), "passa-se pelo meio das alas")
	await at(0, 6)
	ok(people[0]._attention > 0.0, "as cabeças seguem o jogador")
	ok(node("Level/Vesper/Third/Mara").order == 0, "a Mara não entra na ordem")
	ok(node("Level/Atrium/EliRoom").visible and node("Level/Plaza/Plinth").visible and not node("Level/Plaza/StatueA").visible, "o mapa mudou")
	var w := node("Watcher")
	w.enabled = true
	var yaw: float = player.rotation.y
	await w.command()
	ok(absf(absf(angle_difference(yaw, player.rotation.y)) - PI / 2) < 0.1 and not player.locked and player.puppet == Vector2.INF, "o corpo virou sozinho e devolveram o comando")

## Todas as ordens ao corpo, uma a uma, e depois a escolha: nenhuma se repete antes de passarem as outras.
func _corpo() -> void:
	await city(["a3_shift", "a3_sync"])
	var w := node("Watcher")
	var o: BodyOrders = w.orders
	var level := node("LoopManager")
	node("Story")._ordered = true # a do átrio já foi dada
	for i in 3: # andam entre o átrio e a praça e metiam-se à frente
		node("Level/Atrium/People/Trio%d" % i).queue_free()
	var free := func(what: String) -> void:
		ok(not player.locked and player.puppet == Vector2.INF and player.legs == 1.0 and not w.busy and level.held == 0, what + ": devolveram o comando")
	for kind: String in BodyOrders.TEXTS:
		await at(0, 5)
		turn(Vector3(0, 1.6, 40))
		Input.action_press("move_forward")
		await wait(0.4)
		var from: Vector3 = player.global_position
		var yaw: float = player.rotation.y
		o._fits(kind)
		if kind == "camera":
			await at(-13, -26)
		elif kind == "person":
			await at(-1.2, -9.4)
		if kind in ["back", "onward", "run", "eyes"]:
			Input.action_release("move_forward")
		o.last = "x"
		for i in 60: # pode ir alguém a passar à frente
			if o._fits(kind):
				break
			await wait(0.2)
		from = player.global_position
		w.command(kind)
		await wait(2.6)
		var now: Vector3 = player.global_position
		match kind:
			"stop": ok(player.velocity.length() < 0.1, "stop: carrega-se para a frente e não anda")
			"slow": ok(Vector2(player.velocity.x, player.velocity.z).length() < 1.1, "slow: as pernas pesam")
			"swap": ok(player.velocity.z < -1.0, "swap: para a frente é para trás")
			"hand": ok(player.body.joint("ArmR").quaternion.get_angle() > 0.8, "hand: a mão sobe")
		var limit := 0.0
		while w.busy and limit < 9.0:
			await wait(0.1)
			limit += 0.1
		Input.action_release("move_forward")
		ok(o.last == kind, kind + ": foi esta a ordem")
		now = player.global_position
		match kind:
			"back": ok(now.z < from.z - 1.5, "back: recuou %.1f m" % (from.z - now.z))
			"onward", "run", "eyes": ok(now.z > from.z + 2.5, "%s: andou %.1f m sozinho" % [kind, now.z - from.z])
			"behind": ok(absf(angle_difference(player.rotation.y, yaw)) > 3.0, "behind: olhou para trás")
		free.call(kind)
	# baralho: sem repetições
	await at(0, 5)
	turn(Vector3(0, 1.6, 40))
	o.last = "turn"
	o._bag.clear()
	var seen := {}
	for i in 8:
		var k := o.pick()
		o.last = k
		seen[k] = true
	ok(seen.size() == 8, "8 ordens seguidas, todas diferentes")
	# junto ao portão do fim ninguém o empurra
	await at(0, 60.5, -1.1)
	turn(Vector3(0, 0.4, 80))
	ok(not o._fits("onward") and not o._fits("run") and not o._fits("eyes"), "nenhuma ordem o leva para o portão")
	level.syncs = 3
	w.command("say")
	await wait(0.2)
	ok(player.message_label.text.begins_with("A tua voz"), "no fim é a voz dele que manda")

func _raiz(how := "apagar") -> void:
	gs.flags["took_pigeon"] = true
	await open(ROOT)
	await walk([[0, -10], [0, -30], [0, -50], [0, -54.6]])
	await use("Level/Plinth", 1.0)
	var story := node("Story")
	await until(func() -> bool: return story._step == 2, 60.0, "o boletim acaba e abre-se a gaveta")
	await walk([[1.0, -51.6]])
	await use("Level/Drawer413", 0.0)
	ok(Intake.system_user() in player.reading_text.text, "a gaveta 413 tem o nome do utilizador")
	await wait(0.5)
	close_note()
	await until(func() -> bool: return story._step == 4, 24.0, "a Mara pede")
	if how == "apagar":
		await walk([[1.6, -55.0], [3.6, -58.6]])
		await use("Level/Breaker", 1.2)
	else:
		await walk([[-2.2, -52.4]])
		await use("Level/Hand", 1.2)
	await until(func() -> bool: return current_scene.has_node("Ending"), 14.0, "última escolha: " + how)
	await finish("fusao")

func _ficar() -> void:
	await _raiz("ficar")

func _fins1() -> void:
	await city(["a3_shift", "a3_sync"])
	await at(0, 60, -1.1)
	await walk([[0, 69.4]])
	await wait(0.4)
	await finish("fuga")
	await city(["a3_shift", "a3_sync", "a3_aurel"])
	await at(-3.0, -28.2)
	await use("Level/Office/Chair", 0.6)
	await finish("substituicao")
	await city(["a3_shift", "a3_sync"])
	await at(-9.7, -3.45)
	var loops: int = gs.loop_count
	await use("Level/Dorm/Bed412", 0.5)
	await finish("conformidade", "res://scenes/main.tscn")
	ok(gs.loop_count == loops + 1, "volta a acordar em Vesper, mais um dia")

func _fins2() -> void:
	await city(["a3_shift", "a3_sync"])
	await at(-13, -26)
	turn(node("Level/Station/Eye").global_position)
	await until(func() -> bool: return current_scene.has_node("Ending"), 14.0, "olhar de volta para a câmara")
	await finish("observador")
	await city(["a3_shift", "a3_sync", "badge_87"])
	await at(12.5, -25.2)
	await use("Level/Ledger/Terminal", 1.3)
	var term := node("Level/Ledger/Terminal")
	ok(term.press("SIM") and term.press("CONTINUAR") and term.press("RECUSAR TUDO") and term.press("APAGAR"), "recusa tudo")
	await wait(0.2)
	await finish("apagamento")

func _segredo() -> void:
	await city(["a3_shift", "a3_sync"])
	await at(12.5, -25.2)
	for n in Archive.NOTES:
		gs.set_flag(n)
	ok(Archive.notes() == 12, "doze notas no arquivo")
	await use("Level/Ledger/Terminal", 1.3)
	var term := node("Level/Ledger/Terminal")
	ok(term.press("SIM") and term.press("CONTINUAR") and term.press("JUNTAR AS NOTAS"), "junta as notas")
	await wait(0.2)
	await finish("segredo")
