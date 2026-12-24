extends "act2_lib.gd"
## Entrada do metro na avenida do Ato 1: fica fechada até a Mara dar a nota (3.º loop) e leva ao porto (Ato 2).
## Corre no fim do pipeline.sh, sobre scenes/main.tscn.

func _initialize() -> void:
	scene = load("res://scenes/main.tscn").instantiate()
	var street: Node3D = scene.get_node("Level/Street")
	if street.has_node("Metro"):
		street.get_node("Metro").free()
	here = group(street, "Metro")
	here.position = Vector3(6.35, 0.15, 34.0) # parede livre entre as lojas e o cruzamento
	here.rotation.y = -HALF
	prop("metro_entrance", Vector3.ZERO)
	var gate := interactive("travel_door.gd", "MetroGate", Vector3(0, 0, 0.35), 0.0, Vector3(1.9, 2.4, 0.7), {"target_scene": "res://scenes/act2/porto.tscn", "needs_flag": "mara_note",
		"open_prompt": "Descer para o metro", "closed_text": "Sem serviço. Lá em baixo ouve-se água."})
	here = group(gate, "Shutter")
	slab("Grille", Vector3(-1.05, 0, 0.26), Vector3(1.05, 2.45, 0.3), "garage_shutter")
	board(19, Vector3(0, 1.5, 0.31), 0.0, 1.1, 0.5)
	here = gate
	lamp(Vector3(0, 1.9, 0.3), Color(0.8, 0.95, 1.0), 2.0, 5.0, 0.04, "Light")
	sound(gate, "Water", "res://audio/act2/metro_loop.wav", Vector3(0, 1, -0.4), -14.0, 9.0)
	_own(street.get_node("Metro"))
	save("res://scenes/main.tscn")
