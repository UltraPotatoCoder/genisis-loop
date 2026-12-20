extends SceneTree
## Escritório da Meridian Records no lado nascente da avenida (z 3..20).
## Corre depois de city.gd sobre scenes/main.tscn (idempotente).
const SC := "res://scenes/props/office/"
const BLOCK := "res://scenes/props/street/block.tscn"
var scene: Node
var office: Node3D
var rng := RandomNumberGenerator.new()
var M := {}
var P := {}
var FH := 3.4
var TOP := 10.2

func own(n: Node) -> void:
	n.owner = scene

func node3(parent: Node, name_: String, pos := Vector3.ZERO, yaw := 0.0) -> Node3D:
	var n := Node3D.new(); n.name = name_; parent.add_child(n); own(n)
	n.position = pos; n.rotation.y = yaw
	return n

func blk(parent: Node, name_: String, size: Vector3, base: Vector3, m: Material) -> Node3D:
	var b: Node3D = load(BLOCK).instantiate()
	b.name = name_; b.set("size", size); b.set("material", m)
	parent.add_child(b); own(b); b.position = base
	return b

## parede de a até b (ao longo de x ou z), de y0 a y1, com espessura t
func wall(parent: Node, name_: String, a: Vector2, b: Vector2, y0: float, y1: float, m: Material, t := 0.2) -> void:
	var c := (a + b) / 2.0
	var sz := Vector3(absf(b.x - a.x) + (t if a.x == b.x else 0.0), y1 - y0, absf(b.y - a.y) + (t if a.y == b.y else 0.0))
	blk(parent, name_, sz, Vector3(c.x, y0, c.y), m)

func put(parent: Node, key: String, pos: Vector3, yaw := 0.0, scl := 1.0) -> Node3D:
	if not P.has(key):
		P[key] = load(key if key.begins_with("res://") else SC + key + ".tscn")
	var n: Node3D = P[key].instantiate()
	parent.add_child(n); own(n)
	n.position = pos; n.rotation.y = yaw
	if scl != 1.0: n.scale = Vector3.ONE * scl
	return n

func light(parent: Node, name_: String, pos: Vector3, energy := 1.1, rng_ := 6.5, flicker := false) -> void:
	var l := OmniLight3D.new(); l.name = name_
	l.light_color = Color(0.86, 0.95, 0.9); l.light_energy = energy; l.omni_range = rng_
	l.omni_attenuation = 1.2
	if flicker: l.set_script(load("res://scripts/light_flicker.gd"))
	parent.add_child(l); own(l); l.position = pos

## laje/retângulo de x0..x1, z0..z1 (z0 > z1), base em y com espessura t
func rect(parent: Node, name_: String, x0: float, x1: float, z0: float, z1: float, y: float, t: float, m: Material) -> void:
	blk(parent, name_, Vector3(x1 - x0, t, z0 - z1), Vector3((x0 + x1) / 2.0, y, (z0 + z1) / 2.0), m)

## chão de um andar (topo em k*FH + 0.015)
func floor_rect(parent: Node, name_: String, k: int, x0: float, x1: float, z0: float, z1: float, m: Material) -> void:
	rect(parent, name_, x0, x1, z0, z1, k * FH - 0.085, 0.1, m)

func label(parent: Node, name_: String, text: String, pos: Vector3, yaw: float, size := 28, col := Color(0.9, 0.88, 0.8)) -> Label3D:
	var l := Label3D.new(); l.name = name_; l.text = text
	l.font_size = size; l.pixel_size = 0.002; l.modulate = col; l.outline_size = 4
	parent.add_child(l); own(l); l.position = pos; l.rotation.y = yaw
	return l

## parede ao longo de z (x fixo) com uma porta de madeira; hinge = z da dobradiça
func wall_z_door(parent: Node, name_: String, x: float, za: float, zb: float, hinge: float, y0: float, h: float, m: Material, door_name: String, open_angle := -90.0, t := 0.15) -> void:
	wall(parent, name_ + "A", Vector2(x, za), Vector2(x, hinge + 0.03), y0, y0 + h, m, t)
	wall(parent, name_ + "B", Vector2(x, hinge - 1.08), Vector2(x, zb), y0, y0 + h, m, t)
	wall(parent, name_ + "Top", Vector2(x, hinge + 0.03), Vector2(x, hinge - 1.08), y0 + 2.12, y0 + h, m, t)
	var d := put(parent, "res://scenes/props/room/door_wood.tscn", Vector3(x, y0, hinge), 0.0); d.name = door_name
	d.set("open_angle", open_angle)

## parede ao longo de x (z fixo) com porta; hinge = x da dobradiça (folha para +x)
func wall_x_door(parent: Node, name_: String, z: float, xa: float, xb: float, hinge: float, y0: float, h: float, m: Material, door_name: String, open_angle := 90.0, t := 0.15) -> void:
	wall(parent, name_ + "A", Vector2(xa, z), Vector2(hinge - 0.03, z), y0, y0 + h, m, t)
	wall(parent, name_ + "B", Vector2(hinge + 1.08, z), Vector2(xb, z), y0, y0 + h, m, t)
	wall(parent, name_ + "Top", Vector2(hinge - 0.03, z), Vector2(hinge + 1.08, z), y0 + 2.12, y0 + h, m, t)
	var d := put(parent, "res://scenes/props/room/door_wood.tscn", Vector3(hinge, y0, z), -PI / 2); d.name = door_name
	d.set("open_angle", open_angle)

