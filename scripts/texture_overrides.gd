extends Node
## TextureOverrides (autoload): muda o aspeto dos objetos do nível sem mexer em main.tscn.
##
## Lê dois ficheiros de texto com o mesmo formato:
##   data/regras_texturas.txt      regras escritas à mão, aplicadas ao mapa inteiro
##   data/texturas_escolhidas.txt  o que se escolhe com o seletor do god mode (F9)
## As escolhas aplicam-se depois das regras, por isso ganham-lhes.
## Como não tocam na cena, sobrevivem ao tools/pipeline.sh.
##
## Formato (ver o cabeçalho de data/regras_texturas.txt):
##   [nome da regra]
##   onde = material:door_ zona:-7,-84,7,84
##   textura = doors/door_ebony.png
##   tom = #c8b8a0
##   brilho = 0.8

const RULES_PATH := "res://data/regras_texturas.txt"
const PICKS_PATH := "res://data/texturas_escolhidas.txt"
const LIBRARY_DIR := "res://textures/biblioteca"

## Chaves que não são aspeto (são de controlo da secção).
const META_KEYS := ["nome", "onde", "alvo", "superficie", "ativa", "luz", "nova_luz"]
const LIGHT_KEYS := ["cor", "energia", "alcance", "sombras", "ligada"]

## Sufixos de mapas PBR: ao escolher "<nome>_color.png" usa também "<nome>_normal.png", etc.
const COLOR_SUFFIXES := ["_color", "_albedo", "_basecolor", "_base_color", "_diffuse", "_diff", "_col"]
const NORMAL_SUFFIXES := ["_normal", "_normalgl", "_normal_gl", "_nor_gl", "_nrm", "_norm"]
const ROUGH_SUFFIXES := ["_roughness", "_rough"]
const AO_SUFFIXES := ["_ao", "_ambientocclusion", "_occlusion"]
const MAP_SUFFIXES := ["_normal", "_normalgl", "_normal_gl", "_normaldx", "_normal_dx", "_nor_gl", "_nor_dx",
	"_nrm", "_norm", "_roughness", "_rough", "_ao", "_ambientocclusion", "_occlusion", "_height", "_displacement",
	"_disp", "_metallic", "_metalness", "_metal", "_emission", "_emissive", "_opacity", "_mask", "_specular", "_bump"]
const IMAGE_EXTS := ["png", "jpg", "jpeg", "webp", "tga", "bmp"]

signal applied

var rules: Array = []  # secções de regras_texturas.txt
var picks: Array = []  # secções de texturas_escolhidas.txt
## Quantas superfícies cada regra apanhou na última aplicação (nome -> n).
var rule_hits := {}

var _scene: Node
var _seen_scene: Node
var _wait_frames := -1
var _meshes: Array = []
var _meshes_dirty := true
var _tex_cache := {}
var _mat_cache := {}
var _pick_index := {}  # alvo -> [secções]
var _created_lights: Node3D

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().node_added.connect(func(_n: Node) -> void: _meshes_dirty = true)
	get_tree().node_removed.connect(func(_n: Node) -> void: _meshes_dirty = true)
	load_files()

func _process(_delta: float) -> void:
	var cs := get_tree().current_scene
	if cs != _seen_scene:
		_seen_scene = cs
		_wait_frames = 2 # deixa os scripts @tool construírem as malhas primeiro
	if _wait_frames >= 0:
		_wait_frames -= 1
		if _wait_frames < 0 and is_instance_valid(cs):
			apply_all()

# ---------------------------------------------------------------- ficheiros

static func parse_value(v: String) -> Variant:
	var l := v.to_lower()
	if l in ["true", "sim", "yes"]:
		return true
	if l in ["false", "nao", "não", "no"]:
		return false
	if v.is_valid_float():
		return v.to_float()
	if v.begins_with("#") and Color.html_is_valid(v):
		return Color.html(v)
	if "," in v and not ":" in v:
		var parts := v.split(",")
		var nums: Array[float] = []
		for p in parts:
			if not p.strip_edges().is_valid_float():
				return v
			nums.append(p.strip_edges().to_float())
		if nums.size() == 2:
			return Vector2(nums[0], nums[1])
		if nums.size() == 3:
			return Vector3(nums[0], nums[1], nums[2])
	return v

