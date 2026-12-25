extends Interactable
## Terminal do Ledger: o estado do mundo, as notas recuperadas e a opção de recusar tudo.
## Antes de abrir pergunta se queres guardar o jogo. Tanto faz o que responderes.

signal refused ## recusar tudo (final Apagamento)
signal letter ## as doze notas juntas (final Segredo)

const CYAN := Color(0.6, 0.93, 0.93)
const DIM := Color(0.3, 0.5, 0.52)
const HOT := Color(0.95, 0.3, 0.24)

var _panel: CanvasLayer
var _box: VBoxContainer
var _player: Node
var _asked := false

func _ready() -> void:
	prompt = "Usar o terminal"

func interact(player: Node) -> void:
	_player = player
	player.set("locked", true)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if _panel == null:
		_build()
	_panel.visible = true
	if _asked:
		_status()
	else:
		_asked = true
		_page([["GUARDAR O PROGRESSO?", CYAN, 30]], [["SIM", _lie.bind("Já estava guardado. Guardámos antes de chegares.")], ["NÃO", _lie.bind("Guardado.")]])

func is_open() -> bool:
	return _panel != null and _panel.visible

func close() -> void:
	_panel.visible = false
	_player.set("locked", false)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _lie(answer: String) -> void:
	_page([[answer, CYAN, 26]], [["CONTINUAR", _status]])

func _status() -> void:
	var n := Archive.notes()
	var observer := Intake.system_user() if game_state().has_flag("a3_aurel") else "NENHUM ATRIBUÍDO"
	var buttons := [["RECUSAR TUDO", _confirm], ["SAIR", close]]
	if n >= Archive.NOTES.size():
		buttons.push_front(["JUNTAR AS NOTAS", func() -> void:
			close()
			letter.emit()])
	_page([["ESTADO DO LEDGER", CYAN, 30], ["INSTÂNCIAS SOMBRA: 8 214 903 117", CYAN, 22], ["ORIGINAIS: 0", HOT, 22], ["PRÓXIMA SINCRONIZAÇÃO: 06:47", CYAN, 22],
		["OBSERVADOR: " + observer, HOT, 22], ["NOTAS RECUPERADAS: %d DE %d" % [n, Archive.NOTES.size()], DIM, 20]], buttons)

func _confirm() -> void:
	_page([["RECUSAR TUDO", HOT, 30], ["Isto apaga mesmo o arquivo do jogo neste computador:\nos finais que já viste e as notas que encontraste.\nNão mexe em mais nada. Não dá para voltar atrás.", CYAN, 20]],
		[["VOLTAR", _status], ["APAGAR", func() -> void:
			close()
			refused.emit()]])

## Para os testes e para o comando: carrega no botão com este texto.
func press(text: String) -> bool:
	for b in _box.find_children("*", "Button", true, false):
		if (b as Button).text == text and not b.is_queued_for_deletion():
			(b as Button).pressed.emit()
			return true
	return false

func _page(lines: Array, buttons: Array) -> void:
	for c in _box.get_children():
		_box.remove_child(c)
		c.queue_free()
	for l in lines:
		var t := Label.new()
		t.text = l[0]
		t.add_theme_font_override("font", preload("res://fonts/LiberationSans-Bold.ttf"))
		t.add_theme_font_size_override("font_size", l[2])
		t.add_theme_color_override("font_color", l[1])
		_box.add_child(t)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	_box.add_child(row)
	for b in buttons:
		var k := Button.new()
		k.text = b[0]
		k.custom_minimum_size = Vector2(170, 48)
		k.add_theme_font_size_override("font_size", 18)
		k.pressed.connect(b[1])
		row.add_child(k)
	(row.get_child(row.get_child_count() - 1 if buttons.size() > 1 and buttons[0][0] == "RECUSAR TUDO" else 0) as Button).grab_focus()

func _build() -> void:
	_panel = CanvasLayer.new()
	_panel.layer = 6
	add_child(_panel)
	var back := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.015, 0.045, 0.05, 0.97)
	st.border_color = DIM
	st.set_border_width_all(3)
	st.set_content_margin_all(44)
	back.add_theme_stylebox_override("panel", st)
	back.custom_minimum_size = Vector2(720, 440)
	back.set_anchors_preset(Control.PRESET_CENTER)
	back.grow_horizontal = Control.GROW_DIRECTION_BOTH
	back.grow_vertical = Control.GROW_DIRECTION_BOTH
	_panel.add_child(back)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 14)
	back.add_child(_box)

func _input(event: InputEvent) -> void:
	if is_open() and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()
