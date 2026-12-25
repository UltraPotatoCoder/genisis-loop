extends Interactable
## Figurante com uma ocupação: funcionários da Meridian, quem trabalha e quem está nas lojas, estivadores e
## gente do hospital. Cada um tem uma atividade e repete-a em cada loop.
## A origem do nó fica no chão, por baixo da anca; quem está sentado ou de pé olha para -Z.
## Os pontos (work_point, look_point) são no espaço do próprio funcionário.

enum Activity { TYPE, MEETING, PRESENT, LOUNGE, COFFEE, CHAT, PHONE, READ, AUDIENCE, FILE, WALK,
	WIPE, SERVE, BROWSE, CUE, SLEEP, LIE, MOP, FISH, REPAIR, FOLD, STAND }
enum Held { NONE, MUG, PAPER, FOLDER, PHONE, BEER, CLOTH, BAG, BOX, CUE, MOP, ROD, CIGARETTE, CRATE }

@export var activity: Activity = Activity.TYPE
## Aspeto (corpo, rosto, roupa). Escolhe um .tres de characters/looks/.
@export var look: CharacterLook:
	set(v):
		look = v
		if is_node_ready():
			body.look = look
@export var who := "" ## nome mostrado ao falar
@export var held: Held = Held.NONE
## Altura do topo do assento (0 = de pé).
@export var seat_height := 0.0
## Altura do apoio dos pés de quem está sentado (o aro de um banco de bar).
@export var foot_height := 0.0
## Onde as mãos trabalham: teclado, mesa, gaveta.
@export var work_point := Vector3(0, 0.8, -0.45)
## Para onde olha quando está concentrado: monitor, quadro, ecrã.
@export var look_point := Vector3(0, 1.0, -1.0)
## Conversas e reuniões: quem partilha o mesmo nome fala à vez e olha para quem fala.
@export var talk_group := ""
## 0 = escritório da Meridian (só aparece o piso do jogador). Fora de lá: distância a que deixa de se ver.
@export var view_distance := 0.0
@export_group("Percurso (WALK e BROWSE)")
## Pontos no espaço do nó pai; anda de um para o outro, espera e volta para trás.
@export var route: PackedVector3Array = []
@export var speed := 1.15
@export var wait_time := 5.0
## BROWSE dá a volta aos pontos da rota: o que se vê em cada paragem (no espaço do pai) e quanto tempo fica.
@export var stop_look: PackedVector3Array = []
@export var stop_wait: PackedFloat32Array = []
## Só leva o objeto entre estas duas paragens (-1 = leva-o sempre).
@export var carry_from := -1
@export var carry_to := -1
@export_group("Falas")
@export var lines: Array[String] = []
@export var lines_loop_2: Array[String] = [] ## a partir do 2.º loop
@export var lines_loop_3: Array[String] = [] ## a partir do 3.º loop
@export var talk_time := 4.0
@export_group("")
## Desfasa os gestos, para não se mexerem todos ao mesmo tempo.
@export var seed_offset := 0.0

const HIP_ABOVE_SEAT := 0.09
const VIEW_DISTANCE := 45.0
const ANIMATE_DISTANCE := 26.0
const FLOOR_GAP := 2.7 ## diferença de altura a partir da qual é outro piso
const STREET_DEPTH := 5.0
const NOTICE_DISTANCE := 2.6
const TURN_SECONDS := 5.5
const OFFICE_HALF := Vector2(8.6, 16.2)

@onready var body: Humanoid = $Body

var _time := 0.0
var _talk := 0.0
var _line := 0
var _listener: Node3D
var _player: Node3D
var _manager: Node
var _check := 0.0
var _active := true
var _attention := 0.0 # segundos que ainda fica a olhar para o jogador
var _cooldown := 0.0
var _home := Transform3D.IDENTITY
var _prop: Node3D
var _sound: AudioStreamPlayer3D
var _walk := 0.0
var _walk_amount := 0.0
var _leg := 0
var _step := 1
var _wait := 0.0
var _lean := 0.0
var _stare := 0.0 # segundos parado a olhar para o jogador, com a rua inteira
## Quão arrumada está a cidade (só no Ato 3): 1 = ninguém repara no jogador; 2 = todos fazem o mesmo gesto ao mesmo tempo;
## 3 = todas as cabeças o seguem.
var order := 0
var _hands := {} # posição atual de cada mão, no espaço do corpo

func _ready() -> void:
	prompt = "Falar"
	add_to_group("loop_reset")
	add_to_group("office_workers" if view_distance <= 0.0 else "town_people")
	if talk_group != "":
		add_to_group("talk_" + talk_group)
	_home = transform
	body.rebuilt.connect(_no_shadows)
	if look:
		body.look = look
	_build_prop()
	_no_shadows()
	_build_sound()
	reset_loop()

func reset_loop() -> void:
	transform = _home
	_time = 0.0
	_talk = 0.0
	_line = 0
	_attention = 0.0
	_cooldown = 0.0
	_leg = 0
	_step = 1
	_wait = 0.0
	_walk = 0.0
	_hands.clear()
	if activity in [Activity.WALK, Activity.BROWSE] and route.size() > 1:
		position = route[0]
		rotation.y = _yaw_to(route[1] - route[0])
	if is_inside_tree():
		_animate(1.0)

# ---------------------------------------------------------------- objetos e som

func _part(mesh: Mesh, color: Color, pos: Vector3, rough := 0.8) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	mi.mesh = mesh
	mi.material_override = m
	mi.position = pos
	_prop.add_child(mi)
	return mi

func _box(size: Vector3, color: Color, pos := Vector3.ZERO) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size = size
	return _part(b, color, pos)

