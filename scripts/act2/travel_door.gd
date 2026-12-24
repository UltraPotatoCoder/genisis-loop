extends Interactable
## Entrada do metro ou porta que leva a outro nível. Pode exigir uma flag: até lá está fechada (nó Shutter visível).

@export_file("*.tscn") var target_scene := ""
@export var needs_flag := ""
@export var open_prompt := "Descer para o metro"
@export var closed_prompt := "Metro"
@export_multiline var closed_text := "Encerrado. A grade não cede."
@export var card_title := ""
@export var card_text := ""
@export var light_path: NodePath = ^"Light"
@export var shutter_path: NodePath = ^"Shutter"

var _used := false

func _ready() -> void:
	game_state().flag_changed.connect(func(_f: String, _v: Variant) -> void: _refresh())
	_refresh()

func is_open() -> bool:
	return needs_flag == "" or game_state().has_flag(needs_flag)

func _refresh() -> void:
	prompt = open_prompt if is_open() else closed_prompt
	var shutter := get_node_or_null(shutter_path) as Node3D
	if shutter:
		shutter.visible = not is_open()
		for c in shutter.find_children("*", "StaticBody3D", true, false):
			(c as StaticBody3D).process_mode = Node.PROCESS_MODE_DISABLED if is_open() else Node.PROCESS_MODE_INHERIT
	var light := get_node_or_null(light_path) as Light3D
	if light:
		light.visible = is_open()

func interact(player: Node) -> void:
	if not is_open():
		player.show_message(closed_text, 4.0)
		return
	if _used:
		return
	_used = true
	var level := get_tree().get_first_node_in_group("loop_manager")
	if level is Act2Level:
		level.travel(target_scene, card_title, card_text)
		return
	# a partir da avenida do Ato 1: o LoopManager deixa de contar o dia e o ecrã apaga-se
	level.set("_resetting", true)
	var fade: ColorRect = level.get_node("Overlay/Fade")
	var tw := create_tween()
	tw.tween_property(fade, "color:a", 1.0, 1.4)
	ResourceLoader.load_threaded_request(target_scene)
	await tw.finished
	while ResourceLoader.load_threaded_get_status(target_scene) == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await get_tree().process_frame
	get_tree().change_scene_to_packed(ResourceLoader.load_threaded_get(target_scene))
