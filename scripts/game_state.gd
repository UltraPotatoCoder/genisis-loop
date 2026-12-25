extends Node
## Estado global do jogo: flags de escolhas, consciência (awareness) e número do loop.

signal flag_changed(flag: String, value: Variant)

var loop_index := 412
## Quantas vezes o jogador já acordou às 06:47 nesta partida (começa em 1).
var loop_count := 1
var awareness := 0.0
var flags := {}

func set_flag(flag: String, value: Variant = true) -> void:
	flags[flag] = value
	if value:
		Archive.flag_set(flag)
	flag_changed.emit(flag, value)

func has_flag(flag: String) -> bool:
	return flags.get(flag, false)

func add_awareness(amount: float) -> void:
	awareness = clamp(awareness + amount, 0.0, 100.0)

## Partida nova: esquece tudo o que ficou da anterior.
func reset(first_loop := 1) -> void:
	flags.clear()
	awareness = 0.0
	loop_count = first_loop


func _unhandled_input(event: InputEvent) -> void:
	# F11: alterna entre ecrã inteiro (arranque) e janela 1920x1080
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		var mode := DisplayServer.window_get_mode()
		if mode == DisplayServer.WINDOW_MODE_FULLSCREEN or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			var area := DisplayServer.screen_get_usable_rect()
			var size := Vector2i(mini(1920, area.size.x), mini(1080, area.size.y))
			DisplayServer.window_set_size(size)
			DisplayServer.window_set_position(area.position + (area.size - size) / 2)
		else:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
