extends CharacterBody3D
## Controlo em primeira pessoa: WASD, rato, Shift para correr, E para interagir. Esc abre o menu (autoload Settings).
## Clique na roda do rato (ou gatilho esquerdo) mantido = zoom. Também funciona com comando
## (Xbox, 8BitDo e outros): stick esquerdo anda, stick direito olha, A interage, L3/LB corre.

@export var walk_speed := 2.6
@export var sprint_speed := 4.2
@export var mouse_sensitivity := 0.0022
@export var bob_amount := 0.035
@export var bob_speed := 9.0
## Altura máxima de um degrau que o jogador sobe sozinho (passeios, escadas).
@export var max_step_height := 0.35
## Abanar da câmara ao andar (graus): inclinação lateral e aceno.
@export var sway_roll_deg := 0.7
@export var sway_pitch_deg := 0.35
@export var footstep_db := -9.0
## Ampliação enquanto se mantém o zoom carregado (2 = duas vezes mais perto).
@export var zoom_factor := 2.0
## Velocidade de olhar com o stick direito (radianos por segundo no máximo).
@export var stick_look_speed := 2.6
@export var invert_stick_y := false

const STEP_SURFACES := ["pavement", "road", "wood", "carpet", "metal"]
## Ganho extra por superfície (dB) e variação de tom: a alcatifa é mais abafada.
const STEP_GAIN := {"pavement": 0.0, "road": 0.0, "wood": -1.5, "carpet": -4.0, "metal": -2.0}
const STEP_PITCH := {"pavement": 1.04, "road": 0.97, "wood": 1.0, "carpet": 1.0, "metal": 1.0}
static var STEPS := {}

var _bob_time := 0.0
var _head_height := 0.0
var _reading := false
## Preso no sítio (teclado do elevador, ficha do hospital, fim do ato). Ao contrário de uma nota, o E não o solta.
var locked := false
## Passos dados por ordem de outra pessoa (x = lado, y = frente e trás). INF = quem manda é o jogador.
var puppet := Vector2.INF
## O que as pernas fazem ao que se lhes pede: 1 = normal, menos = mais devagar, negativo = ao contrário.
var legs := 1.0
var _message_time := 0.0
var _step_index := 0
var _last_step := -1
var _walk_amount := 0.0
var _strafe := 0.0
var _steps: AudioStreamPlayer
var _rng := RandomNumberGenerator.new()
## Campo de visão sem zoom (o god mode muda este valor).
var base_fov := 70.0
var _zoom := 0.0 # 0 = normal, 1 = zoom completo
## Plano mais fechado durante uma conversa, de 0 a 1 (controlado pelo nó Cinematics).
var focus := 0.0
## Levantar da cama, de 1 (deitado, a olhar para o teto) a 0 (de pé).
var waking := 0.0
var _breath := 0.0
## Conversas com escolhas (scripts/dialogue/conversation.gd).
var conversation: Conversation
@onready var body: Node3D = get_node_or_null("Body")
@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D
@onready var interact_ray: RayCast3D = $Head/Camera3D/InteractRay
@onready var prompt_label: Label = $HUD/Prompt
@onready var message_label: Label = $HUD/Message
@onready var reading_panel: PanelContainer = $HUD/Reading
@onready var reading_text: Label = $HUD/Reading/Text

func _ready() -> void:
	add_to_group("player")
	floor_snap_length = max_step_height
	_head_height = head.position.y
	base_fov = camera.fov
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	reading_panel.visible = false
	message_label.text = ""
	conversation = Conversation.new(self)
	$HUD.add_child(conversation)
	_steps = AudioStreamPlayer.new()
	_steps.name = "Footsteps"
	_steps.volume_db = footstep_db
	add_child(_steps)
	if STEPS.is_empty():
		for surf in STEP_SURFACES:
			var list: Array = []
			for i in 12:
				var path := "res://audio/steps/step_%s_%d.wav" % [surf, i]
				if ResourceLoader.exists(path):
					list.append(load(path))
			STEPS[surf] = list

