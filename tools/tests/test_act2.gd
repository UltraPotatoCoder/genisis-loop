extends SceneTree
## Ato 2 jogado do princípio ao fim, a andar e a carregar em E a sério.
## godot --headless --path . --script tools/tests/test_act2.gd --fixed-fps 60 -- gate|porto|hospital|fenda|cadeira
var fails := 0
var player: CharacterBody3D
var gs: Node

func ok(cond: bool, text: String) -> void:
	print("OK   " if cond else "FAIL ", text)
	if not cond:
		fails += 1

func _initialize() -> void:
	gs = root.get_node("GameState")
	var args := OS.get_cmdline_user_args()
	_run.call_deferred(args[0] if args.size() else "porto")

func _run(part: String) -> void:
	gs.set_flag("took_pigeon")
	await call("_" + part)
	Input.action_release("move_forward")
	Input.action_release("sprint")
	print(part, " falhas: ", fails)
	quit(1 if fails else 0)

func open(path: String) -> void:
	change_scene_to_file(path)
	await arrive(path)

func arrive(path: String) -> bool:
	var limit := Time.get_ticks_msec() + 40000 # tempo real: o carregamento corre noutra thread
	while Time.get_ticks_msec() < limit:
		await process_frame
		OS.delay_msec(2)
		if current_scene and current_scene.scene_file_path == path:
			player = current_scene.get_node_or_null("Player")
			await wait(5.0)
			return true
	ok(false, "chega a " + path)
	return false

func wait(s: float) -> void:
	await create_timer(s).timeout

func node(path: String) -> Node:
	return current_scene.get_node(path)

func turn(to: Vector3) -> void:
	var d: Vector3 = to - player.camera.global_position
	player.rotation.y = atan2(-d.x, -d.z)
	player.head.rotation.x = clampf(atan2(d.y, Vector2(d.x, d.z).length()), -1.45, 1.45)

## Anda até ao ponto (x, z). Falha se ficar preso.
func walk(points: Array, near := 0.45) -> bool:
	for q in points:
		var goal := Vector3(q[0], 0, q[1])
		var frames := 0
		var best := INF
		var stuck := 0
		while true:
			var d := Vector2(goal.x - player.global_position.x, goal.z - player.global_position.z)
			if d.length() < near:
				break
			player.rotation.y = atan2(-d.x, -d.y)
			Input.action_press("move_forward")
			Input.action_press("sprint")
			# contorna quem estiver à frente, como faria qualquer jogador
			var side := "" if stuck < 30 else ("move_left" if (stuck / 60) % 2 else "move_right")
			for a in ["move_left", "move_right"]:
				if a == side:
					Input.action_press(a)
				else:
					Input.action_release(a)
			await physics_frame
			frames += 1
			stuck = 0 if d.length() < best - 0.01 else stuck + 1
			best = minf(best, d.length())
			if stuck > 400:
				Input.action_release("move_forward")
				ok(false, "caminho até %s: preso em %s" % [q, player.global_position])
				return false
		for a in ["move_forward", "move_left", "move_right"]:
			Input.action_release(a)
	await wait(0.3)
	return true

## Olha para a coisa e carrega em E; confirma que é mesmo ela que está na mira.
func use(path: String, up := 0.0, label := "") -> bool:
	var n: Node3D = node(path)
	turn(n.global_position + Vector3(0, up, 0))
	await wait(0.2)
	var t: Node = player._current_target()
	ok(t == n, "E em %s%s" % [label if label else path.get_file(), "" if t == n else " (na mira: %s)" % t])
	if t != n:
		return false
	player._try_interact()
	await process_frame
	return true

func close_note() -> void:
	player._reading = false
	player.reading_panel.visible = false

# ---------------------------------------------------------------- Ato 1 → porto

