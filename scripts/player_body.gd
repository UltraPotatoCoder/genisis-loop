@tool
extends Humanoid
## Corpo do Eli visto na primeira pessoa: tronco e pernas aparecem ao olhar para baixo.
## A cabeça e os braços não se veem, mas continuam a fazer sombra.

const SHADOW_ONLY := ["Torso", "Head", "Ear", "Neck", "Hair", "HairLong", "HairBack", "CapBrim", "ArmL", "ArmR"]

func _build() -> void:
	super._build()
	for c in get_children(true):
		if c.name in SHADOW_ONLY or String(c.name).begins_with("Ear"):
			_shadow_only(c)
	# o peito ficaria colado à câmara: mostra só a barriga (da anca à cintura), com tampa em cima
	var torso := get_node_or_null("Torso") as MeshInstance3D
	if torso:
		var s := (look.height if look else 1.0)
		var belly := loft([[0.86 * s, 0.165, 0.1, 0.05], [0.98 * s, 0.16, 0.095, 0.06], [1.08 * s, 0.15, 0.085, 0.07]], SEG, false, true, 2.0)
		_mesh(self, "Belly", belly, torso.material_override)

func _shadow_only(n: Node) -> void:
	if n is GeometryInstance3D:
		(n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	for c in n.get_children(true):
		_shadow_only(c)

## Balanço das pernas ao andar (fase em radianos, força de 0 a 1).
func walk_pose(phase: float, amount: float) -> void:
	# parado, os pés ficam um pouco à frente da barriga para se verem ao olhar para baixo
	var s := sin(phase) * 0.45 * amount
	var base := 0.14
	var leg_l := get_node_or_null("LegL") as Node3D
	var leg_r := get_node_or_null("LegR") as Node3D
	if leg_l: leg_l.rotation.x = base + s
	if leg_r: leg_r.rotation.x = base - s
