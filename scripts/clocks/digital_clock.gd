@tool
class_name DigitalClock
extends Node3D
## Mostrador digital de sete segmentos (HH:MM) desenhado com caixinhas.
## Cada segmento é aceso ou apagado conforme a hora do jogo. Virado para +Z.

@export var digit_height := 0.034:
	set(v): digit_height = v; _rebuild()
@export var lit_color := Color(1.0, 0.12, 0.05):
	set(v): lit_color = v; _rebuild()
@export var glow := 3.0:
	set(v): glow = v; _rebuild()
@export var blink_colon := true
@export var hour_24 := true

## segmentos: a b c d e f g
const DIGITS := [
	[1,1,1,1,1,1,0], [0,1,1,0,0,0,0], [1,1,0,1,1,0,1], [1,1,1,1,0,0,1], [0,1,1,0,0,1,1],
	[1,0,1,1,0,1,1], [1,0,1,1,1,1,1], [1,1,1,0,0,0,0], [1,1,1,1,1,1,1], [1,1,1,1,0,1,1],
]

var _segs: Array = [] ## 4 dígitos x 7 MeshInstance3D
var _colon: Array = []
var _on: StandardMaterial3D
var _off: StandardMaterial3D
var _last := ""

func _ready() -> void:
	_rebuild()

func _rebuild() -> void:
	if not is_node_ready():
		return
	for c in get_children(true):
		if c.has_meta("_dc"):
			c.free()
	_segs.clear(); _colon.clear(); _last = ""
	_on = StandardMaterial3D.new()
	_on.albedo_color = lit_color
	_on.emission_enabled = true; _on.emission = lit_color; _on.emission_energy_multiplier = glow
	_on.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_off = StandardMaterial3D.new()
	_off.albedo_color = lit_color.darkened(0.88)
	_off.roughness = 0.6
	var h := digit_height
	var w := h * 0.55
	var t := h * 0.13
	var gap := w * 0.45
	var total := 4 * w + 3 * gap + gap
	var x0 := -total * 0.5 + w * 0.5
	for i in 4:
		var cx := x0 + i * (w + gap) + (gap if i >= 2 else 0.0)
		var list: Array = []
		# a, b, c, d, e, f, g
		var defs := [
			[Vector2(cx, h * 0.5), true], [Vector2(cx + w * 0.5, h * 0.25), false],
			[Vector2(cx + w * 0.5, -h * 0.25), false], [Vector2(cx, -h * 0.5), true],
			[Vector2(cx - w * 0.5, -h * 0.25), false], [Vector2(cx - w * 0.5, h * 0.25), false],
			[Vector2(cx, 0.0), true],
		]
		for d in defs:
			var m := MeshInstance3D.new()
			var b := BoxMesh.new()
			b.size = Vector3(w - t * 0.6, t, 0.002) if d[1] else Vector3(t, h * 0.5 - t * 0.6, 0.002)
			m.mesh = b
			m.position = Vector3(d[0].x, d[0].y, 0.001)
			m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			_add(m)
			list.append(m)
		_segs.append(list)
	var colon_x := x0 + 1 * (w + gap) + w * 0.5 + gap
	for y in [h * 0.2, -h * 0.2]:
		var m := MeshInstance3D.new()
		var b := BoxMesh.new(); b.size = Vector3(t, t, 0.002)
		m.mesh = b; m.position = Vector3(colon_x, y, 0.001)
		_add(m); _colon.append(m)
	_update(true)

func _add(n: Node) -> void:
	n.set_meta("_dc", true)
	add_child(n, false, Node.INTERNAL_MODE_FRONT)

func _process(_delta: float) -> void:
	_update(false)

func _update(force: bool) -> void:
	if _segs.is_empty():
		return
	var s := GameClock.seconds(get_tree() if is_inside_tree() else null)
	var hh := int(s / 3600.0) % 24
	if not hour_24:
		hh = hh % 12
		if hh == 0: hh = 12
	var mm := int(s / 60.0) % 60
	var colon_on := (not blink_colon) or int(s) % 2 == 0
	var key := "%02d%02d%s" % [hh, mm, colon_on]
	if key == _last and not force:
		return
	_last = key
	var txt := "%02d%02d" % [hh, mm]
	for i in 4:
		var pat: Array = DIGITS[int(txt[i])]
		if i == 0 and txt[0] == "0" and not hour_24:
			pat = [0, 0, 0, 0, 0, 0, 0]
		for k in 7:
			(_segs[i][k] as MeshInstance3D).material_override = _on if pat[k] == 1 else _off
	for m in _colon:
		m.material_override = _on if colon_on else _off
