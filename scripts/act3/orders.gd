class_name BodyOrders
extends Node
## As ordens a que o corpo do Eli obedece sozinho. O Watcher diz quando; aqui escolhe-se qual, sem repetir nenhuma
## até terem passado todas as que cabem no sítio. A partir da 3.ª sincronização quem manda é a voz do próprio Eli,
## com as palavras que ele usou na consola.

const SELF_FROM := 3 ## sincronizações até a voz ser a dele
const EDGE_Z := 60.0 ## o portão do fundo da praça é um final: só se lá chega pelo próprio pé
const REACH := 6.0

## ordem: [altifalante, a voz do Eli, o que se sente]
const TEXTS := {
	"turn": ["vire à %s.", "Vira à %s.", "As tuas pernas obedecem. Tu ainda não decidiste nada."],
	"stop": ["pare.", "Pára.", "(Queres andar. As pernas estão à espera de outra pessoa.)"],
	"back": ["recue três passos.", "Recua. Três passos.", "(Andas para trás sem olhar. Quem te leva sabe o que lá está.)"],
	"onward": ["não pare.", "Continua.", "(Podes olhar para onde quiseres. As pernas já têm destino.)"],
	"run": ["corra.", "Corre.", "(Corres. O teu coração continua devagar.)"],
	"behind": ["não olhe para trás.", "Não olhes para trás.", "(Era para não olhares. O corpo só ouviu a palavra «trás».)"],
	"up": ["não olhe para cima.", "Não olhes para cima.", "(A cabeça sobe na mesma. Alguém a segura pelo queixo.)"],
	"eyes": ["feche os olhos.", "Fecha os olhos.", "(Ouves passos. São os teus.)"],
	"hand": ["levante a mão direita.", "Levanta a mão.", "(A mão acena. Não sabes a quem.)"],
	"camera": ["olhe para a câmara. Sorria.", "Olha para a câmara. Sorri.", "(Sentes a cara a sorrir. Demora a parar.)"],
	"person": ["repare em quem está ao seu lado.", "Olha para o lado. Para essa pessoa.", "(Já estavam a olhar para ti.)"],
	"say": ["repita o que eu disser.", "Diz comigo.", "(A boca mexeu-se. Tu não ias dizer nada.)"],
	"slow": ["mais devagar.", "Mais devagar.", "(As pernas pesam como se levassem outra pessoa.)"],
	"swap": ["troque a frente com as costas.", "Ao contrário.", "(Dizes às pernas para a frente. Elas ouvem o contrário.)"],
}

var last := ""
var _watcher: Node
var _level: Act3Level
var _player: CharacterBody3D
var _bag: Array[String] = []
var _cameras: Array[Node3D] = []
var _target: Node3D
var _lids: Array[ColorRect] = []

func setup(watcher: Node, level: Act3Level, player: CharacterBody3D) -> void:
	_watcher = watcher
	_level = level
	_player = player
	for n in level.get_parent().find_children("*", "Node3D", true, false):
		if n.get_script() == preload("res://scripts/security_camera.gd"):
			_cameras.append(n)
	var layer := CanvasLayer.new()
	layer.layer = 0 # por baixo das legendas
	layer.name = "Eyelids"
	add_child(layer)
	for i in 2:
		var r := ColorRect.new()
		r.color = Color.BLACK
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		r.visible = false
		layer.add_child(r)
		_lids.append(r)

## A primeira ordem é sempre a mesma: virar. As outras vêm baralhadas.
func pick() -> String:
	if last == "":
		return "turn"
	for round_ in 2:
		for kind in _bag:
			if _fits(kind):
				_bag.erase(kind)
				return kind
		_bag.assign(TEXTS.keys().filter(func(k: String) -> bool: return k != last))
		_bag.shuffle()
	return "say"

## Só se dá uma ordem que o sítio deixe cumprir.
func _fits(kind: String) -> bool:
	match kind:
		"stop", "slow", "swap":
			return Vector2(_player.velocity.x, _player.velocity.z).length() > 1.0
		"back":
			return room(_facing(PI)) > 2.6
		"onward", "run", "eyes":
			return room(_facing()) >= 5.0
		"camera":
			_target = _nearest(_cameras, 12.0)
			return _target != null
		"person":
			_target = _nearest(get_tree().get_nodes_in_group("town_people").filter(_can_face), 6.0)
			return _target != null
	return true

