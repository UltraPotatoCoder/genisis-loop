extends CharacterBody3D
## Controlo em primeira pessoa: WASD, rato, Shift para correr, E para interagir.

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

const STEPS := {
	"pavement": [preload("res://audio/steps/step_pavement_0.wav"), preload("res://audio/steps/step_pavement_1.wav"),
		preload("res://audio/steps/step_pavement_2.wav"), preload("res://audio/steps/step_pavement_3.wav")],
	"road": [preload("res://audio/steps/step_road_0.wav"), preload("res://audio/steps/step_road_1.wav"),
		preload("res://audio/steps/step_road_2.wav"), preload("res://audio/steps/step_road_3.wav")],
	"wood": [preload("res://audio/steps/step_wood_0.wav"), preload("res://audio/steps/step_wood_1.wav"),
		preload("res://audio/steps/step_wood_2.wav"), preload("res://audio/steps/step_wood_3.wav")],
	"carpet": [preload("res://audio/steps/step_carpet_0.wav"), preload("res://audio/steps/step_carpet_1.wav"),
		preload("res://audio/steps/step_carpet_2.wav"), preload("res://audio/steps/step_carpet_3.wav")],
	"metal": [preload("res://audio/steps/step_metal_0.wav"), preload("res://audio/steps/step_metal_1.wav"),
		preload("res://audio/steps/step_metal_2.wav"), preload("res://audio/steps/step_metal_3.wav")],
}

var _bob_time := 0.0
var _head_height := 0.0
var _reading := false
var _message_time := 0.0
var _step_index := 0
var _last_step := -1
var _walk_amount := 0.0
var _strafe := 0.0
var _steps: AudioStreamPlayer
var _rng := RandomNumberGenerator.new()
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
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	reading_panel.visible = false
	message_label.text = ""
	_steps = AudioStreamPlayer.new()
	_steps.name = "Footsteps"
	_steps.volume_db = footstep_db
	add_child(_steps)

func _unhandled_input(event: InputEvent) -> void:
	if _reading:
		if event.is_action_pressed("interact") or event.is_action_pressed("ui_cancel"):
			_reading = false
			reading_panel.visible = false
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		head.rotate_x(-event.relative.y * mouse_sensitivity)
		head.rotation.x = clamp(head.rotation.x, deg_to_rad(-85), deg_to_rad(85))
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event.is_action_pressed("interact"):
		_try_interact()

func _process(delta: float) -> void:
	head.position.y = move_toward(head.position.y, _head_height, delta * 2.5)
	var target := _current_target()
	prompt_label.text = "[E] " + target.prompt if target and not _reading else ""
	if _message_time > 0.0:
		_message_time -= delta
		if _message_time <= 0.0:
			message_label.text = ""

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
	var input := Vector2.ZERO if _reading else Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var dir := (transform.basis * Vector3(input.x, 0, input.y)).normalized()
	var speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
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
	camera.rotation.z = lerpf(camera.rotation.z, roll, minf(1.0, delta * 10.0))
	camera.rotation.x = lerpf(camera.rotation.x, pitch, minf(1.0, delta * 10.0))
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
		if "wood" in path or "floor" in path:
			return "wood"
	return "pavement"

func _footstep() -> void:
	var list: Array = STEPS[_surface()]
	var i := _rng.randi_range(0, list.size() - 2)
	if i >= _step_index: i += 1  # nunca o mesmo som duas vezes seguidas
	_step_index = i
	_steps.stream = list[i]
	_steps.pitch_scale = _rng.randf_range(0.92, 1.08)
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

func show_reading(text: String) -> void:
	reading_text.text = text
	reading_panel.visible = true
	_reading = true

func show_message(text: String, seconds := 4.0) -> void:
	message_label.text = text
	_message_time = seconds