static func value_text(v: Variant) -> String:
	if v is bool:
		return "sim" if v else "nao"
	if v is Color:
		return "#" + (v as Color).to_html((v as Color).a < 0.999)
	if v is Vector2:
		return "%s, %s" % [_num(v.x), _num(v.y)]
	if v is Vector3:
		return "%s, %s, %s" % [_num(v.x), _num(v.y), _num(v.z)]
	if v is float or v is int:
		return _num(float(v))
	return str(v)

static func _num(f: float) -> String:
	var s := str(snappedf(f, 0.001))
	return s.trim_suffix(".0") if s.ends_with(".0") else s

## Lê um ficheiro de secções. Comentários com # ou ; (linha inteira, ou " #" no fim da linha).
static func parse_text(text: String) -> Array:
	var out: Array = []
	var cur = null
	for raw in text.split("\n"):
		var line := raw.strip_edges()
		if line == "" or line.begins_with("#") or line.begins_with(";"):
			continue
		if line.begins_with("[") and line.ends_with("]"):
			cur = {"nome": line.substr(1, line.length() - 2).strip_edges()}
			out.append(cur)
			continue
		var eq := line.find("=")
		if eq < 0 or cur == null:
			continue
		var k := line.substr(0, eq).strip_edges().to_lower()
		var v := line.substr(eq + 1).strip_edges()
		var hc := v.find(" #")
		if hc < 0:
			hc = v.find(" ;")
		if hc >= 0:
			v = v.substr(0, hc).strip_edges()
		cur[k] = parse_value(v)
	return out

static func section_text(sec: Dictionary) -> String:
	var s := "[%s]\n" % sec.get("nome", "sem nome")
	for k in sec:
		if k == "nome":
			continue
		s += "%s = %s\n" % [k, value_text(sec[k])]
	return s

static func _read(path: String) -> Array:
	if not FileAccess.file_exists(path):
		return []
	return parse_text(FileAccess.get_file_as_string(path))

## Onde se escreve: na pasta do projeto ao correr a partir do editor, senão em user://.
static func writable_path(res_path: String) -> String:
	if OS.has_feature("editor"):
		return ProjectSettings.globalize_path(res_path)
	return "user://" + res_path.trim_prefix("res://")

func load_files() -> void:
	rules = _read(RULES_PATH)
	picks = _read(PICKS_PATH)
	if not OS.has_feature("editor"):
		var extra := _read(writable_path(PICKS_PATH))
		if not extra.is_empty():
			picks = extra
	_reindex()
	_mat_cache.clear()

func save_picks() -> void:
	var path := writable_path(PICKS_PATH)
	DirAccess.make_dir_recursive_absolute(path.get_base_dir())
	var txt := "# Escolhas feitas com o seletor de texturas do god mode (F9).\n"
	txt += "# O jogo reescreve este ficheiro. Para regras à mão usa data/regras_texturas.txt.\n\n"
	for sec in picks:
		var has_look := false
		for k in sec:
			if not k in META_KEYS or k == "nova_luz":
				has_look = true
		if has_look:
			txt += section_text(sec) + "\n"
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(txt)

## Acrescenta uma regra ao fim de regras_texturas.txt (sem mexer no resto do ficheiro).
func append_rule(sec: Dictionary) -> void:
	var path := writable_path(RULES_PATH)
	var old := FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else ""
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(old.rstrip("\n") + "\n\n" + section_text(sec))
	rules.append(sec)

func _reindex() -> void:
	_pick_index.clear()
	for p in picks:
		if p.has("alvo"):
			var a := str(p.alvo)
			if not _pick_index.has(a):
				_pick_index[a] = []
			_pick_index[a].append(p)

func find_pick(nome: String) -> Dictionary:
	for p in picks:
		if p.get("nome") == nome:
			return p
	return {}

func ensure_pick(nome: String, fields: Dictionary) -> Dictionary:
	var p := find_pick(nome)
	if p.is_empty():
		p = {"nome": nome}
		p.merge(fields)
		picks.append(p)
		_reindex()
	return p

func remove_pick(nome: String) -> void:
	for i in picks.size():
		if picks[i].get("nome") == nome:
			picks.remove_at(i)
			break
	_reindex()

static func look_of(sec: Dictionary) -> Dictionary:
	var d := {}
	for k in sec:
		if not k in META_KEYS:
			d[k] = sec[k]
	return d

# ---------------------------------------------------------------- texturas

## Aceita "res://...", "doors/door_oak.png" (dentro de textures/) ou "materials/x.tres".
static func resolve_path(p: String) -> String:
	p = p.strip_edges().replace("\\", "/")
	if p.begins_with("res://") or p.begins_with("user://"):
		return p
	for pre in ["res://", "res://textures/", "res://materials/"]:
		var c: String = pre + p
		if ResourceLoader.exists(c) or FileAccess.file_exists(c):
			return c
	return "res://textures/" + p

