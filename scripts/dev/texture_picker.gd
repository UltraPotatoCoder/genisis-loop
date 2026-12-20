extends Control
## Seletor de texturas do god mode (F9).
##
## Aponta para uma superfície e carrega F9: abre um painel com as texturas da pasta
## textures/biblioteca (e das outras pastas do jogo) em miniaturas quadradas.
## Passar o rato por cima mostra a textura no objeto; clicar escolhe-a.
## Os separadores Ajustes e Luz mudam cor, brilho, rugosidade, UV, emissão, as luzes perto, etc.
## Tudo fica guardado em data/texturas_escolhidas.txt e é aplicado sempre que o nível abre.
## Com o painel aberto, um clique esquerdo no mundo escolhe outro objeto.

const THUMB := 92
const COLS := 5
const SCOPES := ["Só esta superfície", "O objeto inteiro", "Tudo com o mesmo material", "Tudo com a mesma textura"]
const FOLDER_LIBRARY := "Biblioteca (textures/biblioteca)"
const FOLDER_ALL := "Todas as texturas"
const FOLDER_MATERIALS := "Materiais (materials/)"

var gm: Node # o god mode
var TO: Node # o autoload TextureOverrides

var _mi: MeshInstance3D
var _surf := 0
var _hit_pos := Vector3.ZERO
var _scope := 0
var _clipboard := {}
var _dirty := 0.0
var _tri_cache := {} # mesh -> [TriangleMesh, [faces por superfície]]

var _catcher: Control
var _panel: PanelContainer
var _target_label: Label
var _scope_opt: OptionButton
var _search: LineEdit
var _folder_opt: OptionButton
var _hide_maps: CheckBox
var _grid: GridContainer
var _grid_info: Label
var _thumb_queue: Array = []
var _thumb_cache := {}
var _cells := {} # caminho -> célula
var _files: Array = []
var _materials: Array = []
var _rows := {} # chave -> {slider, value, name, getter}
var _colors := {} # chave -> ColorPickerButton
var _checks := {} # chave -> CheckBox
var _uv_lock: CheckBox
var _light_opt: OptionButton
var _lights: Array = []
var _light_rows := {}
var _rules_box: VBoxContainer
var _outline: MeshInstance3D

func _ready() -> void:
	TO = get_node_or_null("/root/TextureOverrides")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_build_ui()

func is_open() -> bool:
	return visible

# ---------------------------------------------------------------- abrir e fechar

func toggle() -> void:
	if visible:
		close()
	else:
		open()

func open() -> void:
	if TO == null or not gm._find_player():
		return
	var c: Camera3D = gm._cam()
	if c == null:
		return
	var hit := pick(c.global_position, -c.global_basis.z)
	if hit.is_empty():
		gm.toast("Aponta para um objeto e carrega F9")
		return
	gm._panel.visible = false
	visible = true
	_set_target(hit)
	if _files.is_empty():
		_scan()
	gm._apply_input_lock()

func close() -> void:
	if _mi and is_instance_valid(_mi):
		TO.apply_mesh(_mi) # tira qualquer pré-visualização
	visible = false
	if _outline:
		_outline.visible = false
	_save_now()
	gm._apply_input_lock()

func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).keycode == KEY_ESCAPE:
		close()
		get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	if _dirty > 0.0:
		_dirty -= delta
		if _dirty <= 0.0:
			_save_now()
	# miniaturas: algumas por frame para o painel abrir logo
	var n := 0
	while not _thumb_queue.is_empty() and n < 4:
		_load_thumb(_thumb_queue.pop_front())
		n += 1

func _save_now() -> void:
	_dirty = 0.0
	if TO:
		TO.save_picks()

func _changed(all := false) -> void:
	if all:
		TO.apply_all()
	elif _mi and is_instance_valid(_mi):
		TO.apply_mesh(_mi)
	_dirty = 0.6
	_refresh_rules()

# ---------------------------------------------------------------- escolher o objeto

## Raio contra as malhas visíveis (não só as que têm colisão). Devolve {mi, surface, pos}.
func pick(from: Vector3, dir: Vector3) -> Dictionary:
	dir = dir.normalized()
	var cands: Array = []
	for mi in TO.meshes():
		if not is_instance_valid(mi) or mi.mesh == null or not mi.is_visible_in_tree():
			continue
		var box: AABB = mi.global_transform * mi.get_aabb()
		var t := 0.0
		if not box.grow(0.01).has_point(from):
			var hp = box.grow(0.01).intersects_ray(from, dir)
			if hp == null:
				continue
			t = from.distance_to(hp)
		if t < 300.0:
			cands.append([t, mi])
	cands.sort_custom(func(a, b) -> bool: return a[0] < b[0])
	var best := INF
	var res := {}
	for c in cands:
		if c[0] > best:
			break
		var mi: MeshInstance3D = c[1]
		var tri := _tri(mi.mesh)
		if tri.is_empty() or tri[0] == null:
			continue
		var inv: Transform3D = mi.global_transform.affine_inverse()
		var r: Dictionary = tri[0].intersect_ray(inv * from, (inv.basis * dir).normalized())
		if r.is_empty():
			continue
		var wp: Vector3 = mi.global_transform * r.position
		var d := from.distance_to(wp)
		if d < best:
			best = d
			var face: int = r.face_index
			var s := 0
			for i in tri[1].size():
				if face < tri[1][i]:
					s = i
					break
				face -= tri[1][i]
			res = {"mi": mi, "surface": s, "pos": wp}
	return res

