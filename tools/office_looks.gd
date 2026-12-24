extends SceneTree
## Cria os aspetos dos funcionários da Meridian em characters/looks/office_*.tres.
const M := CharacterLook.BodyType.MALE
const F := CharacterLook.BodyType.FEMALE

func make(name_: String, body: int, height: float, face: int, skin: Color, hair: int, hair_c: Color, top: String, top_c: Color, bottom_c: Color, outfit: int, accent: Color, sleeves := true) -> void:
	var l := CharacterLook.new()
	l.body_type = body
	l.height = height
	l.face_texture = load("res://textures/faces/face_%s_0%d.png" % ["male" if body == M else "female", face])
	l.skin_color = skin
	l.hair = hair
	l.hair_color = hair_c
	l.top_texture = load("res://textures/clothes/%s.png" % top)
	l.top_color = top_c
	l.long_sleeves = sleeves
	l.bottom_texture = load("res://textures/clothes/fabric_plain.png")
	l.bottom_color = bottom_c
	l.outfit = outfit
	l.accent_color = accent
	print(name_, " ", ResourceSaver.save(l, "res://characters/looks/office_%s.tres" % name_))

func _initialize() -> void:
	var tie := CharacterLook.Outfit.TIE
	var suit := CharacterLook.Outfit.SUIT
	var lan := CharacterLook.Outfit.LANYARD
	var short := CharacterLook.Hair.SHORT
	var long := CharacterLook.Hair.LONG
	var bald := CharacterLook.Hair.BALD
	var light := Color(0.86, 0.68, 0.56)
	var tan := Color(0.63, 0.44, 0.32)
	var dark := Color(0.45, 0.32, 0.24)
	var pale := Color(0.9, 0.76, 0.64)
	var red := Color(0.5, 0.12, 0.1)
	var p := "fabric_plain"
	make("male_01", M, 1.0, 1, light, short, Color(0.2, 0.13, 0.08), p, Color(0.8, 0.78, 0.7), Color(0.2, 0.19, 0.2), tie, red)
	make("male_02", M, 1.03, 2, tan, short, Color(0.08, 0.06, 0.05), p, Color(0.55, 0.62, 0.68), Color(0.16, 0.17, 0.22), tie, Color(0.16, 0.2, 0.32), false)
	make("male_03", M, 0.97, 3, dark, bald, Color(0.05, 0.05, 0.05), p, Color(0.72, 0.66, 0.5), Color(0.22, 0.17, 0.12), tie, Color(0.28, 0.32, 0.18))
	make("male_04", M, 1.0, 1, light, bald, Color(0.4, 0.38, 0.35), p, Color(0.2, 0.2, 0.23), Color(0.17, 0.17, 0.2), suit, red)
	make("male_05", M, 0.98, 2, tan, short, Color(0.4, 0.38, 0.35), "knit", Color(0.36, 0.4, 0.3), Color(0.28, 0.23, 0.17), lan, red)
	make("male_06", M, 1.02, 3, dark, short, Color(0.05, 0.05, 0.05), p, Color(0.34, 0.27, 0.2), Color(0.26, 0.21, 0.16), suit, Color(0.6, 0.45, 0.15))
	make("male_07", M, 1.04, 1, light, short, Color(0.55, 0.4, 0.2), p, Color(0.82, 0.82, 0.8), Color(0.13, 0.13, 0.15), tie, Color(0.1, 0.1, 0.1), false)
	make("supervisor", M, 1.03, 1, Color(0.78, 0.62, 0.52), short, Color(0.5, 0.49, 0.47), p, Color(0.13, 0.13, 0.15), Color(0.12, 0.12, 0.14), suit, Color(0.35, 0.05, 0.05))
	make("female_01", F, 1.0, 1, pale, long, Color(0.7, 0.52, 0.28), p, Color(0.78, 0.74, 0.66), Color(0.15, 0.15, 0.18), lan, red)
	make("female_02", F, 1.02, 2, light, short, Color(0.14, 0.09, 0.06), p, Color(0.42, 0.18, 0.17), Color(0.13, 0.12, 0.13), suit, Color(0.12, 0.12, 0.12))
	make("female_03", F, 0.98, 3, tan, long, Color(0.06, 0.05, 0.05), p, Color(0.45, 0.52, 0.5), Color(0.2, 0.2, 0.22), lan, Color(0.12, 0.2, 0.35))
	make("female_04", F, 1.0, 2, light, long, Color(0.35, 0.13, 0.07), "knit", Color(0.62, 0.52, 0.34), Color(0.24, 0.2, 0.17), lan, red)
	make("female_05", F, 1.03, 3, tan, short, Color(0.1, 0.07, 0.05), p, Color(0.2, 0.22, 0.28), Color(0.17, 0.18, 0.23), suit, Color(0.55, 0.45, 0.2))
	make("female_06", F, 0.97, 1, pale, short, Color(0.55, 0.53, 0.5), "knit", Color(0.45, 0.36, 0.42), Color(0.16, 0.15, 0.17), lan, Color(0.3, 0.3, 0.3))
	quit()
