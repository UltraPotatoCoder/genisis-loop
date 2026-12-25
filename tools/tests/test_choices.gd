extends "test_act2.gd"
## Conversas com escolhas e a câmara das conversas.
## godot --headless --path . --script tools/tests/test_choices.gd --fixed-fps 60 -- camara|livro|mara|efeitos

func talk() -> Conversation:
	return player.conversation

func cine() -> Node:
	return get_first_node_in_group("cinematics")

func key(code: int) -> void:
	for down in [true, false]:
		var e := InputEventKey.new()
		e.physical_keycode = code
		e.pressed = down
		Input.parse_input_event(e)
		await process_frame

func face(n: Node3D, gap := 1.5) -> void:
	player.global_position = n.global_position + n.global_basis * Vector3(0, 0.05, -gap)
	player.velocity = Vector3.ZERO
	turn(n.global_position + Vector3(0, 1.4 if not "seat_height" in n or n.seat_height <= 0.0 else 1.1, 0))

func open_with(n: Node3D) -> void:
	face(n)
	await wait(0.1)
	if player._current_target() == n:
		player._try_interact()
	else:
		n.interact(player)
	await wait(0.8)

func _camara() -> void:
	await open("res://scenes/act2/porto.tscn")
	var who := node("Level/Docks/People/Foreman") as Node3D
	await open_with(who)
	await wait(0.8)
	ok(talk().active() and talk().get_child_count() == 2, "o capataz pergunta e há duas respostas")
	ok(player.focus > 0.95 and cine()._bars > 0.95, "o plano fecha durante a conversa")
	ok(player.prompt_label.text == "", "sem [E] por cima das respostas")
	player.rotation.y += deg_to_rad(20)
	await wait(0.4)
	ok(talk().active(), "um olhar de lado não acaba a conversa")
	player.rotation.y += deg_to_rad(50)
	await wait(0.5)
	ok(not talk().active() and player.focus < 0.02 and cine()._bars < 0.02, "desviar o olhar devolve a vista normal em meio segundo")
	await open_with(who)
	ok(talk().active(), "sem resposta, a pergunta volta")
	await key(KEY_2)
	ok(talk().phase == Conversation.Phase.REPLY and "nada" in player.message_label.text, "a tecla 2 escolhe a segunda resposta")
	player.global_position += (player.global_position - who.global_position).normalized() * 2.5
	await wait(0.5)
	ok(player.focus < 0.02 and cine()._bars < 0.02, "afastar-se também")
	await open_with(who)
	ok(not talk().active() and player.message_label.text != "", "depois de responder diz as falas normais")
	await wait(0.6)
	ok(player.focus > 0.5, "o plano também fecha nas falas normais")
	player.rotation.y += PI
	await wait(0.5)
	ok(player.focus < 0.02 and cine()._bars < 0.02, "e abre ao virar costas")

## Toda a gente das lojas, do escritório, das docas, do hospital e da Cidade Exterior tem conversa; as chaves do livro existem.
func _livro() -> void:
	for scene in ["main", "porto", "cidade"]:
		await open({"main": "res://scenes/main.tscn", "porto": "res://scenes/act2/porto.tscn", "cidade": "res://scenes/act3/cidade.tscn"}[scene])
		var seen := {}
		var missing := []
		for n in current_scene.find_children("*", "StaticBody3D", true, false):
			if not (n.has_method("keep_order") or n.name == "Mara"):
				continue
			seen[ChoiceBook.key_of(n)] = true
			if ChoiceBook.find(n, gs).is_empty() and not "Plaza" in str(n.get_path()) and not n.has_signal("face_slipped"):
				missing.append(str(current_scene.get_path_to(n)))
		var orphan: Array = ChoiceBook.BOOK[scene].keys().filter(func(k: String) -> bool: return not seen.has(k.get_slice("@", 0)))
		print(scene, " pessoas: ", seen.size(), " conversas: ", ChoiceBook.BOOK[scene].size())
		ok(missing.is_empty(), "%s: sem conversa %s" % [scene, missing])
		ok(orphan.is_empty(), "%s: conversas sem pessoa %s" % [scene, orphan])
		for k in ChoiceBook.BOOK[scene]:
			var e: Array = ChoiceBook.BOOK[scene][k]
			if e[1].size() < 2 or e[1].size() > 3 or e[0].length() > 100 or e[1].any(func(o: Array) -> bool: return o.size() < 2 or o[0].length() > 36 or o[1].length() > 90):
				ok(false, "curta e com 2 ou 3 respostas: " + k)