## lanço de escada: degraus visíveis + rampa de colisão (anda-se suave, sem solavancos)
func flight(parent: Node, name_: String, x0: float, x1: float, za: float, zb: float, ya: float, yb: float, steps := 10) -> void:
	var body := StaticBody3D.new(); body.name = name_
	parent.add_child(body); own(body)
	var dir := signf(zb - za)
	var run := absf(zb - za) / steps
	var rise := (yb - ya) / steps
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var w := x1 - x0
	var cx := (x0 + x1) / 2.0
	for i in steps:
		var top: float = ya + (i + 1) * rise
		var zc: float = za + dir * (i + 0.5) * run
		var bm := BoxMesh.new(); bm.size = Vector3(w, 0.32, run + 0.002)
		st.append_from(bm, 0, Transform3D(Basis(), Vector3(cx, top - 0.16, zc)))
	var mesh := ArrayMesh.new()
	st.set_material(M.carpet)
	st.commit(mesh)
	var mi := MeshInstance3D.new(); mi.name = "Steps"; mi.mesh = mesh
	body.add_child(mi); own(mi)
	# rampa a meio do cobertor dos degraus
	var a := Vector3(cx, ya + rise * 0.5, za)
	var b := Vector3(cx, yb + rise * 0.5, zb)
	var d := (b - a)
	var L := d.length()
	var zaxis := d.normalized()
	var xaxis := Vector3.RIGHT
	var yaxis := zaxis.cross(xaxis)
	if yaxis.y < 0.0:
		yaxis = -yaxis; xaxis = -xaxis
	var cs := CollisionShape3D.new(); cs.name = "Ramp"
	var bs := BoxShape3D.new(); bs.size = Vector3(w, 0.2, L + 0.1); cs.shape = bs
	cs.transform = Transform3D(Basis(xaxis, yaxis, zaxis), (a + b) / 2.0 - yaxis * 0.1)
	body.add_child(cs); own(cs)
	# corrimão encostado à parede exterior do lanço
	var rail := MeshInstance3D.new(); rail.name = "Handrail"
	var rb := BoxMesh.new(); rb.size = Vector3(0.05, 0.05, L); rb.material = M.metal_light
	rail.mesh = rb
	var rx := x0 + 0.06 if x0 < -8.0 else x1 - 0.06
	rail.transform = Transform3D(Basis(xaxis, yaxis, zaxis), Vector3(rx, 0, 0) + Vector3(0, (a.y + b.y) / 2.0 + 0.9, (a.z + b.z) / 2.0))
	body.add_child(rail); own(rail)

func build_stairs(concrete: Material) -> void:
	var T := node3(office, "Stairs")
	# caixa de escadas: x -8.5..-5.2, z -11.4..-16; lanço A no lado da parede, lanço B junto ao corredor
	wall(T, "CoreWall", Vector2(-6.9, -11.4), Vector2(-6.9, -14.6), 0, TOP - 0.2, M.wall, 0.2)
	wall(T, "StairWall", Vector2(-5.2, -11.4), Vector2(-5.2, -15.98), 0, TOP - 0.2, M.wall, 0.15)
	wall(T, "UnderStair", Vector2(-6.8, -11.45), Vector2(-5.275, -11.45), 0, 3.0, M.wall, 0.1)
	for k in 2:
		var y0: float = k * FH + 0.015
		var ym: float = y0 + FH * 0.5
		flight(T, "FlightA%d" % k, -8.48, -7.0, -11.4, -14.6, y0, ym)
		rect(T, "Landing%d" % k, -8.48, -5.275, -14.6, -15.98, ym - 0.2, 0.2, M.carpet)
		flight(T, "FlightB%d" % k, -6.8, -5.275, -14.6, -11.4, ym, y0 + FH)
		light(T, "StairLight%d" % k, Vector3(-6.9, ym + 2.3, -15.3), 0.8, 5.0, k == 1)
	light(T, "StairLight2", Vector3(-6.9, 2 * FH + 2.6, -13.0), 0.7, 5.0)
	# guarda no piso 2 por cima do lanço A (já não há para onde subir)
	var gy: float = 2 * FH + 0.015
	blk(T, "GuardTop", Vector3(1.48, 1.0, 0.05), Vector3(-7.74, gy, -11.43), M.glass)
	blk(T, "GuardRail", Vector3(1.5, 0.05, 0.08), Vector3(-7.74, gy + 1.0, -11.43), M.metal_light)
	for k in 3:
		var arrows := ["▲ PISO 1", "▲ PISO 2   ▼ PISO 0", "▼ PISO 1  ·  PISO 0"]
		label(T, "FloorSign%d" % k, "PISO %d\n%s" % [k, arrows[k]], Vector3(-6.9, k * FH + 2.55, -11.28), 0.0, 22)