## Dá a ordem e espera que o corpo a cumpra. Devolve false se entretanto aconteceu outra coisa.
func give(kind := "") -> bool:
	if kind == "" or not _fits(kind):
		kind = pick()
	last = kind
	var t: Array = TEXTS[kind]
	var side := 1.0 if room(_facing(PI / 2)) >= room(_facing(-PI / 2)) else -1.0
	var own: bool = _level.syncs >= SELF_FROM
	var words: String = t[1] if own else t[0]
	if kind == "turn":
		words = words % ("esquerda" if side > 0.0 else "direita")
	_level.held += 1 # as 06:47 esperam que o corpo acabe
	_watcher.speak(("A tua voz, no altifalante: %s" if own else "Altifalante: Operador 412, %s") % words, 3.4)
	await _wait(1.4)
	if _interrupted():
		_level.held -= 1
		return false
	_watcher.spike = 0.5
	await call("_do_" + kind, side, t[2])
	_player.puppet = Vector2.INF
	_player.legs = 1.0
	if not _ended():
		_player.locked = false
	_level.held -= 1
	return true

func _interrupted() -> bool:
	return _player.locked or _player.get("_reading") or _level._busy or _level._speech_on or _level.syncing or _ended()

func _ended() -> bool:
	return _level.get_parent().has_node("Ending")

# ---------------------------------------------------------------- as ordens

func _do_turn(side: float, feel: String) -> void:
	_player.locked = true
	await _face(_player.rotation.y + side * PI / 2, 0.0, 1.3)
	_feel(feel)
	await _march(_facing(), 1.1)
	_thanks()

func _do_stop(_side: float, feel: String) -> void:
	_feel(feel)
	await _march(Vector3.ZERO, 3.6, 1.0, true)
	_thanks("Pode andar.", "Já podes.")

func _do_back(_side: float, feel: String) -> void:
	_player.locked = true
	_feel(feel)
	for i in 3:
		await _march(_facing(PI), 0.42, 0.8)
		_player.puppet = Vector2.ZERO
		await _wait(0.35)
	_thanks()

func _do_onward(_side: float, feel: String) -> void:
	_feel(feel)
	await _march(_facing(), 3.8, 0.9, true)
	_thanks()

func _do_run(_side: float, feel: String) -> void:
	_feel(feel)
	await _march(_facing(), 1.9, 1.75, true)
	_thanks("Chega.", "Chega.")

func _do_behind(side: float, feel: String) -> void:
	_player.locked = true
	await _face(_player.rotation.y + side * PI, 0.0, 1.0)
	_feel(feel)
	await _wait(2.0)

func _do_up(_side: float, feel: String) -> void:
	_player.locked = true
	await _face(_player.rotation.y, 1.15, 1.6)
	_feel(feel)
	await _wait(2.2)
	await _face(_player.rotation.y, 0.0, 0.9)

func _do_eyes(_side: float, feel: String) -> void:
	_player.locked = true
	await _blink(1.0, 0.7)
	_feel(feel)
	await _march(_facing(), 1.7)
	_player.puppet = Vector2.ZERO
	await _wait(0.8)
	_thanks("Pode abrir.", "Abre.")
	await _blink(0.0, 0.9)

func _do_hand(_side: float, feel: String) -> void:
	_player.locked = true
	var body: Node = _player.body
	_face(_player.rotation.y, 0.0, 0.8)
	var t := 0.0
	var said := false
	while t < 4.2:
		await get_tree().process_frame
		t += get_process_delta_time()
		body.raise_hand(smoothstep(0.0, 1.1, t) * (1.0 - smoothstep(3.3, 4.2, t)), sin(t * 6.0) * smoothstep(1.2, 1.7, t))
		if t > 1.3 and not said:
			said = true
			_feel(feel)
	body.raise_hand(0.0, 0.0)

func _do_camera(_side: float, feel: String) -> void:
	await _stare(_target.global_position, feel)

func _do_person(_side: float, feel: String) -> void:
	if "_attention" in _target:
		_target.set("_attention", 5.0) # e a pessoa já está virada para cá
	await _stare(_eyes_of(_target), feel)

func _stare(at: Vector3, feel: String) -> void:
	_player.locked = true
	var to: Vector3 = at - _player.camera.global_position
	await _face(atan2(-to.x, -to.z), atan2(to.y, Vector2(to.x, to.z).length()), 1.1)
	_feel(feel)
	await _wait(2.4)

func _do_say(_side: float, feel: String) -> void:
	_player.show_message("Eli: Enquanto alguém estiver a ver, está tudo bem.", 3.0)
	await _wait(3.0)
	if not _interrupted():
		_feel(feel)

func _do_slow(_side: float, feel: String) -> void:
	_feel(feel)
	_player.legs = 0.34
	await _hold(5.5)

