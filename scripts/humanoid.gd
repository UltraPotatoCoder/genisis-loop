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
	# de cima para baixo as faces ficariam viradas para dentro: troca a ordem dos vértices
	var down: bool = rings[rings.size() - 1][0] < rings[0][0]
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
			var tris := [[a, u0, v0], [d, u0, v1], [c, u1, v1], [a, u0, v0], [c, u1, v1], [b, u1, v0]]
			if down:
				tris.reverse()
			for t in tris:
				st.set_uv(Vector2(t[1], t[2]))
				st.add_vertex(t[0])
	if cap_bottom:
		_cap(st, pts[0], rings[0], down)
	if cap_top:
		_cap(st, pts[pts.size() - 1], rings[rings.size() - 1], not down)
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
	# a textura da pele escurece um pouco a cor: compensa-se, para o pescoço e as mãos ficarem iguais à cara
	var skin := _mat(preload("res://textures/clothes/skin.png"), Color(skin_color.r / 0.957, skin_color.g / 0.957, skin_color.b / 0.957))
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
	head_mat.set_shader_parameter("face_tex", face_texture if face_texture else preload("res://textures/faces/man_4.png"))
	head_mat.set_shader_parameter("skin_color", skin_color)
	head_mat.set_shader_parameter("face_size", Vector2(hr.x * 2.0, hr.y * 2.05))
	head_mat.set_shader_parameter("face_offset_y", 0.0)
	# pivô na base do crânio, para a cabeça rodar
	var pivot := _part(self, "HeadPivot", head_c + Vector3(0, -hr.y * 0.75, 0.01))
	var hc := head_c - pivot.position
	_mesh(pivot, "Head", loft(head_rings, 10, false, false), head_mat, hc)
	# orelhas (o cabelo comprido tapa-as)
	if L.hair != CharacterLook.Hair.LONG:
		for sx in [-1.0, 1.0]:
			var ear := BoxMesh.new()
			ear.size = Vector3(0.018, 0.055, 0.032)
			_mesh(pivot, "Ear", ear, skin, hc + Vector3(sx * hr.x * 1.0, -0.03, 0.008))
	_build_hair(pivot, L.hair, hc, hr, hairm)
	_build_outfit(L, torso_rings, s, f)

	# pernas: pivô na anca (LegL/LegR) e no joelho (Knee), para andar e sentar
	thigh_len = (0.9 * s - 0.07) * 0.5
	shin_len = thigh_len + 0.07
	hip_y = 0.9 * s
	for side in [["L", -1.0], ["R", 1.0]]:
		var hip := _part(self, "Leg" + side[0], Vector3(side[1] * (0.095 if f else 0.1), hip_y, 0))
		var t := thigh_len
		var upper_mat := legw if (f and bottom == CharacterLook.Bottom.SKIRT) else bot
		_mesh(hip, "Mesh", loft([[0.03, 0.06, 0.065], [-0.03, 0.085 if f else 0.08, 0.09], [-t, 0.059, 0.065], [-t - 0.04, 0.035, 0.04]], SEG, true, true, 2.0), upper_mat)
		var knee := _part(hip, "Knee", Vector3(0, -t, 0))
		_mesh(knee, "Mesh", loft([[0.045, 0.035, 0.04], [0.0, 0.058, 0.064], [-t, 0.045, 0.05]], SEG, false, true, 2.0), upper_mat)
		var shoe := loft([[-t + 0.005, 0.05, 0.075, -0.03], [-t - 0.07, 0.055, 0.12, -0.04]], SEG, true, true)
		_mesh(knee, "Shoe", shoe, shoes)

	# braços: pivô no ombro (ArmL/ArmR) e no cotovelo (Elbow)
	var sh_y: float = torso_rings[torso_rings.size() - 2][0] - 0.02
	var sh_x: float = torso_rings[torso_rings.size() - 2][1] - 0.005
	upper_arm_len = 0.28 * s
	forearm_len = upper_arm_len + 0.05
	for side in [["L", -1.0], ["R", 1.0]]:
		var sh := _part(self, "Arm" + side[0], Vector3(side[1] * sh_x, sh_y, 0))
		sh.rotation.z = side[1] * 0.1
		var al := upper_arm_len
		var elbow := _part(sh, "Elbow", Vector3(0, -al, 0))
		if long_sleeves:
			_mesh(sh, "Mesh", loft([[0.035, 0.03, 0.032], [0.0, 0.055, 0.058], [-al, 0.045, 0.048], [-al - 0.03, 0.028, 0.03]], SEG, true, true, 2.0), top)
			_mesh(elbow, "Mesh", loft([[0.03, 0.028, 0.03], [0.0, 0.0445, 0.0475], [-al, 0.038, 0.04]], SEG, true, true, 2.0), top)
		else:
			_mesh(sh, "Mesh", loft([[0.035, 0.03, 0.032], [0.0, 0.058, 0.06], [-al * 0.65, 0.052, 0.054]], SEG, true, true, 2.0), top)
			_mesh(sh, "Forearm", loft([[-al * 0.6, 0.042, 0.045], [-al, 0.038, 0.041], [-al - 0.025, 0.024, 0.026]], 6, false, true), skin)
			_mesh(elbow, "Mesh", loft([[0.025, 0.024, 0.026], [0.0, 0.0385, 0.0415], [-al, 0.034, 0.036]], 6, false, true), skin)
		var hand := BoxMesh.new()
		hand.size = Vector3(0.04, 0.1, 0.07)
		_mesh(elbow, "Hand", hand, skin, Vector3(0, -forearm_len, 0))
	rebuilt.emit()

