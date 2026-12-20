extends SceneTree
var scene: Node
var f := 0
func _initialize() -> void:
	scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
func _process(_d: float) -> bool:
	f += 1
	var rain: AudioStreamPlayer = scene.get_node("RainSound")
	if f % 30 == 0:
		var b := AudioServer.get_bus_index("Rain")
		print(f, " db=", snappedf(rain.volume_db, 0.1), " bus=", rain.bus, " playing=", rain.playing, " rainpeak=", snappedf(AudioServer.get_bus_peak_volume_left_db(b, 0), 0.1), " master=", snappedf(AudioServer.get_bus_peak_volume_left_db(0, 0), 0.1), " pos=", scene.get_node("Player").global_position)
	return f > 400