func _mara() -> void:
	await open("res://scenes/main.tscn")
	await wait(16.0)
	var mara := node("Level/NPCs/Mara") as Node3D
	for day in [1, 2, 3]:
		gs.loop_count = day
		await open_with(mara)
		ok(talk().active(), "dia %d: %s" % [day, player.message_label.text])
		await key(KEY_1)
		await wait(5.5)
	ok(gs.has_flag("mara_note") and player._reading, "no 3.º dia dá a nota depois da resposta")
	ok(gs.flags.trust_mara == 3, "a Mara confia em ti")
	close_note()
	var barista := current_scene.find_child("Barista", true, false) as Node3D
	face(barista)
	await wait(1.0) # o interior da loja só aparece com o jogador perto
	await open_with(barista)
	ok(talk().active(), "a empregada pergunta")
	await key(KEY_2)
	await wait(0.3)
	gs.loop_count = 4
	await wait(4.0)
	await open_with(barista)
	ok("um chá" in player.message_label.text, "no dia seguinte lembra-se: " + player.message_label.text)
	var walker := node("Level/NPCs/Citizens/Citizen1") as Node3D
	await open_with(walker)
	ok(not talk().active() and player.message_label.text != "", "na rua só uma frase solta: " + player.message_label.text)

## O que as respostas mudam nos finais.
func _efeitos() -> void:
	const CITY := "res://scenes/act3/cidade.tscn"
	for f in ["a3_shift", "a3_sync", "a3_told", "badge_87"]:
		gs.flags[f] = true
	gs.flags["reed_wish"] = "dormir"
	await open(CITY)
	node("Watcher").enabled = false
	var story := node("Story")
	player.global_position = Vector3(0, -1.1, 69.2)
	await wait(2.5)
	ok(story.ending == "" and player.global_position.z < 66.0, "pediu para dormir: a praça manda-o para trás uma vez")
	gs.flags["reed_wish"] = "sair"
	story._lie_down()
	ok(story.ending == "", "pediu para sair: a cama avisa uma vez")
	var aurel := node("Level/Office/Aurel") as Node3D
	face(aurel)
	aurel.interact(player)
	await _answer(story, 2)
	await wait(5.0)
	ok(not gs.has_flag("a3_aurel") and not node("Level/Office/Chair").visible, "recusar a cadeira: o Aurel continua sentado")
	face(aurel)
	aurel.interact(player)
	await _answer(story, 0)
	await wait(2.0)
	ok(gs.has_flag("a3_aurel") and node("Level/Office/Chair").visible, "mudar de ideias liberta a cadeira")
	story._lie_down()
	ok(story.ending == "conformidade", "à segunda vez a cama deixa")
	gs.flags["trust_mara"] = -2
	gs.flags["took_pigeon"] = true
	await open("res://scenes/act3/raiz.tscn")
	story = node("Story")
	story._step = 2
	story._read_drawer()
	await wait(0.3)
	close_note()
	await wait(17.0)
	ok(story._step == 4 and not node("Level/Hand").visible, "frio com a Mara: não estende a mão")
	var mara := node("Level/People/Mara") as Node3D
	await open_with(mara)
	await key(KEY_2)
	await wait(4.5)
	ok(not node("Level/Hand").visible, "«É melhor assim»: continua com as mãos nos bolsos")
	await open_with(mara)
	await key(KEY_1)
	ok(node("Level/Hand").visible, "pedir desculpa chega")

func _answer(_story: Node, index: int) -> void:
	for i in 400:
		if talk().active():
			break
		await wait(0.1)
	ok(talk().active(), "o Aurel espera por uma resposta: " + str(talk()._options))
	talk().choose(index)