func load_texture(p: String) -> Texture2D:
	var path := resolve_path(p)
	if _tex_cache.has(path):
		return _tex_cache[path]
	var t: Texture2D = null
	if ResourceLoader.exists(path):
		t = load(path) as Texture2D
	elif FileAccess.file_exists(path):
		# Imagem acabada de pôr na pasta e ainda não importada pelo editor.
		var img := Image.load_from_file(ProjectSettings.globalize_path(path))
		if img:
			img.generate_mipmaps()
			t = ImageTexture.create_from_image(img)
			t.resource_name = path
	_tex_cache[path] = t
	return t

static func strip_color_suffix(stem: String) -> String:
	var l := stem.to_lower()
	for s in COLOR_SUFFIXES:
		if l.ends_with(s):
			return stem.substr(0, stem.length() - s.length())
	return stem

static func is_map_file(path: String) -> bool:
	var l := path.get_file().get_basename().to_lower()
	for s in MAP_SUFFIXES:
		if l.ends_with(s):
			return true
	return false

func sibling_map(albedo_path: String, suffixes: Array) -> Texture2D:
	var dir := albedo_path.get_base_dir()
	var stem := strip_color_suffix(albedo_path.get_file().get_basename())
	for s in suffixes:
		for e in IMAGE_EXTS:
			for cand in [stem + s, stem + s.to_upper(), stem + "_" + s.substr(1).capitalize()]:
				var c: String = "%s/%s.%s" % [dir, cand, e]
				if ResourceLoader.exists(c) or FileAccess.file_exists(c):
					return load_texture(c)
	return null

## Lista as imagens de uma pasta (com subpastas), sem os .import. Ignora textures/new.
static func list_images(dir: String, out: Array = []) -> Array:
	var d := DirAccess.open(dir)
	if d == null:
		return out
	d.list_dir_begin()
	var f := d.get_next()
	while f != "":
		if not f.begins_with("."):
			var full := dir.path_join(f)
			if d.current_is_dir():
				if f != "new" and not FileAccess.file_exists(full.path_join(".gdignore")):
					list_images(full, out)
			elif f.get_extension().to_lower() in IMAGE_EXTS:
				out.append(full)
		f = d.get_next()
	d.list_dir_end()
	out.sort()
	return out

# ---------------------------------------------------------------- malhas

func scene() -> Node:
	_scene = get_tree().current_scene
	return _scene

func _skip(n: Node) -> bool:
	return n.is_in_group("player") or n.name == &"DevMarkers" or n.is_in_group("texture_overrides_ignore")

func _walk(n: Node, out: Array) -> void:
	for c in n.get_children(true):
		if _skip(c):
			continue
		if c is MeshInstance3D:
			out.append(c)
		_walk(c, out)

## Todas as MeshInstance3D do nível (sem o jogador nem os marcadores do god mode).
func meshes() -> Array:
	if _meshes_dirty or (_meshes.size() > 0 and not is_instance_valid(_meshes[0])):
		_meshes.clear()
		if scene():
			_walk(_scene, _meshes)
		_meshes_dirty = false
	return _meshes

## Identificador estável de um nó: o caminho a partir da cena, ou, se o nó foi criado
## em código com nome automático (@...), "<antepassado com nome>|<índice>".
func node_id(n: Node) -> String:
	if scene() == null or n == null:
		return ""
	var p := str(_scene.get_path_to(n))
	if not "@" in p:
		return p
	var a := n.get_parent()
	while a != _scene and "@" in str(_scene.get_path_to(a)):
		a = a.get_parent()
	var list: Array = []
	_walk_class(a, n.get_class(), list)
	return "%s|%d" % [str(_scene.get_path_to(a)), list.find(n)]

func _walk_class(n: Node, cls: String, out: Array) -> void:
	for c in n.get_children(true):
		if c.get_class() == cls:
			out.append(c)
		_walk_class(c, cls, out)

func find_node_by_id(id: String) -> Node:
	if scene() == null or id == "":
		return null
	var bar := id.rfind("|")
	if bar < 0:
		return _scene.get_node_or_null(NodePath(id))
	var a := _scene.get_node_or_null(NodePath(id.substr(0, bar))) if id.substr(0, bar) != "." else _scene
	if a == null:
		return null
	var list: Array = []
	# a classe não está no id: procura qualquer MeshInstance3D ou Light3D pela mesma ordem
	_walk_class(a, "MeshInstance3D", list)
	var idx := id.substr(bar + 1).to_int()
	return list[idx] if idx < list.size() else null

