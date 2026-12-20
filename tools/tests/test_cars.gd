extends SceneTree
var scene: Node
var frame := 0
var start := {}
var minspeed := {}
func _initialize() -> void:
	scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
func _process(_d: float) -> bool:
	frame += 1
	var cars := scene.get_node("Level/Street/Traffic").get_children()
	if frame == 5:
		print("cars ", cars.size(), " zones ", Car.crossings.size())
		for c in cars: start[c.name] = c.global_position
		var p: Node3D = scene.get_node("Player")
		p.global_position = Vector3(-2, 0.1, 20)  # no meio da faixa que vai para +z
	if frame == 5 + 60 * 40:
		var stuck := 0
		for c in cars:
			var d: float = (c.global_position - start[c.name]).length()
			if d < 5.0: stuck += 1
			print(c.name, " ", c.global_position.snapped(Vector3(0.1,0.1,0.1)), " speed ", snappedf(c._speed, 0.1))
		print("parados ", stuck, " owners ", Car.crossing_owner.size())
		var p: Node3D = scene.get_node("Player")
		var near := 1e9
		for c in cars:
			var rel: Vector3 = p.global_position - c.global_position
			if absf(rel.x) < 1.6: near = minf(near, absf(rel.z))
		print("jogador em ", p.global_position.snapped(Vector3(0.1,0.1,0.1)), " carro mais perto na faixa ", snappedf(near, 0.1))
		return true
	return false
