extends Node3D
## Balanço de barcos e boias na água, ou da carga da grua que desce e volta a subir sem nunca pousar.

@export var height := 0.12
@export var period := 5.0
@export var roll_deg := 2.0
@export var phase := 0.0
## Sobe e desce devagar, sempre no mesmo ciclo (38 s, como a chuva).
@export var hoist := false

var _t := 0.0
var _base := Transform3D.IDENTITY

func _ready() -> void:
	_base = transform
	_t = phase

func _process(delta: float) -> void:
	_t += delta
	var a := _t * TAU / period
	var y := (cos(a) * 0.5 + 0.5) * height if hoist else sin(a) * height
	transform = _base * Transform3D(Basis(Vector3.BACK, deg_to_rad(roll_deg) * sin(a * 0.8 + 1.0)), Vector3(0, y, 0))