func build_floor1() -> void:
	var k := 1
	var y := k * FH
	var R := node3(office, "Floor1")
	floor_rect(R, "FloorLounge", k, -5.2, 1.5, 0.0, -16.0, M.carpet)
	floor_rect(R, "FloorLoungeStair", k, -8.5, -5.2, 0.0, -11.4, M.carpet)
	floor_rect(R, "FloorKitchen", k, 1.5, 8.5, 0.0, -7.0, M.kitchen_floor)
	floor_rect(R, "FloorBath", k, 1.5, 8.5, -7.0, -16.0, M.bath_floor)
	var h := FH - 0.2
	# cozinha aberta para o lounge (vão em z -2.8..-4.4)
	wall(R, "KitchenWallA", Vector2(1.5, -0.07), Vector2(1.5, -2.8), y, y + h, M.wall)
	wall(R, "KitchenWallB", Vector2(1.5, -4.4), Vector2(1.5, -7.0), y, y + h, M.wall)
	wall(R, "KitchenHeader", Vector2(1.5, -2.8), Vector2(1.5, -4.4), y + 2.3, y + h, M.wall)
	# casas de banho: parede com duas portas, divisória entre elas
	wall_z_door(R, "BathWallM", 1.5, -7.0, -11.5, -8.0, y, h, M.bath_wall, "DoorWCMen")
	wall_z_door(R, "BathWallW", 1.5, -11.5, -15.98, -12.3, y, h, M.bath_wall, "DoorWCWomen")
	wall(R, "KitchenBathWall", Vector2(1.575, -7.0), Vector2(8.48, -7.0), y, y + h, M.bath_wall)
	wall(R, "BathDivider", Vector2(1.575, -11.5), Vector2(8.48, -11.5), y, y + h, M.bath_wall)
	wall(R, "BathLiningR", Vector2(8.45, -7.08), Vector2(8.45, -15.95), y, y + h, M.bath_wall, 0.02)
	wall(R, "BathLiningBack", Vector2(1.58, -15.95), Vector2(8.45, -15.95), y, y + h, M.bath_wall, 0.02)
	wall(R, "KitchenSplash", Vector2(8.45, -0.6), Vector2(8.45, -5.6), y + 0.9, y + 1.5, M.bath_wall, 0.02)
	label(R, "SignMen", "HOMENS", Vector3(1.41, y + 2.35, -8.55), -PI / 2)
	label(R, "SignWomen", "SENHORAS", Vector3(1.41, y + 2.35, -12.85), -PI / 2)
	label(R, "SignKitchen", "COPA", Vector3(1.41, y + 2.55, -3.6), -PI / 2)
	# --- WC homens ---
	put(R, "bath_sinks", Vector3(4.0, y, -7.35), PI)
	for i in 3:
		put(R, "urinal", Vector3(6.2 + i * 0.7, y, -7.08), PI)
	put(R, "hand_dryer", Vector3(5.45, y + 1.3, -7.08), PI)
	for x0 in [6.48, 7.48]:
		put(R, "bath_stall", Vector3(x0, y, -11.43))
		put(R, "toilet", Vector3(x0 + 0.55, y, -11.15))
	put(R, "wastebasket", Vector3(2.0, y, -7.4))
	# --- WC senhoras ---
	put(R, "bath_sinks", Vector3(4.0, y, -11.85), PI)
	put(R, "hand_dryer", Vector3(5.45, y + 1.3, -11.58), PI)
	for x0 in [5.48, 6.48, 7.48]:
		put(R, "bath_stall", Vector3(x0, y, -15.93))
		put(R, "toilet", Vector3(x0 + 0.55, y, -15.65))
	put(R, "plant_small", Vector3(2.0, y, -15.5))
	# --- copa ---
	var zs := [-0.95, -2.15, -3.35, -4.55]
	for i in zs.size():
		put(R, "kitchen_sink" if i == 1 else "kitchen_counter", Vector3(8.17, y, zs[i]), -PI / 2)
		put(R, "upper_cabinet", Vector3(8.3, y + 1.55, zs[i]), -PI / 2)
	put(R, "fridge", Vector3(8.12, y, -6.1), -PI / 2)
	put(R, "microwave", Vector3(8.22, y + 0.89, -3.4), -PI / 2)
	put(R, "coffee_machine", Vector3(8.25, y + 0.89, -0.8), -PI / 2)
	put(R, "cafe_table", Vector3(4.6, y, -3.4))
	for a in 4:
		var ang: float = a * PI / 2 + 0.4
		put(R, "cafe_chair", Vector3(4.6 + sin(ang) * 0.75, y, -3.4 + cos(ang) * 0.75), ang + rng.randf_range(-0.3, 0.3))
	put(R, "wastebasket", Vector3(7.7, y, -5.5))
	put(R, "poster_memory_5", Vector3(1.59, y + 1.6, -5.6), PI / 2)
	var kc: Node3D = put(R, "res://scenes/props/room/wall_clock.tscn", Vector3(4.6, y + 2.45, -6.92), PI)
	kc.set("face_texture", load("res://textures/clocks/face_meridian.png")); kc.name = "KitchenClock"
	# --- lounge ---
	put(R, "rug", Vector3(-3.6, y + 0.015, -4.0))
	put(R, "sofa", Vector3(-3.6, y, -5.4))
	put(R, "armchair", Vector3(-5.6, y, -3.9), PI / 2)
	put(R, "armchair", Vector3(-1.6, y, -3.9), -PI / 2)
	put(R, "coffee_table", Vector3(-3.6, y, -4.0))
	put(R, "tv_cabinet", Vector3(-3.6, y, -1.0), PI)
	put(R, "floor_lamp", Vector3(-5.7, y, -5.6))
	put(R, "bookshelf", Vector3(-8.3, y, -2.2), PI / 2)
	put(R, "bookshelf", Vector3(-8.3, y, -3.45), PI / 2)
	put(R, "plant_tall", Vector3(-8.0, y, -0.7))
	put(R, "plant_tall", Vector3(1.0, y, -0.7))
	put(R, "sofa", Vector3(-1.0, y, -9.2))
	put(R, "coffee_table", Vector3(-1.0, y, -8.1))
	put(R, "armchair", Vector3(-2.9, y, -8.1), PI / 2)
	put(R, "floor_lamp", Vector3(-2.6, y, -10.0))
	put(R, "water_cooler", Vector3(-8.15, y, -6.0), PI / 2)
	put(R, "poster_memory_4", Vector3(-8.44, y + 1.6, -8.0), PI / 2)
	put(R, "poster_memory_6", Vector3(1.41, y + 1.6, -10.3), -PI / 2)
	# zona das máquinas (atrás, ao lado da escada)
	put(R, "vending_machine", Vector3(-4.6, y, -15.5))
	put(R, "vending_machine", Vector3(-3.6, y, -15.5))
	for t in [Vector3(-2.2, 0, -13.4), Vector3(-0.6, 0, -14.9)]:
		put(R, "cafe_table", Vector3(t.x, y, t.z))
		for a in 3:
			var ang: float = a * TAU / 3.0 + (0.5 if t.x > -1.0 else 0.0)
			put(R, "cafe_chair", Vector3(t.x + sin(ang) * 0.75, y, t.z + cos(ang) * 0.75), ang + rng.randf_range(-0.2, 0.2))
	put(R, "plant_small", Vector3(0.95, y, -15.6))
	put(R, "wastebasket", Vector3(-2.9, y, -15.6))
	put(R, "poster_memory_7", Vector3(-1.2, y + 1.6, -15.93))
	# luzes
	for p in [Vector3(-3.6, 0, -3.5), Vector3(-3.6, 0, -8.5), Vector3(-1.0, 0, -13.5), Vector3(4.6, 0, -3.4), Vector3(4.6, 0, -9.2), Vector3(4.6, 0, -13.7), Vector3(-6.8, 0, -8.5)]:
		put(R, "ceiling_panel", Vector3(p.x, y + h, p.z))
	light(R, "LoungeLight1", Vector3(-3.6, y + 2.9, -3.8), 0.9, 6.5)
	light(R, "LoungeLight2", Vector3(-2.0, y + 2.9, -9.5), 0.8, 6.0)
	light(R, "VendingLight", Vector3(-1.5, y + 2.9, -13.8), 0.8, 6.0, true)
	light(R, "KitchenLight", Vector3(4.8, y + 2.9, -3.4), 1.0, 6.0)
	light(R, "WCMenLight", Vector3(4.8, y + 2.9, -9.2), 0.9, 5.0)
	light(R, "WCWomenLight", Vector3(4.8, y + 2.9, -13.7), 0.9, 5.0)