func _tri(mesh: Mesh) -> Array:
	if _tri_cache.has(mesh):
		return _tri_cache[mesh]
	var counts: Array = []
	for s in mesh.get_surface_count():
		var n := 0
		if not mesh is ArrayMesh or (mesh as ArrayMesh).surface_get_primitive_type(s) == Mesh.PRIMITIVE_TRIANGLES:
			var arr := mesh.surface_get_arrays(s)
			var idx = arr[Mesh.ARRAY_INDEX]
			n = (idx.size() if idx != null and idx.size() > 0 else arr[Mesh.ARRAY_VERTEX].size()) / 3
		counts.append(n)
	var res := [mesh.generate_triangle_mesh(), counts]
	_tri_cache[mesh] = res
	return res

func _on_catcher_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and (event as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		var c: Camera3D = gm._cam()
		var mp := get_viewport().get_mouse_position()
		var hit := pick(c.project_ray_origin(mp), c.project_ray_normal(mp))
		if not hit.is_empty():
			if _mi and is_instance_valid(_mi):
				TO.apply_mesh(_mi)
			_set_target(hit)

func _set_target(hit: Dictionary) -> void:
	_mi = hit.mi
	_surf = hit.surface
	_hit_pos = hit.pos
	_update_target_label()
	_draw_outline()
	_populate_tweaks()
	_populate_lights()
	_mark_selected()
	_refresh_rules()

func _update_target_label() -> void:
	if _mi == null:
		return
	var base: Material = TO.base_material(_mi, _surf)
	var tex: String = TO.albedo_path(base)
	_target_label.text = "%s\nsuperfície %d de %d · %s" % [TO.node_id(_mi), _surf + 1, _mi.mesh.get_surface_count(),
		tex.get_file() if tex != "" else (base.resource_path.get_file() if base and base.resource_path != "" else "sem textura")]

func _draw_outline() -> void:
	if _outline == null or not is_instance_valid(_outline):
		_outline = MeshInstance3D.new()
		_outline.name = "PickerOutline"
		_outline.add_to_group("texture_overrides_ignore")
		_outline.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var m := StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.no_depth_test = true
		m.albedo_color = Color(1, 0.8, 0.2)
		m.render_priority = 10
		_outline.material_override = m
		TO.scene().add_child(_outline)
	var box := _mi.get_aabb()
	var im := ImmediateMesh.new()
	im.surface_begin(Mesh.PRIMITIVE_LINES)
	for i in 12:
		var e: Array = [[0, 1], [1, 3], [3, 2], [2, 0], [4, 5], [5, 7], [7, 6], [6, 4], [0, 4], [1, 5], [2, 6], [3, 7]][i]
		im.surface_add_vertex(box.get_endpoint(e[0]))
		im.surface_add_vertex(box.get_endpoint(e[1]))
	im.surface_end()
	_outline.mesh = im
	_outline.global_transform = _mi.global_transform
	_outline.visible = true

# ---------------------------------------------------------------- a secção que se está a editar

func _section_name() -> String:
	var id: String = TO.node_id(_mi)
	match _scope:
		0: return "%s @%d" % [id, _surf]
		1: return id
		2:
			var b: Material = TO.base_material(_mi, _surf)
			return "material: " + (b.resource_path if b and b.resource_path != "" else "?")
		_:
			return "textura: " + TO.albedo_path(TO.base_material(_mi, _surf))

func _section_fields() -> Dictionary:
	match _scope:
		0: return {"alvo": TO.node_id(_mi), "superficie": _surf}
		1: return {"alvo": TO.node_id(_mi)}
		2:
			var b: Material = TO.base_material(_mi, _surf)
			return {"onde": "material:" + b.resource_path} if b and b.resource_path != "" else {}
		_:
			var t: String = TO.albedo_path(TO.base_material(_mi, _surf))
			return {"onde": "textura:" + t} if t != "" else {}

func _current() -> Dictionary:
	return TO.find_pick(_section_name()) if _mi else {}

## Muda (ou apaga, com v == null) uma chave do aspeto e aplica.
func set_value(key: String, v: Variant) -> void:
	if _mi == null:
		return
	var fields := _section_fields()
	if fields.is_empty():
		gm.toast("Este objeto não tem %s partilhado: usa 'Só esta superfície' ou 'O objeto inteiro'" % ("material" if _scope == 2 else "textura"))
		return
	var sec: Dictionary = TO.ensure_pick(_section_name(), fields)
	if v == null:
		sec.erase(key)
	else:
		sec[key] = v
	if TO.look_of(sec).is_empty():
		TO.remove_pick(sec.nome)
	_changed(_scope >= 2)
	_mark_rows()

func _reset_current() -> void:
	if _mi == null:
		return
	TO.remove_pick(_section_name())
	_changed(_scope >= 2)
	_populate_tweaks()
	_mark_selected()
	gm.toast("Aspeto original reposto (%s)" % SCOPES[_scope].to_lower())

# ---------------------------------------------------------------- texturas

func _scan() -> void:
	_files = TO.list_images("res://textures")
	_materials.clear()
	_collect_materials("res://materials")
	var sel := _folder_opt.get_item_text(_folder_opt.selected) if _folder_opt.item_count > 0 else FOLDER_LIBRARY
	_folder_opt.clear()
	var lib_count := 0
	for f in _files:
		if f.begins_with(TO.LIBRARY_DIR + "/"):
			lib_count += 1
	_folder_opt.add_item(FOLDER_LIBRARY if lib_count > 0 else FOLDER_LIBRARY + " (vazia)")
	_folder_opt.add_item(FOLDER_ALL)
	_folder_opt.add_item(FOLDER_MATERIALS)
	var folders := {}
	for f in _files:
		var rel: String = f.trim_prefix("res://textures/")
		if "/" in rel:
			folders[rel.get_slice("/", 0)] = true
	var fk := folders.keys()
	fk.sort()
	for k in fk:
		if k != "biblioteca":
			_folder_opt.add_item("textures/" + k)
	_folder_opt.select(0 if lib_count > 0 else 1)
	for i in _folder_opt.item_count:
		if _folder_opt.get_item_text(i) == sel and (lib_count > 0 or sel != FOLDER_LIBRARY):
			_folder_opt.select(i)
	_fill_grid()

func _collect_materials(dir: String) -> void:
	var d := DirAccess.open(dir)
	if d == null:
		return
	for f in d.get_files():
		if f.ends_with(".tres") or f.ends_with(".tres.remap"):
			var p := dir.path_join(f.trim_suffix(".remap"))
			if ResourceLoader.exists(p) and not p in _materials:
				_materials.append(p)
	for sub in d.get_directories():
		_collect_materials(dir.path_join(sub))

func _fill_grid() -> void:
	for c in _grid.get_children():
		c.queue_free()
	_cells.clear()
	_thumb_queue.clear()
	var folder := _folder_opt.get_item_text(_folder_opt.selected)
	var q := _search.text.strip_edges().to_lower()
	var list: Array = []
	if folder == FOLDER_MATERIALS:
		list = _materials.duplicate()
	else:
		for f in _files:
			if folder.begins_with(FOLDER_LIBRARY) and not f.begins_with(TO.LIBRARY_DIR + "/"):
				continue
			if folder.begins_with("textures/") and not f.begins_with("res://" + folder + "/"):
				continue
			if _hide_maps.button_pressed and TO.is_map_file(f):
				continue
			list.append(f)
	var shown := 0
	for f in list:
		if q != "" and not f.to_lower().contains(q):
			continue
		_grid.add_child(_make_cell(f))
		shown += 1
	if folder.begins_with(FOLDER_LIBRARY) and shown == 0:
		_grid_info.text = "A pasta textures/biblioteca está vazia. Põe lá imagens (png, jpg, webp…) e carrega em Recarregar."
	else:
		_grid_info.text = "%d %s · passa o rato para ver no objeto, clica para escolher" % [shown, "materiais" if folder == FOLDER_MATERIALS else "texturas"]
	_mark_selected()

func _make_cell(path: String) -> Control:
	var cell := PanelContainer.new()
	cell.custom_minimum_size = Vector2(THUMB, THUMB + 18)
	cell.tooltip_text = path.trim_prefix("res://")
	cell.mouse_filter = Control.MOUSE_FILTER_STOP
	cell.add_theme_stylebox_override("panel", _cell_style(false))
	var v := VBoxContainer.new()
	v.name = "V"
	v.add_theme_constant_override("separation", 1)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cell.add_child(v)
	var tr := TextureRect.new()
	tr.custom_minimum_size = Vector2(THUMB - 6, THUMB - 6)
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.name = "Thumb"
	v.add_child(tr)
	var l := Label.new()
	l.text = path.get_file().get_basename()
	l.add_theme_font_size_override("font_size", 10)
	l.clip_text = true
	l.custom_minimum_size = Vector2(THUMB - 6, 0)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(l)
	cell.gui_input.connect(func(e: InputEvent) -> void:
		if e is InputEventMouseButton and e.pressed and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
			choose(path))
	cell.mouse_entered.connect(func() -> void: _preview(path))
	cell.mouse_exited.connect(func() -> void:
		if _mi and is_instance_valid(_mi): TO.apply_mesh(_mi))
	_cells[path] = cell
	if _thumb_cache.has(path):
		tr.texture = _thumb_cache[path]
	else:
		_thumb_queue.append(path)
	return cell

func _cell_style(selected: bool) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.13, 0.12, 0.1) if not selected else Color(0.35, 0.27, 0.08)
	s.border_color = Color(1, 0.8, 0.25) if selected else Color(0.3, 0.28, 0.22)
	s.set_border_width_all(2 if selected else 1)
	s.set_content_margin_all(2)
	return s

