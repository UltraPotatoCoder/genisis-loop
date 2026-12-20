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
@export var plant_pots := true: ## vasos pequenos em alguns patamares
	set(v):
		plant_pots = v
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

func _beam(st: SurfaceTool, a: Vector3, b: Vector3, w: float, h: float) -> void:
	# viga de a até b (secção w × h, w sempre na horizontal)
	var d := b - a
	var up := Vector3.UP if absf(d.normalized().y) < 0.99 else Vector3.RIGHT
	var basis := Basis.looking_at(d, up)
	_box(st, Vector3(w, h, d.length()), Transform3D(basis, (a + b) / 2.0))

func _railing(st: SurfaceTool, a: Vector3, b: Vector3) -> void:
	# grade horizontal de a até b (a e b ao nível do chão do patamar):
	# corrimão, barra do meio, balaústres e uma parede de colisão invisível
	var len := a.distance_to(b)
	for ry in [1.0, 0.5]:
		_beam(st, a + Vector3(0, ry, 0), b + Vector3(0, ry, 0), 0.04, 0.04)
	var n := maxi(1, int(round(len / 0.3)))
	for i in n + 1:
		var p := a.lerp(b, float(i) / n)
		_box(st, Vector3(0.025, 1.0, 0.025), Transform3D(Basis(), p + Vector3(0, 0.5, 0)))
	var d := b - a
	var size := Vector3(absf(d.x) + 0.04, 1.1, absf(d.z) + 0.04)
	_shape(size, Transform3D(Basis(), (a + b) / 2.0 + Vector3(0, 0.55, 0)))

func _slope_wall(a: Vector3, b: Vector3, h: float) -> void:
	# paralelogramo vertical: de a até b ao nível dos degraus, com h de altura e 6 cm de espessura
	var cs := CollisionShape3D.new()
	var sh := ConvexPolygonShape3D.new()
	var pts := PackedVector3Array()
	for dz in [-0.03, 0.03]:
		for p in [a, b]:
			pts.append(p + Vector3(0, -0.05, dz))
			pts.append(p + Vector3(0, h, dz))
	sh.points = pts
	cs.shape = sh
	add_child(cs, false, Node.INTERNAL_MODE_FRONT)

func _build() -> void:
	_pending = false
	for c in get_children(true):
		if c.has_meta("_generated"):
			remove_child(c); c.queue_free()
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var lw := lane_width
	var depth := lw * 2.0
	var Lg := landing_length
	var L := run_length
	var H := floor_height
	var total := Lg * 2.0 + L
	var slope := atan2(H, L)
	var flight_len := sqrt(L * L + H * H)
	var steps := int(H / 0.2)
	var e := 0.02 # folga das grades para dentro das arestas
	# --- lanços: o lanço k vai do piso k ao piso k+1
	# k par: faixa junto à parede, sobe para +x; k ímpar: faixa de fora, sobe para -x
	for k in levels:
		var y0 := k * H
		var up_x := k % 2 == 0
		var z := lw * (0.5 if up_x else 1.5)
		var xs := Lg if up_x else Lg + L # base do lanço
		var xe := Lg + L if up_x else Lg # topo do lanço
		# rampa de colisão (os degraus desenhados ficam por cima)
		var mid := Vector3(Lg + L / 2.0, y0 + H / 2.0, z)
		var rot := Basis(Vector3(0, 0, 1), slope if up_x else -slope)
		_shape(Vector3(flight_len, 0.06, lw - 0.05), Transform3D(rot, mid - rot.y * 0.04))
		# longarinas
		for side in [-1, 1]:
			var sz: float = z + side * (lw / 2.0 - 0.03)
			_beam(st, Vector3(xs, y0 - 0.08, sz), Vector3(xe, y0 + H - 0.08, sz), 0.04, 0.16)
		# degraus
		for i in steps:
			var t := (i + 0.5) / steps
			var sx := xs + (xe - xs) * t
			_box(st, Vector3(L / steps + 0.02, 0.035, lw - 0.08), Transform3D(Basis(), Vector3(sx, y0 + t * H - 0.02, z)))
		# corrimãos: dos dois lados, menos do lado da parede
		var rails := [z + lw / 2.0 - 0.03]
		if not up_x:
			rails.append(z - lw / 2.0 + 0.03)
		# paredes invisíveis dos dois lados do lanço (menos o da parede do prédio),
		# inclinadas como a escada, para não se cair por cima do corrimão
		var walls: Array = [z + lw / 2.0 - 0.02]
		if not up_x:
			walls.append(z - lw / 2.0 + 0.02)
		for wz in walls:
			_slope_wall(Vector3(xs, y0, wz), Vector3(xe, y0 + H, wz), 1.25)
		for rz in rails:
			_beam(st, Vector3(xs, y0 + 0.95, rz), Vector3(xe, y0 + H + 0.95, rz), 0.04, 0.04)
			for t in [0.0, 0.5, 1.0]:
				var px: float = xs + (xe - xs) * t
				_box(st, Vector3(0.03, 0.95, 0.03), Transform3D(Basis(), Vector3(px, y0 + t * H + 0.475, rz)))
	# --- patamares: um por piso, do lado onde o lanço chega e o seguinte parte
	var pots := SurfaceTool.new(); pots.begin(Mesh.PRIMITIVE_TRIANGLES)
	var leaves := SurfaceTool.new(); leaves.begin(Mesh.PRIMITIVE_TRIANGLES)
	var flowers := SurfaceTool.new(); flowers.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n_pots := 0
	var prng := RandomNumberGenerator.new()
	prng.seed = hash(Vector3i((position * 10.0).round())) + 412
	for j in range(1, levels + 1):
		var ly := j * H
		var right := (j - 1) % 2 == 0
		var x0 := total - Lg if right else 0.0 # aresta do patamar
		var x1 := total if right else Lg
		var inner_x := x0 if right else x1 # aresta virada para os lanços
		var outer_x := x1 if right else x0
		var cx := (x0 + x1) / 2.0
		_box(st, Vector3(Lg, 0.06, depth), Transform3D(Basis(), Vector3(cx, ly - 0.03, depth / 2.0)), true)
		# grades: frente e topo exterior; no último piso também a faixa sem lanço
		var ox := outer_x + (e if not right else -e)
		_railing(st, Vector3(x0 + e, ly, depth - e), Vector3(x1 - e, ly, depth - e))
		_railing(st, Vector3(ox, ly, e), Vector3(ox, ly, depth - e))
		if j == levels:
			var ix := inner_x + (e if not right else -e) * -1.0
			# faixa que não tem lanço a subir: a de dentro se j for ímpar, a de fora se par
			var free_inner := j % 2 == 0
			var za := 0.0 if free_inner else lw
			_railing(st, Vector3(ix, ly, za + e), Vector3(ix, ly, za + lw - e))
		# vasos encostados ao canto de fora do patamar (fora do caminho dos lanços)
		if plant_pots:
			var sgn := -1.0 if right else 1.0
			for spot in [Vector3(outer_x + sgn * 0.22, ly, depth - 0.2), Vector3(outer_x + sgn * 0.22, ly, 0.22), Vector3(outer_x + sgn * 0.52, ly, depth - 0.18)]:
				if prng.randf() < 0.42:
					_pot(pots, leaves, flowers, spot, prng)
					n_pots += 1
		# mãos-francesas: duas escoras da parede até à frente do patamar
		for bx in [x0 + 0.12, x1 - 0.12]:
			_beam(st, Vector3(bx, ly - 0.06, 0.0), Vector3(bx, ly - 0.06, depth - 0.03), 0.05, 0.05)
			_beam(st, Vector3(bx, ly - 0.95, 0.0), Vector3(bx, ly - 0.08, depth - 0.08), 0.05, 0.05)
	if material:
		st.set_material(material)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.set_meta("_generated", true)
	add_child(mi, false, Node.INTERNAL_MODE_FRONT)
	if n_pots > 0:
		_add_mesh(pots, _pot_mat())
		_add_mesh(leaves, load("res://materials/office/leaves.tres"))
		_add_mesh(flowers, _flower_mat())
	for c in get_children(true):
		if c is CollisionShape3D:
			c.set_meta("_generated", true)

