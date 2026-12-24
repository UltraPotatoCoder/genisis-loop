extends Node3D
## O quarto do Eli com uma porta a mais. Cada porta que se abre volta a dar ao mesmo quarto, com mais uma porta.
## O jogo nunca diz qual é a verdadeira: à terceira, qualquer uma serve.

@export var level_path: NodePath
@export var spawn_path: NodePath
@export var next_path: NodePath
@export var note_path: NodePath ## a nota da Mara, maior de cada vez
@export var visits_needed := 3
@export var door_paths: Array[NodePath] = [] ## portas a mais, pela ordem em que aparecem
@export var changes: Array[NodePath] = [] ## nós que só aparecem a partir da 2.ª, 3.ª… vez

const NOTES := [
	"Eli,\n\nHá uma porta a mais no teu quarto. Eu ouvi-a chegar.\nNão te digo qual é. Não sei.\n\n- M.",
	"Eli,\n\nOutra vez. São mais, não são?\nQuando te perderes, bate três vezes na parede. Eu respondo. Se responderem quatro, não sou eu.\nOntem tomámos café na minha cozinha. Ainda não aconteceu, mas eu lembro-me.\n\n- M.",
	"Eli,\n\nDesta vez escrevo depressa. Vais encontrar um homem sentado de costas. Ele vai pedir-te que pares. Tem a tua voz porque a usou primeiro.\nNão sei se deves ouvi-lo. Sei que eu estava no patamar quando voltaste, e que choveu, e que me disseste o meu nome inteiro.\nEu sou a mesma em todas as portas. Agarra-te a isso.\n\n- M.",
]

var visit := 0
var chosen: Array[int] = []
var _level: Act2Level

func _ready() -> void:
	_level = get_node(level_path)
	for i in door_paths.size():
		get_node(door_paths[i]).connect("opened", _on_door.bind(i))
	_apply()

func doors_visible() -> int:
	return mini(visit + 2, door_paths.size())

func _apply() -> void:
	for i in door_paths.size():
		var d := get_node(door_paths[i])
		d.set_shown(i < doors_visible())
	for i in changes.size():
		Act2Level.show_node(get_node(changes[i]), visit > i)
	var note := get_node_or_null(note_path)
	if note:
		note.set("text", NOTES[mini(visit, NOTES.size() - 1)])
		note.set("flag", "mara_note_%d" % (visit + 2))

func _on_door(i: int) -> void:
	var gs := get_node("/root/GameState")
	chosen.append(i)
	gs.set_flag("extra_door_choice", chosen.duplicate())
	gs.add_awareness(4.0)
	if visit + 1 >= visits_needed:
		_level.move_to(get_node(next_path), Callable(), 0.6, 0.6, 1.6)
		return
	_level.move_to(get_node(spawn_path), func() -> void:
		visit += 1
		_level.set_clock([6, 23, 3][visit % 3], [47, 12, 38][visit % 3])
		_apply()
		_level.player.show_message(["", "O teu quarto. Outra vez.", "O teu quarto. Contas as portas duas vezes."][mini(visit, 2)], 4.0), 0.4, 0.3, 0.9)
