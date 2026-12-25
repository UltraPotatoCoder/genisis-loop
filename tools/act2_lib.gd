extends SceneTree
## Base dos construtores dos níveis dos Atos 2 e 3: blocos, letreiros, luzes, sons, pessoas, notas e portas.
## O jogador, a chuva, os filtros e o ambiente vêm de scenes/main.tscn, para serem iguais aos do Ato 1.
const Worker := preload("res://scripts/office/worker.gd")
const A := Worker.Activity
const H := Worker.Held
const HALF := PI / 2
const PROPS := "res://scenes/props/act2/"
const OFFICE := "res://scenes/props/office/"
const SHOPS := "res://scenes/props/shops/"
const STREET := "res://scenes/props/street/"
const S := "res://scripts/act2/"

var scene: Node3D
var here: Node3D ## onde se põem as coisas
var people: Node3D
var view := 28.0
var count := 0
var phases := 0 ## 0 = cada pessoa no seu tempo; n = só há n compassos, e quem calha no mesmo mexe-se ao mesmo tempo
var mats := {}
var folders := ["act2/", "shops/", "office/", ""] ## onde se procuram os materiais, por ordem
var rng := RandomNumberGenerator.new()

func start(name_: String) -> void:
	scene = Node3D.new()
	scene.name = name_
	var src: Node = load("res://scenes/main.tscn").instantiate()
	for n in ["WorldEnvironment", "DuskLight", "Player", "Rain", "RainGround", "RainSound", "WindSound", "PS2Filter", "Cinematics"]:
		var c := src.get_node(n).duplicate()
		c.name = n
		scene.add_child(c)
	src.free()
	here = group(scene, "Level")

func group(parent: Node, name_: String) -> Node3D:
	var n := Node3D.new()
	n.name = name_
	parent.add_child(n)
	return n

func manager(props: Dictionary) -> Node:
	var m := Node.new()
	m.name = "LoopManager"
	m.set_script(load(S + "act2_level.gd"))
	for k in props:
		m.set(k, props[k])
	scene.add_child(m)
	return m

func marker(name_: String, pos: Vector3, yaw := 0.0) -> Marker3D:
	var m := Marker3D.new()
	m.name = name_
	scene.add_child(m)
	m.position = pos
	m.rotation.y = yaw
	return m

func material(m: String) -> Material:
	if not mats.has(m):
		for d in folders:
			var p := "res://materials/%s%s.tres" % [d, m]
			if ResourceLoader.exists(p):
				mats[m] = load(p)
				break
	assert(mats.has(m), "material em falta: " + m)
	return mats[m]

## Bloco pela caixa que ocupa: do canto mínimo ao máximo.
func slab(name_: String, from: Vector3, to: Vector3, m: String) -> Node3D:
	var b: Node3D = load(STREET + "block.tscn").instantiate()
	b.name = name_
	b.set("size", to - from)
	b.set("material", material(m))
	here.add_child(b, true)
	b.position = Vector3((from.x + to.x) / 2, from.y, (from.z + to.z) / 2)
	return b

## Parede ao longo de X ou de Z com vãos. gaps: [início, fim, altura do vão] na direção da parede.
func wall(name_: String, a: Vector3, b: Vector3, h: float, m: String, gaps := [], t := 0.2) -> void:
	var along_x := absf(b.x - a.x) > absf(b.z - a.z)
	var s0 := a.x if along_x else a.z
	var s1 := b.x if along_x else b.z
	var c := a.z if along_x else a.x
	var at := func(u: float, y: float, side: float) -> Vector3:
		return Vector3(u, y, c + side * t / 2) if along_x else Vector3(c + side * t / 2, y, u)
	var pos := s0
	for g in gaps:
		if g[0] > pos + 0.01:
			slab(name_, at.call(pos, a.y, -1), at.call(g[0], a.y + h, 1), m)
		if h - g[2] > 0.01:
			slab(name_ + "Top", at.call(g[0], a.y + g[2], -1), at.call(g[1], a.y + h, 1), m)
		pos = g[1]
	if s1 > pos + 0.01:
		slab(name_, at.call(pos, a.y, -1), at.call(s1, a.y + h, 1), m)

