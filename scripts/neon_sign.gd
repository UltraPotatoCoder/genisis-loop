extends Node3D
## Letreiro de néon antigo. Pode tremeluzir de vez em quando.

@export var text := "CAFÉ":
	set(v):
		text = v
		if is_node_ready():
			_apply()
@export var color := Color(1.0, 0.3, 0.45):
	set(v):
		color = v
		if is_node_ready():
			_apply()
@export var flicker := false

@onready var label: Label3D = $Text
@onready var light: OmniLight3D = $Light
@onready var logo: Node3D = get_node_or_null("Logo")
var _t := 0.0
var _off := 0.0

func _ready() -> void:
	_apply()

func _apply() -> void:
	label.text = text
	label.modulate = color.lightened(0.2)
	label.outline_modulate = Color(color.r, color.g, color.b, 0.5)
	light.light_color = color

func _process(delta: float) -> void:
	if not flicker:
		return
	_t -= delta
	if _off > 0.0:
		_off -= delta
		if _off <= 0.0:
			_show(true)
	elif _t <= 0.0:
		_t = randf_range(0.6, 5.0)
		_off = randf_range(0.04, 0.25)
		_show(false)

func _show(v: bool) -> void:
	label.visible = v
	light.visible = v
	if logo:
		logo.visible = v
