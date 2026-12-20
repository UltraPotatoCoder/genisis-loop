@tool
class_name Car
extends AnimatableBody3D
## Carro low-poly feito à mão (sedan, hatchback ou carrinha) que anda sozinho por uma faixa.
## Anda de start a finish, reaparece no início; trava se tiver o jogador ou outro carro à frente
## e espera nos cruzamentos ocupados. A frente do carro é -Z.

@export_enum("sedan", "hatch", "van") var model := 0:
	set(v): model = v; _queue()
@export var paint := Color(0.5, 0.1, 0.1):
	set(v): paint = v; _queue()
@export var start := Vector3.ZERO
@export var finish := Vector3(0, 0, 100)
@export var cruise := 9.0 ## m/s
@export var start_offset := 0.0 ## 0..1, onde começa no percurso
@export var player_path: NodePath
@export var headlights := true
## Volume do motor (dB). O som é um loop baixo de motor e pneus no molhado.
@export var engine_db := -16.0
const ENGINE := preload("res://audio/car/car_engine_loop.wav")

static var all_cars: Array = []
static var crossings: Array[AABB] = [] ## zonas de cruzamento (preenchidas por quem cria os carros)
static var crossing_owner := {}

var _pending := false
var _t := 0.0
var _speed := 0.0
var _player: Node3D
var _wheels: Array = []
var _len := 4.2
var _brake_mat: StandardMaterial3D
var _engine: AudioStreamPlayer3D

func _ready() -> void:
	_build()
	if Engine.is_editor_hint():
		return
	sync_to_physics = false
	_player = get_node_or_null(player_path)
	all_cars.append(self)
	_t = start_offset * start.distance_to(finish)
	_speed = cruise
	_place()
	if _engine:
		_engine.finished.connect(_engine.play)
		_engine.play(randf() * 3.0)

func _exit_tree() -> void:
	all_cars.erase(self)

func _queue() -> void:
	if not is_node_ready() or _pending:
		return
	_pending = true
	_build.call_deferred()

func _add(n: Node) -> void:
	n.set_meta("_car", true)
	add_child(n, false, Node.INTERNAL_MODE_FRONT)

