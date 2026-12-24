extends SceneTree
## Põe os funcionários no escritório da Meridian. Corre depois de office.gd sobre scenes/main.tscn (idempotente).
## Coordenadas no espaço do escritório: x ao longo da rua, z negativo para dentro, pisos de 3.4 m.
const Worker := preload("res://scripts/office/worker.gd")
const A := Worker.Activity
const H := Worker.Held
const FLOOR := 0.015
const FH := 3.4
const SEAT_CHAIR := 0.5
const SEAT_SOFA := 0.39
const SEAT_ARMCHAIR := 0.51
const SEAT_CAFE := 0.455
const SEAT_THEATRE := 0.48

var scene: Node
var office: Node3D
var people: Node3D
var packed: PackedScene
var count := 0

func y(k: int) -> float:
	return k * FH + FLOOR

## Transformação de um nó no espaço do escritório (a cena ainda não está na árvore).
func in_office(n: Node3D) -> Transform3D:
	var t := n.transform
	var p := n.get_parent() as Node3D
	while p and p != office:
		t = p.transform * t
		p = p.get_parent() as Node3D
	return t

## Assento mais próximo de um ponto, para o funcionário ficar com a rotação real da cadeira.
func seat(kind: String, pos: Vector3) -> Transform3D:
	var best: Node3D = null
	var dist := 0.6
	for n in office.find_children("*", "Node3D", true, false):
		if n.scene_file_path.get_file() == kind + ".tscn":
			var d := in_office(n).origin.distance_to(pos)
			if d < dist:
				dist = d
				best = n
	assert(best != null, "sem %s em %s" % [kind, pos])
	return in_office(best)

func add(name_: String, look: String, activity: int, pos: Vector3, yaw: float, props := {}) -> Node3D:
	var w: Node3D = packed.instantiate()
	w.name = name_
	people.add_child(w)
	w.owner = scene
	w.position = pos
	w.rotation.y = yaw
	w.set("look", load("res://characters/looks/office_%s.tres" % look))
	w.set("activity", activity)
	w.set("seed_offset", snappedf(count * 1.37, 0.01))
	count += 1
	for k in props:
		if k == "look_at": # ponto no espaço do escritório
			w.set("look_point", w.transform.affine_inverse() * (props[k] as Vector3))
		elif k == "work_at":
			w.set("work_point", w.transform.affine_inverse() * (props[k] as Vector3))
		elif k in ["lines", "lines_loop_2", "lines_loop_3"]:
			var a: Array[String] = []
			a.assign(props[k])
			w.set(k, a)
		else:
			w.set(k, props[k])
	return w

## Senta alguém numa cadeira, mesa de café ou poltrona já existente. back = o assento abre para +Z (sofás).
func sit(name_: String, look: String, activity: int, kind: String, near: Vector3, height: float, props := {}, side := 0.0) -> Node3D:
	var t := seat(kind, near)
	var sofa := kind in ["sofa", "armchair"]
	var yaw := t.basis.get_euler().y + (PI if sofa else 0.0)
	var pos := t * Vector3(side, 0, 0)
	pos.y = snappedf(pos.y, FH) + FLOOR
	props["seat_height"] = height
	return add(name_, look, activity, pos, yaw, props)

