extends Node
## Ato 3, a Cidade Exterior: o turno na consola, a cidade que recomeça às 06:47, o Aurel, o Ledger e seis dos sete finais
## (o sétimo, a Fusão, acaba em raiz.tscn). A cada sincronização o mapa muda e Vesper aparece onde não devia.

const SHIFT := [
	{"say": [["Altifalante: Boa noite, operador. Fala o Supervisor Aurel. Chegou trinta e oito segundos atrasado.", 4.8], ["Aurel: O do ecrã é o sujeito 412. Julga que vai para o trabalho. Diga-lhe que pare.", 4.6]],
		"buttons": ["CONTINUA", "VIRA À ESQUERDA", "CORRE"], "act": "stop", "after": [["(A tua voz sai pelo altifalante e diz outra coisa: «Bom dia, Eli.»)", 3.8], ["(No ecrã, o homem pára.)", 2.6]]},
	{"say": [["Aurel: Muito bem. Agora que siga.", 2.8]],
		"buttons": ["PÁRA", "PÁRA", "PÁRA"], "act": "walk", "after": [["(Ouves-te dizer «Esquece». Ele recomeça a andar.)", 3.4]]},
	{"say": [["Aurel: Pergunte-lhe se dormiu bem.", 2.8]],
		"buttons": ["DORMISTE BEM?", "QUEM ÉS TU?", "NÃO OLHES PARA CIMA"], "act": "look_up", "after": [["(Nenhum dos botões estava ligado.)", 2.8], ["(O homem pára. Levanta a cabeça. Olha para a câmara.)", 3.8], ["Sujeito 412: Continua a carregar. Eu digo-te em qual.", 4.0]]},
]
const MIRROR := [["(No ecrã, agora, há uma sala com um ecrã. E tu, de costas.)", 4.0], ["Aurel: Isso não está no... (Vira a página.) Isso é normal.", 3.8], ["Aurel: Faça a sua pausa. São seis e quarenta e seis.", 3.4]]
const TOLD := [["Aurel: Vesper é uma... (Vira a página.) ...experiência comportamental. E o senhor ofereceu-se.", 5.0], ["Aurel: Um dia lá em baixo são trinta e oito minutos aqui. O resto está nessa folha. Não faça as contas.", 5.0],
	["Aurel: O Ledger fica ao fundo do corredor. Só abre com crachá. O meu antigo ficou no cacifo.", 4.6], ["Aurel: Eu não lhe disse isto.", 2.6]]
const CONFESSED := [["Aurel: Oitenta e sete. Há muito tempo que ninguém me tratava pelo número.", 4.6], ["Aurel: Eu também tinha uma avenida. E uma vizinha que dizia sempre a mesma frase.", 4.4], ["Aurel: Um dia abri uma porta a mais. Do outro lado havia esta secretária e um guião.", 4.6],
	["Eli: Quem é que o vê a si?", 2.6], ["(Aurel vira a página. A seguinte está em branco. As outras também.)", 4.2], ["Aurel: A cadeira é sua, se a quiser. Eu gostava de dormir.", 4.4]]
const OFFERED := ["Aurel: Obrigado. Costuma demorar mais.", "Aurel: Às... (Procura na folha.) Às seis e quarenta e sete.", "Aurel: Também tenho essa resposta aqui. (Vira a página.) Não muda nada."]
const SYNC_LINES := ["São 06:09. Outra vez. Toda a gente mexe a mesma mão ao mesmo tempo.", "São 06:09. Já não há ninguém fora do sítio. Só tu.", "São 06:09. Estão em fila na praça. Deixaram um lugar.", "São 06:09. Está tudo arrumado."]
const SLOGAN := ["Enquanto", "alguém", "estiver", "a ver,", "está", "tudo", "bem."]
const GAZE_TIME := 9.0
const GAZE_TIME_REMEMBER := 6.5 ## para quem disse ao Dr. Reed que se queria lembrar
const STILL_TIME := 75.0
const STATION := AABB(Vector3(-22, -1, -32), Vector3(16, 7, 15))

