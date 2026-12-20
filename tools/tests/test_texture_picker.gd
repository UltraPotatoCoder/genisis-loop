extends SceneTree
## Testa o seletor de texturas (F9) e as regras: escolhe uma textura numa parede,
## muda o brilho, confirma que fica guardado e que as regras apanham as portas.
## godot --headless --path . --script tools/tests/test_texture_picker.gd
var scene: Node
var f := 0
var gm: Node
var to: Node
var pk: Node
var wall: MeshInstance3D
func _initialize() -> void:
	scene = load("res://scenes/main.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	scene.get_node("LoopManager/Overlay/Fade").visible = false
func _process(_d: float) -> bool:
	f += 1
	if f == 10:
		gm = root.get_node("GodMode")
		to = root.get_node("TextureOverrides")
		pk = gm.picker
		to.picks.clear()
		# a olhar para a fachada oeste da avenida
		gm.teleport_look(Vector3(-7.0, 2.5, -20), Vector3(-2, 0.2, -20))
	if f == 20:
		pk.open()
		print("aberto ", pk.visible, " alvo ", to.node_id(pk._mi), " sup ", pk._surf)
		wall = pk._mi
		print("ficheiros ", pk._files.size(), " na grelha ", pk._grid.get_child_count())
		pk._folder_opt.select(1); pk._fill_grid()
		print("todas na grelha (sem mapas) ", pk._grid.get_child_count())
		pk._scope = 0
		pk.choose("res://textures/doors/door_ebony.png")
		var m: BaseMaterial3D = wall.get_surface_override_material(pk._surf)
		print("textura aplicada ", m.albedo_texture.resource_path if m and m.albedo_texture else "NADA")
		pk.set_value("brilho", 0.5)
		pk.set_value("uv_escala", Vector2(3, 3))
		m = wall.get_surface_override_material(pk._surf)
		print("cor ", m.albedo_color, " uv ", m.uv1_scale)
		pk._preview("res://textures/doors/door_oak.png")
		print("preview ", wall.get_surface_override_material(pk._surf).albedo_texture.resource_path.get_file())
		to.apply_mesh(wall)
		pk.close()
		print("guardado: ", FileAccess.get_file_as_string(to.writable_path(to.PICKS_PATH)).substr(150, 400))
	if f == 25:
		# recarregar a partir do ficheiro e reaplicar tudo
		wall.set_surface_override_material(pk._surf, null)
		to.reload()
		var m: BaseMaterial3D = wall.get_surface_override_material(pk._surf)
		print("depois de recarregar ", m.albedo_texture.resource_path.get_file() if m else "NADA", " ", m.albedo_color if m else "")
		# regras: liga a das portas
		for r in to.rules:
			print("regra '", r.nome, "' ativa=", r.get("ativa", true))
			if r.nome.begins_with("portas"): r["ativa"] = true
		to.apply_all()
		print("hits ", to.rule_hits)
		var door := scene.get_node("Level/Street/Buildings/AvenueE_-84_0/Decor/FacadeDoor/Mesh") as MeshInstance3D
		print("porta ", door.get_surface_override_material(1).albedo_texture.resource_path.get_file())
		# repor
		to.picks.clear(); to.save_picks()
		for r in to.rules: r["ativa"] = false
		to.apply_all()
		print("porta reposta ", door.get_surface_override_material(1).resource_path.get_file(), "  parede ", wall.get_surface_override_material(0))
		# luzes
		gm.teleport_look(Vector3(0, 1, 0), Vector3(-5.4, 0.2, 5.5))
	if f == 30:
		pk.open()
		print("luzes perto ", pk._light_opt.item_count, " primeira ", pk._light_opt.get_item_text(0))
		pk._add_light()
		print("luz nova ", to.find_pick("luz nova 1"))
		to.picks.clear(); to.save_picks(); to.apply_lights()
		pk.close()
		return true
	return false