func ground() -> void:
	sit("Receptionist", "female_02", A.PHONE, "office_chair", Vector3(4.2, 0, -3.5), SEAT_CHAIR, {
		"held": H.PHONE, "who": "Rececionista", "look_point": Vector3(-0.6, 1.3, -3.0), "work_point": Vector3(0, 0.8, -0.42),
		"lines": ["Meridian Records, bom dia. Um momento, por favor.", "Marsh, está atrasado. Como sempre, à mesma hora."],
		"lines_loop_2": ["Meridian Records, bom dia. Um momento... Não, ele acabou de entrar.", "Já assinou a entrada de hoje, senhor Marsh. Está aqui. É a sua letra."],
		"lines_loop_3": ["Sim. Está mesmo à minha frente. ...Não, ainda não percebeu."]})
	sit("Visitor", "male_05", A.LOUNGE, "sofa", Vector3(-5.6, 0, -3.6), SEAT_SOFA, {
		"held": H.PAPER, "who": "Visitante",
		"lines": ["Venho levantar uma memória. Disseram-me para esperar aqui.", "Só não me lembro de qual."],
		"lines_loop_2": ["Estou à espera há... Que horas são? 06:47?"],
		"lines_loop_3": ["Já me chamaram. Várias vezes. Quando entro, estou outra vez aqui sentado."]}, 0.4)

	# postos de trabalho: a secretária 3 fica vazia, é a do Eli
	var typists := {
		0: ["male_01", "Colega", ["Tenho quarenta caixas para catalogar antes das oito.", "Se vires um GENISIS mal escrito, não corrijas. É assim que vem."],
			["Esta ficha já passou por mim. Tenho a certeza."], ["Não pares de andar. Quando paras, eles param todos."]],
		1: ["female_01", "Colega", ["Bom dia, Eli. A tua secretária é a de trás.", "Dormiste mal? Tens cara de quem dormiu trezentas vezes."],
			["Bom dia, Eli. ...Eu já tinha dito bom dia, não tinha?"], ["Estou a escrever o que tu fazes. Agora escrevi que paraste a ler isto."]],
		2: ["female_03", "Colega", ["Shh. Estou a transcrever um aniversário.", "Alguém pagou para se esquecer disto. Imagina."],
			["O aniversário de ontem. É o mesmo. Até a vela que não apaga."], ["O nome na ficha é Marsh. Mas deve ser outro Marsh."]],
		4: ["male_07", "Colega", ["O sistema está lento. É da chuva.", "Reiniciei o terminal. Diz que são 06:47."],
			["O terminal diz que já entreguei isto. Quatrocentas e onze vezes."], ["412. Quatrocentos e doze. Quatrocentos e doze."]],
		5: ["female_06", "Colega", ["Faltam-me três pastas do Bloco 14.", "O supervisor disse para não perguntarmos pelo Bloco 14."],
			["As pastas do Bloco 14 apareceram. Estão vazias, mas apareceram."], ["No Bloco 14 só mora uma pessoa, Eli."]],
	}
	for i in typists:
		var desk: Node3D = office.get_node("OpenSpace/Workstation%d" % i)
		var chair: Node3D
		var keyboard: Node3D
		for c in desk.get_children():
			match c.scene_file_path.get_file():
				"office_chair.tscn": chair = c
				"keyboard.tscn": keyboard = c
		# quem está a trabalhar tem a cadeira direita e perto do teclado
		chair.position = Vector3(keyboard.position.x, 0, 0.63)
		chair.rotation.y = 0.0
		var t := in_office(chair)
		var d: Array = typists[i]
		add("Typist%d" % i, d[0], A.TYPE, Vector3(t.origin.x, FLOOR, t.origin.z), t.basis.get_euler().y, {
			"seat_height": SEAT_CHAIR, "who": d[1], "lines": d[2], "lines_loop_2": d[3], "lines_loop_3": d[4],
			"work_at": in_office(keyboard).origin + Vector3(0, 0.02, 0), "look_at": in_office(desk) * Vector3(-0.2, 1.0, -0.1)})

	# conversa junto ao bebedouro
	add("CoolerA", "male_03", A.CHAT, Vector3(-7.45, FLOOR, -5.55), _facing(Vector3(-7.45, 0, -5.55), Vector3(-7.2, 0, -6.75)), {
		"talk_group": "cooler", "held": H.MUG, "who": "Colega",
		"lines": ["Ouviste o trovão? Parece sempre o mesmo.", "Trinta e oito segundos. Contei."],
		"lines_loop_2": ["Trinta e oito segundos outra vez. Ninguém acha estranho?"],
		"lines_loop_3": ["Paramos de contar quando tu chegas. É a regra."]})
	add("CoolerB", "female_04", A.CHAT, Vector3(-7.2, FLOOR, -6.75), _facing(Vector3(-7.2, 0, -6.75), Vector3(-7.45, 0, -5.55)), {
		"talk_group": "cooler", "who": "Colega",
		"lines": ["O do turno da noite nunca foi para casa, sabias?", "Deixaram-lhe o casaco na cadeira."],
		"lines_loop_2": ["Estávamos a falar de ti. Ou de alguém com a tua cara."],
		"lines_loop_3": ["O casaco na cadeira é teu, Eli."]})

	add("Archivist", "male_06", A.FILE, Vector3(-2.6, FLOOR, -14.82), 0.0, {
		"who": "Arquivista", "work_point": Vector3(0, 1.02, -0.47),
		"lines": ["M de Marsh... Marsh, Marsh, Marsh. Temos muitos.", "O Ledger guarda tudo. Nós só arrumamos."],
		"lines_loop_2": ["Estas pastas têm todas o mesmo nome e datas diferentes."],
		"lines_loop_3": ["A 412 ainda está aberta. As outras já têm data de fecho."]})
	add("RunnerGround", "female_05", A.WALK, Vector3(1.75, FLOOR, -14.0), 0.0, {
		"held": H.FOLDER, "who": "Colega", "wait_time": 6.0,
		"route": PackedVector3Array([Vector3(1.75, FLOOR, -14.0), Vector3(1.75, FLOOR, -5.72), Vector3(-1.7, FLOOR, -5.72), Vector3(-1.7, FLOOR, -14.2)]),
		"lines": ["Com licença. Isto tem de estar no segundo piso às oito."],
		"lines_loop_2": ["Com licença. ...Tu não estavas já ali?"],
		"lines_loop_3": ["Já levei esta pasta. Continuo a levá-la."]})

	# gabinete: o supervisor Aurel
	var chair := _node_at("office_chair", Vector3(6.0, 0, -8.4))
	chair.position = Vector3(6.1, 0, -8.36)
	sit("Supervisor", "supervisor", A.TYPE, "office_chair", Vector3(6.1, 0, -8.36), SEAT_CHAIR, {
		"who": "Supervisor Aurel", "work_at": Vector3(6.15, 0.785, -7.78), "look_at": Vector3(6.2, 1.0, -7.4),
		"lines": ["Bom dia, senhor Marsh. A sua produtividade está dentro do esperado.", "Enquanto alguém estiver a ver, está tudo bem.", "Feche a porta quando sair, por favor."],
		"lines_loop_2": ["Bom dia, senhor Marsh. ...Bom dia, senhor Marsh. Desculpe. Li a mesma linha."],
		"lines_loop_3": ["O meu despertador também toca às 06:47. Não comente isto com os colegas."]})

	# sala de reuniões do rés do chão
	add("SpeakerGround", "female_02", A.PRESENT, Vector3(7.75, FLOOR, -11.45), PI / 2, {
		"talk_group": "ground", "who": "Chefe de equipa", "work_point": Vector3(0.5, 1.45, 0.25), "look_at": Vector3(5.0, 1.15, -12.6),
		"lines": ["Está atrasado, Marsh. Sente-se, estamos no diapositivo doze.", "Doze. Ficamos sempre no doze."],
		"lines_loop_2": ["Pode sentar-se. Guardámos o lugar do costume."],
		"lines_loop_3": ["Ponto único da agenda: o senhor."]})
	var g := [["male_04", Vector3(4.55, 0, -11.3)], ["female_01", Vector3(4.55, 0, -12.5)], ["male_02", Vector3(4.55, 0, -13.7)], ["female_03", Vector3(6.45, 0, -13.7)], ["male_01", Vector3(5.5, 0, -14.75)]]
	for i in g.size():
		sit("MeetingGround%d" % i, g[i][0], A.MEETING, "office_chair", g[i][1], SEAT_CHAIR, {
			"talk_group": "ground", "who": "Colega", "work_point": Vector3(0, 0.8, -0.35), "look_point": Vector3(0, 1.15, -1.6),
			"lines": [["Está em reunião.", "Fala baixo, estão a apresentar.", "Estou a apontar tudo.", "Isto podia ter sido um memorando.", "Ainda falta muito?"][i]],
			"lines_loop_3": ["..."]})