var ending := ""
var _level: Act3Level
var _player: CharacterBody3D
var _root: Node3D
var _watcher: Node
var _working := false
var _gaze := 0.0
var _check := 0.0
var _mirrored := false
var _rewound := false
var _ordered := false
var _lined_up := false

func _ready() -> void:
	_level = get_node("../LoopManager")
	_player = _level.get_node(_level.player_path)
	_root = get_node("../Level")
	_watcher = get_node("../Watcher")
	(_player.get_node("Body") as Humanoid).look = load("res://characters/looks/outer_eli.tres")
	_level.sync_started.connect(_on_sync)
	_level.sync_done.connect(_after_sync)
	_node("Station/Console").used.connect(_shift)
	for a in ["Office/Aurel", "Office/AurelStanding"]:
		_node(a).talked.connect(_talk_aurel)
		_node(a).face_slipped.connect(_face_slipped)
	_node("Office/Chair").opened.connect(_end.bind("substituicao"))
	_node("Dorm/Bed412").opened.connect(_lie_down)
	_node("Dorm/Badge").opened.connect(_take_badge)
	_node("Ledger/Terminal").refused.connect(_end.bind("apagamento"))
	_node("Ledger/Terminal").letter.connect(_end.bind("segredo"))
	_node("Ledger/DoorL1").opened.connect(_open_root)
	_gs().flag_changed.connect(func(_f: String, _v: Variant) -> void: _refresh())
	_changes(0)
	_refresh()
	_welcome()

func _node(path: String) -> Node:
	return _root.get_node(path)

func _gs() -> Node:
	return get_node("/root/GameState")

func _has(flag: String) -> bool:
	return _gs().has_flag(flag)

func _welcome() -> void:
	await get_tree().create_timer(5.0).timeout
	if not _working and not _has("a3_shift"):
		_watcher.speak("Altifalante: Operador 412. O seu posto é o do meio, em frente ao ecrã.", 5.0)

## O que cada coisa responde muda com o que o jogador já sabe.
func _refresh() -> void:
	var free := _has("a3_shift")
	_node("Station/Console").locked_text = "O ecrã mostra-te de costas. Os botões já não acendem." if free else ""
	_node("Dorm/Bed412").locked_text = "" if free else "A cama 412. Está feita, com o canto dobrado como tu dobras. O turno ainda não acabou."
	Act2Level.show_node(_node("Office/Chair"), _has("a3_aurel"))
	Act2Level.show_node(_node("Office/AurelStanding"), _has("a3_aurel"))
	Act2Level.show_node(_node("Office/Aurel"), not _has("a3_aurel"))
	if _has("badge_87") and has_node("../Level/Dorm/Badge"):
		Act2Level.show_node(_node("Dorm/Badge"), false)

# ---------------------------------------------------------------- o turno

func _shift() -> void:
	if _working or _has("a3_shift"):
		return
	_working = true
	_level.held += 1
	_player.locked = true
	_face_screen()
	var feed := _node("Station/Feed")
	var voice := _node("Station/Voice") as AudioStreamPlayer3D
	for round_ in SHIFT:
		voice.play()
		await _level.say(round_.say)
		_player.show_message("", 0.1)
		await _node("Station/Console").ask("SUJEITO 412   ·   ORDEM", round_.buttons)
		voice.play()
		feed.order(round_.act)
		await _level.say(round_.after)
	_watcher.spike = 1.0
	(_watcher.get_node("Glitch") as AudioStreamPlayer).play()
	_mirror()
	voice.play()
	await _level.say(MIRROR)
	_player.locked = false
	_working = false
	_level.held -= 1
	_gs().add_awareness(8.0)
	_gs().set_flag("a3_shift")
	_watcher.enabled = true
	_watcher.unease = 0.08
	_level.sync_in(14.0)

