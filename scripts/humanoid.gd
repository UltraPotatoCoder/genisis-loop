@tool
class_name Humanoid
extends Node3D
## Personagem low poly ao estilo PS2, construído por código a partir de um CharacterLook.

## O aspeto vem de um CharacterLook (.tres em characters/looks/).
@export var look: CharacterLook:
	set(v):
		if look and look.changed.is_connected(_queue):
			look.changed.disconnect(_queue)
		look = v
		if look:
			look.changed.connect(_queue)
		_queue()

const SEG := 8
var _dirty := false

func _ready() -> void:
	_build()

func _queue() -> void:
	if not is_inside_tree() or _dirty:
		return
	_dirty = true
	_build.call_deferred()

# ---------- construção ----------

func _clear() -> void:
	for c in get_children(true):
		if c.has_meta("_generated"):
			remove_child(c)
			c.queue_free()

func _part(parent: Node, name_: String, pos := Vector3.ZERO) -> Node3D:
	var n := Node3D.new()
	n.name = name_
	n.position = pos
	n.set_meta("_generated", true)
	parent.add_child(n, false, Node.INTERNAL_MODE_FRONT if parent == self else Node.INTERNAL_MODE_DISABLED)
	return n

func _mesh(parent: Node, name_: String, mesh: Mesh, mat: Material, pos := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = name_
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	mi.set_meta("_generated", true)
	parent.add_child(mi, false, Node.INTERNAL_MODE_FRONT if parent == self else Node.INTERNAL_MODE_DISABLED)
	return mi

func _mat(tex: Texture2D, color: Color, uv := Vector2(1, 1)) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = tex
	m.albedo_color = color
	m.roughness = 0.9
	m.uv1_scale = Vector3(uv.x, uv.y, 1)
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return m

## Superfície "loft": anéis elípticos [y, rx, rz, cz] ligados entre si, com tampas.
static func loft(rings: Array, seg := SEG, cap_bottom := true, cap_top := true, v_scale := 1.0) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var total := 0.0
	var acc := [0.0]
	for i in range(1, rings.size()):
		total += absf(rings[i][0] - rings[i - 1][0])
		acc.append(total)
	var pts := []
	for i in rings.size():
		var r: Array = rings[i]
		var ring := []
		for s in seg + 1:
			var a := TAU * float(s) / seg
			var cz: float = r[3] if r.size() > 3 else 0.0
			ring.append(Vector3(sin(a) * r[1], r[0], cos(a) * r[2] + cz))
		pts.append(ring)
	for i in rings.size() - 1:
		for s in seg:
			var u0 := float(s) / seg
			var u1 := float(s + 1) / seg
			var v0: float = acc[i] * v_scale
			var v1: float = acc[i + 1] * v_scale
			var a: Vector3 = pts[i][s]
			var b: Vector3 = pts[i][s + 1]
			var c: Vector3 = pts[i + 1][s + 1]
			var d: Vector3 = pts[i + 1][s]
			for t in [[a, u0, v0], [d, u0, v1], [c, u1, v1], [a, u0, v0], [c, u1, v1], [b, u1, v0]]:
				st.set_uv(Vector2(t[1], t[2]))
				st.add_vertex(t[0])
	if cap_bottom:
		_cap(st, pts[0], rings[0], false)
	if cap_top:
		_cap(st, pts[pts.size() - 1], rings[rings.size() - 1], true)
	st.generate_normals()
	return st.commit()

static func _cap(st: SurfaceTool, ring: Array, r: Array, top: bool) -> void:
	var cz: float = r[3] if r.size() > 3 else 0.0
	var center := Vector3(0, r[0], cz)
	for s in ring.size() - 1:
		var a: Vector3 = ring[s]
		var b: Vector3 = ring[s + 1]
		var tri := [center, b, a] if top else [center, a, b]
		for p in tri:
			st.set_uv(Vector2(0.5 + p.x, 0.5 + p.z))
			st.add_vertex(p)

func _build() -> void:
	_dirty = false
	_clear()
	var L: CharacterLook = look if look else CharacterLook.new()
	var body_type := L.body_type
	var height := L.height
	var face_texture := L.face_texture
	var skin_color := L.skin_color
	var hair_color := L.hair_color
	var top_texture := L.top_texture
	var top_color := L.top_color
	var long_sleeves := L.long_sleeves
	var bottom := L.bottom
	var bottom_texture := L.bottom_texture
	var bottom_color := L.bottom_color
	var legwear_color := L.legwear_color
	var shoe_color := L.shoe_color
	var f := body_type == CharacterLook.BodyType.FEMALE
	var h := height * (0.94 if f else 1.0)
	var skin := _mat(preload("res://textures/clothes/skin.png"), skin_color)
	var top := _mat(top_texture, top_color, Vector2(2, 2))
	var bot := _mat(bottom_texture, bottom_color, Vector2(2, 2))
	var shoes := _mat(preload("res://textures/clothes/leather.png"), shoe_color)
	var hairm := _mat(preload("res://textures/clothes/hair.png"), hair_color)
	var legw := _mat(preload("res://textures/clothes/fabric_plain.png"), legwear_color)
	var s := h  # escala vertical

	# tronco
	var torso_rings: Array
	if f:
		torso_rings = [[0.86 * s, 0.17, 0.115], [0.96 * s, 0.165, 0.11], [1.08 * s, 0.125, 0.085], [1.22 * s, 0.15, 0.115, -0.015],
			[1.3 * s, 0.155, 0.115, -0.01], [1.4 * s, 0.17, 0.095], [1.45 * s, 0.09, 0.06]]
	else:
		torso_rings = [[0.88 * s, 0.165, 0.105], [1.0 * s, 0.16, 0.1], [1.14 * s, 0.155, 0.1], [1.3 * s, 0.185, 0.12],
			[1.42 * s, 0.205, 0.105], [1.47 * s, 0.1, 0.065]]
	_mesh(self, "Torso", loft(torso_rings, SEG, true, true, 2.0), top)
	if f and bottom == CharacterLook.Bottom.SKIRT:
		var skirt := loft([[1.06 * s, 0.135, 0.095], [0.95 * s, 0.19, 0.14], [0.66 * s, 0.25, 0.21]], 10, false, false, 2.0)
		var sm := bot.duplicate() as StandardMaterial3D
		sm.cull_mode = BaseMaterial3D.CULL_DISABLED
		_mesh(self, "Skirt", skirt, sm)
	else:
		_mesh(self, "Hips", loft([[0.86 * s, 0.17, 0.11], [0.96 * s, 0.17, 0.11]], SEG, true, false), bot)

	# pescoço e cabeça
	var neck_y: float = torso_rings[torso_rings.size() - 1][0]
	_mesh(self, "Neck", loft([[neck_y - 0.03, 0.05, 0.05], [neck_y + 0.08, 0.045, 0.047]], 6, false, false), skin)
	var head_c := Vector3(0, neck_y + 0.18, 0.005)
	var hr := Vector3(0.088, 0.115, 0.1) if f else Vector3(0.095, 0.12, 0.105)
	var head_rings := []
	for i in 7:
		var t := float(i) / 6.0
		var ang := PI * t
		var y := -cos(ang) * hr.y
		var k := sin(ang)
		var jaw := 0.82 if t < 0.35 else 1.0  # queixo mais estreito
		head_rings.append([y, max(hr.x * k * jaw, 0.001), max(hr.z * k, 0.001), -0.012 * k if t < 0.5 else 0.0])
	var head_mat := ShaderMaterial.new()
	head_mat.shader = preload("res://shaders/face.gdshader")
	head_mat.set_shader_parameter("face_tex", face_texture if face_texture else preload("res://textures/faces/face_male_01.png"))
	head_mat.set_shader_parameter("skin_color", skin_color)
	head_mat.set_shader_parameter("face_size", Vector2(hr.x * 2.0, hr.y * 2.05))
	head_mat.set_shader_parameter("face_offset_y", 0.0)
	_mesh(self, "Head", loft(head_rings, 10, false, false), head_mat, head_c)
	# orelhas
	for sx in [-1.0, 1.0]:
		var ear := BoxMesh.new()
		ear.size = Vector3(0.02, 0.05, 0.035)
		_mesh(self, "Ear", ear, skin, head_c + Vector3(sx * hr.x * 0.98, 0.0, 0.01))
	_build_hair(L.hair, head_c, hr, hairm, f)

	# pernas (pivô na anca, para animar)
	for side in [["L", -1.0], ["R", 1.0]]:
		var hip := _part(self, "Leg" + side[0], Vector3(side[1] * (0.095 if f else 0.1), 0.9 * s, 0))
		var leg_len := 0.9 * s - 0.07
		var upper_mat := legw if (f and bottom == CharacterLook.Bottom.SKIRT) else bot
		var leg := loft([[0.0, 0.085 if f else 0.08, 0.09], [-leg_len * 0.5, 0.058, 0.064], [-leg_len, 0.045, 0.05]], SEG, false, true, 2.0)
		_mesh(hip, "Mesh", leg, upper_mat)
		var shoe := loft([[-leg_len - 0.005, 0.05, 0.075, -0.03], [-leg_len - 0.07, 0.055, 0.12, -0.04]], SEG, true, true)
		_mesh(hip, "Shoe", shoe, shoes)

	# braços (pivô no ombro)
	var sh_y: float = torso_rings[torso_rings.size() - 2][0] - 0.02
	var sh_x: float = torso_rings[torso_rings.size() - 2][1] - 0.005
	for side in [["L", -1.0], ["R", 1.0]]:
		var sh := _part(self, "Arm" + side[0], Vector3(side[1] * sh_x, sh_y, 0))
		sh.rotation.z = side[1] * 0.1
		var arm_len := 0.56 * s
		if long_sleeves:
			_mesh(sh, "Mesh", loft([[0.0, 0.055, 0.058], [-arm_len * 0.5, 0.045, 0.048], [-arm_len, 0.038, 0.04]], SEG, true, true, 2.0), top)
		else:
			_mesh(sh, "Mesh", loft([[0.0, 0.058, 0.06], [-arm_len * 0.3, 0.05, 0.052]], SEG, true, true, 2.0), top)
			_mesh(sh, "Forearm", loft([[-arm_len * 0.28, 0.042, 0.045], [-arm_len, 0.034, 0.036]], 6, false, true), skin)
		var hand := BoxMesh.new()
		hand.size = Vector3(0.04, 0.1, 0.07)
		_mesh(sh, "Hand", hand, skin, Vector3(0, -arm_len - 0.05, 0))

func _build_hair(hair: CharacterLook.Hair, c: Vector3, hr: Vector3, m: Material, f: bool) -> void:
	if hair == CharacterLook.Hair.BALD:
		return
	var rings := []
	var top_part := 0.42 if hair != CharacterLook.Hair.CAP else 0.45
	for i in 6:
		var t: float = top_part + (1.0 - top_part) * float(i) / 5.0
		var ang := PI * t
		var y := -cos(ang) * hr.y * 1.08
		var k := sin(ang)
		rings.append([y + 0.01, max(hr.x * 1.12 * k, 0.001), max(hr.z * 1.12 * k, 0.001), 0.018])
	_mesh(self, "Hair", loft(rings, 10, false, false, 3.0), m, c)
	if hair == CharacterLook.Hair.CAP:
		var brim := loft([[0.0, 0.07, 0.07, -0.09], [0.012, 0.07, 0.07, -0.09]], 8, true, true)
		_mesh(self, "CapBrim", brim, m, c + Vector3(0, hr.y * 0.35, 0))
	elif hair == CharacterLook.Hair.LONG:
		var back := loft([[0.04, hr.x * 1.08, hr.z * 0.45, 0.07], [-0.2, hr.x * 1.1, hr.z * 0.42, 0.075], [-0.3, hr.x * 0.95, hr.z * 0.3, 0.08]], 10, false, true, 3.0)
		_mesh(self, "HairLong", back, m, c)
	else:
		var back := loft([[0.03, hr.x * 1.06, hr.z * 0.45, 0.065], [-0.07, hr.x * 1.0, hr.z * 0.42, 0.07]], 10, false, true, 3.0)
		_mesh(self, "HairBack", back, m, c)