func _unhandled_input(event: InputEvent) -> void:
	if locked:
		return
	if _reading:
		if event.is_action_pressed("interact") or event.is_action_pressed("ui_cancel"):
			_reading = false
			reading_panel.visible = false
			get_viewport().set_input_as_handled() # o Esc fecha a nota sem abrir o menu
		return
	if conversation.handle(event):
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_look(event.relative * mouse_sensitivity * _look_scale())
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event.is_action_pressed("interact"):
		_try_interact()

## Com zoom a câmara roda mais devagar, para a mira não ficar nervosa.
func _look_scale() -> float:
	return tan(deg_to_rad(camera.fov) * 0.5) / tan(deg_to_rad(base_fov) * 0.5)

func _look(rel: Vector2) -> void:
	rotate_y(-rel.x)
	head.rotate_x(-rel.y)
	head.rotation.x = clamp(head.rotation.x, deg_to_rad(-85), deg_to_rad(85))

func _process(delta: float) -> void:
	# stick direito do comando
	if not (_reading or locked):
		var stick := Input.get_vector("look_left", "look_right", "look_up", "look_down")
		if stick.length() > 0.0:
			stick = stick * pow(stick.length(), 0.8) # curva suave: precisão perto do centro
			if invert_stick_y:
				stick.y = -stick.y
			_look(stick * stick_look_speed * delta * _look_scale())
	# zoom enquanto o botão estiver carregado
	var want := 1.0 if Input.is_action_pressed("zoom") and not (_reading or locked) else 0.0
	_zoom = move_toward(_zoom, want, delta * 7.0)
	var z := _zoom * _zoom * (3.0 - 2.0 * _zoom)
	var zoom_fov := rad_to_deg(2.0 * atan(tan(deg_to_rad(base_fov) * 0.5) / zoom_factor))
	camera.fov = lerpf(base_fov, zoom_fov, z) * (1.0 - 0.12 * focus * (1.0 - z))
	head.position.y = move_toward(head.position.y, _head_height - 0.75 * waking, delta * 2.5)
	var target := _current_target()
	prompt_label.text = "[E] " + target.prompt if target and not (_reading or locked or conversation.active()) else ""
	if _message_time > 0.0:
		_message_time -= delta
		if _message_time <= 0.0:
			message_label.text = ""

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	var input := Vector2.ZERO if _reading or locked else Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if puppet != Vector2.INF:
		input = puppet
	elif legs < 0.0:
		input = -input
	var dir := (transform.basis * Vector3(input.x, 0, input.y)).normalized()
	var speed := (sprint_speed if Input.is_action_pressed("sprint") and puppet == Vector2.INF else walk_speed) * absf(legs)
	velocity.x = move_toward(velocity.x, dir.x * speed, speed * 8.0 * delta)
	velocity.z = move_toward(velocity.z, dir.z * speed, speed * 8.0 * delta)
	if not _try_step_up(dir, speed * delta):
		move_and_slide()
	_strafe = input.x
	_head_bob(delta, input.length() > 0.1 and is_on_floor(), speed)

## Se houver um degrau baixo à frente, sobe-o em vez de parar contra ele.
func _try_step_up(dir: Vector3, distance: float) -> bool:
	if not is_on_floor() or dir.length() < 0.1:
		return false
	# olha um pouco mais à frente do que o movimento deste frame
	var motion: Vector3 = dir * maxf(distance, 0.1)
	var from := global_transform
	if not test_move(from, motion):
		return false  # caminho livre, não há degrau
	var up := Vector3(0.0, max_step_height, 0.0)
	if test_move(from, up):
		return false  # teto por cima
	var raised := from.translated(up)
	if test_move(raised, motion):
		return false  # é uma parede, não um degrau
	var ahead := raised.translated(motion)
	var hit := KinematicCollision3D.new()
	if not test_move(ahead, -up, hit):
		return false
	if hit.get_normal().angle_to(Vector3.UP) > floor_max_angle:
		return false
	var old_y := global_position.y
	global_position = ahead.origin + hit.get_travel()
	velocity.y = 0.0
	# a câmara sobe suavemente em vez de saltar
	head.position.y -= global_position.y - old_y
	return true