func _gate() -> void:
	await open("res://scenes/main.tscn")
	await wait(3.0)
	player.global_position = Vector3(3.0, 0.1, 30.0)
	await wait(0.3)
	if not await walk([[5.4, 33.95]]):
		return
	var gate := node("Level/Street/Metro/MetroGate")
	ok(not gate.is_open() and gate.get_node("Shutter").visible, "metro fechado antes da nota da Mara")
	await use("Level/Street/Metro/MetroGate", 1.4)
	ok("Sem serviço" in player.message_label.text, "diz que não há serviço")
	gs.set_flag("mara_note")
	ok(gate.is_open() and not gate.get_node("Shutter").visible, "abre depois da nota")
	await use("Level/Street/Metro/MetroGate", 1.4)
	if await arrive("res://scenes/act2/porto.tscn"):
		ok(gs.has_flag("took_pigeon"), "a escolha do pombo passa para o Ato 2")
		ok(player.is_on_floor() and player.global_position.distance_to(node("Spawn").global_position) < 0.5, "chega à saída do metro")

# ---------------------------------------------------------------- porto

func _porto() -> void:
	await open("res://scenes/act2/porto.tscn")
	ok(node("LoopManager/Overlay/Fade").color.a < 0.05, "a cena abre")
	ok(not node("AfterWard/Mara").visible, "a Mara ainda não está na enfermaria")
	if not await walk([[0.0, 28.0], [6.9, 27.5]]):
		return
	ok(node("Level").find_child("Payphone", true, false).get_node("Ring").playing, "o telefone toca")
	var phone := node("Level").find_child("Payphone", true, false)
	await use(str(current_scene.get_path_to(phone)), 1.35, "telefone")
	ok(gs.has_flag("e0_called"), "atende o telefone 0647")
	# docas, contentor aberto e armazém
	await walk([[10.5, 16], [12.2, 5.0], [12.2, -18]])
	player.global_position = Vector3(16.6, 0.2, -44.6)
	await wait(0.3)
	if await walk([[10.4, -44.5]]):
		var n := node("Level").find_child("Note_Tomorrow", true, false)
		await use(str(current_scene.get_path_to(n)), 0.0, "nota do contentor")
		close_note()
	player.global_position = Vector3(3.0, 0.1, 38.0)
	await wait(0.3)
	var gap := await walk([[9.5, 34.5], [15.5, 35.5], [15.5, 42.0]])
	ok(gap, "entra-se no Armazém 14 a pé")
	var people := get_nodes_in_group("town_people").size()
	ok(people >= 15, "%d pessoas no porto e no hospital" % people)

