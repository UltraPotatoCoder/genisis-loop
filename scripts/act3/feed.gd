extends SubViewport
## A avenida de Vesper vista pela câmara de vigilância: um mundo à parte, com o seu nevoeiro amarelo e um homem que lá anda.
## Quem está na consola dá-lhe ordens. Ele faz o que quer.

@export var subject_path: NodePath = ^"World/Subject"
@export var camera_path: NodePath = ^"World/Camera"
@export var screens: Array[NodePath] = []
@export var from_z := 14.0
@export var to_z := -34.0
## Só trabalha com o jogador nesta zona do nível.
@export var active_area := AABB()

var stopped := false
var _phase := 0.0
var _amount := 1.0
var _look := 0.0
var _look_want := 0.0
var _player: Node3D
@onready var subject: Humanoid = get_node(subject_path)
@onready var camera: Camera3D = get_node(camera_path)

func _ready() -> void:
	for s in screens:
		show_on(get_node(s), get_texture(), Color(0.84, 0.82, 0.76))

static func show_on(screen: MeshInstance3D, picture: Texture2D, color := Color.WHITE) -> void:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.disable_fog = true
	m.albedo_texture = picture
	m.albedo_color = color
	screen.material_override = m

func order(what: String) -> void:
	match what:
		"stop":
			stopped = true
		"walk":
			stopped = false
		"look_up":
			stopped = true
			_look_want = 1.0
		"away":
			stopped = false
			_look_want = 0.0

func _process(delta: float) -> void:
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
		return
	var on := active_area.has_point(_player.global_position)
	render_target_update_mode = UPDATE_ALWAYS if on else UPDATE_DISABLED
	if not on:
		return
	_amount = move_toward(_amount, 0.0 if stopped else 1.0, delta * 3.0)
	_phase += delta * 5.2 * _amount
	subject.walk_pose(_phase, _amount)
	subject.position.z -= delta * 1.15 * _amount
	if subject.position.z < to_z:
		subject.position.z = from_z
	_look = move_toward(_look, _look_want, delta * 0.5)
	var head := subject.joint("HeadPivot")
	var k := smoothstep(0.0, 1.0, _look)
	# a câmara segue-o de cima; quando ele levanta a cabeça, ela aproxima-se sozinha
	var focus := subject.position + Vector3(0, 1.1 + 0.5 * k, 0)
	camera.look_at_from_position(Vector3(2.0, 3.9, subject.position.z - 6.6).lerp(subject.position + Vector3(1.5, 3.3, -2.4), k), focus)
	camera.fov = lerpf(42.0, 32.0, k)
	if head:
		var to := subject.global_transform.affine_inverse() * camera.global_position - Vector3(0, 1.6, 0)
		head.rotation = Vector3(atan2(to.y, Vector2(to.x, to.z).length()) * k, atan2(-to.x, -to.z) * k * 0.9, 0)