# ---------- poses ----------

## Medidas do corpo atual (preenchidas ao construir), para calcular poses.
var hip_y := 0.9
var thigh_len := 0.415
var shin_len := 0.485
var upper_arm_len := 0.28
var forearm_len := 0.33

signal rebuilt

## Nó de uma articulação: HeadPivot, LegL/R, ArmL/R, ou "LegL/Knee", "ArmR/Elbow", "ArmR/Elbow/Hand".
func joint(path: NodePath) -> Node3D:
	return get_node_or_null(path) as Node3D

## Dobra uma perna: ângulos (radianos) da coxa e da canela em relação à vertical do corpo; positivo é para a frente.
func pose_leg(side: String, thigh: float, shin: float, splay := 0.0) -> void:
	var hip := joint("Leg" + side)
	var knee := joint("Leg" + side + "/Knee")
	if hip == null or knee == null:
		return
	hip.rotation = Vector3(thigh, splay * (1.0 if side == "L" else -1.0), 0)
	knee.rotation = Vector3(shin - thigh, 0, 0)

## Leva a mão a um ponto (no espaço do corpo) por cinemática inversa de dois ossos.
## weight é quanto se aproxima da pose neste frame (1 = de imediato).
func reach(side: String, target: Vector3, weight := 1.0) -> void:
	var sh := joint("Arm" + side)
	var elbow := joint("Arm" + side + "/Elbow")
	if sh == null or elbow == null:
		return
	var sx := -1.0 if side == "L" else 1.0
	var to := target - sh.position
	var a := upper_arm_len
	var b := forearm_len
	var d := clampf(to.length(), absf(a - b) + 0.02, a + b - 0.005)
	var dir := to.normalized()
	# o cotovelo cai para baixo, para fora e um pouco para trás
	var pole := Vector3(sx * 0.55, -1.0, 0.35)
	pole = (pole - dir * pole.dot(dir)).normalized()
	var ca := clampf((a * a + d * d - b * b) / (2.0 * a * d), -1.0, 1.0)
	var e := dir * a * ca + pole * a * sqrt(1.0 - ca * ca)
	var upper := _bone_basis(e.normalized(), sx)
	var fore := _bone_basis((dir * d - e).normalized(), sx)
	var qu := upper.get_rotation_quaternion()
	var qf := (upper.inverse() * fore).get_rotation_quaternion()
	sh.quaternion = sh.quaternion.slerp(qu, weight)
	elbow.quaternion = elbow.quaternion.slerp(qf, weight)