## Prédio com janelas: face para +Z local. at é o meio da fachada, no chão.
func building(name_: String, at: Vector3, yaw: float, w: float, h: float, d: float, m: String, style := "facade_window", ground := "door") -> void:
	var keep := here
	here = group(keep, name_)
	here.position = at
	here.rotation.y = yaw
	slab("Core", Vector3(-w / 2, 0, -d), Vector3(w / 2, h, 0), m)
	slab("Cornice", Vector3(-w / 2 - 0.15, h - 0.35, -d), Vector3(w / 2 + 0.15, h, 0.15), "wall_concrete")
	slab("Band", Vector3(-w / 2, 3.4, 0), Vector3(w / 2, 3.55, 0.12), "wall_concrete")
	var step := 3.0 if style.ends_with("wide") else 2.4
	var cols := maxi(1, int((w - 1.2) / step))
	step = (w - 1.2) / cols
	for fl in int((h - 1.0) / 3.0):
		for c in cols:
			var x := -w / 2 + 0.6 + step * (c + 0.5)
			if fl == 0:
				if ground == "garage" and c % 2 == 0:
					put(STREET + "facade_garage", Vector3(x, 0, 0.005))
				elif ground == "door" and c == cols / 2:
					put(STREET + "facade_door", Vector3(x, 0, 0.005))
				elif ground == "door":
					put(STREET + style, Vector3(x, 0.9, 0.005))
			else:
				put(STREET + style + ("_lit" if rng.randf() < 0.18 else ""), Vector3(x, 0.9 + fl * 3.0, 0.005))
	here = keep

func put(path: String, pos: Vector3, yaw := 0.0, name_ := "") -> Node3D:
	var n: Node3D = load(path + ".tscn").instantiate()
	if name_ != "":
		n.name = name_
	here.add_child(n, true)
	n.position = pos
	n.rotation.y = yaw
	return n

func prop(name_: String, pos: Vector3, yaw := 0.0, as_name := "") -> Node3D:
	return put(PROPS + name_, pos, yaw, as_name)

func board(cell: int, pos: Vector3, yaw: float, w := 1.2, light := 0.0) -> MeshInstance3D:
	var s := MeshInstance3D.new()
	s.set_script(load(S + "wall_sign.gd"))
	s.name = "Sign"
	s.set("cell", cell)
	s.set("size", Vector2(w, w / 2))
	s.set("light", light)
	here.add_child(s, true)
	s.position = pos
	s.rotation.y = yaw
	return s

func poster(cell: int, pos: Vector3, yaw: float, w := 0.6) -> void:
	var s := board(cell, pos, yaw, w)
	s.name = "Poster"
	s.set("atlas", load("res://textures/act2/posters.png"))
	s.set("columns", 4)
	s.set("rows", 1)
	s.set("size", Vector2(w, w * 1.5))
	s.set("depth", 0.012)

func lamp(pos: Vector3, color: Color, energy: float, reach: float, flicker := 0.0, name_ := "Lamp") -> OmniLight3D:
	var l := OmniLight3D.new()
	l.name = name_
	if flicker > 0.0:
		l.set_script(load("res://scripts/light_flicker.gd"))
		l.set("flicker_chance", flicker)
	here.add_child(l, true)
	l.position = pos
	l.light_color = color
	l.light_energy = energy
	l.omni_range = reach
	l.omni_attenuation = 1.2
	l.distance_fade_enabled = true
	l.distance_fade_begin = 30.0
	l.distance_fade_length = 8.0
	return l

func sound(parent: Node, name_: String, file: String, pos: Vector3, db: float, reach: float, loop := true) -> AudioStreamPlayer3D:
	var s := AudioStreamPlayer3D.new()
	s.name = name_
	if loop:
		s.set_script(load("res://scripts/shops/loop_sound.gd"))
	s.stream = load(file)
	parent.add_child(s, true)
	s.position = pos
	s.volume_db = db
	s.max_distance = reach
	s.unit_size = maxf(2.0, reach * 0.12)
	return s

