class_name Act3Level
extends Act2Level
## Nível da Cidade Exterior. Aqui também há um ciclo, só que mais curto: das 06:09 às 06:47.
## Quando chega a hora, tudo pára, os despertadores tocam e a cidade recomeça. O jogador fica onde está.

signal sync_started
signal sync_done

const LOOP_START := 6 * 3600 + 9 * 60
const SYNC_TIME := 6 * 3600 + 47 * 60
const HOLD := 4.9 ## duração dos despertadores

@export var loops := true
var syncs := 0
var syncing := false
var held := 0 ## enquanto for maior do que zero o relógio não chega às 06:47 (conversas importantes)

func _process(delta: float) -> void:
	if not syncing:
		_time += delta
		if loops and game_seconds() >= SYNC_TIME:
			if held > 0:
				set_clock(6, 46)
				_time = 59.0 / time_scale
			else:
				_sync()
	_watch_fall(delta)

## Adianta o relógio para a sincronização chegar daqui a tantos segundos reais.
func sync_in(seconds: float) -> void:
	set_clock(6, 47)
	_time = -seconds

func _sync() -> void:
	syncing = true
	set_clock(6, 47)
	var town := get_tree().get_nodes_in_group("town_people")
	for p in town: # ficam a meio do gesto
		p.set_meta("mode", p.process_mode)
		p.process_mode = Node.PROCESS_MODE_DISABLED
	sync_started.emit()
	await get_tree().create_timer(HOLD).timeout
	if not is_inside_tree():
		return
	var before := _fade.color.a
	_fade.color.a = 1.0
	syncs += 1
	set_clock(6, 9)
	for p in town:
		if is_instance_valid(p):
			p.process_mode = p.get_meta("mode")
			p.reset_loop()
	sync_done.emit()
	await get_tree().create_timer(0.35).timeout
	_fade.color.a = before
	syncing = false
