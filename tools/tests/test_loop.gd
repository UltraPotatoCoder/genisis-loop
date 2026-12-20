extends SceneTree
var scene: Node
var t := 0.0
var step := 0
func _initialize() -> void:
	Engine.time_scale = 10.0
	scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
func _process(d: float) -> bool:
	t += d
	var gs = root.get_node("GameState")
	var lm = scene.get_node("LoopManager")
	var p = scene.get_node("Player")
	var mara = scene.get_node("Level/NPCs/Mara")
	var note = scene.get_node("Level/Note_Lamp")
	if step == 0 and t > 30:
		print("day1 loop=", gs.loop_count, " note_visible=", note.visible, " msg=", p.get_node("HUD/Message").text)
		mara.interact(p); print("mara1: ", p.get_node("HUD/Message").text)
		lm.end_day("teste"); step = 1
	elif step == 1 and t > 60:
		print("day2 loop=", gs.loop_count, " note_visible=", note.visible, " pos=", p.global_position)
		mara.interact(p); mara.interact(p); print("mara2: ", p.get_node("HUD/Message").text)
		lm.end_day("teste"); step = 2
	elif step == 2 and t > 90:
		for i in 3: mara.interact(p)
		print("day3 loop=", gs.loop_count, " flags=", gs.flags, " reading=", p.get_node("HUD/Reading").visible)
		scene.get_node("Level/Pigeon").interact(p)
		print("pigeon flag=", gs.has_flag("took_pigeon"))
		return true
	return false