func build_floor2() -> void:
	var k := 2
	var y := k * FH
	var h := TOP - 0.2 - y
	var R := node3(office, "Floor2")
	floor_rect(R, "FloorMain", k, -5.2, 8.5, 0.0, -16.0, M.carpet)
	floor_rect(R, "FloorStair", k, -8.5, -5.2, 0.0, -11.4, M.carpet)
	# salas de reunião à frente, corredor, auditório atrás
	wall(R, "ConfDividerWall", Vector2(0.0, -0.07), Vector2(0.0, -5.925), y, y + h, M.wall)
	wall_x_door(R, "ConfWallA", -6.0, -8.48, 0.0, -2.6, y, h, M.wall, "DoorMeetingA")
	wall_x_door(R, "ConfWallB", -6.0, 0.0, 8.48, 3.0, y, h, M.wall, "DoorMeetingB")
	label(R, "SignMeetingA", "SALA 2A", Vector3(-2.05, y + 2.35, -6.09), PI)
	label(R, "SignMeetingB", "SALA 2B", Vector3(3.55, y + 2.35, -6.09), PI)
	wall(R, "TheatreWallL", Vector2(-5.2, -7.8), Vector2(-5.2, -11.4), y, y + h, M.wall)
	wall_x_door(R, "TheatreWall", -7.8, -5.275, 8.48, -3.0, y, h, M.wall, "DoorTheatre")
	label(R, "SignTheatre", "AUDITÓRIO", Vector3(-2.45, y + 2.4, -7.7), 0.0)
	# --- sala 2A ---
	put(R, "conference_table", Vector3(-4.3, y, -3.1))
	for x in [-5.5, -4.3, -3.1]:
		put(R, "office_chair", Vector3(x, y, -2.25), rng.randf_range(-0.25, 0.25))
		put(R, "office_chair", Vector3(x, y, -3.95), PI + rng.randf_range(-0.25, 0.25))
	put(R, "office_chair", Vector3(-6.4, y, -3.1), -PI / 2)
	put(R, "whiteboard_0", Vector3(-8.43, y + 1.55, -3.1), PI / 2)
	put(R, "poster_memory_2", Vector3(-0.09, y + 1.6, -3.0), -PI / 2)
	put(R, "plant_tall", Vector3(-0.6, y, -5.4))
	var ca: Node3D = put(R, "res://scenes/props/room/wall_clock.tscn", Vector3(-5.0, y + 2.45, -5.9))
	ca.set("face_texture", load("res://textures/clocks/face_meridian.png")); ca.name = "MeetingAClock"
	# --- sala 2B ---
	put(R, "conference_table", Vector3(4.3, y, -3.1))
	for x in [3.1, 4.3, 5.5]:
		put(R, "office_chair", Vector3(x, y, -2.25), rng.randf_range(-0.25, 0.25))
		put(R, "office_chair", Vector3(x, y, -3.95), PI + rng.randf_range(-0.25, 0.25))
	put(R, "office_chair", Vector3(6.4, y, -3.1), PI / 2)
	put(R, "whiteboard_1", Vector3(8.43, y + 1.55, -3.1), -PI / 2)
	put(R, "poster_memory_0", Vector3(0.09, y + 1.6, -3.0), PI / 2)
	put(R, "crt_monitor_1", Vector3(4.3, y + 0.78, -3.4), PI)
	var cb: Node3D = put(R, "res://scenes/props/room/wall_clock.tscn", Vector3(5.6, y + 2.45, -5.9))
	cb.set("face_texture", load("res://textures/clocks/face_meridian.png")); cb.name = "MeetingBClock"
	# --- corredor ---
	put(R, "plant_small", Vector3(8.1, y, -6.9))
	put(R, "plant_tall", Vector3(-4.8, y, -7.3))
	put(R, "poster_memory_3", Vector3(2.0, y + 1.6, -7.7))
	put(R, "poster_memory_1", Vector3(5.5, y + 1.6, -7.7))
	put(R, "water_cooler", Vector3(-8.15, y, -7.0), PI / 2)
	# --- auditório ---
	var scr: Node3D = load("res://scenes/props/office/projection_screen.tscn").instantiate()
	scr.name = "ProjectionScreen"; R.add_child(scr); own(scr)
	scr.position = Vector3(8.35, y + 1.85, -11.9); scr.rotation.y = -PI / 2
	put(R, "lectern", Vector3(7.2, y, -14.5), -PI / 2)
	for row in 6:
		var x: float = -2.6 + row * 1.15
		for zc in [-10.3, -13.5]:
			put(R, "theatre_row", Vector3(x, y, zc), -PI / 2)
	var proj := put(R, "projector", Vector3(-3.6, TOP - 0.2, -11.9 - 0.1), PI / 2)
	proj.name = "Projector"
	# cone de luz do projetor até à tela (malha em pirâmide, aditiva)
	var lens := Vector3(-3.6 + 0.216, TOP - 0.2 - 0.46, -11.9 - 0.1 - 0.1)
	var sw := 2.0; var sh := 1.125
	var cy: float = y + 1.85
	var corners := [Vector3(8.33, cy - sh, -11.9 + sw), Vector3(8.33, cy - sh, -11.9 - sw), Vector3(8.33, cy + sh, -11.9 - sw), Vector3(8.33, cy + sh, -11.9 + sw)]
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 4:
		var a: Vector3 = corners[i]; var b: Vector3 = corners[(i + 1) % 4]
		st.add_vertex(lens); st.add_vertex(a); st.add_vertex(b)
	var bmesh := ArrayMesh.new(); st.set_material(M.beam); st.commit(bmesh)
	var beam := MeshInstance3D.new(); beam.name = "ProjectorBeam"; beam.mesh = bmesh
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	R.add_child(beam); own(beam)
	put(R, "wall_speaker", Vector3(8.0, y + 2.6, -7.9), PI)
	put(R, "wall_speaker", Vector3(8.0, y + 2.6, -15.9), 0.0)
	put(R, "poster_memory_6", Vector3(-5.11, y + 1.6, -13.6), PI / 2)
	put(R, "plant_small", Vector3(8.0, y, -8.3))
	# luzes: salas normais e auditório na penumbra
	for p in [Vector3(-4.3, 0, -3.1), Vector3(4.3, 0, -3.1), Vector3(-6.8, 0, -9.5), Vector3(2.0, 0, -6.9), Vector3(-6.8, 0, -6.9)]:
		put(R, "ceiling_panel", Vector3(p.x, y + h, p.z))
	light(R, "MeetingALight", Vector3(-4.3, y + 2.9, -3.1), 1.0, 6.0)
	light(R, "MeetingBLight", Vector3(4.3, y + 2.9, -3.1), 1.0, 6.0, true)
	light(R, "CorridorLight", Vector3(-2.0, y + 2.9, -6.9), 0.8, 7.0)
	light(R, "StairHallLight", Vector3(-6.8, y + 2.9, -9.4), 0.7, 5.0)
	var tl := OmniLight3D.new(); tl.name = "TheatreDim"; tl.light_color = Color(0.9, 0.75, 0.55); tl.light_energy = 0.25; tl.omni_range = 9.0
	R.add_child(tl); own(tl); tl.position = Vector3(-1.0, y + 2.9, -11.9)

