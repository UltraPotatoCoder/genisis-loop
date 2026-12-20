@tool
class_name ProjectionScreen
extends Node3D
## Tela de projeção com uma apresentação em loop (frente +Z, origem no centro do ecrã).
## Os diapositivos passam sozinhos com um pequeno corte a negro entre eles; uma luz
## à frente da tela toma a cor média do diapositivo para iluminar a sala às escuras.

@export var size := Vector2(4.4, 2.475):
	set(v): size = v; _rebuild()
@export var slides: Array[Texture2D] = []
@export var seconds_per_slide := 7.0
## Brilho do ecrã. Fica abaixo do limiar do bloom (0.9) para os slides claros se lerem;
## os slides escuros recebem um pouco mais (até dark_boost) para não ficarem apagados.
@export var brightness := 0.78
@export var dark_boost := 1.6
@export var light_energy := 0.9

var _mat: StandardMaterial3D
var _light: OmniLight3D
var _avg: Array[Color] = []
var _i := 0
var _t := 0.0

func _ready() -> void:
	_rebuild()

func _rebuild() -> void:
	if not is_node_ready():
		return
	for c in get_children(true):
		if c.has_meta("_ps"):
			c.free()
	var frame := MeshInstance3D.new()
	var fb := BoxMesh.new(); fb.size = Vector3(size.x + 0.16, size.y + 0.16, 0.03)
	var fm := StandardMaterial3D.new(); fm.albedo_color = Color(0.05, 0.05, 0.06); fm.roughness = 0.7
	fb.material = fm; frame.mesh = fb; frame.position.z = -0.016
	_add(frame)
	var roll := MeshInstance3D.new()
	var rc := CylinderMesh.new(); rc.top_radius = 0.06; rc.bottom_radius = 0.06; rc.height = size.x + 0.4
	var rm := StandardMaterial3D.new(); rm.albedo_color = Color(0.85, 0.85, 0.85); rm.metallic = 0.4; rm.roughness = 0.4
	rc.material = rm; roll.mesh = rc; roll.rotation.z = PI / 2
	roll.position = Vector3(0, size.y * 0.5 + 0.16, 0.03)
	_add(roll)
	var screen := MeshInstance3D.new(); screen.name = "Screen"
	var q := QuadMesh.new(); q.size = size
	_mat = StandardMaterial3D.new()
	_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat.disable_fog = true # o nevoeiro amarelo lavava o texto
	_mat.albedo_color = Color(1, 1, 1) * brightness
	q.material = _mat
	screen.mesh = q; screen.position.z = 0.002
	screen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add(screen)
	_light = OmniLight3D.new()
	_light.omni_range = 9.0; _light.light_energy = light_energy; _light.omni_attenuation = 1.4
	_light.position = Vector3(0, 0, 1.6)
	_add(_light)
	_avg.clear()
	for t in slides:
		_avg.append(_average(t))
	_show(0, 1.0)

func _add(n: Node) -> void:
	n.set_meta("_ps", true)
	add_child(n, false, Node.INTERNAL_MODE_FRONT)

func _average(t: Texture2D) -> Color:
	if t == null:
		return Color.WHITE
	var img := t.get_image()
	if img == null:
		return Color.WHITE
	img = img.duplicate()
	if img.is_compressed():
		img.decompress()
	img.resize(4, 4, Image.INTERPOLATE_BILINEAR)
	var c := Color(0, 0, 0)
	for y in 4:
		for x in 4:
			c += img.get_pixel(x, y)
	return c / 16.0

## Brilho do slide atual: os claros ficam em `brightness`, os escuros sobem até brightness * dark_boost.
func _gain() -> float:
	if _i >= _avg.size():
		return brightness
	var lum := _avg[_i].get_luminance()
	return brightness * lerpf(dark_boost, 1.0, clampf(lum, 0.0, 1.0))

func _show(i: int, level: float) -> void:
	if _mat == null or slides.is_empty():
		return
	_i = i % slides.size()
	_mat.albedo_texture = slides[_i]
	_mat.albedo_color = Color(1, 1, 1) * _gain() * level
	if _light and _i < _avg.size():
		_light.light_color = _avg[_i].lerp(Color.WHITE, 0.3)
		_light.light_energy = light_energy * level

func _process(delta: float) -> void:
	if Engine.is_editor_hint() or slides.is_empty():
		return
	_t += delta
	# 0.25 s a escurecer, troca, 0.25 s a voltar
	var fade := 0.25
	if _t >= seconds_per_slide:
		_t = 0.0
		_show(_i + 1, 0.0)
	var level := 1.0
	if _t < fade:
		level = _t / fade
	elif _t > seconds_per_slide - fade:
		level = (seconds_per_slide - _t) / fade
	_mat.albedo_color = Color(1, 1, 1) * _gain() * clampf(level, 0.0, 1.0)
	if _light:
		_light.light_energy = light_energy * clampf(level, 0.0, 1.0)
