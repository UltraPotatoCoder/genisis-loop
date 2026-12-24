extends AudioStreamPlayer3D
## Som de fundo de um sítio, sempre em repetição. Cala-se quando o interior está escondido por estar longe.

@export var loop := true
@export var start_at := 0.0

func _ready() -> void:
	var wav := stream as AudioStreamWAV
	if wav and loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = int(wav.get_length() * wav.mix_rate)
	if is_visible_in_tree():
		play(start_at)

func _notification(what: int) -> void:
	if what != NOTIFICATION_VISIBILITY_CHANGED or not is_node_ready() or not loop:
		return
	if is_visible_in_tree() and not playing:
		play(start_at)
	elif not is_visible_in_tree():
		stop()