func _face_screen() -> void:
	var to: Vector3 = _node("Station/MainScreen").global_position - _player.camera.global_position
	var tw := create_tween().set_parallel()
	tw.tween_property(_player, "rotation:y", _player.rotation.y + angle_difference(_player.rotation.y, atan2(-to.x, -to.z)), 1.0)
	tw.tween_property(_player.head, "rotation:x", atan2(to.y, Vector2(to.x, to.z).length()), 1.0)

## A partir daqui o ecrã grande mostra o jogador, em direto.
func _mirror() -> void:
	_mirrored = true
	var live := _node("Station/Live")
	live.process_mode = Node.PROCESS_MODE_INHERIT
	for s in ["MainScreen", "SideScreenL", "SideScreenR"]:
		_node("Station/Feed").show_on(_node("Station/" + s), live.picture(), Color(0.86, 0.95, 0.97))
	var sign_ := _node("Station/ScreenSign")
	sign_.set("cell", 30)

# ---------------------------------------------------------------- 06:47

func _on_sync() -> void:
	(_watcher.get_node("Alarm") as AudioStreamPlayer).play()
	_watcher.spike = 0.7
	if _has("a3_shift"):
		_player.show_message(["(Todos os despertadores da cidade, ao mesmo tempo. Ninguém se mexe.)", "Toda a gente, ao mesmo tempo: Enquanto alguém estiver a ver, está tudo bem."][mini(_level.syncs, 1)], 4.6)

func _after_sync() -> void:
	_changes(_level.syncs)
	_player.show_message(SYNC_LINES[mini(_level.syncs, SYNC_LINES.size()) - 1], 4.0)
	_gs().add_awareness(4.0)
	if _has("a3_shift") and not _has("a3_sync"):
		_gs().set_flag("a3_sync")
		await get_tree().create_timer(6.0).timeout
		if not _level._speech_on and not _has("a3_told"):
			_watcher.speak("Aurel: Se ouviu um despertador, não ouviu. Passe pelo meu gabinete.", 5.0)

## O mapa depois de n sincronizações. As coisas que mudam têm os metadados from e until.
func _changes(n: int) -> void:
	for c in get_tree().get_nodes_in_group("a3_change"):
		Act2Level.show_node(c, n >= int(c.get_meta("from", 0)) and n < int(c.get_meta("until", 99)))
	for p in get_tree().get_nodes_in_group("a3_poster"):
		p.set("cell", int(p.get_meta("cell")) + (4 if n >= int(p.get_meta("from", 1)) else 0))
	for w in get_tree().get_nodes_in_group("a3_eli"): # cada vez mais gente com a mesma cara
		if n >= int(w.get_meta("from")) and not w.has_meta("done"):
			w.set_meta("done", true)
			w.call("wear_face", load("res://characters/looks/eli.tres"))
	for t in get_tree().get_nodes_in_group("a3_closer"): # as torres aproximam-se
		if not t.has_meta("home"):
			t.set_meta("home", t.position)
		t.position = (t.get_meta("home") as Vector3) * Vector3(1.0 - 0.09 * mini(n, 4), 1, 1.0 - 0.05 * mini(n, 4))
	_tidy(n)
	if n > 0 and _watcher.enabled:
		_watcher.unease = minf(0.08 + 0.1 * n, 0.45)

## Cada volta deixa a cidade mais arrumada: gestos iguais, depois cabeças que seguem o jogador, depois duas alas de gente
## igual na praça (a farda, a cara e a altura do Eli), viradas para o corredor por onde ele tem de passar. O slogan diz-se uma palavra de cada vez.
func _tidy(n: int) -> void:
	for p in get_tree().get_nodes_in_group("town_people"):
		if not p.is_in_group("anchor") and p.has_method("keep_order"): # a Mara é a única que não entra na ordem
			p.keep_order(mini(n + 1, 3))
	if n < 3 or _lined_up:
		return
	_lined_up = true
	var same: CharacterLook = load("res://characters/looks/outer_eli.tres")
	# os três que andavam entre o átrio e a praça: dois completam as alas, o do meio deixou o lugar vago
	_node("Atrium/People/Trio0").reparent(_node("Plaza/People"))
	_node("Atrium/People/Trio2").reparent(_node("Plaza/People"))
	_node("Atrium/People/Trio1").queue_free()
	var i := 0
	for p in _node("Plaza/People").get_children():
		var side := -1.0 if i % 2 else 1.0
		var row := i / 2 % 9
		p.fall_in(Vector3(side * (2.3 + 1.7 * (i / 18)), 0.0, 5.0 + row * 2.9 + (0.6 if row > 3 else 0.0)), side * PI / 2, SLOGAN[row % SLOGAN.size()])
		p.look = same
		i += 1