func _hospital() -> void:
	await open("res://scenes/act2/porto.tscn")
	if not await walk([[-3.5, 20], [-3.5, 8], [-10, 8], [-18.5, 8], [-18.5, 1.6], [-21.0, 1.6]]):
		return
	ok(true, "da rua até ao gabinete do Dr. Reed a pé")
	await wait(1.5)
	var reed := node("Level").find_child("Reed", true, false) as Node3D
	var gap := reed.global_position.distance_to(player.global_position)
	ok(gap > 2.2, "com o pombo, o Dr. Reed guarda distância (%.1f m)" % gap)
	await walk([[-18.5, 1.6], [-18.6, -4.4]])
	var lift := str(current_scene.get_path_to(node("Level").find_child("Lift", true, false)))
	await use(lift, 1.2, "elevador")
	ok(player.global_position.y > -1, "o elevador não anda sem código")
	var pad := node("Level").find_child("Keypad", true, false)
	await walk([[-17.9, -4.9]])
	await use(str(current_scene.get_path_to(pad)), 0.0, "teclado")
	ok(player.locked, "o jogador fica parado a marcar")
	for k in "1234":
		pad.press(k)
	await wait(1.0)
	ok(not gs.has_flag("lift_unlocked"), "um código errado não abre")
	for k in "0647":
		pad.press(k)
	await wait(1.0)
	ok(gs.has_flag("lift_unlocked") and not player.locked, "0647 abre")
	await walk([[-18.8, -4.6]])
	await use(lift, 1.2, "elevador")
	await wait(6.5)
	ok(player.global_position.y < -25, "desce à morgue")
	# exatamente 411 gavetas, mais a 412
	var seen := {}
	for w in ["DrawersA", "DrawersB", "DrawersC"]:
		var d := node("Level/Morgue/" + w)
		for i in d.columns * d.rows:
			seen[d.first_number + i] = true
	ok(seen.size() == 411 and seen.has(1) and seen.has(411), "%d gavetas" % seen.size())
	if not await walk([[-6.9, 3.0], [-20, 3.0], [-30.2, 2.9]]):
		return
	var bed := "Level/Morgue/Drawer412"
	turn(node(bed).global_position + Vector3(1.0, 0.1, 0))
	await wait(0.2)
	ok(player._current_target() == node(bed), "a gaveta 412 está na mira")
	player._try_interact()
	ok(gs.has_flag("found_412"), "toca no lençol")
	await wait(0.5)
	player._try_interact()
	var form: Node = null
	for i in 1800:
		await process_frame
		if form == null:
			for c in node("Story").get_children():
				if c is Intake:
					form = c
		if form and form._button and form._button.visible:
			break
	ok(form != null and form._button.visible, "a ficha de entrada aparece")
	ok(player.locked, "não se anda durante a ficha")
	if form == null:
		return
	form._button.pressed.emit()
	await wait(9.0)
	ok(gs.has_flag("act2_awake") and not player.locked and player.global_position.distance_to(node("WardSpawn").global_position) < 1.0, "acorda na enfermaria")
	var same := 0
	var eli: Resource = load("res://characters/looks/eli.tres")
	for n in get_nodes_in_group("town_people"):
		if n.body.look and n.body.look.face_texture == eli.face_texture and n.body.look.hair_color == eli.hair_color:
			same += 1
	print("     com a cara do Eli: ", same, " de ", get_nodes_in_group("town_people").size())
	ok(same >= get_nodes_in_group("town_people").size() - 2, "toda a gente tem a cara do Eli")
	ok(node("AfterWard/Mara").visible and not node("AfterWard/Mara").body.look == eli, "a Mara está lá e é ela")
	if not await walk([[-25.2, 14.3]]):
		return
	await use("AfterWard/Mara", 1.3)
	if not await walk([[-25.0, 13.2], [-21.0, 14.0], [-18.5, 14.0], [-18.5, 8.0], [-9.0, 8.0], [-3.8, 8.0]]):
		return
	ok(gs.has_flag("crowd_turned"), "a rua vira-se ao mesmo tempo")
	await wait(0.6)
	if not await walk([[-3.8, 30.0], [-5.2, 31.0]]):
		return
	await use(str(current_scene.get_path_to(node("Level").get_parent().find_child("MetroGate", true, false))), 1.4, "metro")
	if await arrive("res://scenes/act2/fenda.tscn"):
		ok(gs.has_flag("took_pigeon"), "a escolha do pombo passa para A Fenda")

# ---------------------------------------------------------------- A Fenda