func _load_thumb(path: String) -> void:
	var t: Texture2D = null
	if path.ends_with(".tres"):
		var m = load(path)
		if m is BaseMaterial3D:
			t = (m as BaseMaterial3D).albedo_texture
			if t == null:
				var img := Image.create(8, 8, false, Image.FORMAT_RGBA8)
				img.fill((m as BaseMaterial3D).albedo_color)
				t = ImageTexture.create_from_image(img)
	elif ResourceLoader.exists(path):
		t = load(path) as Texture2D
	else:
		var img := Image.load_from_file(ProjectSettings.globalize_path(path))
		if img:
			var k := float(THUMB * 2) / maxf(img.get_width(), img.get_height())
			if k < 1.0:
				img.resize(maxi(1, int(img.get_width() * k)), maxi(1, int(img.get_height() * k)), Image.INTERPOLATE_BILINEAR)
			t = ImageTexture.create_from_image(img)
	_thumb_cache[path] = t
	if _cells.has(path) and is_instance_valid(_cells[path]):
		(_cells[path].get_node("V/Thumb") as TextureRect).texture = t

func _preview(path: String) -> void:
	if _mi == null or not is_instance_valid(_mi):
		return
	var look := {"material": path} if path.ends_with(".tres") else {"textura": path}
	TO.apply_mesh(_mi, {"superficie": _surf if _scope == 0 or _scope >= 2 else -1, "look": look})

