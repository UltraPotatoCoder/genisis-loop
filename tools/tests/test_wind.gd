extends SceneTree
var scene
var f := 0
var mn := 1.0
var mx := 0.0
func _initialize():
	scene = load("res://scenes/main.tscn").instantiate()
	scene.get_node("LoopManager").process_mode = Node.PROCESS_MODE_DISABLED
	root.add_child(scene)
func _process(d):
	f += 1
	var p: Node3D = scene.get_node("Player")
	var w = scene.get_node("WindSound")
	if f == 2: p.global_position = Vector3(0, 0.2, -20)
	if f > 120 and f < 3000:
		w.set("_t", w.get("_t") + 0.5) # acelera o tempo do ruído
		var v := db_to_linear(w.volume_db); mn = minf(mn, v); mx = maxf(mx, v)
	if f == 3000:
		print("rua: volume entre %.3f e %.3f" % [mn, mx])
		p.global_position = scene.get_node("Level/Street/MeridianOffice").to_global(Vector3(2, 6.85, -12))
	if f == 3200: print("auditório db=", snappedf(w.volume_db, 0.1))
	if f == 3201: p.global_position = Vector3(-6.0, 0.2, 30)
	if f == 3400: print("passeio db=", snappedf(w.volume_db, 0.1))
	if f == 3401:
		var d0 = scene.get_node("Level/Street/MeridianOffice/Floor2/DoorTheatre"); d0.interact(p)
		var cr = d0.get_child(0, true)
		print("creak a tocar=", cr.playing, " stream=", cr.stream.resource_path)
	return f > 3402
