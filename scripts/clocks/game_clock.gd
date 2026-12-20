class_name GameClock
## Hora do jogo partilhada por todos os relógios do mapa.
## Fora do jogo (no editor) mostra 06:47, a hora a que o loop começa.

static func seconds(tree: SceneTree) -> float:
	if tree:
		var lm := tree.get_first_node_in_group("loop_manager")
		if lm and lm.has_method("game_seconds"):
			return lm.game_seconds()
	return 6 * 3600.0 + 47 * 60.0