## Escolhe uma textura (ou um material .tres) para o alvo atual.
func choose(path: String) -> void:
	if _mi == null:
		return
	if path.ends_with(".tres"):
		var sec := _current()
		if not sec.is_empty():
			sec.erase("textura")
		set_value("material", path)
	else:
		var sec := _current()
		if not sec.is_empty():
			sec.erase("material")
		set_value("textura", path)
	_mark_selected()
	_populate_tweaks()
	gm.toast("%s → %s" % [SCOPES[_scope], path.get_file()], 1.5)

func _mark_selected() -> void:
	var cur := _current()
	var sel := str(cur.get("textura", cur.get("material", "")))
	if sel != "":
		sel = TO.resolve_path(sel)
	for p in _cells:
		if is_instance_valid(_cells[p]):
			_cells[p].add_theme_stylebox_override("panel", _cell_style(p == sel))

# ---------------------------------------------------------------- ajustes

func _eff() -> BaseMaterial3D:
	if _mi == null or not is_instance_valid(_mi):
		return null
	var m := _mi.get_active_material(_surf)
	return m as BaseMaterial3D

func _populate_tweaks() -> void:
	var cur := _current()
	var base: BaseMaterial3D = (TO.base_material(_mi, _surf) as BaseMaterial3D) if _mi else null
	for k in _rows:
		var r: Dictionary = _rows[k]
		var v = r.getter.call(cur, base)
		r.slider.set_value_no_signal(v)
		r.value.text = TO._num(v)
	for k in _colors:
		var c: Color = Color.WHITE
		if cur.has(k):
			c = cur[k] if cur[k] is Color else Color.html(str(cur[k]))
		elif base:
			c = base.albedo_color if k == "tom" else base.emission
		_colors[k].color = c
	for k in _checks:
		var on := false
		if cur.has(k):
			on = bool(cur[k])
		elif k == "sombra":
			on = _mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF if _mi else true
		elif k == "mapas_auto":
			on = true
		elif base:
			match k:
				"triplanar": on = base.uv1_triplanar
				"pixelizado": on = base.texture_filter in [BaseMaterial3D.TEXTURE_FILTER_NEAREST, BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS]
				"sem_luz": on = base.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED
				"dois_lados": on = base.cull_mode == BaseMaterial3D.CULL_DISABLED
		_checks[k].set_pressed_no_signal(on)
	_mark_rows()