func mesh(name_: String, m: Mesh, pos: Vector3, mat: Material = null, rot := Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = name_
	mi.mesh = m
	if mat:
		mi.material_override = mat
	here.add_child(mi, true)
	mi.position = pos
	mi.rotation = rot
	return mi

func shader(path: String, params := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(path)
	for k in params:
		m.set_shader_parameter(k, params[k])
	return m

func water(pos: Vector3, size: Vector2, params := {}, cell := 2.0) -> MeshInstance3D:
	var p := PlaneMesh.new()
	p.size = size
	p.subdivide_width = mini(int(size.x / cell), 90)
	p.subdivide_depth = mini(int(size.y / cell), 90)
	var mi := mesh("Water", p, pos, shader("res://shaders/water.gdshader", params))
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

func rift(pos: Vector3, size: Vector2, rot: Vector3, params := {}) -> void:
	var q := QuadMesh.new()
	q.size = size
	var d := {"cells": Vector2(roundf(size.x * 10.0), roundf(size.y * 10.0)), "seed": float(count)}
	d.merge(params, true)
	count += 1
	mesh("Rift", q, pos, shader("res://shaders/seam_rift.gdshader", d), rot)

## Uma pessoa. props aceita os campos de worker.gd e ainda look_at, work_at (pontos do nível), stops e script.
func add(name_: String, look: String, activity: int, pos: Vector3, yaw: float, props := {}) -> Node3D:
	var w: Node3D = load("res://scenes/characters/office_worker.tscn").instantiate()
	w.name = name_
	if props.has("script_path"):
		w.set_script(load(props.script_path))
		props.erase("script_path")
	people.add_child(w)
	w.position = pos
	w.rotation.y = yaw
	w.set("look", load("res://characters/looks/%s.tres" % look))
	w.set("activity", activity)
	w.set("seed_offset", snappedf((count % phases if phases > 0 else count) * 1.37 + 0.4, 0.01))
	w.set("view_distance", view)
	count += 1
	for k in props:
		if k in ["look_at", "work_at"]:
			w.set(k.replace("_at", "_point"), w.transform.affine_inverse() * (props[k] as Vector3))
		elif k in ["lines", "lines_loop_2", "lines_loop_3"]:
			var a: Array[String] = []
			a.assign(props[k])
			w.set(k, a)
		elif k == "stops": # [ponto, para onde olha, segundos]
			var r := PackedVector3Array()
			var l := PackedVector3Array()
			var t := PackedFloat32Array()
			for s in props[k]:
				r.append(s[0])
				l.append(s[1] if s.size() > 1 else Vector3.ZERO)
				t.append(s[2] if s.size() > 2 else 0.0)
			w.set("route", r)
			w.set("stop_look", l)
			w.set("stop_wait", t)
			w.position = r[0]
		else:
			w.set(k, props[k])
	return w

func note(name_: String, pos: Vector3, yaw: float, text: String, flag: String, tilt := 0.0, prompt := "Ler") -> Node3D:
	var n: Node3D = load("res://scenes/props/interactive/note.tscn").instantiate()
	n.name = name_
	here.add_child(n)
	n.position = pos
	n.rotation = Vector3(tilt, yaw, 0)
	n.set("text", text)
	n.set("flag", flag)
	n.set("prompt", prompt)
	return n

func interactive(script: String, name_: String, pos: Vector3, yaw: float, size: Vector3, props := {}, center := Vector3.INF) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.name = name_
	b.set_script(load(script if script.begins_with("res://") else S + script))
	here.add_child(b)
	b.position = pos
	b.rotation.y = yaw
	var c := CollisionShape3D.new()
	c.name = "Shape"
	var bs := BoxShape3D.new()
	bs.size = size
	c.shape = bs
	c.position = center if center != Vector3.INF else Vector3(0, size.y / 2, 0)
	b.add_child(c)
	for k in props:
		b.set(k, props[k])
	return b

## Adereço que também é um objeto interativo: põe o script na própria cena.
func active(name_: String, script: String, as_name: String, pos: Vector3, yaw: float, props := {}) -> Node3D:
	var n := prop(name_, pos, yaw, as_name)
	n.set_script(load(script if script.begins_with("res://") else S + script))
	for k in props:
		n.set(k, props[k])
	return n

func rain_block(from: Vector3, to: Vector3) -> void:
	var r := GPUParticlesCollisionBox3D.new()
	r.name = "RainBlock"
	r.size = to - from
	here.add_child(r, true)
	r.position = (from + to) / 2

func save(path: String) -> void:
	_own(scene)
	var ps := PackedScene.new()
	ps.pack(scene)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	print("nível ", path.get_file(), " ", ResourceSaver.save(ps, path), " nós ", scene.find_children("*", "", true, false).size(), " pessoas ", people.get_child_count() if people else 0)
	quit()

## Dentro de uma cena instanciada só se guardam os nós que lhe juntámos (os de origem já têm dono).
func _own(n: Node) -> void:
	var instanced := n.scene_file_path != ""
	for c in n.get_children():
		if instanced and c.owner != null:
			continue
		_own(c)
	if n != scene:
		n.owner = scene