func first_floor() -> void:
	var k := 1
	var Y := k * FH
	var tv := Vector3(-3.6, Y + 1.0, -1.0)
	sit("LoungeSofaA", "male_07", A.LOUNGE, "sofa", Vector3(-3.6, Y, -5.4), SEAT_SOFA, {
		"held": H.MUG, "who": "Colega", "look_at": tv, "talk_group": "lounge",
		"lines": ["Pausa de dez minutos. Já vai em quarenta.", "O café daqui sabe a ontem."],
		"lines_loop_2": ["Esta parte do programa já deu, não deu?"], "lines_loop_3": ["Senta-te. Dá sempre a mesma coisa."]}, 0.45)
	sit("LoungeSofaB", "female_04", A.LOUNGE, "sofa", Vector3(-3.6, Y, -5.4), SEAT_SOFA, {
		"held": H.PAPER, "who": "Colega", "look_at": tv, "talk_group": "lounge",
		"lines": ["O jornal diz que amanhã chove.", "Também dizia ontem. Com as mesmas palavras."],
		"lines_loop_2": ["Olha a data do jornal. Não tem."], "lines_loop_3": ["Vens na página sete. Não leias."]}, -0.45)
	sit("LoungeArmchair", "male_03", A.LOUNGE, "armchair", Vector3(-5.6, Y, -3.9), SEAT_ARMCHAIR, {
		"held": H.MUG, "who": "Colega", "look_at": tv, "talk_group": "lounge",
		"lines": ["Dizem que há câmaras no lounge. Eu até durmo melhor."],
		"lines_loop_2": ["Enquanto alguém estiver a ver... como é que era o resto?"], "lines_loop_3": ["Está tudo bem. Está tudo bem. Está tudo bem."]})
	sit("LoungeAsleep", "male_05", A.AUDIENCE, "sofa", Vector3(-1.0, Y, -9.2), SEAT_SOFA, {
		"who": "Colega a dormir", "look_point": Vector3(0, 0.9, -1.4), "seed_offset": 0.1,
		"lines": ["Zzz... só mais cinco minutos...", "...ainda são 06:47..."],
		"lines_loop_3": ["...não acordes... se acordas, começa outra vez..."]}, -0.35)
	add("CoffeeMachine", "female_06", A.COFFEE, Vector3(7.35, Y + FLOOR, -1.0), -PI / 2 - 0.25, {
		"held": H.MUG, "who": "Colega", "look_point": Vector3(0, 1.15, -1.0),
		"lines": ["A máquina só dá café. Carregues no que carregares.", "Queres? Este já está frio. Saiu frio."],
		"lines_loop_2": ["Este é o meu primeiro café. Acho eu."], "lines_loop_3": ["A chávena nunca fica vazia. Repara."]})
	var kt := Vector3(4.6, Y, -3.4)
	for i in [0, 2]:
		var ang: float = i * PI / 2 + 0.4
		sit("Kitchen%d" % i, ["male_01", "", "female_03"][i], A.CHAT, "cafe_chair", kt + Vector3(sin(ang), 0, cos(ang)) * 0.75, SEAT_CAFE, {
			"held": H.MUG, "who": "Colega", "talk_group": "kitchen", "work_point": Vector3(0, 0.79, -0.36),
			"lines": [["Quem é que levou o meu almoço? Tinha nome.", "Tinha o nome do Eli, agora que penso nisso."], [], ["Sonhei que trabalhava aqui.", "Depois acordei e vim trabalhar."]][i],
			"lines_loop_2": [["O meu almoço apareceu. Já comido."], [], ["Sonhei outra vez com isto. Tu entravas por ali."]][i],
			"lines_loop_3": [["Come connosco. Há sempre um lugar a mais."], [], ["Agora é a parte em que te vais embora."]][i]})
	sit("CafeWriter", "male_02", A.MEETING, "cafe_chair", Vector3(-2.2, Y, -13.4) + Vector3(0, 0, 0.75), SEAT_CAFE, {
		"who": "Colega", "work_point": Vector3(0, 0.79, -0.36), "look_point": Vector3(0, 0.8, -0.8),
		"lines": ["Estou a escrever à minha mulher. Não me lembro da morada."],
		"lines_loop_2": ["Estou a escrever à minha mulher. Não me lembro do nome."], "lines_loop_3": ["Estou a escrever. Já não sei a quem."]})
	add("RunnerLounge", "female_01", A.WALK, Vector3(-6.6, Y + FLOOR, -10.4), 0.0, {
		"held": H.MUG, "who": "Colega", "wait_time": 8.0,
		"route": PackedVector3Array([Vector3(-6.6, Y + FLOOR, -10.4), Vector3(-6.6, Y + FLOOR, -6.95), Vector3(0.65, Y + FLOOR, -6.95), Vector3(0.65, Y + FLOOR, -12.2)]),
		"lines": ["Vou só esticar as pernas."], "lines_loop_2": ["Vou só esticar as pernas. ...Outra vez."], "lines_loop_3": ["Não encontro as escadas para baixo."]})