## As linhas mudadas ficam a amarelo; as outras mostram o valor original.
func _mark_rows() -> void:
	var cur := _current()
	for k in _rows:
		var key: String = _rows[k].key
		_rows[k].name.add_theme_color_override("font_color", Color(1, 0.8, 0.3) if cur.has(key) else Color(0.75, 0.75, 0.7))
	for k in _colors:
		_colors[k].get_parent().get_child(0).add_theme_color_override("font_color", Color(1, 0.8, 0.3) if cur.has(k) else Color(0.75, 0.75, 0.7))
	for k in _checks:
		_checks[k].add_theme_color_override("font_color", Color(1, 0.8, 0.3) if cur.has(k) else Color(0.85, 0.85, 0.8))

func _uv_get(cur: Dictionary, base: BaseMaterial3D, axis: int, key: String, def: float) -> float:
	if cur.has(key):
		var u = cur[key]
		return float(u[axis]) if u is Vector2 else float(u)
	if base:
		var vb: Vector3 = base.uv1_scale if key == "uv_escala" else base.uv1_offset
		return vb[axis]
	return def

func _uv_set(key: String, axis: int, v: float) -> void:
	var cur := _current()
	var base: BaseMaterial3D = TO.base_material(_mi, _surf) as BaseMaterial3D
	var u := Vector2(_uv_get(cur, base, 0, key, 1.0), _uv_get(cur, base, 1, key, 1.0))
	u[axis] = v
	if key == "uv_escala" and _uv_lock.button_pressed:
		u = Vector2(v, v)
		var other: String = "uv_y" if axis == 0 else "uv_x"
		_rows[other].slider.set_value_no_signal(v)
		_rows[other].value.text = TO._num(v)
	set_value(key, u)

# ---------------------------------------------------------------- luzes

func _populate_lights() -> void:
	_lights.clear()
	_light_opt.clear()
	var sc: Node = TO.scene()
	var found: Array = []
	for l in sc.find_children("*", "Light3D", true, false):
		var d := 999.0 if l is DirectionalLight3D else (l as Light3D).global_position.distance_to(_hit_pos)
		if d < 12.0 or l is DirectionalLight3D:
			found.append([d, l])
	found.sort_custom(func(a, b) -> bool: return a[0] < b[0])
	for f in found:
		_lights.append(f[1])
		var l: Light3D = f[1]
		_light_opt.add_item("%s  (%s)" % [l.name, "sol / céu" if l is DirectionalLight3D else "%.1f m" % f[0]])
	if _lights.is_empty():
		_light_opt.add_item("(não há luzes a menos de 12 m)")
	_light_opt.select(0)
	_populate_light_rows()

func _sel_light() -> Light3D:
	if _lights.is_empty():
		return null
	var l = _lights[clampi(_light_opt.selected, 0, _lights.size() - 1)]
	return l if is_instance_valid(l) else null

func _light_section(l: Light3D) -> Dictionary:
	if l.has_meta("_to_section"):
		return TO.find_pick(str(l.get_meta("_to_section")))
	var id: String = TO.light_id(l)
	return TO.ensure_pick("luz: " + id, {"luz": id})

func _populate_light_rows() -> void:
	var l := _sel_light()
	for k in _light_rows:
		_light_rows[k].get_parent().visible = l != null
	if l == null:
		return
	_light_rows.cor.color = l.light_color
	_light_rows.energia.set_value_no_signal(l.light_energy)
	_light_rows.alcance.set_value_no_signal(l.get("omni_range") if l is OmniLight3D else (l.get("spot_range") if l is SpotLight3D else 0.0))
	_light_rows.alcance.editable = not l is DirectionalLight3D
	for k in ["energia", "alcance"]:
		_light_rows[k].get_meta("val").text = TO._num(_light_rows[k].value)
	_light_rows.sombras.set_pressed_no_signal(l.shadow_enabled)
	_light_rows.ligada.set_pressed_no_signal(l.visible)

func _light_set(key: String, v: Variant) -> void:
	var l := _sel_light()
	if l == null:
		return
	var sec := _light_section(l)
	if sec.is_empty():
		return
	sec[key] = v
	TO.apply_light(l, sec)
	_dirty = 0.6

func _light_reset() -> void:
	var l := _sel_light()
	if l == null:
		return
	if l.has_meta("_to_section"):
		TO.remove_pick(str(l.get_meta("_to_section")))
	else:
		TO.remove_pick("luz: " + TO.light_id(l))
	TO.apply_lights()
	_dirty = 0.6
	_populate_lights()