func _do_swap(_side: float, feel: String) -> void:
	_feel(feel)
	_player.legs = -0.85
	await _hold(5.5)
	if not _interrupted():
		_thanks("Pode trocar outra vez.", "Já está.")

# ---------------------------------------------------------------- o corpo

func _feel(text: String) -> void:
	_player.show_message(text, 3.4)

func _thanks(formal := "Obrigado.", own := "Obrigado.") -> void:
	_player.show_message("A tua voz, no altifalante: " + own if _level.syncs >= SELF_FROM else "Altifalante: " + formal, 2.0)

func _facing(turn := 0.0) -> Vector3:
	return (-_player.global_basis.z).rotated(Vector3.UP, turn)

## Leva as pernas numa direção do mundo. Com look_free o jogador continua a poder olhar à volta.
func _march(dir: Vector3, seconds: float, pace := 1.0, look_free := false) -> void:
	_player.locked = not look_free
	_player.legs = pace
	var t := 0.0
	while t < seconds:
		if look_free and _interrupted():
			break
		var blocked := dir != Vector3.ZERO and room(dir) < 0.8
		var local := _player.global_basis.inverse() * dir
		_player.puppet = Vector2.ZERO if blocked else Vector2(local.x, local.z)
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	_player.puppet = Vector2.INF
	_player.legs = 1.0

## O jogador continua a mandar, mas as pernas vão como lhes disseram.
func _hold(seconds: float) -> void:
	var t := 0.0
	while t < seconds and not _interrupted():
		await get_tree().physics_frame
		t += get_physics_process_delta_time()

func _face(yaw: float, pitch: float, seconds: float) -> void:
	var tw := create_tween().set_parallel()
	tw.tween_property(_player, "rotation:y", _player.rotation.y + _short(yaw), seconds).set_trans(Tween.TRANS_SINE)
	tw.tween_property(_player.head, "rotation:x", pitch, seconds).set_trans(Tween.TRANS_SINE)
	await tw.finished

func _short(yaw: float) -> float:
	return angle_difference(_player.rotation.y, yaw)

func _blink(closed: float, seconds: float) -> void:
	for l in _lids:
		l.visible = true
	var tw := create_tween()
	tw.tween_method(_lid, 1.0 - closed, closed, seconds).set_trans(Tween.TRANS_SINE)
	await tw.finished
	for l in _lids:
		l.visible = closed > 0.0

func _lid(k: float) -> void:
	var s := get_viewport().get_visible_rect().size
	for i in 2:
		_lids[i].size = Vector2(s.x, s.y * 0.5 * k + 1.0)
		_lids[i].position = Vector2(0, 0.0 if i == 0 else s.y - _lids[i].size.y)

func _nearest(list: Array, reach: float) -> Node3D:
	var best: Node3D = null
	var eye: Vector3 = _player.camera.global_position
	for n: Node3D in list:
		if not n.is_visible_in_tree():
			continue
		var at := _eyes_of(n)
		var d := eye.distance_to(at)
		if d < 1.0 or d > reach:
			continue
		var hit := _ray(eye, at)
		if hit.is_empty() or hit.collider == n or hit.position.distance_to(at) < 0.7:
			reach = d
			best = n
	return best

## Só serve quem consegue virar a cabeça para o jogador.
func _can_face(n: Node3D) -> bool:
	return (-n.global_basis.z).dot(n.global_position.direction_to(_player.global_position)) > -0.2

## A cabeça, se for uma pessoa (sentada ou de pé); senão, o próprio objeto.
func _eyes_of(n: Node3D) -> Vector3:
	var body := n.get_node_or_null("Body") as Humanoid
	var h: Node3D = body.joint("HeadPivot") if body else null
	return h.global_position + Vector3.UP * 0.1 if h else n.global_position

## Espaço livre nessa direção, até REACH metros e sem contar o portão do fundo da praça.
func room(dir: Vector3) -> float:
	var from := _player.global_position + Vector3.UP * 0.6
	if dir.z > 0.1 and from.z + dir.z * REACH > EDGE_Z:
		return maxf((EDGE_Z - from.z) / dir.z, 0.0)
	var hit := _ray(from, from + dir * REACH)
	return REACH if hit.is_empty() else from.distance_to(hit.position)

func _ray(from: Vector3, to: Vector3) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(from, to)
	q.exclude = [_player.get_rid()]
	return _player.get_world_3d().direct_space_state.intersect_ray(q)

func _wait(s: float) -> void:
	await get_tree().create_timer(s).timeout