func _head_bob(delta: float, moving: bool, speed: float) -> void:
	_walk_amount = move_toward(_walk_amount, 1.0 if moving else 0.0, delta * 4.0)
	if moving:
		_bob_time += delta * bob_speed * (speed / walk_speed)
		camera.position.y = sin(_bob_time) * bob_amount
		camera.position.x = cos(_bob_time * 0.5) * bob_amount * 0.5
		# um passo em cada ponto mais baixo do balanço
		var step := int(floor((_bob_time - PI * 0.5) / TAU))
		if step != _last_step:
			_last_step = step
			_footstep()
	else:
		camera.position = camera.position.lerp(Vector3.ZERO, delta * 6.0)
	# abanar ligeiro: inclina para o lado do pé de apoio e acena a cada passo
	var k := _walk_amount * (speed / walk_speed)
	var roll := sin(_bob_time * 0.5) * deg_to_rad(sway_roll_deg) * k - _strafe * deg_to_rad(1.2)
	var pitch := -absf(sin(_bob_time)) * deg_to_rad(sway_pitch_deg) * k
	# parado, a câmara respira; ao acordar, começa a olhar para o teto com a cabeça de lado
	_breath += delta
	var still := 1.0 - _walk_amount
	pitch += deg_to_rad(0.22) * sin(_breath * 1.3) * still + deg_to_rad(38.0) * waking
	roll += deg_to_rad(0.16) * sin(_breath * 0.7 + 1.0) * still + deg_to_rad(16.0) * waking
	camera.rotation.z = lerpf(camera.rotation.z, roll, minf(1.0, delta * 10.0))
	camera.rotation.x = lerpf(camera.rotation.x, pitch, minf(1.0, delta * 10.0))
	if body:
		body.visible = waking < 0.35 # deitado, a câmara está ao nível da barriga
	if body and body.has_method("walk_pose"):
		body.walk_pose(_bob_time * 0.5, _walk_amount)

func _surface() -> String:
	var q := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP * 0.3, global_position + Vector3.DOWN * 0.4)
	q.exclude = [get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit.is_empty():
		return "pavement"
	var c: Object = hit.collider
	if c is FireEscape:
		return "metal"
	var m = c.get("material")
	if not (m is Resource) and c is Node:
		for ch in (c as Node).get_children():
			if ch is MeshInstance3D:
				var mi := ch as MeshInstance3D
				m = mi.material_override if mi.material_override else (mi.mesh.surface_get_material(0) if mi.mesh else null)
				break
	if m is Resource:
		var path: String = (m as Resource).resource_path
		if "carpet" in path:
			return "carpet"
		if "asphalt" in path or "road" in path:
			return "road"
		if "tile" in path or "bath_floor" in path or "kitchen_floor" in path:
			return "pavement" # azulejo e mosaico: som duro
		if "wood" in path or "floor" in path:
			return "wood"
	return "pavement"

func _footstep() -> void:
	var surf := _surface()
	var list: Array = STEPS.get(surf, [])
	if list.is_empty():
		return
	# Um único leitor: cada passo novo corta o anterior, os sons nunca se sobrepõem.
	var i := _rng.randi_range(0, list.size() - 2)
	if i >= _step_index: i += 1  # nunca o mesmo som duas vezes seguidas
	i = clampi(i, 0, list.size() - 1)
	_step_index = i
	_steps.stream = list[i]
	_steps.volume_db = footstep_db + STEP_GAIN.get(surf, 0.0)
	_steps.pitch_scale = STEP_PITCH.get(surf, 1.0) * _rng.randf_range(0.95, 1.05)
	_steps.play()

func _current_target() -> Node:
	if interact_ray.is_colliding():
		var c := interact_ray.get_collider()
		if c and c.has_method("interact"):
			return c
	return null

func _try_interact() -> void:
	var target := _current_target()
	if target:
		target.interact(self)
		if "talk_time" in target and not conversation.active():
			get_tree().call_group("cinematics", "focus_on", target, float(target.talk_time))

## Começa a conversa com escolhas desta pessoa. false = não tem nenhuma por responder.
func talk(target: Node3D) -> bool:
	return conversation.start(target)

func show_reading(text: String) -> void:
	reading_text.text = text
	reading_panel.visible = true
	_reading = true

func show_message(text: String, seconds := 4.0) -> void:
	message_label.text = text
	_message_time = seconds