func _add_light() -> void:
	var n := 1
	while not TO.find_pick("luz nova %d" % n).is_empty():
		n += 1
	var c: Camera3D = gm._cam()
	var pos := _hit_pos + (c.global_position - _hit_pos).normalized() * 0.4
	TO.ensure_pick("luz nova %d" % n, {"nova_luz": pos.snapped(Vector3(0.01, 0.01, 0.01))})
	TO.apply_lights()
	_dirty = 0.6
	_populate_lights()
	gm.toast("Luz nova %d criada à frente da superfície" % n)

# ---------------------------------------------------------------- regras

func _refresh_rules() -> void:
	if _rules_box == null or not visible:
		return
	for c in _rules_box.get_children():
		c.queue_free()
	if TO.rules.is_empty():
		gm._label(_rules_box, "(ainda não há regras: abre o ficheiro e tira o # das que quiseres)")
	for r in TO.rules:
		var h := HBoxContainer.new()
		_rules_box.add_child(h)
		var cb := CheckBox.new()
		cb.focus_mode = Control.FOCUS_NONE
		cb.button_pressed = r.get("ativa", true)
		cb.text = "%s  (%d superfícies)" % [r.nome, int(TO.rule_hits.get(r.nome, 0))]
		cb.tooltip_text = "onde = %s" % str(r.get("onde", r.get("luz", "")))
		cb.toggled.connect(func(on: bool) -> void:
			r["ativa"] = on
			TO.apply_all()
			_refresh_rules())
		h.add_child(cb)

func _rule_from_current() -> void:
	var cur := _current()
	if cur.is_empty():
		gm.toast("Muda primeiro alguma coisa neste objeto")
		return
	var sec := {"nome": "regra %d (%s)" % [TO.rules.size() + 1, _mi.name]}
	if cur.has("onde"):
		sec["onde"] = cur.onde
	else:
		sec["onde"] = "no:" + str(TO.scene().get_path_to(_mi))
		if cur.has("superficie"):
			sec["superficie"] = cur.superficie
	sec.merge(TO.look_of(cur))
	TO.append_rule(sec)
	_refresh_rules()
	gm.toast("Regra acrescentada a data/regras_texturas.txt")

# ---------------------------------------------------------------- interface

