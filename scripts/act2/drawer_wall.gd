@tool
class_name DrawerWall
extends Interactable
## Parede de gavetas da morgue. Cada gaveta tem o seu número e todas dizem MARSH, ELI.
## A origem fica no chão, no canto esquerdo de quem olha para a parede (frente +Z).

@export var columns := 34:
	set(v): columns = v; _rebuild()
@export var rows := 6:
	set(v): rows = v; _rebuild()
@export var first_number := 1:
	set(v): first_number = v; _rebuild()
@export var pitch := Vector2(0.764, 0.58):
	set(v): pitch = v; _rebuild()
@export var base_height := 0.18:
	set(v): base_height = v; _rebuild()

const TRAY := "res://scenes/props/act2/drawer_open.tscn"
const SLIDE := 1.75
const NOTES := {
	1: "Gaveta 001. A etiqueta está gasta de tanto lhe tocarem. Lá dentro, só frio.",
	87: "Gaveta 087. Vazia. Alguém riscou o nome e escreveu por cima: AUREL.",
	341: "Gaveta 341. O lençol tem a dobra da tua almofada.",
	411: "Gaveta 411. Tem a barba por fazer. Como tu, ontem.",
}
const COMMON := ["%s. MARSH, ELI. Trinta e quatro anos.", "%s. A mesma cicatriz no queixo.", "%s. Os sapatos são os teus.", "%s. Parece que vai dizer bom dia."]

static var opened := {}
var _mm: MultiMeshInstance3D
var _open_tray: Node3D
var _busy := false

func _ready() -> void:
	prompt = "Abrir a gaveta"
	_rebuild()

func count() -> int:
	return columns * rows

func _slot(i: int) -> Vector3:
	return Vector3((i / rows + 0.5) * pitch.x, base_height + (rows - 1 - i % rows + 0.5) * pitch.y, 0.012)

func _rebuild() -> void:
	if not is_node_ready():
		return
	for c in get_children(true):
		if c.has_meta("_auto"):
			c.free()
	var q := QuadMesh.new()
	q.size = pitch - Vector2(0.025, 0.025)
	var m := ShaderMaterial.new()
	m.shader = preload("res://shaders/drawer_wall.gdshader")
	m.set_shader_parameter("drawer_texture", preload("res://textures/act2/drawer.png"))
	m.set_shader_parameter("digits", preload("res://textures/act2/digits.png"))
	q.material = m
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = q
	mm.instance_count = count()
	for i in count():
		mm.set_instance_transform(i, Transform3D(Basis(), _slot(i)))
		mm.set_instance_custom_data(i, Color(first_number + i, 0, 0))
	_mm = MultiMeshInstance3D.new()
	_mm.multimesh = mm
	_auto(_mm)
	# fundo escuro, que só se vê quando uma gaveta sai do sítio
	var back := MeshInstance3D.new()
	var bm := QuadMesh.new()
	bm.size = Vector2(columns * pitch.x, rows * pitch.y)
	var dark := StandardMaterial3D.new()
	dark.albedo_color = Color(0.05, 0.055, 0.06)
	bm.material = dark
	back.mesh = bm
	back.position = Vector3(bm.size.x / 2, base_height + bm.size.y / 2, 0.006)
	_auto(back)
	var shape := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(bm.size.x, base_height + bm.size.y, 0.1)
	shape.shape = bs
	shape.position = Vector3(bs.size.x / 2, bs.size.y / 2, -0.04)
	_auto(shape)

func _auto(n: Node) -> void:
	n.set_meta("_auto", true)
	add_child(n, false, Node.INTERNAL_MODE_FRONT)

func number_at(point: Vector3) -> int:
	var l := to_local(point)
	var c := clampi(int(l.x / pitch.x), 0, columns - 1)
	var r := clampi(int((l.y - base_height) / pitch.y), 0, rows - 1)
	return first_number + c * rows + (rows - 1 - r)

func interact(player: Node) -> void:
	if _busy:
		return
	var ray: RayCast3D = player.get("interact_ray")
	open_drawer(number_at(ray.get_collision_point() if ray and ray.is_colliding() else player.global_position), player)

func open_drawer(number: int, player: Node) -> void:
	_busy = true
	var i := number - first_number
	var label := "Gaveta %03d" % number
	var text: String = NOTES.get(number, COMMON[number % COMMON.size()] % label)
	player.show_message(text, 4.5)
	opened[number] = true
	game_state().add_awareness(1.0)
	if opened.size() == 5:
		game_state().set_flag("counted_drawers")
	var tray := _tray(number != 87)
	var slot := _slot(i)
	_mm.multimesh.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), slot))
	(tray.get_node("Number") as Label3D).text = "%03d" % number
	tray.position = slot + Vector3(0, -0.06, -1.92)
	tray.visible = true
	var snd := get_node_or_null("Slide") as AudioStreamPlayer3D
	if snd:
		snd.position = slot
		snd.play()
	var tw := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(tray, "position:z", tray.position.z + (SLIDE if slot.y < 1.9 else 0.7), 1.1)
	tw.tween_interval(3.2)
	tw.tween_property(tray, "position:z", tray.position.z, 1.0)
	await tw.finished
	tray.visible = false
	_mm.multimesh.set_instance_transform(i, Transform3D(Basis(), slot))
	_busy = false

## O tabuleiro que desliza é sempre o mesmo, com um Eli tapado até ao peito.
func _tray(with_body: bool) -> Node3D:
	if _open_tray == null:
		_open_tray = load(TRAY).instantiate()
		_open_tray.get_node("Shape0").disabled = true
		add_child(_open_tray)
		var n := Label3D.new()
		n.name = "Number"
		n.font = preload("res://fonts/LiberationSans-Bold.ttf")
		n.font_size = 64
		n.pixel_size = 0.0016
		n.modulate = Color(0.5, 0.05, 0.04)
		n.outline_size = 0
		n.position = Vector3(0, 0.115, 1.93)
		_open_tray.add_child(n)
		var h := Humanoid.new()
		h.name = "Eli"
		h.look = preload("res://characters/looks/eli.tres")
		_open_tray.add_child(h)
		h.basis = Basis(Vector3.RIGHT, PI / 2) * Basis(Vector3.UP, PI)
		h.position = Vector3(0, 0.13, 1.82)
		var sheet := MeshInstance3D.new()
		sheet.name = "Sheet"
		var bm := BoxMesh.new()
		bm.size = Vector3(0.6, 0.22, 1.25)
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.74, 0.78, 0.76)
		m.roughness = 1.0
		bm.material = m
		sheet.mesh = bm
		sheet.position = Vector3(0, 0.15, 1.24)
		_open_tray.add_child(sheet)
	_open_tray.get_node("Eli").visible = with_body
	_open_tray.get_node("Sheet").visible = with_body
	return _open_tray
