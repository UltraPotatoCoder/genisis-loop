@tool
extends Node3D
## Porta de fachada: escolhe um tom de madeira a partir da posição,
## para as portas vizinhas não ficarem todas iguais (e não mudarem entre sessões).

const TONES: Array[Material] = [
	preload("res://materials/door_oak.tres"),
	preload("res://materials/door_walnut.tres"),
	preload("res://materials/door_mahogany.tres"),
	preload("res://materials/door_pine.tres"),
	preload("res://materials/door_ebony.tres"),
]

func _ready() -> void:
	var p := global_position
	var h: int = absi(int(floor(p.x * 7.0)) * 73856093 ^ int(floor(p.z * 7.0)) * 19349663)
	($Mesh as MeshInstance3D).set_surface_override_material(1, TONES[h % TONES.size()])
