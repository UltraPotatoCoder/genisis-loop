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
	flag_changed.emit(flag, value)

func has_flag(flag: String) -> bool:
	return flags.get(flag, false)

func add_awareness(amount: float) -> void:
	awareness = clamp(awareness + amount, 0.0, 100.0)


func _unhandled_input(event: InputEvent) -> void:
	# F11: alterna entre janela e ecrã inteiro
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F11:
		var fs := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if fs else DisplayServer.WINDOW_MODE_FULLSCREEN)