func _mat(c: Color, rough := 0.5, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new(); m.albedo_color = c; m.roughness = rough; m.metallic = metal
	return m

func _build() -> void:
	_pending = false
	for c in get_children(true):
		if c.has_meta("_car"):
			c.free()
	_wheels.clear()
	var body := _mat(paint, 0.3, 0.35)
	body.clearcoat_enabled = true; body.clearcoat = 0.6
	var dark := _mat(Color(0.05, 0.05, 0.06), 0.6)
	var chrome := _mat(Color(0.75, 0.76, 0.78), 0.25, 0.9)
	var glass: Material = load("res://materials/facade_glass_dark.tres")
	var st := {} # material -> SurfaceTool
	var box := func(m: Material, sz: Vector3, p: Vector3, rx := 0.0) -> void:
		if not st.has(m):
			var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); st[m] = s
		var bm := BoxMesh.new(); bm.size = sz
		(st[m] as SurfaceTool).append_from(bm, 0, Transform3D(Basis(Vector3.RIGHT, rx), p))
	# dimensões por modelo: comprimento, largura, altura do corpo, cabine (início, fim, altura)
	var L := 4.3; var W := 1.75; var bh := 0.62; var cab0 := -0.55; var cab1 := 1.05; var ch := 0.55
	if model == 1:
		L = 3.7; W = 1.68; cab0 = -0.7; cab1 = 1.55
	elif model == 2:
		L = 4.8; W = 1.9; bh = 0.75; cab0 = -1.4; cab1 = 2.3; ch = 1.0
	_len = L
	var y0 := 0.32 # altura do fundo
	box.call(body, Vector3(W, bh, L), Vector3(0, y0 + bh / 2.0, 0))
	# cabine com vidros escuros (pilares na cor do carro)
	var cl := cab1 - cab0
	box.call(glass, Vector3(W - 0.16, ch, cl), Vector3(0, y0 + bh + ch / 2.0, (cab0 + cab1) / 2.0))
	box.call(body, Vector3(W - 0.12, 0.06, cl + 0.02), Vector3(0, y0 + bh + ch, (cab0 + cab1) / 2.0))
	for x in [-(W - 0.16) / 2.0, (W - 0.16) / 2.0]:
		for z in [cab0, cab1, (cab0 + cab1) / 2.0]:
			box.call(body, Vector3(0.05, ch, 0.08), Vector3(x, y0 + bh + ch / 2.0, z))
	# para-choques, grelha, matrícula
	box.call(dark, Vector3(W + 0.04, 0.18, 0.12), Vector3(0, y0 + 0.12, -L / 2.0))
	box.call(dark, Vector3(W + 0.04, 0.18, 0.12), Vector3(0, y0 + 0.12, L / 2.0))
	box.call(dark, Vector3(W * 0.5, 0.14, 0.02), Vector3(0, y0 + 0.38, -L / 2.0 - 0.005))
	box.call(chrome, Vector3(0.5, 0.11, 0.02), Vector3(0, y0 + 0.2, L / 2.0 + 0.065))
	box.call(chrome, Vector3(0.5, 0.11, 0.02), Vector3(0, y0 + 0.2, -L / 2.0 - 0.065))
	# espelhos e puxadores
	for sx in [-1, 1]:
		box.call(dark, Vector3(0.12, 0.08, 0.1), Vector3(sx * (W / 2.0 + 0.05), y0 + bh + 0.05, cab0 + 0.15))
		box.call(chrome, Vector3(0.02, 0.03, 0.15), Vector3(sx * (W / 2.0 + 0.005), y0 + bh - 0.12, cab0 + 0.6))
	for m in st:
		(st[m] as SurfaceTool).set_material(m)
		var mi := MeshInstance3D.new(); mi.mesh = (st[m] as SurfaceTool).commit(); _add(mi)
	# rodas
	var tyre := _mat(Color(0.03, 0.03, 0.03), 0.9)
	for wx in [-W / 2.0 + 0.1, W / 2.0 - 0.1]:
		for wz in [-L / 2.0 + 0.75, L / 2.0 - 0.75]:
			var pivot := Node3D.new(); pivot.position = Vector3(wx, 0.32, wz); _add(pivot)
			var wm := MeshInstance3D.new(); var cm := CylinderMesh.new()
			cm.top_radius = 0.32; cm.bottom_radius = 0.32; cm.height = 0.22; cm.radial_segments = 10; cm.material = tyre
			wm.mesh = cm; wm.rotation.z = PI / 2.0; pivot.add_child(wm)
			var hub := MeshInstance3D.new(); var hm := CylinderMesh.new()
			hm.top_radius = 0.18; hm.bottom_radius = 0.18; hm.height = 0.24; hm.radial_segments = 8; hm.material = chrome
			hub.mesh = hm; hub.rotation.z = PI / 2.0; pivot.add_child(hub)
			_wheels.append(pivot)
	# faróis e farolins
	var head := _mat(Color(1, 0.95, 0.8)); head.emission_enabled = true; head.emission = Color(1, 0.92, 0.75); head.emission_energy_multiplier = 3.0
	_brake_mat = _mat(Color(0.6, 0.02, 0.02)); _brake_mat.emission_enabled = true; _brake_mat.emission = Color(1, 0.05, 0.03); _brake_mat.emission_energy_multiplier = 1.0
	for sx in [-1, 1]:
		var h := MeshInstance3D.new(); var hb := BoxMesh.new(); hb.size = Vector3(0.32, 0.12, 0.04); hb.material = head
		h.mesh = hb; h.position = Vector3(sx * (W / 2.0 - 0.25), y0 + 0.42, -L / 2.0 - 0.01); _add(h)
		var r := MeshInstance3D.new(); var rb := BoxMesh.new(); rb.size = Vector3(0.3, 0.12, 0.04); rb.material = _brake_mat
		r.mesh = rb; r.position = Vector3(sx * (W / 2.0 - 0.22), y0 + 0.45, L / 2.0 + 0.01); _add(r)
	if headlights:
		var sl := SpotLight3D.new(); sl.light_color = Color(1, 0.93, 0.78); sl.light_energy = 3.0
		sl.spot_range = 22.0; sl.spot_angle = 32.0; sl.spot_attenuation = 0.8
		sl.position = Vector3(0, y0 + 0.45, -L / 2.0 - 0.1); sl.rotation.x = deg_to_rad(-6.0)
		_add(sl)
		var tl := OmniLight3D.new(); tl.light_color = Color(1, 0.1, 0.05); tl.light_energy = 0.4; tl.omni_range = 2.5
		tl.position = Vector3(0, y0 + 0.45, L / 2.0 + 0.4); _add(tl)
	_engine = AudioStreamPlayer3D.new()
	_engine.stream = ENGINE
	_engine.volume_db = engine_db
	_engine.unit_size = 4.0
	_engine.max_distance = 35.0
	_engine.attenuation_filter_cutoff_hz = 2500.0
	_engine.position = Vector3(0, 0.5, -_len * 0.3)
	_engine.bus = &"Efeitos"
	_add(_engine)
	var cs := CollisionShape3D.new(); var bs := BoxShape3D.new(); bs.size = Vector3(W, bh + ch + 0.2, L)
	cs.shape = bs; cs.position = Vector3(0, y0 + (bh + ch) / 2.0, 0); _add(cs)

