extends Interactable
## Consola do operador 412. O painel tem três botões e nenhum faz o que diz: o que se ouve, o que se lê
## e o que acontece no ecrã nunca coincidem.

signal used
signal pressed(index: int)

@export var open_prompt := "Assumir o posto"
@export_multiline var locked_text := ""

var _panel: CanvasLayer
var _row: HBoxContainer
var _header: Label
var _waiting := false

func _ready() -> void:
	prompt = open_prompt

func interact(player: Node) -> void:
	if locked_text != "":
		player.show_message(locked_text, 3.5)
		return
	used.emit()

func is_asking() -> bool:
	return _waiting

## Mostra os botões e espera por um. Devolve o índice escolhido.
func ask(header: String, options: Array) -> int:
	if _panel == null:
		_build()
	_header.text = header
	for c in _row.get_children():
		_row.remove_child(c)
		c.queue_free()
	for i in options.size():
		var b := Button.new()
		b.text = options[i]
		b.custom_minimum_size = Vector2(250, 58)
		b.add_theme_font_override("font", preload("res://fonts/LiberationSans-Bold.ttf"))
		b.add_theme_font_size_override("font_size", 20)
		for s in ["normal", "hover", "pressed", "focus"]:
			var st := StyleBoxFlat.new()
			st.bg_color = Color(0.56, 0.1, 0.09) if s != "normal" else Color(0.12, 0.14, 0.155)
			st.border_color = Color(0.5, 0.55, 0.57)
			st.set_border_width_all(2)
			st.set_content_margin_all(10)
			b.add_theme_stylebox_override(s, st)
		b.pressed.connect(choose.bind(i))
		b.mouse_entered.connect(b.grab_focus)
		_row.add_child(b)
	_waiting = true
	_panel.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	(_row.get_child(0) as Button).grab_focus()
	var index: int = await pressed
	return index

func choose(index: int) -> void:
	if not _waiting:
		return
	_waiting = false
	_panel.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var click := get_node_or_null("Click") as AudioStreamPlayer3D
	if click:
		click.play()
	pressed.emit(index)

func _build() -> void:
	_panel = CanvasLayer.new()
	_panel.layer = 6
	add_child(_panel)
	var v := VBoxContainer.new()
	v.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	v.grow_horizontal = Control.GROW_DIRECTION_BOTH
	v.grow_vertical = Control.GROW_DIRECTION_BEGIN
	v.offset_bottom = -150
	v.add_theme_constant_override("separation", 14)
	_panel.add_child(v)
	_header = Label.new()
	_header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_header.add_theme_font_override("font", preload("res://fonts/LiberationSans-Bold.ttf"))
	_header.add_theme_font_size_override("font_size", 18)
	_header.add_theme_color_override("font_color", Color(0.6, 0.92, 0.92))
	_header.add_theme_color_override("font_shadow_color", Color.BLACK)
	v.add_child(_header)
	_row = HBoxContainer.new()
	_row.add_theme_constant_override("separation", 16)
	v.add_child(_row)