func _stick(radius: float, length: float, color: Color, center: float) -> void:
	var c := CylinderMesh.new()
	c.top_radius = radius * 0.5
	c.bottom_radius = radius
	c.height = length
	c.radial_segments = 6
	c.rings = 0
	_part(c, color, Vector3(0, center, 0), 0.6)

func _build_prop() -> void:
	if held == Held.NONE:
		return
	_prop = Node3D.new()
	_prop.name = "Held"
	add_child(_prop)
	match held:
		Held.MUG:
			var c := CylinderMesh.new()
			c.top_radius = 0.04; c.bottom_radius = 0.036; c.height = 0.095
			c.radial_segments = 8; c.rings = 0
			_part(c, Color(0.82, 0.8, 0.74), Vector3.ZERO, 0.4)
			var d := CylinderMesh.new()
			d.top_radius = 0.034; d.bottom_radius = 0.034; d.height = 0.004
			d.radial_segments = 8; d.rings = 0
			_part(d, Color(0.12, 0.06, 0.03), Vector3(0, 0.047, 0), 0.1)
			_box(Vector3(0.012, 0.055, 0.035), Color(0.82, 0.8, 0.74), Vector3(0, 0, 0.052))
		Held.PAPER:
			var paper := _box(Vector3(0.21, 0.003, 0.29), Color(0.88, 0.86, 0.78))
			(paper.material_override as StandardMaterial3D).albedo_texture = load("res://textures/office/report.png")
			(paper.material_override as StandardMaterial3D).uv1_scale = Vector3(3, 2, 1)
		Held.FOLDER:
			_box(Vector3(0.025, 0.31, 0.23), Color(0.72, 0.58, 0.34))
			_box(Vector3(0.016, 0.3, 0.225), Color(0.9, 0.88, 0.8), Vector3(0, 0.012, 0.004))
		Held.PHONE:
			_box(Vector3(0.035, 0.2, 0.035), Color(0.1, 0.1, 0.1))
			_box(Vector3(0.05, 0.045, 0.055), Color(0.1, 0.1, 0.1), Vector3(0, 0.085, -0.02))
			_box(Vector3(0.05, 0.045, 0.055), Color(0.1, 0.1, 0.1), Vector3(0, -0.085, -0.02))
		Held.BEER:
			var g := CylinderMesh.new()
			g.top_radius = 0.037; g.bottom_radius = 0.031; g.height = 0.12
			g.radial_segments = 8; g.rings = 0
			_part(g, Color(0.75, 0.82, 0.8) if activity == Activity.WIPE else Color(0.82, 0.48, 0.1), Vector3.ZERO, 0.15)
			if activity != Activity.WIPE:
				var foam := CylinderMesh.new()
				foam.top_radius = 0.039; foam.bottom_radius = 0.038; foam.height = 0.022
				foam.radial_segments = 8; foam.rings = 0
				_part(foam, Color(0.94, 0.9, 0.8), Vector3(0, 0.07, 0))
		Held.CLOTH:
			_box(Vector3(0.17, 0.018, 0.14), Color(0.78, 0.74, 0.64))
		Held.BAG:
			_box(Vector3(0.1, 0.26, 0.22), Color(0.84, 0.82, 0.74), Vector3(0, -0.16, 0))
			_box(Vector3(0.104, 0.07, 0.224), Color(0.16, 0.46, 0.3), Vector3(0, -0.16, 0))
			_box(Vector3(0.012, 0.05, 0.1), Color(0.7, 0.68, 0.6), Vector3(0, -0.01, 0))
		Held.BOX:
			_box(Vector3(0.1, 0.06, 0.06), Color(0.86, 0.85, 0.8))
			_box(Vector3(0.102, 0.02, 0.062), Color(0.66, 0.16, 0.14))
		Held.CIGARETTE:
			_box(Vector3(0.008, 0.008, 0.06), Color(0.9, 0.88, 0.8))
			var tip := _box(Vector3(0.009, 0.009, 0.01), Color(1, 0.35, 0.1), Vector3(0, 0, -0.034))
			(tip.material_override as StandardMaterial3D).emission_enabled = true
			(tip.material_override as StandardMaterial3D).emission = Color(1, 0.3, 0.05)
			(tip.material_override as StandardMaterial3D).emission_energy_multiplier = 3.0
		Held.CRATE:
			_box(Vector3(0.46, 0.3, 0.32), Color(0.5, 0.36, 0.2))
			for y in [-0.09, 0.0, 0.09]:
				_box(Vector3(0.47, 0.014, 0.33), Color(0.25, 0.17, 0.09), Vector3(0, y, 0))
		Held.CUE: # origem na mão direita, ao longo de +Y
			_stick(0.012, 1.45, Color(0.72, 0.5, 0.26), 0.35)
		Held.MOP: # origem na mão de cima, para baixo ao longo de +Y
			_stick(0.012, 1.4, Color(0.6, 0.48, 0.3), 0.55)
			_box(Vector3(0.3, 0.07, 0.16), Color(0.75, 0.74, 0.68), Vector3(0, 1.22, 0))
		Held.ROD:
			_stick(0.011, 2.6, Color(0.16, 0.14, 0.12), 1.15)