## Materiais originais (antes de qualquer regra), guardados no próprio nó.
func originals(mi: MeshInstance3D) -> Dictionary:
	if mi.has_meta("_to_orig"):
		return mi.get_meta("_to_orig")
	var n := mi.mesh.get_surface_count() if mi.mesh else 0
	var o := {"mo": mi.material_override, "shadow": mi.cast_shadow, "over": [], "base": []}
	for s in n:
		o.over.append(mi.get_surface_override_material(s))
		o.base.append(mi.material_override if mi.material_override else mi.get_active_material(s))
	mi.set_meta("_to_orig", o)
	return o

func base_material(mi: MeshInstance3D, s: int) -> Material:
	var o := originals(mi)
	return o.base[s] if s < o.base.size() else null

static func albedo_path(m: Material) -> String:
	if m is BaseMaterial3D and (m as BaseMaterial3D).albedo_texture:
		var t := (m as BaseMaterial3D).albedo_texture
		return t.resource_path if t.resource_path != "" else t.resource_name
	return ""

## A secção aplica-se a esta superfície?
func matches(sec: Dictionary, mi: MeshInstance3D, s: int, info: Dictionary) -> bool:
	if sec.has("superficie") and int(sec.superficie) != s:
		return false
	if sec.has("alvo"):
		return str(sec.alvo) == info.id
	var onde := str(sec.get("onde", "")).strip_edges()
	if onde == "":
		return false
	for tok in onde.split(" ", false):
		if not _token(tok, mi, s, info):
			return false
	return true

func _token(tok: String, mi: MeshInstance3D, s: int, info: Dictionary) -> bool:
	var neg := tok.begins_with("!")
	if neg:
		tok = tok.substr(1)
	var c := tok.find(":")
	var kind := tok.substr(0, c).to_lower() if c > 0 else "nome"
	var pat := tok.substr(c + 1) if c > 0 else tok
	var loose := pat if ("*" in pat or "?" in pat) else "*" + pat + "*"
	var r := false
	match kind:
		"tudo":
			r = true
		"no", "caminho":
			r = info.path.matchn(pat)
		"nome":
			for seg in info.path.split("/"):
				if seg.matchn(loose):
					r = true
					break
		"textura":
			var base := base_material(mi, s)
			r = albedo_path(base).matchn(loose)
		"material":
			var base := base_material(mi, s)
			r = base != null and (base.resource_path.matchn(loose) or base.resource_name.matchn(loose))
		"zona":
			var v := pat.split(",")
			if v.size() >= 4:
				var p := mi.global_position
				var x0 := minf(v[0].to_float(), v[2].to_float()); var x1 := maxf(v[0].to_float(), v[2].to_float())
				var z0 := minf(v[1].to_float(), v[3].to_float()); var z1 := maxf(v[1].to_float(), v[3].to_float())
				r = p.x >= x0 and p.x <= x1 and p.z >= z0 and p.z <= z1
		"altura":
			var v := pat.split(",")
			if v.size() >= 2:
				r = mi.global_position.y >= v[0].to_float() and mi.global_position.y <= v[1].to_float()
		"grupo":
			var n: Node = mi
			while n and n != _scene:
				if n.is_in_group(pat):
					r = true
					break
				n = n.get_parent()
	return r != neg

## O aspeto final de uma superfície: regras, depois escolhas, depois a pré-visualização.
func look_for(mi: MeshInstance3D, s: int, info: Dictionary, preview := {}, count := false) -> Dictionary:
	var look := {}
	for r in rules:
		if r.get("ativa", true) and not r.has("luz") and not r.has("nova_luz") and matches(r, mi, s, info):
			look.merge(look_of(r), true)
			if count:
				rule_hits[r.nome] = int(rule_hits.get(r.nome, 0)) + 1
	for p in picks:
		if p.get("ativa", true) and not p.has("luz") and not p.has("nova_luz") and matches(p, mi, s, info):
			look.merge(look_of(p), true)
	if not preview.is_empty() and (preview.get("superficie", -1) < 0 or preview.superficie == s):
		look.merge(preview.look, true)
	return look

func _has_any_onde() -> bool:
	for r in rules + picks:
		if r.get("ativa", true) and r.has("onde"):
			return true
	return false