func _dir() -> Vector3:
	return (finish - start).normalized()

func _place() -> void:
	var d := _dir()
	global_position = start + d * _t
	global_basis = Basis.looking_at(d, Vector3.UP)

func _blocked() -> float:
	## distância livre à frente (jogador ou outro carro na mesma faixa)
	var d := _dir()
	var free := 1e9
	var here := global_position
	if _player:
		var rel := _player.global_position - here
		var ahead := rel.dot(d)
		var side := (rel - d * ahead).length()
		if ahead > 0.0 and side < 1.6 and absf(rel.y) < 2.5:
			free = minf(free, ahead - _len / 2.0 - 0.6)
	for c in all_cars:
		if c == self:
			continue
		var rel: Vector3 = (c as Node3D).global_position - here
		var ahead := rel.dot(d)
		if ahead > 0.0 and (rel - d * ahead).length() < 1.2 and (c as Car)._dir().dot(d) > 0.9:
			free = minf(free, ahead - _len / 2.0 - (c as Car)._len / 2.0 - 1.5)
	# cruzamentos: espera se outro carro estiver lá dentro
	for i in crossings.size():
		var box: AABB = crossings[i]
		var front := here + d * (_len / 2.0 + 6.0)
		var inside_now := box.has_point(Vector3(here.x, box.get_center().y, here.z))
		var near := box.has_point(Vector3(front.x, box.get_center().y, front.z))
		var owner = crossing_owner.get(i)
		if owner != null and not is_instance_valid(owner):
			crossing_owner.erase(i); owner = null
		if inside_now or near:
			if owner == null or owner == self:
				crossing_owner[i] = self
			elif not inside_now:
				free = minf(free, 2.0)
		elif owner == self:
			crossing_owner.erase(i)
	return free

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	var free := _blocked()
	var target := cruise
	if free < 14.0:
		target = clampf((free - 1.0) * 0.8, 0.0, cruise)
	var acc := 3.0 if target > _speed else 9.0
	_speed = move_toward(_speed, target, acc * delta)
	if _brake_mat:
		_brake_mat.emission_energy_multiplier = 4.0 if _speed < target - 0.5 or _speed < 0.5 else 1.0
	_t += _speed * delta
	var total := start.distance_to(finish)
	if _t > total:
		_t = 0.0 # volta a aparecer no início, escondido pelo nevoeiro
	_place()
	if _engine:
		# o motor sobe de tom com a velocidade e fica quase calado parado
		var k := clampf(_speed / maxf(cruise, 0.1), 0.0, 1.0)
		_engine.pitch_scale = 0.75 + 0.55 * k
		_engine.volume_db = engine_db - 8.0 * (1.0 - k)
	for w in _wheels:
		(w as Node3D).rotation.x -= _speed * delta / 0.32
