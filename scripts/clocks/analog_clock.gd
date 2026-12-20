@tool
class_name AnalogClock
extends Node3D
## Relógio de parede analógico feito à mão: aro, mostrador, vidro e três ponteiros.
## O mostrador fica virado para +Z e a parte de trás em z = 0 (encosta à parede).
## Os ponteiros seguem a hora do jogo (GameClock); o dos segundos dá saltos de 1 s.

@export var radius := 0.18:
	set(v): radius = v; _rebuild()
@export var depth := 0.045:
	set(v): depth = v; _rebuild()
@export var face_texture: Texture2D = preload("res://textures/clocks/face_home.png"):
	set(v): face_texture = v; _rebuild()
@export var rim_color := Color(0.12, 0.11, 0.1):
	set(v): rim_color = v; _rebuild()
@export var hand_color := Color(0.06, 0.06, 0.06):
	set(v): hand_color = v; _rebuild()
@export var second_color := Color(0.7, 0.08, 0.06):
	set(v): second_color = v; _rebuild()
@export var show_seconds := true:
	set(v): show_seconds = v; _rebuild()
@export var tick_sound := false ## tiquetaque baixinho (só quando perto)

var _hour: Node3D
var _minute: Node3D
var _second: Node3D
var _last_sec := -1
var _tick: AudioStreamPlayer3D

func _ready() -> void:
	_rebuild()

func _mat(c: Color, rough := 0.6, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c; m.roughness = rough; m.metallic = metal
	return m

func _rebuild() -> void:
	if not is_node_ready():
		return
	for c in get_children(true):
		if c.has_meta("_clock_part"):
			c.free()
	_hour = null; _minute = null; _second = null
	# aro (cilindro deitado com o eixo em z)
	var rim := MeshInstance3D.new()
	var cyl := CylinderMesh.new()
	cyl.top_radius = radius; cyl.bottom_radius = radius; cyl.height = depth
	cyl.radial_segments = 32; cyl.rings = 1
	cyl.material = _mat(rim_color, 0.45, 0.3)
	rim.mesh = cyl
	rim.rotation.x = PI * 0.5
	rim.position.z = depth * 0.5
	_add(rim)
	# mostrador
	var face := MeshInstance3D.new()
	var q := QuadMesh.new(); q.size = Vector2.ONE * radius * 1.84
	var fm := StandardMaterial3D.new()
	fm.albedo_texture = face_texture; fm.roughness = 0.8
	fm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	q.material = fm
	face.mesh = q
	face.position.z = depth + 0.001
	_add(face)
	# máscara redonda: um anel à volta do mostrador quadrado fica escondido pelo aro frontal
	var bezel := MeshInstance3D.new()
	var tor := TorusMesh.new()
	tor.inner_radius = radius * 0.9; tor.outer_radius = radius * 1.03
	tor.rings = 32; tor.ring_segments = 8
	tor.material = _mat(rim_color.lightened(0.1), 0.35, 0.4)
	bezel.mesh = tor
	bezel.rotation.x = PI * 0.5
	bezel.position.z = depth + 0.004
	bezel.scale = Vector3(1, 0.6, 1)
	_add(bezel)
	# cantos do quad escondidos: disco de fundo maior não ajuda, por isso cortamos com alpha
	fm.albedo_texture = _round_face(face_texture)
	# ponteiros (pivô no centro, apontam para +Y quando a 0)
	_hour = _hand(radius * 0.5, 0.018, 0.006, depth + 0.008, hand_color)
	_minute = _hand(radius * 0.78, 0.012, 0.005, depth + 0.013, hand_color)
	if show_seconds:
		_second = _hand(radius * 0.85, 0.004, 0.003, depth + 0.018, second_color, 0.18)
	# eixo central
	var cap := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.009; cm.bottom_radius = 0.009; cm.height = 0.02; cm.radial_segments = 12
	cm.material = _mat(second_color if show_seconds else hand_color, 0.4, 0.5)
	cap.mesh = cm; cap.rotation.x = PI * 0.5; cap.position.z = depth + 0.012
	_add(cap)
	# vidro
	var glass := MeshInstance3D.new()
	var gq := CylinderMesh.new()
	gq.top_radius = radius * 0.93; gq.bottom_radius = radius * 0.93; gq.height = 0.002; gq.radial_segments = 32
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color(0.85, 0.9, 0.95, 0.08)
	gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	gm.roughness = 0.05; gm.metallic_specular = 1.0
	gm.normal_enabled = true; gm.normal_scale = 0.5
	gm.normal_texture = load("res://textures/glass/droplets_normal.png")
	gq.material = gm
	glass.mesh = gq; glass.rotation.x = PI * 0.5; glass.position.z = depth + 0.022
	glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add(glass)
	if tick_sound and not Engine.is_editor_hint():
		_tick = AudioStreamPlayer3D.new()
		_tick.stream = preload("res://audio/clock_tick.wav")
		_tick.volume_db = -18.0; _tick.max_distance = 5.0; _tick.unit_size = 1.0
		_add(_tick)
	_update(true)

static var _round_cache := {}
static func _round_face(tex: Texture2D) -> Texture2D:
	if tex == null:
		return null
	if _round_cache.has(tex):
		return _round_cache[tex]
	var img := tex.get_image()
	if img == null:
		return tex
	img = img.duplicate()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width(); var h := img.get_height()
	var r2 := pow(w * 0.5, 2)
	for y in h:
		for x in w:
			if pow(x - w * 0.5 + 0.5, 2) + pow(y - h * 0.5 + 0.5, 2) > r2:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
	var t := ImageTexture.create_from_image(img)
	_round_cache[tex] = t
	return t

func _hand(length: float, width: float, thick: float, z: float, col: Color, tail := 0.12) -> Node3D:
	var pivot := Node3D.new()
	pivot.position.z = z
	_add(pivot)
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(width, length * (1.0 + tail), thick)
	b.material = _mat(col, 0.5, 0.2)
	m.mesh = b
	m.position.y = length * (1.0 - tail) * 0.5
	pivot.add_child(m)
	return pivot

func _add(n: Node) -> void:
	n.set_meta("_clock_part", true)
	add_child(n, false, Node.INTERNAL_MODE_FRONT)

func _process(_delta: float) -> void:
	_update(false)

func _update(force: bool) -> void:
	if _hour == null:
		return
	var t := GameClock.seconds(get_tree() if is_inside_tree() else null)
	var sec := int(t) % 60
	if sec == _last_sec and not force:
		return
	_last_sec = sec
	var mins := fmod(t / 60.0, 60.0)
	var hours := fmod(t / 3600.0, 12.0)
	# rodar no sentido dos ponteiros visto de frente (+Z) = rotação negativa em z
	_hour.rotation.z = -hours / 12.0 * TAU
	_minute.rotation.z = -mins / 60.0 * TAU
	if _second:
		_second.rotation.z = -sec / 60.0 * TAU
	if _tick and _tick.is_inside_tree() and not force:
		_tick.pitch_scale = 1.0 if sec % 2 == 0 else 0.9
		_tick.play()
