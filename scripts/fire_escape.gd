@tool
class_name FireEscape
extends StaticBody3D
## Escada de incêndio em ziguezague, encostada a uma parede.
## Origem: no chão, encostada à parede. A escada sai para +z e sobe ao longo de +x.
## Muda os valores no Inspector: a malha e as colisões refazem-se sozinhas.

@export_range(1, 12) var levels := 3:
	set(v):
		levels = v
		_queue()
@export var floor_height := 3.0:
	set(v):
		floor_height = v
		_queue()
@export var run_length := 3.6:
	set(v):
		run_length = v
		_queue()
@export var lane_width := 0.85:
	set(v):
		lane_width = v
		_queue()
@export var landing_length := 1.2:
	set(v):
		landing_length = v
		_queue()
@export var material: Material:
	set(v):
		material = v
		_queue()

var _pending := false

func _ready() -> void:
	_build()

func _queue() -> void:
	if _pending or not is_inside_tree():
		return
	_pending = true
	_build.call_deferred()

func _box(st: SurfaceTool, size: Vector3, xf: Transform3D, shape := false) -> void:
	var b := BoxMesh.new(); b.size = size
	st.append_from(b, 0, xf)
	if shape:
		var cs := CollisionShape3D.new()
		var bs := BoxShape3D.new(); bs.size = size
		cs.shape = bs; cs.transform = xf
		add_child(cs, false, Node.INTERNAL_MODE_FRONT)

func _shape(size: Vector3, xf: Transform3D) -> void:
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new(); bs.size = size
	cs.shape = bs; cs.transform = xf
	add_child(cs, false, Node.INTERNAL_MODE_FRONT)

func _build() -> void:
	_pending = false
	for c in get_children(true):
		if c.has_meta("_generated"):
			remove_child(c); c.queue_free()
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var depth := lane_width * 2.0
	var L := run_length
	var H := floor_height
	var total := landing_length * 2.0 + L
	var slope := atan2(H, L)
	var flight_len := sqrt(L * L + H * H)
	var steps := int(H / 0.2)
	for k in levels:
		var y0 := k * H
		var inner := k % 2 == 0
		var z := lane_width * (0.5 if inner else 1.5)
		var up_x := inner # par: sobe para +x; ímpar: sobe para -x
		# rampa de colisão (invisível no desenho: os degraus estão por cima)
		var mid := Vector3(landing_length + L / 2.0, y0 + H / 2.0, z)
		var rot := Basis(Vector3(0, 0, 1), slope if up_x else -slope)
		var cs := CollisionShape3D.new(); var bs := BoxShape3D.new()
		bs.size = Vector3(flight_len, 0.06, lane_width - 0.05); cs.shape = bs
		cs.transform = Transform3D(rot, mid - rot.y * 0.04)
		cs.set_meta("_generated", true)
		add_child(cs, false, Node.INTERNAL_MODE_FRONT)
		# longarinas e degraus
		for side in [-1, 1]:
			_box(st, Vector3(flight_len, 0.16, 0.04), Transform3D(rot, mid + Vector3(0, 0, side * (lane_width / 2.0 - 0.03))))
		for i in steps:
			var t := (i + 0.5) / steps
			var sx := landing_length + (t if up_x else 1.0 - t) * L
			_box(st, Vector3(L / steps + 0.04, 0.035, lane_width - 0.08), Transform3D(Basis(), Vector3(sx, y0 + t * H, z)))
		# corrimão do lado de fora da faixa
		_box(st, Vector3(flight_len, 0.035, 0.035), Transform3D(rot, mid + rot.y * 0.9 + Vector3(0, 0, lane_width / 2.0 - 0.03)))
		# patamares nos dois lados, em cada piso acima do chão
		var ly := y0 + H
		for lx in [landing_length / 2.0, total - landing_length / 2.0]:
			_box(st, Vector3(landing_length, 0.06, depth), Transform3D(Basis(), Vector3(lx, ly - 0.03, depth / 2.0)), true)
			# grades dos patamares: colisão invisível + corrimão e balaústres
			_shape(Vector3(landing_length, 1.0, 0.04), Transform3D(Basis(), Vector3(lx, ly + 0.5, depth - 0.02)))
			var endx: float = lx - landing_length / 2.0 if lx < total / 2.0 else lx + landing_length / 2.0
			_shape(Vector3(0.04, 1.0, depth), Transform3D(Basis(), Vector3(endx, ly + 0.5, depth / 2.0)))
			for ry in [0.95, 0.5]:
				_box(st, Vector3(landing_length, 0.035, 0.035), Transform3D(Basis(), Vector3(lx, ly + ry, depth - 0.02)))
				_box(st, Vector3(0.035, 0.035, depth), Transform3D(Basis(), Vector3(endx, ly + ry, depth / 2.0)))
			var nb := int(landing_length / 0.3)
			for bi in nb + 1:
				_box(st, Vector3(0.025, 0.95, 0.025), Transform3D(Basis(), Vector3(lx - landing_length / 2.0 + bi * landing_length / nb, ly + 0.47, depth - 0.02)))
			var nz := int(depth / 0.3)
			for bi in nz + 1:
				_box(st, Vector3(0.025, 0.95, 0.025), Transform3D(Basis(), Vector3(endx, ly + 0.47, bi * depth / nz)))
		# suportes à parede
		_box(st, Vector3(0.06, 0.06, depth), Transform3D(Basis(Vector3(1, 0, 0), 0.6), Vector3(landing_length / 2.0, ly - 0.45, depth / 2.0)))
		_box(st, Vector3(0.06, 0.06, depth), Transform3D(Basis(Vector3(1, 0, 0), 0.6), Vector3(total - landing_length / 2.0, ly - 0.45, depth / 2.0)))
	if material:
		st.set_material(material)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.set_meta("_generated", true)
	add_child(mi, false, Node.INTERNAL_MODE_FRONT)
	for c in get_children(true):
		if c is CollisionShape3D:
			c.set_meta("_generated", true)
