@tool
extends Humanoid
## Corpo do Eli visto na primeira pessoa: tronco e pernas aparecem ao olhar para baixo.
## A cabeça e os braços não se veem, mas continuam a fazer sombra.

const SHADOW_ONLY := ["Torso", "HeadPivot", "Neck", "ArmL", "ArmR", "Shirt", "Tie", "Lanyard", "Collar", "Badge"]

func _build() -> void:
	super._build()
	for c in get_children(true):
		if c.name in SHADOW_ONLY or String(c.name).begins_with("Lanyard"):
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
	pose_leg("L", base + s, base + s - maxf(cos(phase), 0.0) * 0.5 * amount)
	pose_leg("R", base - s, base - s - maxf(-cos(phase), 0.0) * 0.5 * amount)

## Levanta a mão direita à frente dos olhos (k de 0 a 1) e abana-a (wave de -1 a 1). Só aí é que o braço se vê.
func raise_hand(k: float, wave: float) -> void:
	var arm := joint("ArmR")
	var elbow := joint("ArmR/Elbow")
	if arm == null or elbow == null:
		return
	if not arm.has_meta("rest"):
		arm.set_meta("rest", [arm.quaternion, elbow.quaternion])
		_fingers(elbow.get_node("Hand"))
	var rest: Array = arm.get_meta("rest")
	arm.quaternion = rest[0]
	elbow.quaternion = rest[1]
	_show_arm(arm, k > 0.0)
	if k > 0.0:
		reach("R", arm.position + Vector3(0.04 + wave * 0.07, 0.24, -0.5), k)
	else:
		arm.remove_meta("rest")

## A mão das personagens é um bloco. De perto precisa de dedos, e de ficar com a palma virada para a frente.
func _fingers(hand: MeshInstance3D) -> void:
	hand.rotation.y = -PI / 2
	if hand.has_node("Finger0"):
		return
	for i in 5:
		var thumb := i == 4
		var box := BoxMesh.new()
		box.size = Vector3(0.018, [0.066, 0.078, 0.074, 0.058, 0.05][i], 0.015)
		var f := MeshInstance3D.new()
		f.name = "Finger%d" % i
		f.mesh = box
		f.material_override = hand.material_override
		f.position = Vector3(0, 0.005, -0.048) if thumb else Vector3(0, -0.048 - box.size.y * 0.5, -0.0265 + i * 0.0177)
		f.rotation.x = 0.7 if thumb else (i - 1.5) * -0.07
		hand.add_child(f)

func _show_arm(n: Node, on: bool) -> void:
	if n is GeometryInstance3D:
		(n as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if on else GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
	for c in n.get_children(true):
		_show_arm(c, on)
