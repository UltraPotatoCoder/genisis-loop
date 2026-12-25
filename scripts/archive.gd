class_name Archive
## O que sobrevive de partida para partida: os finais já vistos e as notas encontradas.
## Fica só neste computador, em user://arquivo.cfg. O final Apagamento apaga mesmo este ficheiro (e mais nenhum).

const NOTES := ["note_desk", "clipping_solar", "clipping_first_case", "mara_note", "note_tomorrow", "note_manifest",
	"note_chart", "note_morgue", "mara_note_2", "note_fragment", "note_dilation", "note_script"]
const ENDINGS := ["conformidade", "fuga", "substituicao", "apagamento", "observador", "fusao", "segredo"]

static var path := "user://arquivo.cfg" ## os testes usam outro ficheiro

static func _load() -> ConfigFile:
	var c := ConfigFile.new()
	c.load(path)
	return c

static func _mark(section: String, key: String) -> void:
	var c := _load()
	if not c.get_value(section, key, false):
		c.set_value(section, key, true)
		c.save(path)

static func _count(section: String, keys: Array) -> int:
	var c := _load()
	return keys.filter(func(k: String) -> bool: return c.get_value(section, k, false)).size()

static func flag_set(flag: String) -> void:
	if flag in NOTES:
		_mark("notas", flag)

static func add_ending(id: String) -> void:
	_mark("finais", id)

static func notes() -> int:
	return _count("notas", NOTES)

static func endings() -> int:
	return _count("finais", ENDINGS)

static func erase() -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

## Nome de utilizador do sistema e hora a que o jogo arrancou: só para mostrar no ecrã.
static func launch_time() -> String:
	var started := Time.get_unix_time_from_system() - Time.get_ticks_msec() / 1000.0
	var bias: int = Time.get_time_zone_from_system().bias
	var t := Time.get_datetime_dict_from_unix_time(int(started) + bias * 60)
	return "%02d:%02d:%02d" % [t.hour, t.minute, t.second]