func second_floor() -> void:
	var k := 2
	var Y := k * FH
	# sala 2A: reunião com apresentação
	add("Speaker2A", "male_04", A.PRESENT, Vector3(-7.75, Y + FLOOR, -4.15), -PI / 2, {
		"talk_group": "room2a", "who": "Arquivista-chefe", "work_point": Vector3(0.5, 1.45, 0.25), "look_at": Vector3(-4.3, Y + 1.15, -3.1),
		"lines": ["Como podem ver no esquema, o esquecimento é linear.", "Perguntas? Não? Então volto ao início."],
		"lines_loop_2": ["Como podem ver no esquema... já podem ver no esquema."], "lines_loop_3": ["O círculo no quadro é o senhor. Os riscos também."]})
	var a := [["female_05", Vector3(-5.5, Y, -2.25)], ["male_01", Vector3(-3.1, Y, -2.25)], ["female_06", Vector3(-4.3, Y, -3.95)], ["male_06", Vector3(-5.5, Y, -3.95)]]
	for i in a.size():
		sit("Meeting2A%d" % i, a[i][0], A.MEETING, "office_chair", a[i][1], SEAT_CHAIR, {
			"talk_group": "room2a", "who": "Colega", "work_point": Vector3(0, 0.8, -0.35), "look_point": Vector3(0, 1.15, -1.6),
			"lines": [["Podes fechar a porta?", "Aponta: esquecimento linear.", "Eu faço as atas.", "Concordo com o que ele vai dizer."][i]],
			"lines_loop_3": [["Podes fechar a porta? Por fora.", "Já apontei isto noutra folha.", "As atas já estavam escritas quando cheguei.", "Concordo. Concordo. Concordo."][i]]})
	# sala 2B: ninguém fala, estão todos a ver o mesmo monitor
	var monitor := Vector3(4.3, Y + 1.0, -3.4)
	var b := [["female_02", Vector3(3.1, Y, -3.95)], ["male_03", Vector3(4.3, Y, -3.95)], ["female_04", Vector3(5.5, Y, -3.95)], ["male_07", Vector3(6.4, Y, -3.1)]]
	for i in b.size():
		sit("Watcher%d" % i, b[i][0], A.AUDIENCE, "office_chair", b[i][1], SEAT_CHAIR, {
			"who": "Colega", "look_at": monitor, "seed_offset": 0.0,
			"lines": [["Estamos a ver.", "Alguém tem de estar a ver.", "Shh.", "Ele ainda não olhou para cima."][i]],
			"lines_loop_2": [["Ele voltou a entrar no edifício.", "Vai falar com quatro pessoas. Esta é a segunda.", "Shh.", "Está a olhar para cima agora."][i]],
			"lines_loop_3": [["És mais alto no ecrã."  , "412.", "Shh.", "Diz olá à câmara, Eli."][i]]})
	# corredor
	add("CorridorPhone", "male_02", A.PHONE, Vector3(6.9, Y + FLOOR, -7.35), 0.35, {
		"held": H.PHONE, "who": "Colega", "look_point": Vector3(-0.8, 1.5, -2.0),
		"lines": ["Sim. Sim. Não. Sim. ...Desculpa, estou numa chamada."],
		"lines_loop_2": ["Não está ninguém do outro lado. Só chuva."], "lines_loop_3": ["É para ti. É a tua voz."]})
	add("PosterReader", "male_05", A.READ, Vector3(2.0, Y + FLOOR, -7.0), 0.0, {
		"held": H.PAPER, "who": "Colega", "look_point": Vector3(0, 1.6, -1.0),
		"lines": ["Estou a rever o cartaz. Falta uma letra, mas não encontro qual."],
		"lines_loop_2": ["Hoje o cartaz está certo. É isso que me preocupa."], "lines_loop_3": ["A cara do cartaz mudou. Agora é a tua."]})
	add("RunnerTop", "female_03", A.WALK, Vector3(-6.7, Y + FLOOR, -10.4), 0.0, {
		"held": H.FOLDER, "who": "Colega", "wait_time": 5.0,
		"route": PackedVector3Array([Vector3(-6.7, Y + FLOOR, -10.4), Vector3(-6.7, Y + FLOOR, -6.45), Vector3(5.6, Y + FLOOR, -6.45)]),
		"lines": ["A sala 2B está ocupada. Está sempre ocupada."],
		"lines_loop_2": ["Não entres na 2B."], "lines_loop_3": ["Entraste na 2B, não entraste?"]})
	# auditório: filas viradas para o ecrã (+x); lugar = desvio ao longo da fila
	var screen := Vector3(8.35, Y + 1.85, -11.9)
	add("Lecturer", "female_05", A.PRESENT, Vector3(7.82, Y + FLOOR, -14.5), PI / 2, {
		"talk_group": "auditorium", "who": "Oradora", "work_point": Vector3.ZERO, "look_at": Vector3(1.0, Y + 1.1, -11.9),
		"lines": ["A memória é um recurso. E os recursos gerem-se.", "Próximo diapositivo. ...Próximo diapositivo."],
		"lines_loop_2": ["Esta sessão está gravada. Todas as sessões estão gravadas."], "lines_loop_3": ["Uma salva de palmas para a iteração 412."]})
	var s := [["male_06", 0, -10.3, 0.3], ["female_01", 1, -13.5, 0.9], ["male_01", 1, -10.3, -0.3], ["female_06", 2, -10.3, 0.9], ["male_03", 3, -13.5, 0.3], ["female_04", 4, -10.3, -0.9], ["male_02", 4, -13.5, -0.3]]
	for i in s.size():
		var x: float = -2.6 + s[i][1] * 1.15
		sit("Audience%d" % i, s[i][0], A.AUDIENCE, "theatre_row", Vector3(x, Y, s[i][2]), SEAT_THEATRE, {
			"who": "Colega", "look_at": screen,
			"lines": [["Shh.", "Já começou.", "Este é o meu diapositivo preferido.", "Zzz...", "Isto é obrigatório?", "Baixa-te, não vejo.", "Já vi esta apresentação. Gosto do fim."][i]],
			"lines_loop_3": [["Shh.", "Nunca acabou.", "Agora aparece a tua rua.", "Não há fim."][i % 4]]}, s[i][3])

