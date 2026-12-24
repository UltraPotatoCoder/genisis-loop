extends Node
## O que acontece no porto e no hospital: a buzina do navio, a gaveta 412, acordar como doente com toda a gente
## com a cara do Eli, a Mara à espera e a rua inteira a virar-se ao mesmo tempo.

@export var level_path: NodePath = ^"../LoopManager"
@export var drawer_path: NodePath
@export var ward_spawn: NodePath
@export var morgue_spawn: NodePath
## Nós que só existem depois de acordar na enfermaria (a Mara e a nota dela).
@export var after_nodes: Array[NodePath] = []
## Zonas em coordenadas do mundo.
@export var morgue_area := AABB(Vector3(-36, -31, -3), Vector3(36, 6, 12))
@export var street_area := AABB(Vector3(-6.4, -1, -64), Vector3(32, 6, 128))

const FACE := preload("res://characters/looks/eli.tres")
const GOWN := preload("res://characters/looks/eli_gown.tres")

var _level: Act2Level
var _player: CharacterBody3D
var _seen_morgue := false
var _turned := false
var _check := 0.0

func _ready() -> void:
	_level = get_node(level_path)
	_player = _level.get_node(_level.player_path)
	get_node(drawer_path).connect("lay_down", _lie_down)
	_set_after(_gs().has_flag("act2_awake"))
	if _gs().has_flag("act2_awake"):
		_everyone_is_eli.call_deferred()

func _gs() -> Node:
	return get_node("/root/GameState")

func _set_after(on: bool) -> void:
	for p in after_nodes:
		var n := get_node_or_null(p) as Node3D
		if n:
			Act2Level.show_node(n, on)

func _process(delta: float) -> void:
	_check -= delta
	if _check > 0.0:
		return
	_check = 0.15
	var p := _player.global_position
	if not _seen_morgue and morgue_area.has_point(p):
		_seen_morgue = true
		_gs().set_flag("act2_morgue")
		_gs().add_awareness(6.0)
	if not _turned and _gs().has_flag("act2_awake") and street_area.has_point(p) and p.x > -5.5:
		_turned = true
		crowd_turns()

## A gaveta 412: escuro, um ecrã de carregamento que não é, e a ficha de entrada.
func _lie_down() -> void:
	_player.set("locked", true)
	await _level.fade_to(1.0, 1.6)
	var form := Intake.new()
	add_child(form)
	await form.signed
	wake_as_patient()

func wake_as_patient() -> void:
	_gs().set_flag("act2_awake")
	_gs().add_awareness(12.0)
	_player.set("locked", false)
	_level.set_clock(19, 33) # faltam horas
	(_player.get_node("Body") as Humanoid).look = GOWN
	_everyone_is_eli()
	_set_after(true)
	_level.place(get_node(ward_spawn))
	get_tree().call_group("cinematics", "reset_loop") # levanta-se da cama, como todas as manhãs
	await _level.fade_to(0.0, 2.4)
	await get_tree().create_timer(3.0).timeout
	_level.say([["Uma bata de hospital. Não te lembras de a vestir.", 4.0], ["Tens sangue seco debaixo das unhas.", 4.0]])

func _everyone_is_eli() -> void:
	for n in get_tree().get_nodes_in_group("town_people"):
		if n.has_method("wear_face") and not n.is_in_group("anchor"):
			n.wear_face(FACE)

func crowd_turns() -> void:
	_gs().set_flag("crowd_turned")
	_gs().add_awareness(6.0)
	for n in get_tree().get_nodes_in_group("town_people"):
		if n.has_method("stare"):
			n.stare(5.0)
	var hit := get_node_or_null("StareHit") as AudioStreamPlayer
	if hit:
		hit.play()