func _add_mesh(st: SurfaceTool, m: Material) -> void:
	st.set_material(m)
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	mi.set_meta("_generated", true)
	add_child(mi, false, Node.INTERNAL_MODE_FRONT)

static var _pm: StandardMaterial3D
static var _fm: StandardMaterial3D
static func _pot_mat() -> StandardMaterial3D:
	if _pm == null:
		_pm = StandardMaterial3D.new(); _pm.albedo_color = Color(0.55, 0.27, 0.16); _pm.roughness = 0.9
	return _pm
static func _flower_mat() -> StandardMaterial3D:
	if _fm == null:
		_fm = StandardMaterial3D.new(); _fm.albedo_color = Color(0.75, 0.1, 0.12); _fm.roughness = 0.7
	return _fm

## vaso de barro com folhas (quadrados cruzados) e às vezes flores vermelhas
func _pot(pots: SurfaceTool, leaves: SurfaceTool, flowers: SurfaceTool, p: Vector3, r: RandomNumberGenerator) -> void:
	var h := r.randf_range(0.16, 0.26)
	var rad := r.randf_range(0.09, 0.14)
	var cm := CylinderMesh.new(); cm.top_radius = rad; cm.bottom_radius = rad * 0.75; cm.height = h
	cm.radial_segments = 8; cm.rings = 1
	pots.append_from(cm, 0, Transform3D(Basis(), p + Vector3(0, h / 2.0, 0)))
	var lh := r.randf_range(0.22, 0.42)
	var lw := rad * 2.4
	for a in 3:
		var b := Basis(Vector3.UP, a * PI / 3.0 + r.randf() * 0.5)
		var qm := QuadMesh.new(); qm.size = Vector2(lw, lh)
		leaves.append_from(qm, 0, Transform3D(b, p + Vector3(0, h + lh / 2.0 - 0.03, 0)))
	if r.randf() < 0.45:
		for k in 4:
			var bm := BoxMesh.new(); bm.size = Vector3.ONE * 0.04
			var o := Vector3(r.randf_range(-rad, rad), h + lh * r.randf_range(0.6, 0.95), r.randf_range(-rad, rad))
			flowers.append_from(bm, 0, Transform3D(Basis(), p + o))