## Aplica regras e escolhas a uma malha. preview = {"superficie": s ou -1, "look": {...}} (só no ecrã).
func apply_mesh(mi: MeshInstance3D, preview := {}, count := false, any_onde := true) -> void:
	if mi.mesh == null:
		return
	var info := {"path": str(_scene.get_path_to(mi)) if scene() else "", "id": ""}
	info.id = info.path if not "@" in info.path else node_id(mi)
	if not mi.has_meta("_to_orig") and preview.is_empty() and not any_onde and not _pick_index.has(info.id):
		return # nada a fazer e nunca foi mexida
	var o := originals(mi)
	var touched := false
	var shadow = null
	for s in o.base.size():
		var look := look_for(mi, s, info, preview, count)
		if look.is_empty():
			mi.set_surface_override_material(s, o.over[s])
			continue
		touched = true
		if look.has("sombra"):
			shadow = look.sombra
		var m := build_material(o.base[s], look)
		mi.set_surface_override_material(s, m)
	mi.material_override = null if touched and o.mo else o.mo
	if shadow != null:
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadow else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	else:
		mi.cast_shadow = o.shadow

func apply_all() -> void:
	if scene() == null:
		return
	rule_hits.clear()
	var any := _has_any_onde()
	for mi in meshes():
		if is_instance_valid(mi):
			apply_mesh(mi, {}, true, any)
	apply_lights()
	applied.emit()

## Volta a ler os dois ficheiros e aplica tudo outra vez (as mudanças vêem-se logo).
func reload() -> void:
	load_files()
	apply_all()

func build_material(base: Material, look: Dictionary) -> Material:
	var key := "%d|%s" % [base.get_instance_id() if base else 0, JSON.stringify(look, "", true)]
	if _mat_cache.has(key):
		return _mat_cache[key]
	var src: Material = base
	if look.has("material"):
		var lm := load(resolve_path(str(look.material))) if ResourceLoader.exists(resolve_path(str(look.material))) else null
		if lm is Material:
			src = lm
	var sm: BaseMaterial3D
	if src is BaseMaterial3D:
		sm = src.duplicate()
	elif look.has("textura") or src == null:
		sm = StandardMaterial3D.new()
	else:
		return src # ShaderMaterial: só se pode trocar a textura, os ajustes não se aplicam
	if look.has("textura"):
		var path := resolve_path(str(look.textura))
		var t := load_texture(path)
		if t:
			sm.albedo_texture = t
			if look.get("mapas_auto", true):
				var nt := sibling_map(path, NORMAL_SUFFIXES)
				sm.normal_enabled = nt != null
				sm.normal_texture = nt
				var rt := sibling_map(path, ROUGH_SUFFIXES)
				sm.roughness_texture = rt
				if rt:
					sm.roughness = 1.0
				var at := sibling_map(path, AO_SUFFIXES)
				sm.ao_enabled = at != null
				sm.ao_texture = at
	if look.has("tom"):
		var tc: Color = look.tom if look.tom is Color else Color.html(str(look.tom))
		sm.albedo_color = Color(tc.r, tc.g, tc.b, sm.albedo_color.a)
	if look.has("brilho"):
		var b := float(look.brilho)
		var c := sm.albedo_color
		sm.albedo_color = Color(c.r * b, c.g * b, c.b * b, c.a)
	if look.has("rugosidade"):
		sm.roughness = float(look.rugosidade)
	if look.has("metalico"):
		sm.metallic = float(look.metalico)
	if look.has("especular"):
		sm.metallic_specular = float(look.especular)
	if look.has("relevo"):
		sm.normal_scale = float(look.relevo)
	if look.has("uv_escala"):
		var u = look.uv_escala
		sm.uv1_scale = Vector3(u.x, u.y, 1.0) if u is Vector2 else Vector3(float(u), float(u), 1.0)
	if look.has("uv_desvio"):
		var d = look.uv_desvio
		sm.uv1_offset = Vector3(d.x, d.y, 0.0) if d is Vector2 else Vector3(float(d), float(d), 0.0)
	if look.has("triplanar"):
		sm.uv1_triplanar = bool(look.triplanar)
		sm.uv1_world_triplanar = bool(look.triplanar)
	if look.has("emissao") or look.has("emissao_energia"):
		sm.emission_enabled = true
		if look.has("emissao"):
			sm.emission = look.emissao if look.emissao is Color else Color.html(str(look.emissao))
		if look.has("emissao_energia"):
			sm.emission_energy_multiplier = float(look.emissao_energia)
	if look.has("opacidade"):
		var a := float(look.opacidade)
		sm.albedo_color.a = a
		sm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA if a < 0.999 else BaseMaterial3D.TRANSPARENCY_DISABLED
	if look.has("pixelizado"):
		sm.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS if look.pixelizado else BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if look.has("sem_luz"):
		sm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED if look.sem_luz else BaseMaterial3D.SHADING_MODE_PER_PIXEL
	if look.has("dois_lados"):
		sm.cull_mode = BaseMaterial3D.CULL_DISABLED if look.dois_lados else BaseMaterial3D.CULL_BACK
	_mat_cache[key] = sm
	return sm

