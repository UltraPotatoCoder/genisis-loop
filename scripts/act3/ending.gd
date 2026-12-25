class_name Ending
extends CanvasLayer
## Os sete finais. Cada um é um ecrã preto com falas, um truque próprio e um título; fica registado no Archive
## e devolve o jogador ao menu (ou, na Conformidade, à cama das 06:47).

const MENU := "res://scenes/menu/main_menu.tscn"
const VESPER := "res://scenes/main.tscn"
const PAPER := Color(0.86, 0.89, 0.89)
const RED := Color(0.86, 0.24, 0.2)

const TITLES := {
	"conformidade": ["CONFORMIDADE", "O turno acabou. O turno começa."],
	"fuga": ["FUGA", "Havia outra cidade. Há sempre outra cidade."],
	"substituicao": ["SUBSTITUIÇÃO", "A cadeira ainda estava quente."],
	"apagamento": ["APAGAMENTO", "Não ficou nada por guardar."],
	"observador": ["O OBSERVADOR", "Enquanto alguém estiver a ver."],
	"fusao": ["FUSÃO", "L0: sem observador."],
	"segredo": ["AS DOZE NOTAS", "A letra é a tua."],
}
const SPEECH := {
	"conformidade": [["Deitas-te na cama 412.", 2.8], ["O lençol tem a tua forma.", 2.8], ["Lá em baixo, um rádio liga-se sozinho.", 3.2]],
	"substituicao": [["Sentas-te. A cadeira ajusta-se antes de tu te ajeitares.", 3.6], ["À tua frente há um guião. Reconheces a letra.", 3.4], ["No ecrã, um homem abre os olhos às 06:47.", 3.4], ["Carregas no botão. Ouves a tua voz sair lá em baixo.", 3.6], ["«Bom dia, Eli. Não olhe já para trás.»", 4.0], ["Vira-se uma página.", 2.6]],
	"fusao_apagar": [["As janelas apagam-se por ordem. As de Vesper. As da Cidade Exterior.", 4.4], ["Quatrocentos e doze homens param de acordar às 06:47.", 4.2], ["A Mara é a última. Não diz nada. Acena, como se faz a quem vai só até à esquina.", 5.0], ["(Silêncio. Não chove em lado nenhum.)", 4.0], ["Agora podes levantar-te.", 3.6]],
	"fusao_ficar": [["A mão dela está quente. Nunca tinhas reparado que as tuas também.", 4.8], ["As duas cidades acendem-se ao mesmo tempo. Uma cheira a café, a outra a pedra molhada.", 4.8], ["São 06:48.", 3.2], ["Mara: Ficaste.", 2.8], ["Mara: Então amanhã há amanhã. Enquanto puderes.", 4.2]],
	"segredo": [["As doze notas, postas umas em cima das outras, fazem uma carta só.", 4.2], ["«Mara,", 1.8], ["Se leste isto por esta ordem, é porque nenhum de nós conseguiu parar de procurar.", 4.8], ["Guardei a única memória a que não sobrevivi. Escondi-a em doze sítios, para nunca a ter inteira.", 5.2],
		["Não te vou dizer qual das cidades é a verdadeira. Escrevi esta carta nas duas.", 4.8], ["Se alguém te bater à porta com a minha cara, dá-lhe café. Ele também não sabe.", 4.8], ["- E.»", 2.4], ["Viras a folha. No verso, na mesma letra, está a data de amanhã.", 4.4]],
}

var id := ""
var variant := "" ## a Fusão tem duas saídas: apagar ou ficar
var _bg: ColorRect
var _text: Label
var _title: Label
var _small: Label
var _stage: Control
var speed := 1.0 ## os testes passam os finais mais depressa

## Começa um final por cima do nível atual. O jogador fica parado.
static func play(from: Node, which: String, how := "") -> Ending:
	var e := Ending.new()
	e.variant = how
	e.id = which
	e.name = "Ending"
	var p := from.get_tree().get_first_node_in_group("player")
	if p:
		p.set("locked", true)
	from.get_tree().current_scene.add_child(e)
	return e

