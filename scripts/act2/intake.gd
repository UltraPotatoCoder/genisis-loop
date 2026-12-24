class_name Intake
extends CanvasLayer
## Um ecrã de carregamento a fingir que se transforma numa ficha de entrada do hospital com o nome do utilizador
## do computador. O nome lê-se do sistema só para o mostrar: não se guarda nem se envia para lado nenhum.

signal signed

const CREAM := Color(0.87, 0.84, 0.74)
const INK := Color(0.12, 0.13, 0.2)
const FIELDS := [
	["Processo", "412"],
	["Nome", "MARSH, Eli"],
	["Nome verdadeiro", "%USER%"],
	["Idade", "34 (sempre)"],
	["Hora de entrada", "06:47"],
	["Quem o acompanha", "ninguém está atribuído"],
	["Motivo", "O doente acredita que está a jogar."],
]

var user := ""
var _bar: ProgressBar
var _tip: Label
var _form: PanelContainer
var _rows: VBoxContainer
var _button: Button

static func system_user() -> String:
	for key in ["USERNAME", "USER", "LOGNAME"]:
		var v := OS.get_environment(key)
		if v != "":
			return v
	return "(ilegível)"

func _ready() -> void:
	layer = 20
	user = system_user()
	var bg := ColorRect.new()
	bg.color = Color.BLACK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var col := VBoxContainer.new()
	col.set_anchors_preset(Control.PRESET_CENTER)
	col.grow_horizontal = Control.GROW_DIRECTION_BOTH
	col.grow_vertical = Control.GROW_DIRECTION_BOTH
	col.custom_minimum_size = Vector2(520, 0)
	col.add_theme_constant_override("separation", 14)
	add_child(col)
	_tip = _label(col, "A carregar…", 24, CREAM, true)
	_bar = ProgressBar.new()
	_bar.custom_minimum_size = Vector2(520, 14)
	_bar.show_percentage = false
	for s in [["background", Color(0.2, 0.19, 0.17)], ["fill", Color(0.667, 0.157, 0.141)]]:
		var st := StyleBoxFlat.new()
		st.bg_color = s[1]
		_bar.add_theme_stylebox_override(s[0], st)
	col.add_child(_bar)
	_run(col)

func _label(parent: Node, text: String, size: int, color: Color, serif := false) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_override("font", load("res://fonts/LiberationSerif-Italic.ttf" if serif else "res://fonts/LiberationSans-Bold.ttf"))
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	parent.add_child(l)
	return l

func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout

func _run(col: Control) -> void:
	var tw := create_tween()
	tw.tween_property(_bar, "value", 87.0, 3.0).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	await _wait(2.2)
	_tip.text = "Sugestão: carrega em E para interagir."
	await _wait(2.2)
	_tip.text = "Sugestão: não te mexas."
	await _wait(1.8)
	_tip.text = "A carregar o doente…"
	create_tween().tween_property(_bar, "value", 100.0, 1.2)
	await _wait(1.6)
	col.visible = false
	_build_form()
	for f in FIELDS:
		var row := HBoxContainer.new()
		_rows.add_child(row)
		_label(row, f[0] + ":", 18, Color(INK, 0.6)).custom_minimum_size = Vector2(190, 0)
		var value := _label(row, "", 22, INK, true)
		for c: String in String(f[1]).replace("%USER%", user):
			value.text += c
			await _wait(0.028)
		await _wait(0.3)
	_button.visible = true
	_button.grab_focus()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _build_form() -> void:
	_form = PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = CREAM
	st.set_content_margin_all(40)
	_form.add_theme_stylebox_override("panel", st)
	_form.custom_minimum_size = Vector2(680, 470)
	_form.set_anchors_preset(Control.PRESET_CENTER)
	_form.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_form.grow_vertical = Control.GROW_DIRECTION_BOTH
	add_child(_form)
	_rows = VBoxContainer.new()
	_rows.add_theme_constant_override("separation", 9)
	_form.add_child(_rows)
	_label(_rows, "HOSPITAL CENTRAL DE VESPER", 26, Color(0.667, 0.157, 0.141))
	_label(_rows, "Ficha de entrada", 20, INK, true)
	_button = Button.new()
	_button.text = "Assinar"
	_button.visible = false
	_button.size_flags_horizontal = Control.SIZE_SHRINK_END
	_button.custom_minimum_size = Vector2(150, 40)
	_button.pressed.connect(_sign, CONNECT_ONE_SHOT)
	var side := MarginContainer.new()
	side.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	side.grow_horizontal = Control.GROW_DIRECTION_BOTH
	side.grow_vertical = Control.GROW_DIRECTION_BEGIN
	side.offset_bottom = -34
	side.add_child(_button)
	add_child(side)

func _sign() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	signed.emit()
	queue_free()
