extends Interactable
## Teclado do elevador. Abre um painel com quatro algarismos: escreve-se com o teclado, com o rato ou com o comando.

signal unlocked

@export var code := "0647"
@export var flag := "lift_unlocked"

var _entry := ""
var _open := false
var _player: Node
var _panel: CanvasLayer
var _screen: Label
var _first: Button

func _ready() -> void:
	prompt = "Marcar o código"

func interact(player: Node) -> void:
	if game_state().has_flag(flag):
		player.show_message("A luz do teclado está verde.", 3.0)
		return
	_player = player
	if _panel == null:
		_build()
	_entry = ""
	_show("")
	_panel.visible = true
	_open = true
	player.set("locked", true) # o jogador fica parado enquanto marca
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_first.grab_focus()

func _close() -> void:
	_open = false
	_panel.visible = false
	_player.set("locked", false)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _build() -> void:
	_panel = CanvasLayer.new()
	_panel.layer = 6
	add_child(_panel)
	var box := PanelContainer.new()
	var st := StyleBoxFlat.new()
	st.bg_color = Color(0.13, 0.14, 0.15, 0.97)
	st.set_border_width_all(3)
	st.border_color = Color(0.4, 0.42, 0.43)
	st.set_content_margin_all(22)
	box.add_theme_stylebox_override("panel", st)
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.grow_horizontal = Control.GROW_DIRECTION_BOTH
	box.grow_vertical = Control.GROW_DIRECTION_BOTH
	_panel.add_child(box)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	box.add_child(v)
	_screen = Label.new()
	_screen.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_screen.add_theme_font_override("font", preload("res://fonts/LiberationSans-Bold.ttf"))
	_screen.add_theme_font_size_override("font_size", 40)
	v.add_child(_screen)
	var grid := GridContainer.new()
	grid.columns = 3
	v.add_child(grid)
	for k in ["1", "2", "3", "4", "5", "6", "7", "8", "9", "C", "0", "Sair"]:
		var b := Button.new()
		b.text = k
		b.custom_minimum_size = Vector2(78, 58)
		b.add_theme_font_size_override("font_size", 22)
		b.pressed.connect(press.bind(k))
		grid.add_child(b)
		if _first == null:
			_first = b

func _show(note: String) -> void:
	_screen.text = note if note != "" else (_entry + "____").substr(0, 4)
	_screen.add_theme_color_override("font_color", Color(1.0, 0.2, 0.1) if note != "----" else Color(0.3, 1.0, 0.5))

func press(key: String) -> void:
	if not _open:
		return
	match key:
		"Sair":
			_close()
		"C":
			_entry = ""
			_show("")
		_:
			if _entry.length() >= 4:
				return
			_entry += key
			_show("")
			if _entry.length() == 4:
				_check()

func _check() -> void:
	if _entry == code:
		_show("----")
		game_state().set_flag(flag)
		await get_tree().create_timer(0.5).timeout
		_close()
		_player.show_message("A luz passa a verde. É a hora a que acordas todos os dias.", 4.0)
		unlocked.emit()
		return
	_show("ERRO")
	await get_tree().create_timer(0.7).timeout
	_entry = ""
	if _open:
		_show("")

func _input(event: InputEvent) -> void:
	if not _open:
		return
	if event.is_action_pressed("ui_cancel"):
		_close()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo:
		var c := char(event.unicode)
		if c.is_valid_int():
			press(c)
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_BACKSPACE:
			press("C")
			get_viewport().set_input_as_handled()