func _ready() -> void:
	layer = 40
	process_mode = Node.PROCESS_MODE_ALWAYS
	_bg = ColorRect.new()
	_bg.color = Color.BLACK
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	_bg.modulate.a = 0.0
	add_child(_bg)
	_stage = Control.new()
	_stage.set_anchors_preset(Control.PRESET_FULL_RECT)
	_stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_stage)
	_text = _label(preload("res://fonts/LiberationSerif-Italic.ttf"), 28, PAPER, 0)
	_title = _label(preload("res://fonts/LiberationSans-Bold.ttf"), 54, RED, -46)
	_small = _label(preload("res://fonts/LiberationSerif-Italic.ttf"), 24, PAPER, 34)
	_run()

func _label(font: Font, size: int, color: Color, y: float) -> Label:
	var l := Label.new()
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.set_anchors_preset(Control.PRESET_HCENTER_WIDE)
	l.offset_left = 140
	l.offset_right = -140
	l.offset_top = y - 60
	l.offset_bottom = y + 60
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	return l

func _wait(s: float) -> void:
	await get_tree().create_timer(s / speed).timeout

func _black(seconds: float) -> void:
	create_tween().tween_property(_bg, "modulate:a", 1.0, seconds / speed)
	await _wait(seconds)

func _lines(list: Array) -> void:
	for l in list:
		_text.text = l[0]
		_text.modulate.a = 0.0
		create_tween().tween_property(_text, "modulate:a", 1.0, 0.5 / speed)
		await _wait(l[1])
	_text.text = ""

func _sound(file: String, db := -4.0) -> AudioStreamPlayer:
	var s := AudioStreamPlayer.new()
	s.stream = load("res://audio/%s.wav" % file)
	s.volume_db = db
	add_child(s)
	s.play()
	return s

func _run() -> void:
	match id:
		"fuga":
			await _escape()
		"apagamento":
			await _erase()
		"observador":
			await _observer()
		_:
			await _black(2.0)
			await _lines(SPEECH.get(id + ("_" + variant if variant != "" else ""), []))
	Archive.add_ending(id)
	if id == "conformidade":
		await _continue()
		return
	await _credits()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file(MENU)

func _credits() -> void:
	_title.text = TITLES[id][0]
	_small.text = TITLES[id][1] if variant != "ficar" else "L0: um observador."
	await _wait(4.5)
	_small.text = "Final %d de %d" % [Archive.endings(), Archive.ENDINGS.size()]
	await _wait(3.0)

# ---------------------------------------------------------------- Conformidade: o ecrã «Continuar?» que não espera por ti

func _continue() -> void:
	_title.text = "CONTINUAR?"
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_CENTER)
	row.grow_horizontal = Control.GROW_DIRECTION_BOTH
	row.position.y += 90
	row.add_theme_constant_override("separation", 30)
	_stage.add_child(row)
	var answer := [false]
	for t in ["SIM", "NÃO"]:
		var b := Button.new()
		b.text = t
		b.custom_minimum_size = Vector2(150, 50)
		b.pressed.connect(func() -> void: answer[0] = true)
		row.add_child(b)
	for n in range(9, -1, -1):
		_small.text = str(n)
		await _wait(0.9)
		if answer[0] or n == 5:
			break
	row.queue_free()
	_small.text = "Já continuaste." if answer[0] else "Continuámos sem ti."
	_sound("alarm", -8.0)
	await _wait(2.6)
	var gs := get_node("/root/GameState")
	gs.loop_count += 1
	gs.set_flag("a3_complied")
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	get_tree().change_scene_to_file(VESPER)

# ---------------------------------------------------------------- Fuga: a imagem encolhe para dentro de um monitor