func _fenda() -> void:
	gs.loop_count = 3
	await open("res://scenes/act2/fenda.tscn")
	if not await walk([[-12, 103.6], [-4.3, 104.9]]):
		return
	await use("Level/Station/Tape", 0.05)
	ok(gs.has_flag("elias_voicemail"), "ouve-se a gravação")
	ok(node("Level/Station/People/OtherEli").visible, "há outro Eli ao fundo")
	if not await walk([[14.5, 104.0]]):
		return
	ok(not node("Level/Station/People/OtherEli").visible, "desaparece ao aproximar")
	await walk([[26.9, 103.6]])
	await use("Level/Station/Exit", 1.2)
	await wait(2.5)
	var cor := node("Level/Corridor")
	ok(absf(player.global_position.z + 100) < 1.2, "entra no corredor")
	# quem anda sempre em frente não sai de lá
	var travelled := 0.0
	var last := player.global_position.x
	player.rotation.y = -PI / 2
	Input.action_press("move_forward"); Input.action_press("sprint")
	for i in 60 * 14:
		await physics_frame
		var dx := player.global_position.x - last
		if absf(dx) < 1.0:
			travelled += dx
		last = player.global_position.x
	Input.action_release("move_forward")
	ok(travelled > 40 and absf(player.global_position.x) < 5, "anda %.0f m e continua no mesmo sítio" % travelled)
	ok(cor.solved() and cor.laps() >= 3, "a saída apareceu atrás")
	var way: Node3D = node("Level/Corridor/EndCap/Way")
	ok(way.global_position.x < player.global_position.x - 2.0, "está mesmo para trás")
	if not await walk([[way.global_position.x + 1.1, -100.0]]):
		return
	await use("Level/Corridor/EndCap/Way", 1.2)
	await wait(2.5)
	var rooms := node("Level/ExtraDoors")
	ok(player.global_position.distance_to(node("ApartmentSpawn").global_position) < 0.6 and player.is_on_floor(), "chega ao quarto")
	for i in 3:
		var shown := 0
		for k in 4:
			shown += int(node("Level/ExtraDoors/Door%d" % k).visible)
		ok(shown == mini(i + 2, 4), "visita %d: %d portas" % [i + 1, shown])
		ok(node("Level/ExtraDoors/Sleeper").visible == (i == 2), "visita %d: %s na cama" % [i + 1, "alguém" if i == 2 else "ninguém"])
		if i == 0:
			await walk([[-11.6, 7.0]], 0.7)
			await use("Level/ExtraDoors/Note_Mara")
			ok("porta a mais" in player.reading_text.text, "nota da Mara")
			close_note()
			await walk([[-10.4, 5.4]])
		var pick: int = [0, 1, 2][i]
		var spot: Array = [[-8.2, 7.4], [-10.45, 3.0], [-8.2, 8.0]][pick]
		if not await walk([spot]):
			return
		await use("Level/ExtraDoors/Door%d" % pick, 1.2)
		await wait(3.0)
	ok(rooms.chosen == [0, 1, 2], "as portas escolhidas ficam guardadas")
	ok(player.global_position.x > 190, "chega ao E-0")
	await _talk_to_e0()
	if not await walk([[202.0, -1.0], [201.5, -4.0], [200.0, -4.9]]):
		return
	await use("Level/FirstEli/LastDoor", 1.2)
	await wait(5.0)
	ok(player.global_position.x > 290 and node("Level/Control").is_live(), "sala de controlo com monitores em direto")
	await wait(8.0)
	ok(node("LoopManager/Overlay/Fade").color.a < 0.05, "a sala vê-se")
	if not await walk([[298.8, -0.6], [298.7, -3.6]]):
		return
	await use("Level/Control/Console", 2.0)
	if await arrive("res://scenes/act3/cidade.tscn"):
		ok(gs.has_flag("act2_done") and gs.has_flag("took_pigeon"), "fim do ato, começa a Cidade Exterior")

func _talk_to_e0() -> void:
	await use("Level/FirstEli/E0", 1.0) if await walk([[201.2, 0.3]]) else null
	ok(node("Level/FirstEli/Chair").locked_text != "", "antes de falar não se escolhe")
	var t := 0.0
	while not player.conversation.active() and t < 8.0:
		await wait(0.1)
		t += 0.1
	ok(player.conversation.active(), "o E-0 deixa responder")
	player.conversation.choose(1)
	await wait(33.0)
	ok(gs.has_flag("met_e0") and node("Level/FirstEli/Chair").locked_text == "", "depois da conversa há duas escolhas")

func _cadeira() -> void:
	gs.loop_count = 3
	await open("res://scenes/act2/fenda.tscn")
	node("LoopManager").place(node("E0Spawn"))
	await wait(0.3)
	await _talk_to_e0()
	if not await walk([[201.7, -1.0], [201.0, -3.2]]):
		return
	await use("Level/FirstEli/Chair", 0.6)
	if await arrive("res://scenes/main.tscn"):
		ok(gs.loop_count == 4 and gs.has_flag("sat_with_e0"), "sentar-se volta ao quarto e o loop continua")
		ok(gs.has_flag("took_pigeon"), "a escolha do pombo mantém-se")
