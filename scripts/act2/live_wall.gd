extends Node3D
## Parede de monitores da sala de controlo: mostram em direto o próprio jogador, visto de trás.
## O jogador não tem cabeça em primeira pessoa, por isso as câmaras veem um duplo que copia os movimentos.

@export var screens: Array[NodePath] = []
@export var camera_offset := Vector3(1.1, 2.35, 3.0) ## atrás e por cima do ombro
@export var active_area := AABB(Vector3(-6, -1, -6), Vector3(12, 5, 12))

const DOUBLE_LAYER := 1 << 19
const HIDDEN_LAYER := 1 << 18

var _viewport: SubViewport
var _camera: Camera3D
var _double: Humanoid
var _player: CharacterBody3D
var _phase := 0.0
var _last := Vector3.ZERO

func _ready() -> void:
	_viewport = SubViewport.new()
	_viewport.size = Vector2i(320, 240)
	_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(_viewport)
	_camera = Camera3D.new()
	_camera.fov = 62.0
	_camera.cull_mask = 0xFFFFF & ~HIDDEN_LAYER
	_viewport.add_child(_camera)
	for i in screens.size():
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.albedo_texture = _viewport.get_texture()
		m.albedo_color = Color(0.62, 0.9, 0.78) if i % 3 else Color(0.8, 0.85, 0.8)
		m.uv1_scale = Vector3.ONE if i % 4 != 2 else Vector3(0.5, 0.5, 1)
		m.uv1_offset = Vector3.ZERO if i % 4 != 2 else Vector3(0.25, 0.2, 0)
		(get_node(screens[i]) as MeshInstance3D).material_override = m

func _setup() -> void:
	_double = Humanoid.new()
	_double.look = (_player.get_node("Body") as Humanoid).look
	add_child(_double)
	_double.top_level = true
	_layers(_double, DOUBLE_LAYER)
	_layers(_player.get_node("Body"), HIDDEN_LAYER) # vê-se em primeira pessoa, mas não nas câmaras
	var cam: Camera3D = _player.get_node("Head/Camera3D")
	cam.cull_mask &= ~DOUBLE_LAYER

func _layers(n: Node, layers: int) -> void:
	if n is VisualInstance3D:
		n.layers = layers
	for c in n.get_children(true):
		_layers(c, layers)

## O que as câmaras veem, para pôr noutro ecrã.
func picture() -> Texture2D:
	return _viewport.get_texture()

func is_live() -> bool:
	return _viewport.render_target_update_mode == SubViewport.UPDATE_ALWAYS

func _process(delta: float) -> void:
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as CharacterBody3D
		return
	var on := active_area.has_point(to_local(_player.global_position))
	var arrived := on and not is_live()
	_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS if on else SubViewport.UPDATE_DISABLED
	if not on:
		return
	if _double == null:
		_setup()
	var p := _player.global_position
	_double.global_transform = Transform3D(_player.global_basis, p)
	var speed := Vector2(p.x - _last.x, p.z - _last.z).length() / maxf(delta, 0.001)
	_last = p
	_phase += delta * speed * 2.4
	_double.walk_pose(_phase, clampf(speed / 2.0, 0.0, 1.0))
	var head := _double.joint("HeadPivot")
	if head:
		head.rotation = Vector3((_player.get_node("Head") as Node3D).rotation.x * 0.7, 0, 0)
	var want := p + _player.global_basis * camera_offset
	_camera.global_position = want if arrived else _camera.global_position.lerp(want, 1.0 - exp(-delta * 4.0))
	_camera.look_at(p + Vector3.UP * 1.35)
