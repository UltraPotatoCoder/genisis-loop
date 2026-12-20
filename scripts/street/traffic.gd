class_name Traffic
extends Node3D
## Pai dos carros: regista as zonas de cruzamento onde os carros dão a vez uns aos outros.

@export var crossing_zones: Array[AABB] = []

func _ready() -> void:
	Car.crossings = crossing_zones.duplicate()
	Car.crossing_owner.clear()