func _facing(from: Vector3, to: Vector3) -> float:
	var d := to - from
	return atan2(-d.x, -d.z)

func _node_at(kind: String, pos: Vector3) -> Node3D:
	for n in office.find_children("*", "Node3D", true, false):
		if n.scene_file_path.get_file() == kind + ".tscn" and in_office(n).origin.distance_to(pos) < 0.3:
			return n
	return null

func phones() -> void:
	for p in [["PhoneOpenSpace", Vector3(-4.0, 0.9, -13.0), 25.0], ["PhoneUpstairs", Vector3(4.3, 2 * FH + 0.9, -3.1), 62.0]]:
		var a := AudioStreamPlayer3D.new()
		a.name = p[0]
		a.stream = load("res://audio/office/phone_ring.wav")
		a.volume_db = -16.0
		a.unit_size = 3.0
		a.max_distance = 22.0
		a.attenuation_filter_cutoff_hz = 2500.0
		a.set_script(load("res://scripts/office/distant_phone.gd"))
		a.set("first_ring", p[2])
		people.add_child(a)
		a.owner = scene
		a.position = p[1]

func _initialize() -> void:
	packed = load("res://scenes/characters/office_worker.tscn")
	scene = load("res://scenes/main.tscn").instantiate()
	office = scene.get_node("Level/Street/MeridianOffice")
	if office.has_node("People"):
		office.get_node("People").free()
	people = Node3D.new()
	people.name = "People"
	office.add_child(people)
	people.owner = scene
	ground()
	first_floor()
	second_floor()
	phones()
	var ps := PackedScene.new()
	ps.pack(scene)
	print("people ", count, " ", ResourceSaver.save(ps, "res://scenes/main.tscn"))
	quit()