func _escape() -> void:
	await get_tree().process_frame
	var shot: Texture2D
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		shot = ImageTexture.create_from_image(get_viewport().get_texture().get_image())
	_bg.modulate.a = 1.0
	var size := get_viewport().get_visible_rect().size
	var wall := Control.new()
	wall.size = size
	wall.pivot_offset = size / 2
	_stage.add_child(wall)
	# nove monitores iguais; o do meio é o ecrã onde estavas a jogar
	for i in 9:
		var cell := Vector2(i % 3 - 1, i / 3 - 1) * size * 1.12
		var rim := ColorRect.new()
		rim.color = Color(0.09, 0.1, 0.11)
		rim.position = cell - size * 0.045
		rim.size = size * 1.09
		wall.add_child(rim)
		var pic := TextureRect.new()
		pic.texture = shot
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.position = cell
		pic.size = size
		pic.modulate = Color.WHITE if i == 4 else Color(0.42, 0.55, 0.56)
		wall.add_child(pic)
	create_tween().tween_property(wall, "scale", Vector2.ONE * 0.29, 5.0 / speed).set_trans(Tween.TRANS_SINE)
	_sound("act3/city_loop", -6.0)
	await _wait(5.6)
	await _crash()
	wall.queue_free()
	await _lines([["Do outro lado da moldura há uma praça. Há uma estação. Há chuva.", 4.0], ["Alguém dobra um papel e diz: «Chegou trinta e oito segundos atrasado.»", 4.4], ["Tu respondes. Já sabias a resposta.", 3.4]])

## Uma janela do próprio jogo a dizer que o jogo falhou. Os dois botões fazem o mesmo.
func _crash() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var glitch := _sound("act3/glitch")
	var win := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.9, 0.91, 0.91)
	st.border_color = Color(0.13, 0.15, 0.16)
	st.set_border_width_all(2)
	st.border_width_top = 26
	st.set_content_margin_all(26)
	win.add_theme_stylebox_override("panel", st)
	win.set_anchors_preset(Control.PRESET_CENTER)
	win.grow_horizontal = Control.GROW_DIRECTION_BOTH
	win.grow_vertical = Control.GROW_DIRECTION_BOTH
	win.custom_minimum_size = Vector2(560, 0)
	_stage.add_child(win)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 18)
	win.add_child(v)
	var l := Label.new()
	l.text = "Genisis Loop não está a responder."
	l.add_theme_font_size_override("font_size", 22)
	l.add_theme_color_override("font_color", Color(0.1, 0.11, 0.12))
	v.add_child(l)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	v.add_child(row)
	var pressed := [false]
	for t in ["Esperar", "Fechar"]:
		var b := Button.new()
		b.text = t
		b.custom_minimum_size = Vector2(150, 40)
		b.pressed.connect(func() -> void: pressed[0] = true)
		row.add_child(b)
	for i in 50:
		await _wait(0.1)
		if pressed[0]:
			break
	l.text = "Não está a responder porque está a ouvir."
	glitch.play()
	await _wait(2.6)
	win.queue_free()

# ---------------------------------------------------------------- Apagamento: apaga mesmo o ficheiro do jogo

func _erase() -> void:
	await _black(1.2)
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_text.add_theme_font_override("font", preload("res://fonts/LiberationSans-Bold.ttf"))
	_text.offset_top -= 100
	_text.offset_bottom += 100
	Archive.erase()
	var all := ""
	for s in ["A apagar os finais… feito", "A apagar as notas… feito", "A apagar MARSH, ELI… feito", "A apagar VESPER… feito", "A apagar a CIDADE EXTERIOR… feito", "A apagar MARA… recusado"]:
		all += s + "\n"
		_text.text = all
		_sound("act3/button", -10.0)
		await _wait(1.1)
	await _wait(1.6)
	_text.text = ""
	_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	await _lines([["(Uma voz, muito perto:) Não faz mal. Eu lembro-me por ti.", 4.6]])

# ---------------------------------------------------------------- O Observador: quem está a ser testado és tu

func _observer() -> void:
	var gs := get_node("/root/GameState")
	_sound("act3/glitch")
	await _black(0.4)
	var minutes := int(Time.get_ticks_msec() / 60000.0)
	await _lines([["A câmara não estava a gravar o Eli.", 3.4], ["Sujeito: %s" % Intake.system_user(), 3.2], ["Início da sessão: %s" % Archive.launch_time(), 3.2], ["Duração: %d minutos. Disseste que era só um bocadinho." % maxi(minutes, 1), 3.6],
		["Paraste %d vezes. Olhaste para trás %d." % [int(gs.flags.get("a3_stops", 0)), int(gs.flags.get("a3_back", 0))], 3.8], ["Fizeste sempre o que o texto no ecrã te mandou fazer.", 3.8], ["Continua sentado. Está quase a acabar.", 3.4]])