## Base com -Y ao longo do osso e -Z o mais para a frente possível.
static func _bone_basis(down: Vector3, sx: float) -> Basis:
	var y := -down
	var fwd := Vector3(0, 0, 1) if absf(y.z) < 0.92 else Vector3(-sx * 0.2, signf(y.z) * -1.0, 0)
	var z := (fwd - y * fwd.dot(y)).normalized()
	return Basis(y.cross(z), y, z)

## Braço solto ao lado do corpo, a balançar para a frente (radianos).
func swing_arm(side: String, angle: float, bend := 0.18, weight := 1.0) -> void:
	var sh := joint("Arm" + side)
	var elbow := joint("Arm" + side + "/Elbow")
	if sh == null or elbow == null:
		return
	sh.quaternion = sh.quaternion.slerp(Quaternion.from_euler(Vector3(angle, 0, 0.1 * (-1.0 if side == "L" else 1.0))), weight)
	elbow.quaternion = elbow.quaternion.slerp(Quaternion.from_euler(Vector3(bend, 0, 0)), weight)

## Passada completa (fase em radianos, força de 0 a 1). O joelho dobra na perna que avança.
func walk_pose(phase: float, amount: float) -> void:
	var s := sin(phase) * 0.45 * amount
	var c := cos(phase)
	pose_leg("L", s, s - maxf(c, 0.0) * 0.7 * amount)
	pose_leg("R", -s, -s - maxf(-c, 0.0) * 0.7 * amount)
	swing_arm("L", -s * 0.7, 0.15 + maxf(-s, 0.0) * 0.6)
	swing_arm("R", s * 0.7, 0.15 + maxf(s, 0.0) * 0.6)

# ---------- roupa de escritório ----------

## Frente do tronco à altura y e distância x do centro (os anéis têm 8 lados).
func _front(rings: Array, y: float, x: float) -> float:
	var r: Array = rings[0]
	for i in range(1, rings.size()):
		if y <= rings[i][0] or i == rings.size() - 1:
			var a: Array = rings[i - 1]
			var b: Array = rings[i]
			var t := clampf((y - a[0]) / (b[0] - a[0]), 0.0, 1.0)
			r = [y, lerpf(a[1], b[1], t), lerpf(a[2], b[2], t), lerpf(a[3] if a.size() > 3 else 0.0, b[3] if b.size() > 3 else 0.0, t)]
			break
	var k := clampf(absf(x) / (r[1] * 0.7071), 0.0, 1.0)
	return (r[3] as float) - (r[2] as float) * (1.0 - 0.2929 * k)

## Tira de tecido colada à frente do tronco. pts: [y, centro x, meia largura].
func _strip(name_: String, rings: Array, pts: Array, mat: Material, off: float) -> void:
	# subdivide para acompanhar a curva do peito
	var fine := []
	for i in pts.size() - 1:
		for k in 5:
			var t := k / 5.0
			fine.append([lerpf(pts[i][0], pts[i + 1][0], t), lerpf(pts[i][1], pts[i + 1][1], t), lerpf(pts[i][2], pts[i + 1][2], t)])
	fine.append(pts[pts.size() - 1])
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in fine.size() - 1:
		var q := []
		for p in [fine[i], fine[i + 1]]:
			for sx in [-1.0, 0.0, 1.0]:
				var x: float = p[1] + sx * p[2]
				q.append(Vector3(x, p[0], _front(rings, p[0], x) - off))
		for t in [[0, 1, 4], [0, 4, 3], [1, 2, 5], [1, 5, 4]]:
			for n in t:
				var v: Vector3 = q[n]
				st.set_normal(Vector3(0, 0, -1))
				st.set_uv(Vector2(v.x * 4.0, v.y * 4.0))
				st.add_vertex(v)
	_mesh(self, name_, st.commit(), mat)

