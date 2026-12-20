extends CharacterBody3D
## Controlo em primeira pessoa: WASD, rato, Shift para correr, E para interagir.

@export var walk_speed := 2.6
@export var sprint_speed := 4.2
@export var mouse_sensitivity := 0.0022
@export var bob_amount := 0.035
@export var bob_speed := 9.0
## Altura máxima de um degrau que o jogador sobe sozinho (passeios, escadas).
@export var max_step_height := 0.35

var _bob_time := 0.0
var _head_height := 0.0
var _reading := false
var _message_time := 0.0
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
	if moving:
		_bob_time += delta * bob_speed * (speed / walk_speed)
		camera.position.y = sin(_bob_time) * bob_amount
		camera.position.x = cos(_bob_time * 0.5) * bob_amount * 0.5
	else:
		camera.position = camera.position.lerp(Vector3.ZERO, delta * 6.0)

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
