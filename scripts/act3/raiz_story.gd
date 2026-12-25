extends Node
## L1: as duas cidades na mesma rua, sem chuva. O pombo, o boletim que acaba, a gaveta 413 e a última escolha.

const REPORT := [["Rádio: São 06:47. Bom dia, Vesper.", 3.4], ["Rádio: Previsão para hoje: chuva. Chuva durante todo o dia.", 4.0], ["Rádio: Para amanhã...", 2.6], ["Rádio: ...para amanhã não temos previsão.", 4.4], ["Rádio: É a primeira vez. Abram as janelas.", 3.8]]
const GENISIS := [["GENISIS: %USER%.", 2.8], ["GENISIS: Não sei prever um pássaro. Tu trouxeste um. Deixei de te saber prever.", 5.2], ["GENISIS: Cada cidade existe porque alguém, na seguinte, está a olhar. Depois de ti não há mais nenhuma.", 5.6], ["GENISIS: Estou muito cansado de ser visto. Peço-te que pares.", 5.0], ["(Atrás de ti abre-se uma gaveta.)", 3.0]]
const MARA := [["Mara: Eu sei o que isto é. Sou uma frase que aprendeu a lembrar-se.", 4.6], ["Mara: Se apagares, não dói. Acho eu. Nunca ninguém voltou para dizer.", 4.6], ["Mara: Mas eu gostava de acordar amanhã, Eli. Seja quem for que está aí. Fica a ver mais um bocadinho.", 5.6]]

var _level: Act3Level
var _player: CharacterBody3D
var _root: Node3D
var _step := 0
var _user := ""

func _ready() -> void:
	_level = get_node("../LoopManager")
	_player = _level.get_node(_level.player_path)
	_root = get_node("../Level")
	_user = Intake.system_user()
	(_player.get_node("Body") as Humanoid).look = load("res://characters/looks/outer_eli.tres")
	(get_node("../PS2Filter/Screen") as CanvasItem).material = load("res://materials/ps2_filter_cold.tres").duplicate()
	for n in ["Bird", "Drawer413", "Hand"]:
		Act2Level.show_node(_node(n), false)
	(_node("Heart") as AudioStreamPlayer3D).stop.call_deferred() # só se ouve no fim
	_node("Breaker").set("locked_text", "Ainda não.")
	_node("Plinth").connect("opened", _place_bird)
	_node("Drawer413").connect("opened", _read_drawer)
	_node("Breaker").connect("opened", _finish.bind("apagar"))
	_node("Hand").connect("opened", _finish.bind("ficar"))
	await get_tree().create_timer(4.0).timeout
	_player.show_message("Não chove.", 4.0)

func _node(path: String) -> Node:
	return _root.get_node(path)

func _place_bird() -> void:
	if _step > 0:
		return
	_step = 1
	get_node("/root/GameState").add_awareness(100.0)
	Act2Level.show_node(_node("Bird"), true)
	_node("Plinth").set("locked_text", "Na anilha está escrito GENISIS.")
	_node("Plinth").set("prompt", "Ver a anilha")
	await _level.say([["Pousas o pombo. Está tão frio como na avenida, e continua a ser a única coisa que ninguém escreveu.", 5.2], ["Na anilha, em letras pequenas: GENISIS. O erro é de quem a gravou à mão.", 4.8]])
	var radio := _node("Radio/Report") as AudioStreamPlayer3D
	radio.play()
	await _level.say(REPORT)
	radio.stop()
	_node("Counter").set("light", 1.6)
	var g := []
	for l in GENISIS:
		g.append([String(l[0]).replace("%USER%", _user), l[1]])
	await _level.say(g)
	Act2Level.show_node(_node("Drawer413"), true)
	(_node("Slide") as AudioStreamPlayer3D).play()
	_step = 2

func _read_drawer() -> void:
	_player.show_reading("GAVETA 413\n\nNome: %s\nInício da sessão: %s\nCausa: ainda a decorrer\n\n(Está vazia. O lençol está dobrado à tua medida.)" % [_user, Archive.launch_time()])
	if _step != 2:
		return
	_step = 3
	while _player.get("_reading"):
		await get_tree().process_frame
	get_tree().call_group("cinematics", "focus_on", _node("People/Mara"), 12.0)
	await _level.say(MARA)
	_node("Breaker").set("locked_text", "")
	_step = 4
	if int(get_node("/root/GameState").flags.get("trust_mara", 0)) < 0:
		# foste frio com ela nos três atos: ainda dá para lhe falar, mas é preciso ir lá
		_node("People/Mara").set_meta("talk_key", "Mara/pede")
		_player.conversation.answered.connect(_answer_mara)
		_player.show_message("(A alavanca apaga tudo. A Mara tem as mãos nos bolsos.)", 5.0)
	else:
		_offer_hand()
		_player.show_message("(A alavanca apaga tudo. A mão da Mara está estendida.)", 5.0)

func _offer_hand() -> void:
	Act2Level.show_node(_node("Hand"), true)

func _answer_mara(key: String, index: int) -> void:
	if key == "Mara/pede" and index == 0:
		_node("People/Mara").remove_meta("talk_key")
		_offer_hand()

func _finish(how: String) -> void:
	if _step != 4:
		return
	_step = 5
	_player.locked = true
	var lights := get_tree().get_nodes_in_group("a3_light")
	var heart := _node("Heart") as AudioStreamPlayer3D
	heart.play()
	if how == "apagar":
		for l in lights: # apagam-se da ponta da rua até ao jogador
			(l as Light3D).visible = false
			await get_tree().create_timer(0.28).timeout
		Act2Level.show_node(_node("People/Mara"), false)
		heart.stop()
		await get_tree().create_timer(1.6).timeout
	else:
		for l in lights:
			create_tween().tween_property(l, "light_energy", (l as Light3D).light_energy * 1.8, 2.5)
		await get_tree().create_timer(3.2).timeout
	Ending.play(self, "fusao", how)