func _build_outfit(L: CharacterLook, rings: Array, s: float, f: bool) -> void:
	if L.outfit == CharacterLook.Outfit.CASUAL:
		return
	if L.outfit >= CharacterLook.Outfit.APRON:
		_build_workwear(L, rings, s, f)
		return
	var plain := preload("res://textures/clothes/fabric_plain.png")
	var neck: float = rings[rings.size() - 1][0]
	var flat := func(c: Color) -> StandardMaterial3D:
		var m := _mat(plain, c)
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		return m
	var badge_x := 0.0
	var badge_y := 1.13 * s
	if L.outfit == CharacterLook.Outfit.SUIT:
		_strip("Shirt", rings, [[neck, 0.0, 0.055], [1.3 * s, 0.0, 0.045], [1.1 * s, 0.0, 0.004]], flat.call(L.shirt_color), 0.004)
	if L.outfit == CharacterLook.Outfit.TIE or L.outfit == CharacterLook.Outfit.SUIT:
		_strip("Tie", rings, [[neck - 0.005, 0.0, 0.02], [neck - 0.04, 0.0, 0.013], [1.1 * s, 0.0, 0.034], [1.05 * s, 0.0, 0.004]], flat.call(L.accent_color), 0.009)
		badge_x = -0.085
		badge_y = 1.27 * s
	else:
		for sx in [-1.0, 1.0]:
			_strip("Lanyard", rings, [[neck - 0.005, sx * 0.05, 0.007], [badge_y, 0.0, 0.007]], flat.call(L.accent_color), 0.006)
	# colarinho e cartão da Meridian
	var collar := loft([[neck - 0.035, 0.075, 0.072], [neck + 0.03, 0.056, 0.06]], SEG, false, false)
	_mesh(self, "Collar", collar, flat.call(L.shirt_color if L.outfit == CharacterLook.Outfit.SUIT else L.top_color.lightened(0.15)))
	var card := BoxMesh.new()
	card.size = Vector3(0.055, 0.075, 0.006)
	var cm := StandardMaterial3D.new()
	cm.albedo_texture = preload("res://textures/office/badge.png")
	cm.roughness = 0.5
	cm.uv1_scale = Vector3(3, 2, 1)
	var mi := _mesh(self, "Badge", card, cm, Vector3(badge_x, badge_y, _front(rings, badge_y, badge_x) - 0.014))
	if badge_x != 0.0:
		mi.rotation.y = 0.27