# ---------------------------------------------------------------- Aurel e o crachá

func _talk_aurel() -> void:
	if _working:
		return
	if not _has("a3_shift"):
		_player.show_message("Aurel: O seu posto é na sala ao lado. (Não levanta os olhos do papel.)", 4.0)
		return
	if _has("a3_aurel"):
		_player.show_message("Aurel: Lá em baixo chovia assim? Já não me lembro se isto é a janela ou o ecrã.", 4.6)
		return
	if _has("a3_told") and not _has("badge_87"):
		_player.show_message("Aurel: Dormitórios, cacifo oitenta e sete. Está sempre aberto.", 4.0)
		return
	_working = true
	_level.held += 1
	var aurel := _node("Office/Aurel")
	if _has("a3_refused"): # já ouviu a história; só falta decidir
		if await _player.conversation.ask(aurel, "Aurel: A cadeira. Mudou de ideias?", ["Mudei. Fico com ela.", "Ainda não."]) == 0:
			await _free_chair()
		_level.held -= 1
		_working = false
		return
	get_tree().call_group("cinematics", "focus_on", aurel, 14.0)
	if _has("badge_87"):
		await _level.say(CONFESSED)
		var choice: int = await _player.conversation.ask(aurel, CONFESSED[-1][0], ["Fico com ela.", "E o senhor, para onde vai?", "Não a quero."])
		if choice == 2:
			_gs().set_flag("a3_refused")
			await _level.say([["Aurel: Então fico eu. (Volta à primeira página.)", 3.6]])
		else:
			if choice == 1:
				await _level.say([["Aurel: Dormir. A sério, desta vez.", 3.0]])
			await _free_chair()
	else:
		await _level.say(TOLD.slice(0, 1))
		var answer: int = await _player.conversation.ask(aurel, TOLD[0][0], ["Está bem.", "A que horas é que me ofereci?", "Não me ofereci."])
		if answer >= 0:
			await _level.say([[OFFERED[answer], 3.6]])
		await _level.say(TOLD.slice(1))
		_gs().set_flag("a3_told")
	_level.held -= 1
	_working = false

## Aurel levanta-se e a cadeira fica à espera de alguém.
func _free_chair() -> void:
	await _level.fade_to(1.0, 0.6)
	_gs().set_flag("a3_aurel")
	_gs().add_awareness(8.0)
	await get_tree().create_timer(0.6).timeout
	_level.fade_to(0.0, 1.2)

## O que o jogador pediu ao Dr. Reed no Ato 2 ficou na ficha.
func _wish() -> String:
	return str(_gs().flags.get("reed_wish", ""))

## Quem pediu para sair encontra a ficha presa à cama; à segunda vez pode deitar-se.
func _lie_down() -> void:
	if _wish() == "sair" and not _has("a3_bed_note"):
		_gs().set_flag("a3_bed_note")
		_player.show_message("Há uma ficha presa ao lençol: «Disse que queria sair. Não insistir.»", 5.0)
		return
	_end("conformidade")

## Quem pediu para dormir é mandado para trás uma vez; à segunda o portão deixa-o passar.
func _leave() -> void:
	if _level._busy: # já vai a caminho de volta
		return
	if _wish() == "dormir" and not _has("a3_gate_note"):
		_gs().set_flag("a3_gate_note")
		_level.move_to(get_node("../PlazaBack"), func() -> void: _player.show_message("Altifalante: Operador 412, na sua ficha diz que queria dormir. A cama está feita.", 5.0))
		return
	_end("fuga")