func _initialize() -> void:
	rng.seed = 412
	for k in ["carpet", "ceiling_tiles", "lobby_tiles", "wall", "glass", "metal_grey", "black_plastic", "bath_wall", "bath_floor", "kitchen_floor", "beam", "metal_light"]:
		M[k] = load("res://materials/office/%s.tres" % k)
	var concrete: Material = load("res://materials/wall_concrete.tres")
	scene = load("res://scenes/main.tscn").instantiate()
	var street := scene.get_node("Level/Street")
	var blds := street.get_node("Buildings")
	if street.has_node("MeridianOffice"):
		street.get_node("MeridianOffice").free()
	for n in ["AvenueE_-38_3", "AvenueE_-38_4"]:
		if blds.has_node(n): blds.get_node(n).free()
	# o miolo do quarteirão abre espaço para o escritório (x 15..23, z 3..20)
	if blds.has_node("BlockCore4"):
		var core: Node3D = blds.get_node("BlockCore4")
		var cm: Material = core.get("material")
		var y := core.position.y
		core.free()
		blk(blds, "BlockCore4", Vector3(30, 10, 54), Vector3(38, y, 0), cm)
		blk(blds, "BlockCore4b", Vector3(8, 10, 30), Vector3(19, y, -12), cm)
		blk(blds, "BlockCore4c", Vector3(8, 10, 7), Vector3(19, y, 23.5), cm)

	office = node3(street, "MeridianOffice", Vector3(7, 0.15, 11.5), -PI / 2)
	# referencial local: x ao longo da rua (-8.5..8.5), z = 0 na fachada, interior até z = -16
	var S := node3(office, "Structure")
	var H := 3.2
	FH = 3.4
	TOP = 3 * FH
	blk(S, "FloorLobby", Vector3(17, 0.1, 4.5), Vector3(0, -0.085, -2.25), M.lobby_tiles)
	blk(S, "FloorOffice", Vector3(17, 0.1, 11.5), Vector3(0, -0.085, -10.25), M.carpet)
	for k in [1, 2, 3]:
		var cy: float = k * FH - 0.2
		if k < 3:
			rect(S, "Ceiling%d_A" % k, -5.2, 8.5, 0.0, -16.0, cy, 0.115, M.ceiling_tiles)
			rect(S, "Ceiling%d_B" % k, -8.5, -5.2, 0.0, -11.4, cy, 0.115, M.ceiling_tiles)
		else:
			rect(S, "CeilingTop", -8.5, 8.5, 0.0, -16.0, cy, 0.115, M.ceiling_tiles)
	blk(S, "Roof", Vector3(17.4, 0.4, 16.2), Vector3(0, TOP - 0.085, -8.1), concrete)
	blk(S, "Parapet", Vector3(17.6, 0.5, 16.4), Vector3(0, TOP + 0.3, -8.1), concrete)
	# paredes exteriores (betão por fora, forro pintado por dentro)
	wall(S, "BackWall", Vector2(-8.6, -16.1), Vector2(8.6, -16.1), 0, TOP + 0.3, concrete)
	wall(S, "SideWallL", Vector2(-8.6, 0), Vector2(-8.6, -16.1), 0, TOP + 0.3, concrete)
	wall(S, "SideWallR", Vector2(8.6, 0), Vector2(8.6, -16.1), 0, TOP + 0.3, concrete)
	wall(S, "FrontL", Vector2(-8.7, 0.05), Vector2(-3.0, 0.05), 0, H, concrete)
	wall(S, "FrontR", Vector2(3.0, 0.05), Vector2(8.7, 0.05), 0, H, concrete)
	wall(S, "LiningBack", Vector2(-8.48, -15.98), Vector2(8.48, -15.98), 0, TOP - 0.2, M.wall, 0.04)
	wall(S, "LiningL", Vector2(-8.48, 0), Vector2(-8.48, -15.98), 0, TOP - 0.2, M.wall, 0.04)
	wall(S, "LiningR", Vector2(8.48, 0), Vector2(8.48, -15.98), 0, TOP - 0.2, M.wall, 0.04)
	wall(S, "LiningFrontL", Vector2(-8.48, -0.07), Vector2(-3.0, -0.07), 0, H, M.wall, 0.04)
	wall(S, "LiningFrontR", Vector2(3.0, -0.07), Vector2(8.48, -0.07), 0, H, M.wall, 0.04)
	# montra de vidro com duas portas de vidro ao meio
	wall(S, "GlassL", Vector2(-3.0, 0.05), Vector2(-1.05, 0.05), 0, H, M.glass, 0.04)
	wall(S, "GlassR", Vector2(1.05, 0.05), Vector2(3.0, 0.05), 0, H, M.glass, 0.04)
	wall(S, "GlassTransom", Vector2(-1.05, 0.05), Vector2(1.05, 0.05), 2.2, H, M.glass, 0.04)
	for x in [-3.0, -1.05, 1.05, 3.0]:
		blk(S, "Mullion", Vector3(0.08, H, 0.1), Vector3(x, 0, 0.05), M.metal_grey)
	for k in [1, 2]:
		var y0: float = k * FH - 0.2
		var sill: float = k * FH + (1.3 if k == 1 else 0.9)
		var head: float = k * FH + 3.0
		wall(S, "FrontSpandrel%d" % k, Vector2(-8.7, 0.05), Vector2(8.7, 0.05), y0, sill, concrete)
		wall(S, "FrontGlass%d" % k, Vector2(-8.5, 0.05), Vector2(8.5, 0.05), sill, head, M.glass, 0.04)
		wall(S, "FrontHead%d" % k, Vector2(-8.7, 0.05), Vector2(8.7, 0.05), head, (k + 1) * FH - 0.2, concrete)
		wall(S, "LiningSpandrel%d" % k, Vector2(-8.48, -0.07), Vector2(8.48, -0.07), k * FH, sill, M.wall, 0.04)
		blk(S, "Sill%d" % k, Vector3(16.96, 0.04, 0.3), Vector3(0, sill, -0.12), M.metal_grey)
		for i in 9:
			blk(S, "Mullion%d_%d" % [k, i], Vector3(0.08, head - sill, 0.1), Vector3(-8.45 + i * 2.1125, sill, 0.05), M.metal_grey)
	blk(S, "TransomBar", Vector3(2.1, 0.08, 0.1), Vector3(0, 2.16, 0.05), M.metal_grey)
	var dl := put(S, "glass_door", Vector3(-1.0, 0, 0.05), -PI / 2); dl.name = "EntranceDoorL"
	dl.set("open_angle", 90.0); dl.set("prompt_open", "Abrir a porta de vidro"); dl.set("prompt_close", "Fechar a porta de vidro")
	var dr := put(S, "glass_door", Vector3(1.0, 0, 0.05), PI / 2); dr.name = "EntranceDoorR"
	dr.set("open_angle", -90.0); dr.set("prompt_open", "Abrir a porta de vidro"); dr.set("prompt_close", "Fechar a porta de vidro")
	# divisória receção | open space (z = -4.5), porta em x -1.62..-0.57
	wall(S, "PartitionA", Vector2(-8.48, -4.5), Vector2(-1.65, -4.5), 0, H, M.wall, 0.15)
	wall(S, "PartitionB", Vector2(-0.54, -4.5), Vector2(8.48, -4.5), 0, H, M.wall, 0.15)
	wall(S, "PartitionTop", Vector2(-1.65, -4.5), Vector2(-0.54, -4.5), 2.12, H, M.wall, 0.15)
	var d1 := put(S, "res://scenes/props/room/door_wood.tscn", Vector3(-1.62, 0, -4.5), -PI / 2); d1.name = "DoorOpenSpace"
	d1.set("open_angle", 90.0)
	# parede x = 2.5 (open space | gabinete e sala de reuniões), portas em z -6.18 e -10.48
	wall(S, "EastA", Vector2(2.5, -4.57), Vector2(2.5, -6.15), 0, H, M.wall, 0.15)
	wall(S, "EastB", Vector2(2.5, -7.26), Vector2(2.5, -10.45), 0, H, M.wall, 0.15)
	wall(S, "EastC", Vector2(2.5, -11.56), Vector2(2.5, -15.98), 0, H, M.wall, 0.15)
	wall(S, "EastTop1", Vector2(2.5, -6.15), Vector2(2.5, -7.26), 2.12, H, M.wall, 0.15)
	wall(S, "EastTop2", Vector2(2.5, -10.45), Vector2(2.5, -11.56), 2.12, H, M.wall, 0.15)
	wall(S, "SupervisorConf", Vector2(2.58, -9.0), Vector2(8.48, -9.0), 0, H, M.wall, 0.15)
	var d2 := put(S, "res://scenes/props/room/door_wood.tscn", Vector3(2.5, 0, -6.18), 0.0); d2.name = "DoorSupervisor"
	d2.set("open_angle", -90.0)
	var d3 := put(S, "res://scenes/props/room/door_wood.tscn", Vector3(2.5, 0, -10.48), 0.0); d3.name = "DoorConference"
	d3.set("open_angle", -90.0)
	var rb := GPUParticlesCollisionBox3D.new(); rb.name = "RainBlock"; rb.size = Vector3(17.6, 14, 16.6)
	S.add_child(rb); own(rb); rb.position = Vector3(0, 6.5, -8.1)

	# ---------- fachada ----------
	var F := node3(office, "Facade")
	var signb := MeshInstance3D.new(); signb.name = "SignBoard"; var bm := BoxMesh.new(); bm.size = Vector3(6.2, 1.35, 0.14); bm.material = M.black_plastic
	signb.mesh = bm; F.add_child(signb); own(signb); signb.position = Vector3(0, 3.95, 0.12)
	var lg := put(F, "logo_wall", Vector3(0, 3.95, 0.2), 0.0, 1.9); lg.name = "SignLogo"
	var sl := OmniLight3D.new(); sl.name = "SignLight"; sl.light_color = Color(0.8, 0.9, 1.0); sl.light_energy = 1.4; sl.omni_range = 5.5
	F.add_child(sl); own(sl); sl.position = Vector3(0, 3.4, 1.4)
	var styles := ["res://scenes/props/street/facade_window.tscn", "res://scenes/props/street/facade_window_lit.tscn"]
	rng.randf()
	for x in [-6.6, -4.6, 4.6, 6.6]:
		put(F, "res://scenes/props/street/facade_window_lit.tscn", Vector3(x, 0.9, 0.155))
	var cam: Node3D = load("res://scenes/props/street/security_camera.tscn").instantiate()
	F.add_child(cam); own(cam); cam.position = Vector3(7.9, 2.9, 0.25)

	# ---------- receção ----------
	var L := node3(office, "Lobby")
	put(L, "reception_desk", Vector3(4.2, 0, -2.6))
	put(L, "office_chair", Vector3(4.2, 0, -3.5), PI)
	put(L, "crt_monitor_0", Vector3(4.8, 0.757, -2.75), PI + 0.3)
	put(L, "logo_wall", Vector3(4.2, 2.35, -4.41))
	put(L, "sofa", Vector3(-5.6, 0, -3.6))
	put(L, "plant_tall", Vector3(-7.9, 0, -3.9))
	put(L, "plant_tall", Vector3(7.9, 0, -0.6))
	put(L, "plant_small", Vector3(-3.4, 0, -0.5))
	put(L, "water_cooler", Vector3(-8.15, 0, -1.2), PI / 2)
	put(L, "poster_memory_0", Vector3(-2.6, 1.6, -4.41))
	put(L, "poster_memory_2", Vector3(-8.44, 1.6, -2.4), PI / 2)
	put(L, "wastebasket", Vector3(5.6, 0, -3.3))
	var clk: Node3D = put(L, "res://scenes/props/room/wall_clock.tscn", Vector3(0.6, 2.55, -4.41))
	clk.set("face_texture", load("res://textures/clocks/face_meridian.png")); clk.set("radius", 0.21)
	clk.name = "LobbyClock"

	# ---------- open space ----------
	var O := node3(office, "OpenSpace")
	var di := 0
	for row in 3:
		for col in 2:
			var cx := -3.7 + col * 4.0
			var cz := -7.0 - row * 3.0
			var desk := node3(O, "Workstation%d" % di, Vector3(cx, 0, cz), rng.randf_range(-0.02, 0.02))
			put(desk, "desk", Vector3.ZERO)
			put(desk, "crt_monitor_%d" % (di % 4), Vector3(-0.2, 0.7575, -0.12), rng.randf_range(-0.15, 0.15))
			put(desk, "keyboard", Vector3(-0.15, 0.7575, 0.16), rng.randf_range(-0.1, 0.1))
			if rng.randf() < 0.6:
				put(desk, "desk_clutter", Vector3(0.42, 0.7575, 0.05), rng.randf_range(-0.6, 0.6))
			put(desk, "office_chair", Vector3(rng.randf_range(-0.25, 0.1), 0, 0.75 + rng.randf_range(0, 0.25)), rng.randf_range(-0.5, 0.5))
			if rng.randf() < 0.5:
				put(desk, "wastebasket", Vector3(-0.6, 0, 0.1))
			di += 1
	put(O, "server_rack", Vector3(-4.6, 0, -15.3))
	put(O, "server_rack", Vector3(-3.95, 0, -15.3))
	for i in 3:
		put(O, "filing_cabinet", Vector3(-3.1 + i * 0.5, 0, -15.6))
	put(O, "water_cooler", Vector3(-8.15, 0, -5.4), PI / 2)
	put(O, "whiteboard_0", Vector3(-8.43, 1.55, -8.5), PI / 2)
	put(O, "whiteboard_1", Vector3(-5.11, 1.55, -13.6), PI / 2)
	put(O, "whiteboard_2", Vector3(0.0, 1.55, -15.93))
	put(O, "poster_memory_1", Vector3(-6.0, 1.6, -4.59), PI)
	put(O, "poster_memory_3", Vector3(-3.4, 1.6, -4.59), PI)
	put(O, "poster_memory_0", Vector3(2.41, 1.6, -8.6), -PI / 2)
	put(O, "poster_memory_2", Vector3(2.41, 1.6, -13.6), -PI / 2)
	put(O, "plant_tall", Vector3(1.9, 0, -15.4))
	put(O, "plant_tall", Vector3(-4.85, 0, -10.9))
	put(O, "plant_small", Vector3(1.9, 0, -5.1))
	put(O, "plant_small", Vector3(-1.4, 0, -15.5))

	# ---------- gabinete do supervisor ----------
	var G := node3(office, "Supervisor")
	put(G, "desk", Vector3(6.0, 0, -7.6), PI)
	put(G, "crt_monitor_3", Vector3(6.2, 0.7575, -7.48), PI)
	put(G, "keyboard", Vector3(6.15, 0.7575, -7.76), PI)
	put(G, "desk_clutter", Vector3(5.5, 0.7575, -7.6), 2.0)
	put(G, "office_chair", Vector3(6.0, 0, -8.4), PI)
	put(G, "office_chair", Vector3(5.6, 0, -6.4), 0.2)
	put(G, "filing_cabinet", Vector3(8.1, 0, -5.2), -PI / 2)
	put(G, "filing_cabinet", Vector3(8.1, 0, -5.75), -PI / 2)
	put(G, "plant_small", Vector3(3.0, 0, -8.6))
	put(G, "poster_memory_3", Vector3(8.43, 1.6, -7.2), -PI / 2)
	var plate := Label3D.new(); plate.name = "NamePlate"; plate.text = "A. AUREL\nSupervisor de turno"
	plate.font_size = 22; plate.pixel_size = 0.0012; plate.modulate = Color(0.15, 0.12, 0.08); plate.outline_size = 0
	G.add_child(plate); own(plate); plate.position = Vector3(5.6, 0.8, -7.23); plate.rotation.y = 0.0
	var plate2 := Label3D.new(); plate2.name = "DoorSign"; plate2.text = "SUPERVISOR"
	plate2.font_size = 28; plate2.pixel_size = 0.002; plate2.modulate = Color(0.9, 0.88, 0.8); plate2.outline_size = 4
	G.add_child(plate2); own(plate2); plate2.position = Vector3(2.41, 2.35, -6.7); plate2.rotation.y = -PI / 2
	# ---------- sala de reuniões ----------
	var C := node3(office, "Conference")
	put(C, "conference_table", Vector3(5.5, 0, -12.5), PI / 2)
	for i in 3:
		var z := -11.3 - i * 1.2
		put(C, "office_chair", Vector3(4.55, 0, z), -PI / 2 + rng.randf_range(-0.3, 0.3))
		put(C, "office_chair", Vector3(6.45, 0, z), PI / 2 + rng.randf_range(-0.3, 0.3))
	put(C, "office_chair", Vector3(5.5, 0, -14.75), PI)
	put(C, "whiteboard_2", Vector3(8.43, 1.55, -12.5), -PI / 2)
	put(C, "poster_memory_1", Vector3(5.5, 1.6, -15.93))
	put(C, "plant_tall", Vector3(7.9, 0, -9.6))
	put(C, "plant_small", Vector3(3.1, 0, -15.4))
	var clk2: Node3D = put(C, "res://scenes/props/room/wall_clock.tscn", Vector3(5.5, 2.55, -9.09), PI)
	clk2.set("face_texture", load("res://textures/clocks/face_meridian.png")); clk2.set("radius", 0.21)
	clk2.name = "ConferenceClock"
	var csign := Label3D.new(); csign.name = "DoorSign"; csign.text = "SALA DE REUNIÕES"
	csign.font_size = 28; csign.pixel_size = 0.002; csign.modulate = Color(0.9, 0.88, 0.8); csign.outline_size = 4
	C.add_child(csign); own(csign); csign.position = Vector3(2.41, 2.35, -11.0); csign.rotation.y = -PI / 2

	# ---------- teto: painéis e luzes ----------
	var Lt := node3(office, "Lights")
	for x in [-6.6, -3.6, -0.6]:
		for z in [-6.0, -9.0, -12.0, -15.0]:
			if x < -5.2 and z < -11.4:
				continue
			put(Lt, "ceiling_panel", Vector3(x, H, z))
	for p in [Vector3(-5.0, H, -2.2), Vector3(0.5, H, -2.2), Vector3(5.0, H, -2.2), Vector3(5.5, H, -6.8), Vector3(5.5, H, -11.0), Vector3(5.5, H, -14.0)]:
		put(Lt, "ceiling_panel", p)
	light(Lt, "LobbyLight", Vector3(0, 2.9, -2.3), 1.1, 7.5)
	light(Lt, "OpenLight1", Vector3(-5.0, 2.9, -7.5), 1.0, 6.0)
	light(Lt, "OpenLight2", Vector3(-1.0, 2.9, -7.5), 1.0, 6.0, true)
	light(Lt, "OpenLight3", Vector3(-5.0, 2.9, -13.0), 0.9, 6.0)
	light(Lt, "OpenLight4", Vector3(-1.0, 2.9, -13.0), 0.9, 6.0)
	light(Lt, "SupervisorLight", Vector3(5.5, 2.9, -6.8), 0.9, 5.0)
	light(Lt, "ConferenceLight", Vector3(5.5, 2.9, -12.5), 1.0, 6.0)

	build_stairs(concrete)
	build_floor1()
	build_floor2()

	var ps := PackedScene.new(); ps.pack(scene)
	print("office ", ResourceSaver.save(ps, "res://scenes/main.tscn"))
	quit()