## As luzes do escritório não fazem sombras: sem isto, só pesava nos candeeiros da rua.
func _no_shadows() -> void:
	for c in body.get_children(true):
		if c is MeshInstance3D:
			(c as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for n in c.find_children("*", "MeshInstance3D", true, false):
			(n as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _build_sound() -> void:
	var path := ""
	if activity == Activity.TYPE:
		path = "res://audio/office/typing_loop.wav"
	elif talk_group != "" or activity == Activity.PHONE:
		path = "res://audio/office/murmur_low.wav" if look == null or look.body_type == CharacterLook.BodyType.MALE else "res://audio/office/murmur_high.wav"
	if path == "" or not ResourceLoader.exists(path):
		return
	_sound = AudioStreamPlayer3D.new()
	_sound.name = "Sound"
	var wav := load(path) as AudioStreamWAV
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = int(wav.get_length() * wav.mix_rate)
	_sound.stream = wav
	_sound.position = Vector3(0, 1.1, -0.2)
	_sound.unit_size = 1.6
	_sound.max_distance = 11.0
	_sound.volume_db = -11.0 if activity == Activity.TYPE else -15.0
	_sound.pitch_scale = 0.94 + 0.13 * absf(sin(seed_offset * 7.3))
	_sound.attenuation_filter_cutoff_hz = 3500.0
	add_child(_sound)

func _play(on: bool) -> void:
	if _sound == null:
		return
	if on and not _sound.playing:
		_sound.play(fmod(seed_offset * 1.7, 4.0))
	elif not on and _sound.playing:
		_sound.stop()

# ---------------------------------------------------------------- ciclo

func _process(delta: float) -> void:
	_check -= delta
	if _check <= 0.0:
		_check = 0.25
		_update_visibility()
	if not _active:
		return
	_time = _shared_time() if order >= 2 else _time + delta
	_talk = maxf(_talk - delta, 0.0)
	_notice(delta)
	if activity == Activity.WALK:
		_walk_route(delta)
	elif activity == Activity.BROWSE:
		_browse(delta)
	_animate(delta)

func _find_player() -> Node3D:
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
	return _player

## Só se anima quem está perto. Dentro do edifício só existe o piso do jogador;
## da rua só se vê quem está perto dos vidros da fachada.
func _update_visibility() -> void:
	var p := _find_player()
	if p == null:
		return
	var d := global_position.distance_to(p.global_position)
	if view_distance > 0.0:
		visible = d < view_distance
		_active = visible and is_visible_in_tree()
		if not _active:
			_play(false)
		return
	var show := d < VIEW_DISTANCE
	var parent := get_parent() as Node3D
	if show and parent:
		var l := parent.to_local(p.global_position)
		var inside := absf(l.x) < OFFICE_HALF.x and l.z < 0.0 and l.z > -OFFICE_HALF.y
		if inside:
			show = absf(p.global_position.y - global_position.y) < FLOOR_GAP
		else:
			show = position.z > -STREET_DEPTH
	visible = show
	_active = show and d < ANIMATE_DISTANCE
	if not _active:
		_play(false)

func _loop() -> int:
	return game_state().loop_count if game_state() else 1

## Repara em quem se aproxima. No 1.º loop dá só uma olhadela; a partir do 3.º não tira os olhos do jogador.
func _notice(delta: float) -> void:
	_stare = maxf(_stare - delta, 0.0)
	if _stare > 0.0:
		_attention = maxf(_attention, 0.2)
	_cooldown = maxf(_cooldown - delta, 0.0)
	_attention = maxf(_attention - delta, 0.0)
	var p := _find_player()
	if p == null or activity in [Activity.AUDIENCE, Activity.SLEEP, Activity.LIE]:
		return
	var l := to_local(p.global_position)
	if order > 0:
		if order >= 3 and l.length() < 18.0:
			_attention = 0.6
		return
	var near := Vector2(l.x, l.z).length() < NOTICE_DISTANCE and absf(l.y) < 1.5
	var ahead := l.z < 0.7
	if not near or not ahead:
		return
	if _loop() >= 3:
		_attention = 0.6
	elif _cooldown <= 0.0:
		_attention = 1.6 + 1.2 * absf(sin(seed_offset * 3.1))
		_cooldown = _attention + (9.0 if _loop() == 1 else 4.0)

func _watching() -> bool:
	return (_talk > 0.0 or _attention > 0.0) and is_instance_valid(_find_player())

## Tempo partilhado por todos (o do dia), para as conversas baterem certo e se repetirem em cada loop.
func _shared_time() -> float:
	if not is_instance_valid(_manager):
		_manager = get_tree().get_first_node_in_group("loop_manager")
	return _manager.game_seconds() / _manager.time_scale if _manager else _time

## Quem tem a palavra neste momento no grupo de conversa.
func _speaker() -> Node3D:
	if talk_group == "":
		return null
	var members := get_tree().get_nodes_in_group("talk_" + talk_group)
	if members.is_empty():
		return null
	var turn := int(_shared_time() / TURN_SECONDS)
	for m in members:
		# quem apresenta fala dois em cada três turnos
		if m.activity == Activity.PRESENT and turn % 3 != 2:
			return m
	return members[absi(hash("%s%d" % [talk_group, turn])) % members.size()]

# ---------------------------------------------------------------- andar

func _yaw_to(dir: Vector3) -> float:
	return atan2(-dir.x, -dir.z)

func _walk_route(delta: float) -> void:
	var moving := false
	if route.size() > 1 and _talk <= 0.0 and _stare <= 0.0:
		if _wait > 0.0:
			_wait -= delta
		else:
			var goal := route[_leg + _step]
			var to := goal - position
			to.y = 0.0
			if to.length() < 0.05:
				_leg += _step
				if _leg + _step >= route.size() or _leg + _step < 0:
					_step = -_step
					_wait = wait_time
			elif _blocked(to.normalized()):
				_attention = maxf(_attention, 0.5)
			else:
				var yaw := _yaw_to(to)
				rotation.y = rotate_toward(rotation.y, yaw, delta * 4.0)
				if absf(angle_difference(rotation.y, yaw)) < 0.6:
					position += to.normalized() * minf(speed * delta, to.length())
					moving = true
	_walk_amount = move_toward(_walk_amount, 1.0 if moving else 0.0, delta * 4.0)
	if moving:
		_walk += delta * speed * 5.0

## Volta fechada: anda até à paragem, vira-se para o que lá está, mexe-lhe e segue.
func _browse(delta: float) -> void:
	var moving := false
	if route.size() > 1 and _talk <= 0.0 and _stare <= 0.0:
		var goal := route[_leg]
		var to := goal - position
		if _wait > 0.0:
			_wait -= delta
			if _leg < stop_look.size():
				var face := stop_look[_leg] - position
				rotation.y = lerp_angle(rotation.y, _yaw_to(face), _ease(delta, 4.0))
			if _wait <= 0.0:
				_leg = (_leg + 1) % route.size()
		elif to.length() < 0.06:
			_wait = stop_wait[_leg] if _leg < stop_wait.size() else 0.0
			if _wait <= 0.0:
				_leg = (_leg + 1) % route.size()
		elif _blocked(to.normalized()):
			_attention = maxf(_attention, 0.5)
		else:
			var yaw := _yaw_to(to)
			rotation.y = rotate_toward(rotation.y, yaw, delta * 4.5)
			if absf(angle_difference(rotation.y, yaw)) < 0.7:
				position += to.normalized() * minf(speed * delta, to.length())
				moving = true
	_walk_amount = move_toward(_walk_amount, 1.0 if moving else 0.0, delta * 4.0)
	if moving:
		_walk += delta * speed * 5.0

func _carrying() -> bool:
	if carry_from < 0:
		return true
	if carry_from <= carry_to:
		return _leg > carry_from and _leg <= carry_to
	return _leg > carry_from or _leg <= carry_to

func _blocked(dir: Vector3) -> bool:
	var p := _find_player()
	if p == null:
		return false
	var parent := get_parent() as Node3D
	var to := parent.to_local(p.global_position) - position
	if absf(to.y) > 1.2:
		return false
	to.y = 0.0
	return to.length() < 1.0 and to.normalized().dot(dir) > 0.3

# ---------------------------------------------------------------- poses

func _wave(period: float, phase := 0.0) -> float:
	return sin((_time + seed_offset * 5.0) * TAU / period + phase)

## 0..1 durante uma parte de cada ciclo, com entrada e saída suaves.
func _pulse(period: float, from: float, to: float, ease_ := 0.05) -> float:
	var t := fposmod((_time + seed_offset * 3.7) / period, 1.0)
	return smoothstep(from, from + ease_, t) * (1.0 - smoothstep(to - ease_, to, t))

func _ease(delta: float, rate: float) -> float:
	return 1.0 - exp(-delta * rate)

func _sit(delta: float, lean: float, shin := 0.0, splay := 0.12) -> void:
	_lean = lerpf(_lean, lean, _ease(delta, 3.0))
	var hip := seat_height + HIP_ABOVE_SEAT
	var knee := hip - foot_height
	body.basis = Basis(Vector3.RIGHT, -_lean)
	body.position = Vector3(0, hip, 0.06) - body.basis * Vector3(0, body.hip_y, 0)
	for side in ["L", "R"]:
		var sh: float = shin + (0.12 if side == "R" else -0.06)
		var thigh := acos(clampf((knee - body.shin_len * cos(sh)) / body.thigh_len, -0.2, 1.0))
		body.pose_leg(side, thigh + _lean, sh + _lean, splay)

func _stand(delta: float) -> void:
	_lean = lerpf(_lean, 0.015 * _wave(5.0), _ease(delta, 3.0))
	var shift := 0.025 * _wave(9.0)
	body.basis = Basis(Vector3.BACK, shift * 0.6) * Basis(Vector3.RIGHT, -_lean)
	body.position = Vector3(shift, 0, 0)
	body.pose_leg("L", 0.03, -0.02, 0.1)
	body.pose_leg("R", -0.02, -0.08, 0.1)

## Mão num ponto do espaço do funcionário, com movimento suave.
func _hand(side: String, point: Vector3, delta: float, rate := 7.0) -> void:
	var target := body.transform.affine_inverse() * point
	var now: Vector3 = _hands.get(side, target)
	now = now.lerp(target, _ease(delta, rate))
	_hands[side] = now
	body.reach(side, now)

func _hand_pos(side: String) -> Vector3:
	var h := body.joint("Arm%s/Elbow/Hand" % side)
	return to_local(h.global_position) if h else Vector3.ZERO

func _gaze(point: Vector3, delta: float, rate := 4.0) -> void:
	var pivot := body.joint("HeadPivot")
	if pivot == null:
		return
	var d := body.transform.affine_inverse() * point - (pivot.position + Vector3(0, 0.09, 0))
	var yaw := clampf(atan2(-d.x, -d.z), -1.15, 1.15)
	var pitch := clampf(atan2(d.y, Vector2(d.x, d.z).length()), -0.75, 0.5)
	pivot.quaternion = pivot.quaternion.slerp(Quaternion.from_euler(Vector3(pitch, yaw, 0)), _ease(delta, rate))

func _head_height() -> float:
	return (seat_height + HIP_ABOVE_SEAT + 0.72) if seat_height > 0.0 else 1.6

func _head_of(n: Node3D) -> Vector3:
	return to_local(n.global_position + Vector3(0, n._head_height() if n.has_method("_head_height") else 1.6, 0))

func _animate(delta: float) -> void:
	if body.joint("HeadPivot") == null:
		return
	var watching := _watching()
	var speaker := _speaker()
	var speaking := speaker == self or (activity == Activity.PHONE and _pulse(13.0, 0.0, 0.6) > 0.5)
	var gaze := look_point
	if speaker and speaker != self:
		gaze = _head_of(speaker)
	var breath := 0.008 * _wave(3.8)
	if seat_height > 0.0:
		pass
	elif not activity in [Activity.WALK, Activity.BROWSE, Activity.LIE]:
		_stand(delta)
	match activity:
		Activity.TYPE:
			# de vez em quando encosta-se para trás a ler, ou pega no rato
			var rest := _pulse(31.0, 0.7, 0.86)
			var mouse := _pulse(17.0, 0.55, 0.75)
			var stopped := watching and (_talk > 0.0 or _loop() >= 3)
			_sit(delta, lerpf(0.16, -0.1, rest) + breath, -0.1)
			var typing := rest < 0.2 and not stopped
			var kl := work_point + Vector3(-0.1, 0.035, 0.03)
			var kr := work_point + Vector3(0.1, 0.035, 0.03).lerp(Vector3(0.36, 0.03, 0.05), mouse)
			if typing:
				kl += Vector3(0.035 * _wave(0.83), 0.014 * _wave(0.21), 0.012 * _wave(0.61))
				if mouse < 0.5:
					kr += Vector3(0.035 * _wave(0.71, 1.0), 0.014 * _wave(0.19, 2.0), 0.012 * _wave(0.53))
				else:
					kr += Vector3(0.02 * _wave(1.3), 0, 0.02 * _wave(1.7))
			elif rest >= 0.2:
				kl = Vector3(-0.2, seat_height + 0.24, -0.12)
				kr = Vector3(0.2, seat_height + 0.24, -0.12)
			_hand("L", kl, delta, 14.0)
			_hand("R", kr, delta, 14.0)
			gaze = look_point if _pulse(7.0, 0.0, 0.18) < 0.5 else work_point
			_play(typing and mouse < 0.5)
		Activity.MEETING:
			var note := _pulse(19.0, 0.2, 0.55)
			_sit(delta, (0.14 if speaking else 0.02 + 0.08 * note) + breath, 0.05)
			var l := work_point + Vector3(-0.16, 0.0, 0.0)
			var r := work_point + Vector3(0.12, 0.0, 0.0)
			if speaking:
				r += Vector3(0.05 * _wave(1.9), 0.13 + 0.07 * _wave(1.3), 0.02 * _wave(2.3))
				l += Vector3(0.0, 0.05 + 0.05 * maxf(_wave(2.7), 0.0), 0.0)
				gaze = look_point + Vector3(0.7 * _wave(6.0), 0, 0)
			elif note > 0.5:
				r += Vector3(0.03 * _wave(0.9), 0.008 * _wave(0.3), 0.012 * _wave(0.37))
				gaze = work_point if _pulse(5.0, 0.0, 0.6) > 0.5 else gaze
			_hand("L", l, delta)
			_hand("R", r, delta)
		Activity.PRESENT:
			var point := _pulse(12.0, 0.1, 0.45)
			var r := Vector3(0.24, 1.05, -0.3) + Vector3(0.05 * _wave(1.7), 0.09 * _wave(1.25), 0)
			var l := Vector3(-0.22, 1.0, -0.28) + Vector3(0, 0.05 * _wave(2.1), 0)
			if work_point.length() > 0.01:
				r = r.lerp(work_point, point)
			if not speaking:
				r = Vector3(0.12, 0.95, -0.2)
				l = Vector3(-0.1, 0.95, -0.22)
			_hand("L", l, delta, 5.0)
			_hand("R", r, delta, 5.0)
			gaze = work_point + Vector3(0, 0.1, 0) if point > 0.5 and speaking and work_point.x > 0.3 else gaze + Vector3(0.8 * _wave(7.0), 0, 0)
		Activity.LOUNGE:
			_sit(delta, -0.2 + breath, 0.3, 0.16)
			_hand("L", Vector3(-0.27, seat_height + 0.2, -0.16), delta)
			_drink("R", Vector3(0.2, seat_height + 0.25, -0.26), delta)
			if held == Held.PAPER:
				_read(delta, Vector3(0, seat_height + 0.42, -0.36))
				gaze = Vector3(0, seat_height + 0.42, -0.4)
		Activity.COFFEE, Activity.CHAT:
			if seat_height > 0.0:
				_sit(delta, 0.05 + breath, 0.0)
				_hand("L", work_point + Vector3(-0.14, 0, 0), delta)
				_drink("R", work_point + Vector3(0.14, 0.04, 0.02), delta)
			else:
				body.swing_arm("L", 0.04 * _wave(6.0), 0.25, _ease(delta, 5.0))
				if speaking:
					_hand("L", Vector3(-0.2 + 0.05 * _wave(1.8), 1.08 + 0.07 * _wave(1.25), -0.28), delta, 5.0)
				else:
					_hands.erase("L")
				_drink("R", Vector3(0.14, 1.08, -0.26), delta)
		Activity.PHONE:
			if seat_height > 0.0:
				_sit(delta, -0.04 + breath, 0.05)
			var ear := body.joint("HeadPivot").global_transform * Vector3(0.13, 0.03, -0.03)
			_hand("R", to_local(ear), delta, 10.0)
			if seat_height > 0.0:
				_hand("L", work_point + Vector3(-0.12 + 0.03 * _wave(2.0), 0.05 * maxf(_wave(1.6), 0.0) if speaking else 0.0, 0), delta)
			else:
				_hand("L", Vector3(-0.2, 1.0 + (0.08 * _wave(1.5) if speaking else 0.0), -0.24), delta, 5.0)
			gaze = look_point + Vector3(0.6 * _wave(11.0), 0.2 * _wave(8.0), 0)
		Activity.READ:
			var at := Vector3(0, (seat_height + 0.52) if seat_height > 0.0 else 1.16, -0.33)
			if seat_height > 0.0:
				_sit(delta, -0.06 + breath, 0.1)
			_read(delta, at)
			gaze = at + Vector3(0, -0.04, -0.05)
			if _pulse(14.0, 0.75, 0.95) > 0.5:
				gaze = look_point
		Activity.AUDIENCE:
			_sit(delta, -0.13 + breath, 0.1)
			_hand("L", Vector3(-0.12, seat_height + 0.22, -0.24), delta)
			_hand("R", Vector3(0.12, seat_height + 0.22, -0.24), delta)
			# alguns vão adormecendo e acordam de repente
			if sin(seed_offset * 12.9) > 0.45:
				var nod := fposmod((_time + seed_offset * 4.0) / 11.0, 1.0)
				gaze = look_point.lerp(Vector3(0, 0.5, -0.5), smoothstep(0.2, 0.85, nod) * (1.0 - smoothstep(0.93, 0.96, nod)))
		Activity.FILE:
			var dig := 0.05 * _wave(1.1)
			_lean = lerpf(_lean, 0.2, _ease(delta, 4.0))
			body.basis = Basis(Vector3.RIGHT, -_lean)
			body.position = Vector3(0, body.hip_y, 0) - body.basis * Vector3(0, body.hip_y, 0)
			body.pose_leg("L", 0.03 + _lean, _lean, 0.08)
			body.pose_leg("R", -0.03 + _lean, -0.06 + _lean, 0.08)
			_hand("L", work_point + Vector3(-0.11 + dig, 0.02, 0), delta)
			_hand("R", work_point + Vector3(0.11 - dig * 0.6, 0.02 + 0.04 * maxf(_wave(1.7), 0.0), dig), delta)
			gaze = work_point
		Activity.WIPE:
			# limpa o copo ou o balcão em círculos; de vez em quando passa para outro sítio
			var spot := 0.22 * _wave(23.0)
			var c := work_point + Vector3(spot, 0.03, 0)
			if held == Held.BEER:
				_hand("L", Vector3(-0.07, 1.08, -0.3), delta)
				_hand("R", Vector3(0.05 + 0.02 * _wave(0.8), 1.12 + 0.03 * _wave(0.8, 1.5), -0.3), delta, 12.0)
				gaze = Vector3(0, 1.05, -0.4) if _pulse(11.0, 0.0, 0.5) > 0.5 else look_point
			else:
				_hand("R", c + Vector3(0.12 * _wave(1.5), 0, 0.07 * _wave(1.5, PI / 2)), delta, 12.0)
				_hand("L", work_point + Vector3(-0.3, 0.02, 0.04), delta)
				gaze = c if _pulse(9.0, 0.0, 0.6) > 0.5 else look_point
		Activity.SERVE:
			# vira-se para a prateleira, tira uma coisa e pousa-a no balcão
			var fetch := _pulse(19.0, 0.15, 0.45, 0.08)
			if _talk <= 0.0 and _attention <= 0.0:
				rotation.y = _home.basis.get_euler().y + PI * fetch
			if fetch > 0.5:
				_hand("R", Vector3(0.12, 1.45 + 0.12 * _wave(6.0), -0.42), delta, 5.0)
				_hand("L", Vector3(-0.12, 1.3, -0.36), delta, 5.0)
				gaze = Vector3(0.05, 1.45, -0.7)
			else:
				_hand("L", work_point + Vector3(-0.2, 0.02, 0.02), delta, 5.0)
				_hand("R", work_point + Vector3(0.12 + 0.04 * _wave(2.1), 0.03 + 0.04 * maxf(_wave(1.7), 0.0), 0), delta, 5.0)
				gaze = gaze if _pulse(8.0, 0.0, 0.55) > 0.5 else work_point
		Activity.BROWSE:
			_animate_walk(delta)
			gaze = Vector3(0.3 * _wave(9.0), 1.45, -2.0)
			if _walk_amount < 0.3 and _wait > 0.0 and _leg < stop_look.size():
				var thing := to_local((get_parent() as Node3D).to_global(stop_look[_leg]))
				gaze = thing
				if Vector2(thing.x, thing.z).length() < 1.1 and _pulse(7.0, 0.15, 0.7, 0.12) > 0.4:
					_hand("R", thing.limit_length(1.6) + Vector3(0.03 * _wave(2.3), 0.02 * _wave(1.9), 0.1), delta, 4.0)
				else:
					_hands.erase("R")
			else:
				_hands.erase("R")
		Activity.CUE:
			# debruça-se, mede a tacada e volta a endireitar-se
			var aim := _pulse(15.0, 0.2, 0.75, 0.08)
			_lean = 0.75 * aim
			body.basis = Basis(Vector3.RIGHT, -_lean)
			body.position = Vector3(0, body.hip_y, 0.1 * aim) - body.basis * Vector3(0, body.hip_y, 0)
			body.pose_leg("L", 0.16 * aim + _lean, _lean, 0.1)
			body.pose_leg("R", -0.2 * aim + _lean, -0.26 * aim + _lean, 0.1)
			var stroke := 0.07 * _wave(1.4) * smoothstep(0.8, 1.0, aim)
			_hand("L", Vector3(-0.2, 1.2, -0.2).lerp(Vector3(-0.04, 0.93, -0.62), aim), delta, 8.0)
			_hand("R", Vector3(0.1, 0.85, -0.16).lerp(Vector3(0.18, 1.0, 0.08 + stroke), aim), delta, 12.0)
			gaze = Vector3(0, 0.9, -1.6)
		Activity.SLEEP:
			_sit(delta, 0.62 + breath, 0.0)
			_hand("L", work_point + Vector3(-0.18, 0.05, 0.02), delta)
			_hand("R", work_point + Vector3(0.16, 0.05, -0.03), delta)
			gaze = Vector3(0.5, work_point.y - 0.2, -0.35)
		Activity.LIE:
			_lie(breath)
			gaze = Vector3(look_point.x, 3.0, 0.4)
		Activity.MOP:
			var push := _wave(1.9)
			_lean = 0.16 + 0.05 * push
			body.basis = Basis(Vector3.RIGHT, -_lean)
			body.position = Vector3(0, body.hip_y, 0) - body.basis * Vector3(0, body.hip_y, 0)
			body.pose_leg("L", 0.16 + _lean, 0.1 + _lean, 0.08)
			body.pose_leg("R", -0.14 + _lean, -0.2 + _lean, 0.08)
			_hand("L", Vector3(-0.02, 1.12, -0.26 - 0.05 * push), delta, 12.0)
			_hand("R", Vector3(0.1, 0.82, -0.34 - 0.1 * push), delta, 12.0)
			gaze = Vector3(0, 0, -1.0)
		Activity.FISH:
			if seat_height > 0.0:
				_sit(delta, 0.05 + breath, -0.1)
			var base := (seat_height + 0.3) if seat_height > 0.0 else 1.02
			var tug := 0.05 * maxf(_wave(0.7), 0.0) * _pulse(21.0, 0.6, 0.75)
			_hand("L", Vector3(-0.03, base + 0.08 + tug, -0.4), delta)
			_hand("R", Vector3(0.05, base, -0.24), delta)
			gaze = Vector3(0.6 * _wave(17.0), 0.0, -4.0)
		Activity.REPAIR:
			_sit(delta, 0.34 + breath, 0.0)
			_hand("L", work_point + Vector3(-0.07, 0.03, 0.02), delta)
			_hand("R", work_point + Vector3(0.07 + 0.012 * _wave(0.7), 0.05 + 0.012 * _wave(0.43), 0.012 * _wave(0.9)), delta, 12.0)
			gaze = work_point
		Activity.FOLD:
			var t := fposmod((_time + seed_offset) / 5.0, 1.0)
			var open := 0.24 - 0.16 * smoothstep(0.2, 0.5, t) + 0.16 * smoothstep(0.85, 1.0, t)
			var lift := 0.22 * sin(PI * clampf(t / 0.6, 0.0, 1.0))
			_lean = 0.12
			_hand("L", work_point + Vector3(-open, 0.04 + lift, 0), delta, 9.0)
			_hand("R", work_point + Vector3(open, 0.04 + lift, 0), delta, 9.0)
			gaze = work_point
		Activity.STAND:
			if held == Held.CIGARETTE:
				var puff := _pulse(12.0, 0.3, 0.5, 0.08)
				var mouth := to_local(body.joint("HeadPivot").global_transform * Vector3(0.02, 0.0, -0.14))
				_hand("R", Vector3(0.2, 1.0, -0.24).lerp(mouth, puff), delta, 6.0)
			elif held == Held.CUE:
				_hand("R", Vector3(0.24, 1.1, -0.24), delta)
			else:
				body.swing_arm("R", 0.03 * _wave(6.0), 0.2, _ease(delta, 5.0))
			body.swing_arm("L", 0.03 * _wave(7.0), 0.22, _ease(delta, 5.0))
		Activity.WALK:
			_animate_walk(delta)
			gaze = Vector3(0.5 * _wave(9.0) * (1.0 - _walk_amount), 1.5, -2.0)
	if activity != Activity.TYPE:
		_play(speaking and _talk <= 0.0)
	if watching:
		var cam := _find_player().get_node_or_null("Head") as Node3D
		gaze = to_local(cam.global_position if cam else _find_player().global_position + Vector3.UP * 1.6)
	if _talk > 0.0 and seat_height <= 0.0 and activity != Activity.LIE and is_instance_valid(_listener):
		var parent := get_parent() as Node3D
		var dir := parent.to_local(_listener.global_position) - position
		rotation.y = lerp_angle(rotation.y, _yaw_to(dir), _ease(delta, 4.0))
	elif _stare > 0.0 and seat_height <= 0.0 and activity != Activity.LIE:
		rotation.y = lerp_angle(rotation.y, _yaw_to((get_parent() as Node3D).to_local(_find_player().global_position) - position), _ease(delta, 9.0))
	elif not activity in [Activity.WALK, Activity.BROWSE, Activity.SERVE]:
		rotation.y = lerp_angle(rotation.y, _home.basis.get_euler().y, _ease(delta, 3.0))
	_gaze(gaze, delta, 5.0 if watching else 3.0)
	_place_prop()

## Deitado de costas, com a cabeça para +Z e à altura de seat_height.
func _lie(breath: float) -> void:
	body.basis = Basis(Vector3.RIGHT, PI / 2)
	body.position = Vector3(0, seat_height + 0.11 + breath * 0.5, -0.85)
	body.pose_leg("L", 0.0, 0.0, 0.05)
	body.pose_leg("R", 0.0, 0.0, 0.05)
	body.swing_arm("L", 0.12, 0.1)
	body.swing_arm("R", 0.12, 0.1)

func _drink(side: String, rest: Vector3, delta: float) -> void:
	var sip := _pulse(16.0, 0.4, 0.58, 0.07) if held in [Held.MUG, Held.BEER] and _talk <= 0.0 else 0.0
	var mouth := to_local(body.joint("HeadPivot").global_transform * Vector3(0.02, 0.0, -0.16))
	_hand(side, rest.lerp(mouth + Vector3(0.03, -0.02, -0.02), sip), delta, 6.0)

func _read(delta: float, at: Vector3) -> void:
	_hand("L", at + Vector3(-0.12, 0, 0.02 + 0.01 * _wave(4.0)), delta)
	_hand("R", at + Vector3(0.12, 0, 0.02), delta)

func _animate_walk(delta: float) -> void:
	_lean = 0.03 * _walk_amount
	body.basis = Basis(Vector3.RIGHT, -_lean)
	body.position = Vector3(0, absf(sin(_walk)) * 0.025 * _walk_amount, 0)
	body.walk_pose(_walk, _walk_amount)
	match held:
		Held.MUG:
			_hand("R", Vector3(0.16, 1.05, -0.27), delta)
		Held.FOLDER:
			_hand("L", Vector3(-0.12, 1.02, -0.17), delta)
		Held.PAPER:
			_read(delta, Vector3(0, 1.12, -0.33))
		Held.CRATE:
			if _carrying():
				_hand("L", Vector3(-0.2, 1.02, -0.32), delta, 12.0)
				_hand("R", Vector3(0.2, 1.02, -0.32), delta, 12.0)
			else:
				_hands.clear()

func _place_prop() -> void:
	if _prop == null:
		return
	if carry_from >= 0:
		_prop.visible = _carrying()
	match held:
		Held.MUG, Held.BEER when activity != Activity.WIPE:
			_prop.position = _hand_pos("R") + Vector3(-0.045, 0.02, -0.01)
			var lift := clampf((_prop.position.y - _head_height() + 0.2) * 6.0, 0.0, 1.0)
			_prop.basis = Basis(Vector3.RIGHT, 0.5 * lift)
		Held.PAPER:
			_prop.position = (_hand_pos("L") + _hand_pos("R")) * 0.5 + Vector3(0, 0.04, -0.02)
			_prop.basis = Basis(Vector3.RIGHT, 0.75)
		Held.FOLDER:
			_prop.position = _hand_pos("L") + Vector3(-0.03, 0.06, 0.02)
			_prop.basis = Basis(Vector3.UP, 1.1)
		Held.PHONE:
			var pivot := body.joint("HeadPivot")
			_prop.global_transform = pivot.global_transform * Transform3D(Basis(Vector3.RIGHT, 0.35) * Basis(Vector3.UP, PI / 2), Vector3(0.125, 0.05, -0.02))
		Held.BEER: # o copo que o empregado seca
			_prop.position = _hand_pos("L") + Vector3(0.05, 0.05, -0.02)
		Held.CLOTH:
			_prop.position = _hand_pos("R") + Vector3(0, -0.045, -0.03)
		Held.BAG:
			_prop.position = _hand_pos("L") + Vector3(0, -0.06, 0)
			_prop.basis = Basis(Vector3.RIGHT, 0.06 * sin(_walk) * _walk_amount)
		Held.BOX:
			_prop.position = _hand_pos("R") + Vector3(-0.05, 0.01, -0.03)
		Held.CIGARETTE:
			_prop.position = _hand_pos("R") + Vector3(-0.03, 0.02, -0.05)
		Held.CRATE:
			_prop.position = (_hand_pos("L") + _hand_pos("R")) * 0.5 + Vector3(0, 0.02, -0.04)
		Held.CUE, Held.MOP, Held.ROD:
			var a := _hand_pos("R")
			var b := _hand_pos("L")
			if held == Held.CUE and activity != Activity.CUE:
				b = a + Vector3(0.0, 1.0, 0.0)
			elif held == Held.MOP:
				a = _hand_pos("L")
				b = _hand_pos("R")
			var dir := (b - a).normalized()
			if dir.length() > 0.5:
				var side := dir.cross(Vector3.BACK if absf(dir.z) < 0.9 else Vector3.UP).normalized()
				_prop.basis = Basis(side, dir, side.cross(dir))
				_prop.position = a

# ---------------------------------------------------------------- falar

## Larga o que está a fazer e fica virado para o jogador durante uns segundos.
func stare(seconds: float) -> void:
	_stare = seconds

## Troca de cara e de cabelo, mas mantém a roupa.
func wear_face(other: CharacterLook) -> void:
	var l: CharacterLook = look.duplicate()
	l.body_type = other.body_type
	l.face_texture = other.face_texture
	l.skin_color = other.skin_color
	l.hair = other.hair
	l.hair_color = other.hair_color
	if l.bottom == CharacterLook.Bottom.SKIRT:
		l.bottom = CharacterLook.Bottom.TROUSERS
	look = l

## A cidade arruma-se mais um bocado.
func keep_order(level: int) -> void:
	order = level
	if order >= 2:
		seed_offset = 1.0
		speed = 1.2

## Larga tudo o que estava a fazer e entra na formatura. Cada pessoa só sabe dizer uma palavra.
func fall_in(point: Vector3, yaw: float, word: String) -> void:
	activity = Activity.STAND
	route.clear()
	seat_height = 0.0
	talk_group = ""
	look_point = Vector3(0, 1.6, -3.0)
	transform = Transform3D(Basis(Vector3.UP, yaw), point)
	_home = transform
	if _prop:
		_prop.visible = false
	_play(false)
	lines.assign([word])
	who = ""
	reset_loop()

func interact(player: Node) -> void:
	if player.talk(self):
		return
	_listener = player as Node3D
	_talk = talk_time
	var pool := lines
	if _loop() >= 3 and not lines_loop_3.is_empty():
		pool = lines_loop_3
	elif _loop() >= 2 and not lines_loop_2.is_empty():
		pool = lines_loop_2
	if pool.is_empty():
		return
	var text: String = pool[_line % pool.size()]
	if "%USER%" in text: # sabe o nome de quem está ao computador (só se mostra)
		text = text.replace("%USER%", Intake.system_user())
	player.show_message("%s: %s" % [who, text] if who != "" else text, talk_time)
	_line += 1