func _face_slipped() -> void:
	(_watcher.get_node("Glitch") as AudioStreamPlayer).play()
	_watcher.spike = 0.8
	_gs().add_awareness(5.0)
	if not _level._speech_on:
		_player.show_message("(Por um instante, ele tem a tua cara.)", 3.2)

func _take_badge() -> void:
	_gs().set_flag("badge_87")
	_player.show_message("Um crachá antigo da Meridian. Vesper, número 87. A fotografia é de um homem igual a ti.", 5.0)

# ---------------------------------------------------------------- a olhar de volta, o fim da praça e o Ledger

func _process(delta: float) -> void:
	if ending != "":
		return
	_check -= delta
	if _check <= 0.0:
		_check = 0.1
		_places(0.1)

func _places(delta: float) -> void:
	var p := _player.global_position
	if not _has("a3_shift") or _working:
		if p.z > 63.0 and not _level._busy and not _working:
			_level.move_to(get_node("../PlazaBack"), func() -> void: _player.show_message("Altifalante: Operador 412, o seu turno ainda não acabou.", 4.0))
		return
	if p.z > 68.6 and absf(p.x) < 5.0:
		_leave()
		return
	# a primeira vez que se passa no corredor, e outra vez no átrio, o tempo dá um passo atrás
	if not _rewound and _has("a3_told") and p.z < -14.2 and p.z > -16.8 and p.x > 4.0 and not _watcher.busy:
		_rewound = true
		_watcher.rewind("Já passaste por aqui. Ela já disse isto.")
	if not _ordered and _has("a3_sync") and p.z > -12.0 and p.z < -3.0 and absf(p.x) < 6.0 and not _watcher.busy and not _level._speech_on:
		_ordered = true
		_watcher.command()
	_look_back(delta, p)

## Olhar muito tempo para a câmara, ou não fazer nada, é a única coisa que não está no guião.
func _look_back(delta: float, p: Vector3) -> void:
	if not STATION.has_point(p):
		_gaze = 0.0
		return
	var cam: Camera3D = _player.camera
	var eye: Node3D = _node("Station/Eye")
	var to := eye.global_position + Vector3(0, -0.1, 0.0) - cam.global_position
	if -cam.global_basis.z.dot(to.normalized()) > 0.985:
		var was := _gaze
		_gaze += delta
		_watcher.spike = maxf(_watcher.spike, minf(_gaze / GAZE_TIME, 1.0) * 0.8)
		if was < 3.0 and _gaze >= 3.0:
			_player.show_message("(A câmara deixou de se mexer. Está à espera.)", 3.0)
		elif was < 6.0 and _gaze >= 6.0:
			_player.show_message("(Alguém, do outro lado, está sentado como tu.)", 3.0)
	else:
		_gaze = maxf(_gaze - delta * 2.0, 0.0)
	if _gaze > (GAZE_TIME_REMEMBER if _wish() == "lembrar" else GAZE_TIME) or _watcher.still_time() > STILL_TIME:
		_end("observador")

func _open_root() -> void:
	if ending != "":
		return
	if not _has("took_pigeon"): # não dar pista nenhuma do que falta
		_player.show_message("L1. Não tem puxador, nem dobradiças, nem fechadura. Está quente.", 4.5)
		return
	ending = "fusao"
	_watcher.enabled = false
	_level.held += 1
	_player.show_message("(Dentro do teu casaco, qualquer coisa se mexe.)", 3.4)
	await get_tree().create_timer(2.6).timeout
	_node("Ledger/DoorL1").open()
	_watcher.spike = 1.0
	await get_tree().create_timer(2.6).timeout
	_level.travel("res://scenes/act3/raiz.tscn")

func _end(which: String) -> void:
	if ending != "" or _working:
		return
	ending = which
	_watcher.enabled = false
	_watcher.busy = true
	_level.held += 1
	Ending.play(self, which)