## Avental, bata, colete refletor e bata de doente: uma casca por cima do tronco.
func _build_workwear(L: CharacterLook, rings: Array, s: float, f: bool) -> void:
	var m := _mat(preload("res://textures/clothes/fabric_plain.png"), L.accent_color, Vector2(2, 2))
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var neck: float = rings[rings.size() - 1][0]
	var hem := 0.1 if f else 0.075
	if L.outfit == CharacterLook.Outfit.APRON:
		_strip("Bib", rings, [[1.32 * s, 0.0, 0.085], [1.1 * s, 0.0, 0.125], [0.92 * s, 0.0, 0.135]], m, 0.008)
		for sx in [-1.0, 1.0]:
			_strip("Strap", rings, [[neck - 0.004, sx * 0.05, 0.009], [1.31 * s, sx * 0.075, 0.009]], m, 0.008)
		var skirt := BoxMesh.new()
		skirt.size = Vector3(0.29, 0.34 * s, 0.012)
		_mesh(self, "Apron", skirt, m, Vector3(0, 0.77 * s, -0.128)).rotation.x = 0.06
		_mesh(self, "Belt", loft([[0.99 * s, 0.178, 0.118], [1.03 * s, 0.174, 0.115]], SEG, false, false), m)
		return
	var shell := []
	for r in rings:
		var cz: float = r[3] if r.size() > 3 else 0.0
		if r[0] < neck - 0.001:
			shell.append([r[0], r[1] + 0.014, r[2] + 0.014, cz])
	if L.outfit == CharacterLook.Outfit.VEST:
		_mesh(self, "Vest", loft(shell, SEG, false, false, 2.0), m)
		var band := _mat(null, Color(0.85, 0.87, 0.82))
		band.emission_enabled = true
		band.emission = Color(0.6, 0.62, 0.56)
		band.emission_energy_multiplier = 0.35
		for y in [1.06, 1.2]:
			var ry := 0.0
			for i in range(1, shell.size()):
				if shell[i][0] >= y * s:
					ry = lerpf(shell[i - 1][1], shell[i][1], (y * s - shell[i - 1][0]) / (shell[i][0] - shell[i - 1][0]))
					break
			_mesh(self, "Band", loft([[y * s - 0.02, ry + 0.006, 0.137], [y * s + 0.02, ry + 0.006, 0.137]], SEG, false, false), band)
		return
	# bata comprida, aberta em baixo
	var low := 0.5 * s if L.outfit == CharacterLook.Outfit.COAT else 0.55 * s
	shell.push_front([low, 0.2 + hem, 0.16 + hem, 0.0])
	_mesh(self, "Coat", loft(shell, SEG, false, false, 2.0), m)
	if L.outfit == CharacterLook.Outfit.COAT:
		_strip("Shirt", rings, [[neck, 0.0, 0.05], [1.3 * s, 0.0, 0.035], [1.14 * s, 0.0, 0.004]], _mat(preload("res://textures/clothes/fabric_plain.png"), L.shirt_color), 0.02)
		var pocket := BoxMesh.new()
		pocket.size = Vector3(0.07, 0.07, 0.006)
		_mesh(self, "Pocket", pocket, m, Vector3(-0.08, 1.26 * s, _front(rings, 1.26 * s, -0.08) - 0.018)).rotation.y = 0.27

func _build_hair(parent: Node3D, hair: CharacterLook.Hair, c: Vector3, hr: Vector3, m: Material) -> void:
	if hair == CharacterLook.Hair.BALD:
		return
	# mesmos anéis da cabeça, um pouco maiores, para a pele não furar o cabelo; os de baixo recuam e deixam a cara livre
	# [altura, largura, desvio para trás, profundidade]
	var rings := []
	for r in [[-0.17, 0.955, 0.036, 0.85], [0.0, 1.0, 0.024, 1.0], [0.4, 0.9, 0.022, 0.9], [0.52, 0.875, 0.0, 0.875], [0.93, 0.52, 0.002, 0.52], [1.03, 0.26, 0.002, 0.26], [1.08, 0.01, 0.002, 0.01]]:
		rings.append([r[0] * hr.y, hr.x * 1.13 * r[1], hr.z * 1.13 * r[3], r[2]])
	_mesh(parent, "Hair", loft(rings, 10, false, false, 3.0), m, c)
	if hair == CharacterLook.Hair.CAP:
		var brim := loft([[0.0, 0.07, 0.07, -0.09], [0.012, 0.07, 0.07, -0.09]], 8, true, true)
		_mesh(parent, "CapBrim", brim, m, c + Vector3(0, hr.y * 0.35, 0))
	elif hair == CharacterLook.Hair.LONG:
		var back := loft([[0.04, hr.x * 1.08, hr.z * 0.45, 0.07], [-0.2, hr.x * 1.1, hr.z * 0.42, 0.075], [-0.3, hr.x * 0.95, hr.z * 0.3, 0.08]], 10, false, true, 3.0)
		_mesh(parent, "HairLong", back, m, c)
	else:
		var back := loft([[0.03, hr.x * 1.08, hr.z * 0.5, 0.07], [-0.03, hr.x * 0.96, hr.z * 0.48, 0.068], [-0.085, hr.x * 0.8, hr.z * 0.42, 0.06]], 10, false, true, 3.0)
		_mesh(parent, "HairBack", back, m, c)