func _build_ui() -> void:
	_catcher = Control.new()
	_catcher.set_anchors_preset(Control.PRESET_FULL_RECT)
	_catcher.mouse_filter = Control.MOUSE_FILTER_STOP
	_catcher.gui_input.connect(_on_catcher_input)
	add_child(_catcher)

	_panel = PanelContainer.new()
	_panel.add_theme_stylebox_override("panel", gm._box_style(0.92) if gm else StyleBoxFlat.new())
	_panel.anchor_bottom = 1.0
	_panel.offset_left = 10; _panel.offset_right = 10 + 560; _panel.offset_top = 10; _panel.offset_bottom = -10
	add_child(_panel)
	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 6)
	_panel.add_child(root)
	gm._label(root, "SELETOR DE TEXTURAS  ·  F9 ou Esc fecha  ·  clique no mundo = outro objeto", 14)
	_target_label = gm._label(root, "", 12)
	_target_label.add_theme_color_override("font_color", Color(1, 0.85, 0.45))
	var r: HBoxContainer = gm._row(root)
	gm._label(r, "Aplicar a")
	_scope_opt = OptionButton.new()
	_scope_opt.focus_mode = Control.FOCUS_NONE
	for s in SCOPES:
		_scope_opt.add_item(s)
	_scope_opt.item_selected.connect(func(i: int) -> void:
		_scope = i
		_populate_tweaks(); _mark_selected())
	r.add_child(_scope_opt)
	r = gm._row(root)
	gm._btn(r, "Copiar aspeto", func() -> void:
		_clipboard = TO.look_of(_current())
		gm.toast("Aspeto copiado (%d ajustes)" % _clipboard.size() if not _clipboard.is_empty() else "Este objeto ainda não tem mudanças para copiar"))
	gm._btn(r, "Colar aspeto", func() -> void:
		if _clipboard.is_empty(): gm.toast("Primeiro copia o aspeto de outro objeto"); return
		for k in _clipboard: set_value(k, _clipboard[k])
		_populate_tweaks(); _mark_selected())
	gm._btn(r, "Repor original", _reset_current)

	var tabs := TabContainer.new()
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root.add_child(tabs)

	# --- Texturas ---
	var tx := VBoxContainer.new()
	tx.name = "Texturas"
	tabs.add_child(tx)
	r = gm._row(tx)
	_folder_opt = OptionButton.new()
	_folder_opt.focus_mode = Control.FOCUS_NONE
	_folder_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_folder_opt.item_selected.connect(func(_i: int) -> void: _fill_grid())
	r.add_child(_folder_opt)
	gm._btn(r, "Recarregar", func() -> void:
		_thumb_cache.clear(); TO._tex_cache.clear(); _scan()
		gm.toast("Pastas lidas outra vez: %d imagens" % _files.size()))
	r = gm._row(tx)
	_search = LineEdit.new()
	_search.placeholder_text = "procurar (ex.: brick, wood, door)"
	_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search.text_changed.connect(func(_t: String) -> void: _fill_grid())
	r.add_child(_search)
	_hide_maps = gm._check(r, "Esconder mapas", true, func(_on: bool) -> void: _fill_grid())
	_hide_maps.tooltip_text = "Esconde normal, roughness, AO, etc. São usados sozinhos quando escolhes a cor."
	_grid_info = gm._label(tx, "", 11)
	var sc := ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	tx.add_child(sc)
	_grid = GridContainer.new()
	_grid.columns = COLS
	_grid.add_theme_constant_override("h_separation", 5)
	_grid.add_theme_constant_override("v_separation", 5)
	sc.add_child(_grid)

	# --- Ajustes ---
	var aj: VBoxContainer = gm._tab(tabs, "Ajustes")
	gm._label(aj, "A amarelo o que já mudaste. ↺ volta ao valor original.", 11)
	_color_row(aj, "tom", "Cor (tom)")
	_slider_row(aj, "brilho", "brilho", "Brilho", 0.0, 3.0, 0.01, func(c, _b): return float(c.get("brilho", 1.0)))
	_slider_row(aj, "rugosidade", "rugosidade", "Rugosidade", 0.0, 1.0, 0.01, func(c, b): return float(c.get("rugosidade", b.roughness if b else 1.0)))
	_slider_row(aj, "metalico", "metalico", "Metálico", 0.0, 1.0, 0.01, func(c, b): return float(c.get("metalico", b.metallic if b else 0.0)))
	_slider_row(aj, "especular", "especular", "Reflexo especular", 0.0, 1.0, 0.01, func(c, b): return float(c.get("especular", b.metallic_specular if b else 0.5)))
	_slider_row(aj, "relevo", "relevo", "Relevo (normal map)", 0.0, 4.0, 0.05, func(c, b): return float(c.get("relevo", b.normal_scale if b else 1.0)))
	gm._label(aj, "Repetição da textura (UV)", 13)
	_uv_lock = gm._check(aj, "X e Y juntos", true, func(_on: bool) -> void: pass)
	_slider_row(aj, "uv_x", "uv_escala", "Escala X", 0.05, 16.0, 0.05, func(c, b): return _uv_get(c, b, 0, "uv_escala", 1.0), func(v): _uv_set("uv_escala", 0, v))
	_slider_row(aj, "uv_y", "uv_escala", "Escala Y", 0.05, 16.0, 0.05, func(c, b): return _uv_get(c, b, 1, "uv_escala", 1.0), func(v): _uv_set("uv_escala", 1, v))
	_slider_row(aj, "uv_ox", "uv_desvio", "Deslocar X", 0.0, 1.0, 0.01, func(c, b): return _uv_get(c, b, 0, "uv_desvio", 0.0), func(v): _uv_set("uv_desvio", 0, v))
	_slider_row(aj, "uv_oy", "uv_desvio", "Deslocar Y", 0.0, 1.0, 0.01, func(c, b): return _uv_get(c, b, 1, "uv_desvio", 0.0), func(v): _uv_set("uv_desvio", 1, v))
	_check_row(aj, "triplanar", "Triplanar (não estica em paredes compridas)")
	gm._label(aj, "Luz e brilho próprio", 13)
	_color_row(aj, "emissao", "Cor da emissão")
	_slider_row(aj, "emissao_energia", "emissao_energia", "Força da emissão", 0.0, 10.0, 0.05, func(c, b): return float(c.get("emissao_energia", b.emission_energy_multiplier if b and b.emission_enabled else 0.0)))
	_slider_row(aj, "opacidade", "opacidade", "Opacidade", 0.0, 1.0, 0.01, func(c, b): return float(c.get("opacidade", b.albedo_color.a if b else 1.0)))
	_check_row(aj, "sem_luz", "Ignora as luzes (néon, ecrã)")
	_check_row(aj, "sombra", "Projeta sombra")
	_check_row(aj, "dois_lados", "Ver dos dois lados")
	_check_row(aj, "pixelizado", "Pixelizado (mais PS2)")
	_check_row(aj, "mapas_auto", "Mapas normal/roughness/AO da pasta")

	# --- Luz ---
	var lz: VBoxContainer = gm._tab(tabs, "Luz")
	gm._label(lz, "Luzes a menos de 12 m do ponto escolhido (e o sol).", 11)
	r = gm._row(lz)
	_light_opt = OptionButton.new()
	_light_opt.focus_mode = Control.FOCUS_NONE
	_light_opt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_light_opt.item_selected.connect(func(_i: int) -> void: _populate_light_rows())
	r.add_child(_light_opt)
	r = gm._row(lz)
	gm._label(r, "Cor")
	var lc := ColorPickerButton.new()
	lc.custom_minimum_size = Vector2(80, 24); lc.edit_alpha = false
	lc.color_changed.connect(func(c: Color) -> void: _light_set("cor", c))
	r.add_child(lc)
	_light_rows["cor"] = lc
	_light_rows["energia"] = _light_slider(lz, "Energia", 0.0, 16.0, 0.05, "energia")
	_light_rows["alcance"] = _light_slider(lz, "Alcance (m)", 0.0, 60.0, 0.1, "alcance")
	_light_rows["sombras"] = gm._check(gm._row(lz), "Sombras", false, func(on: bool) -> void: _light_set("sombras", on))
	_light_rows["ligada"] = gm._check(gm._row(lz), "Ligada", true, func(on: bool) -> void: _light_set("ligada", on))
	r = gm._row(lz)
	gm._btn(r, "Repor esta luz", _light_reset)
	gm._btn(r, "Acrescentar luz aqui", _add_light)

	# --- Regras ---
	var rg: VBoxContainer = gm._tab(tabs, "Regras")
	gm._label(rg, "Regras para o mapa inteiro, escritas em data/regras_texturas.txt (o cabeçalho do ficheiro explica o formato). Desligar aqui só vale até fechares o jogo.", 12)
	r = gm._row(rg)
	gm._btn(r, "Abrir o ficheiro", func() -> void:
		OS.shell_open(ProjectSettings.globalize_path(TO.RULES_PATH)))
	gm._btn(r, "Recarregar regras", func() -> void:
		TO.reload(); _populate_tweaks(); _refresh_rules()
		gm.toast("Regras e escolhas lidas outra vez"))
	gm._btn(r, "Fazer regra disto", _rule_from_current)
	_rules_box = VBoxContainer.new()
	rg.add_child(_rules_box)

	if gm:
		gm._style_sliders(_panel)