# ---------------------------------------------------------------- luzes

func light_originals(l: Light3D) -> Dictionary:
	if not l.has_meta("_to_orig"):
		var o := {"cor": l.light_color, "energia": l.light_energy, "sombras": l.shadow_enabled, "ligada": l.visible,
			"alcance": l.get("omni_range") if l is OmniLight3D else (l.get("spot_range") if l is SpotLight3D else 0.0)}
		l.set_meta("_to_orig", o)
	return l.get_meta("_to_orig")

func apply_light(l: Light3D, sec: Dictionary) -> void:
	var o := light_originals(l)
	var v := o.duplicate()
	for k in LIGHT_KEYS:
		if sec.has(k):
			v[k] = sec[k]
	l.light_color = v.cor if v.cor is Color else Color.html(str(v.cor))
	l.light_energy = float(v.energia)
	l.shadow_enabled = bool(v.sombras)
	l.visible = bool(v.ligada)
	if l is OmniLight3D:
		(l as OmniLight3D).omni_range = float(v.alcance)
	elif l is SpotLight3D:
		(l as SpotLight3D).spot_range = float(v.alcance)

func find_light(id: String) -> Light3D:
	if scene() == null:
		return null
	var bar := id.rfind("|")
	if bar < 0:
		return _scene.get_node_or_null(NodePath(id)) as Light3D
	var a := _scene.get_node_or_null(NodePath(id.substr(0, bar)))
	if a == null:
		return null
	var list: Array = []
	for cls in ["OmniLight3D", "SpotLight3D", "DirectionalLight3D"]:
		var part: Array = []
		_walk_class(a, cls, part)
		list += part
	var idx := id.substr(bar + 1).to_int()
	return list[idx] if idx < list.size() else null

func light_id(l: Light3D) -> String:
	var p := str(scene().get_path_to(l))
	if not "@" in p:
		return p
	var a := l.get_parent()
	while a != _scene and "@" in str(_scene.get_path_to(a)):
		a = a.get_parent()
	var list: Array = []
	for cls in ["OmniLight3D", "SpotLight3D", "DirectionalLight3D"]:
		var part: Array = []
		_walk_class(a, cls, part)
		list += part
	return "%s|%d" % [str(_scene.get_path_to(a)), list.find(l)]

## Luzes já existentes (secções com "luz = <id>") e luzes novas (secções com "nova_luz = x, y, z").
func apply_lights() -> void:
	if scene() == null:
		return
	if is_instance_valid(_created_lights) and _created_lights.get_parent() == _scene:
		for c in _created_lights.get_children():
			c.free()
	else:
		_created_lights = Node3D.new()
		_created_lights.name = "LuzesNovas"
		_scene.add_child(_created_lights)
	# repõe as luzes mexidas e volta a aplicar
	for l in _scene.find_children("*", "Light3D", true, false):
		if l.has_meta("_to_orig"):
			apply_light(l, {})
	for sec in rules + picks:
		if not sec.get("ativa", true):
			continue
		if sec.has("luz"):
			var l := find_light(str(sec.luz))
			if l:
				apply_light(l, sec)
		elif sec.has("nova_luz") and sec.nova_luz is Vector3:
			var ol := OmniLight3D.new()
			ol.name = str(sec.nome).validate_node_name()
			ol.position = sec.nova_luz
			ol.light_color = Color(1.0, 0.85, 0.6)
			ol.light_energy = 1.5
			ol.omni_range = 6.0
			ol.shadow_enabled = false
			_created_lights.add_child(ol)
			ol.set_meta("_to_orig", {"cor": ol.light_color, "energia": ol.light_energy, "sombras": false, "ligada": true, "alcance": 6.0})
			ol.set_meta("_to_section", sec.nome)
			apply_light(ol, sec)