func _slider_row(parent: Node, id: String, key: String, label: String, mn: float, mx: float, step: float, getter: Callable, setter := Callable()) -> void:
	var r: HBoxContainer = gm._row(parent)
	var l: Label = gm._label(r, label)
	l.custom_minimum_size = Vector2(150, 0)
	var s := HSlider.new()
	s.min_value = mn; s.max_value = mx; s.step = step
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.custom_minimum_size = Vector2(0, 22)
	s.focus_mode = Control.FOCUS_NONE
	r.add_child(s)
	var val: Label = gm._label(r, "")
	val.custom_minimum_size = Vector2(44, 0)
	s.value_changed.connect(func(v: float) -> void:
		val.text = TO._num(v)
		if setter.is_valid(): setter.call(v)
		else: set_value(key, v))
	gm._btn(r, "↺", func() -> void:
		set_value(key, null); _populate_tweaks())
	_rows[id] = {"slider": s, "value": val, "name": l, "getter": getter, "key": key}

func _color_row(parent: Node, key: String, label: String) -> void:
	var r: HBoxContainer = gm._row(parent)
	var l: Label = gm._label(r, label)
	l.custom_minimum_size = Vector2(150, 0)
	var cp := ColorPickerButton.new()
	cp.custom_minimum_size = Vector2(90, 24)
	cp.edit_alpha = false
	cp.color_changed.connect(func(c: Color) -> void: set_value(key, c))
	r.add_child(cp)
	gm._btn(r, "↺", func() -> void:
		set_value(key, null); _populate_tweaks())
	_colors[key] = cp

func _check_row(parent: Node, key: String, label: String) -> void:
	var r: HBoxContainer = gm._row(parent)
	var cb: CheckBox = gm._check(r, label, false, func(on: bool) -> void: set_value(key, on))
	gm._btn(r, "↺", func() -> void:
		set_value(key, null); _populate_tweaks())
	_checks[key] = cb

func _light_slider(parent: Node, label: String, mn: float, mx: float, step: float, key: String) -> HSlider:
	var r: HBoxContainer = gm._row(parent)
	var l: Label = gm._label(r, label)
	l.custom_minimum_size = Vector2(110, 0)
	var s := HSlider.new()
	s.min_value = mn; s.max_value = mx; s.step = step
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.custom_minimum_size = Vector2(0, 22)
	s.focus_mode = Control.FOCUS_NONE
	r.add_child(s)
	var val: Label = gm._label(r, "")
	val.custom_minimum_size = Vector2(44, 0)
	s.value_changed.connect(func(v: float) -> void:
		val.text = TO._num(v)
		_light_set(key, v))
	s.set_meta("val", val)
	return s
