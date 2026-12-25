extends SceneTree
## Aspetos de quem trabalha e vive em Vesper fora do escritório: lojas (town_*), docas e hospital.
const M := CharacterLook.BodyType.MALE
const F := CharacterLook.BodyType.FEMALE
const FaceBook := preload("face_book.gd")
const O := CharacterLook.Outfit
const H := CharacterLook.Hair
const GREY_HAIR := Color(0.52, 0.5, 0.48)
const BLACK := Color(0.07, 0.06, 0.05)
const BROWN := Color(0.24, 0.15, 0.09)

func make(name_: String, body: int, height: float, hair: int, hair_c: Color, top: String, top_c: Color,
		bottom: String, bottom_c: Color, outfit: int, accent: Color, sleeves := true) -> void:
	var l := CharacterLook.new()
	l.body_type = body
	l.height = height
	FaceBook.dress(l, "town_" + name_)
	l.hair = hair
	l.hair_color = hair_c
	l.top_texture = load("res://textures/clothes/%s.png" % top)
	l.top_color = top_c
	l.long_sleeves = sleeves
	l.bottom_texture = load("res://textures/clothes/%s.png" % bottom)
	l.bottom_color = bottom_c
	l.outfit = outfit
	l.accent_color = accent
	var err := ResourceSaver.save(l, "res://characters/looks/town_%s.tres" % name_)
	if err != OK:
		push_error("%s: %d" % [name_, err])

func _initialize() -> void:
	var p := "fabric_plain"
	var white := Color(0.86, 0.86, 0.83)
	# lojas
	make("barista", F, 1.0, H.SHORT, Color(0.3, 0.12, 0.06), p, Color(0.8, 0.76, 0.68), p, Color(0.14, 0.13, 0.13), O.APRON, Color(0.36, 0.09, 0.08), false)
	make("barman", M, 1.04, H.BALD, BLACK, p, Color(0.76, 0.74, 0.68), p, Color(0.12, 0.12, 0.13), O.APRON, Color(0.09, 0.09, 0.1), false)
	make("pharmacist", M, 0.99, H.SHORT, GREY_HAIR, p, Color(0.5, 0.6, 0.66), p, Color(0.2, 0.2, 0.24), O.COAT, white)
	make("pharmacist_2", F, 1.01, H.LONG, BLACK, p, Color(0.4, 0.56, 0.5), p, Color(0.22, 0.22, 0.26), O.COAT, white)
	make("laundress", F, 0.98, H.SHORT, GREY_HAIR, "knit", Color(0.5, 0.36, 0.42), p, Color(0.24, 0.22, 0.26), O.APRON, Color(0.36, 0.5, 0.56))
	make("tobacconist", M, 0.97, H.CAP, Color(0.3, 0.24, 0.17), "knit", Color(0.42, 0.28, 0.18), p, Color(0.2, 0.17, 0.14), O.CASUAL, BLACK)
	make("watchmaker", M, 0.96, H.BALD, GREY_HAIR, p, Color(0.62, 0.58, 0.48), p, Color(0.18, 0.16, 0.14), O.APRON, Color(0.2, 0.15, 0.1))
	make("clerk", F, 1.02, H.LONG, BROWN, p, Color(0.2, 0.18, 0.26), p, Color(0.12, 0.12, 0.14), O.SUIT, Color(0.5, 0.4, 0.2))
	make("cleaner", M, 1.0, H.CAP, Color(0.2, 0.28, 0.4), p, Color(0.22, 0.32, 0.46), p, Color(0.2, 0.28, 0.4), O.CASUAL, BLACK)
	make("drunk", M, 1.01, H.SHORT, BROWN, "plaid_green", Color(0.7, 0.7, 0.66), "denim", Color(0.4, 0.42, 0.5), O.CASUAL, BLACK)
	make("old_man", M, 0.95, H.CAP, Color(0.32, 0.3, 0.28), "knit", Color(0.36, 0.34, 0.3), p, Color(0.26, 0.23, 0.2), O.CASUAL, BLACK)
	make("old_woman", F, 0.94, H.SHORT, Color(0.66, 0.64, 0.62), "knit", Color(0.42, 0.24, 0.32), p, Color(0.2, 0.18, 0.2), O.CASUAL, BLACK)
	make("red_coat", F, 1.03, H.LONG, Color(0.62, 0.42, 0.18), "knit", Color(0.56, 0.13, 0.12), p, Color(0.12, 0.12, 0.14), O.CASUAL, BLACK)
	make("student", M, 1.0, H.SHORT, BLACK, "plaid_red", Color(0.9, 0.86, 0.8), "denim", Color(0.36, 0.42, 0.56), O.CASUAL, BLACK)
	make("grey_coat", M, 1.03, H.SHORT, BLACK, p, Color(0.3, 0.3, 0.32), p, Color(0.16, 0.16, 0.18), O.CASUAL, BLACK)
	make("green_knit", F, 0.99, H.LONG, BLACK, "knit", Color(0.24, 0.4, 0.3), "denim", Color(0.34, 0.38, 0.48), O.CASUAL, BLACK)
	# docas
	make("docker_1", M, 1.05, H.CAP, Color(0.7, 0.42, 0.08), p, Color(0.2, 0.24, 0.32), "denim", Color(0.3, 0.33, 0.42), O.VEST, Color(0.86, 0.4, 0.06))
	make("docker_2", M, 1.02, H.CAP, Color(0.72, 0.68, 0.2), "plaid_red", Color(0.7, 0.66, 0.6), "denim", Color(0.32, 0.34, 0.4), O.VEST, Color(0.86, 0.4, 0.06))
	make("docker_3", M, 0.99, H.CAP, Color(0.7, 0.42, 0.08), "knit", Color(0.26, 0.28, 0.24), p, Color(0.2, 0.2, 0.2), O.VEST, Color(0.72, 0.74, 0.1))
	make("foreman", M, 1.0, H.CAP, Color(0.86, 0.86, 0.8), p, Color(0.44, 0.4, 0.32), p, Color(0.2, 0.18, 0.16), O.VEST, Color(0.72, 0.74, 0.1))
	make("fisherman", M, 0.96, H.CAP, Color(0.16, 0.2, 0.28), "knit", Color(0.62, 0.56, 0.36), p, Color(0.24, 0.26, 0.22), O.CASUAL, BLACK)
	make("sailor", M, 1.03, H.SHORT, GREY_HAIR, "knit", Color(0.14, 0.18, 0.28), p, Color(0.13, 0.13, 0.16), O.CASUAL, BLACK)
	# hospital
	make("reed", M, 1.05, H.SHORT, Color(0.42, 0.4, 0.38), p, Color(0.88, 0.88, 0.86), p, Color(0.12, 0.12, 0.15), O.COAT, Color(0.9, 0.9, 0.88))
	make("nurse_1", F, 1.0, H.SHORT, BROWN, p, Color(0.62, 0.78, 0.78), p, Color(0.62, 0.78, 0.78), O.COAT, Color(0.74, 0.86, 0.85))
	make("nurse_2", F, 1.02, H.SHORT, BLACK, p, Color(0.62, 0.78, 0.78), p, Color(0.62, 0.78, 0.78), O.COAT, Color(0.74, 0.86, 0.85))
	make("patient_1", M, 0.98, H.BALD, GREY_HAIR, p, Color(0.7, 0.76, 0.74), p, Color(0.6, 0.66, 0.66), O.GOWN, Color(0.66, 0.74, 0.72), false)
	make("patient_2", F, 0.98, H.LONG, GREY_HAIR, p, Color(0.7, 0.76, 0.74), p, Color(0.6, 0.66, 0.66), O.GOWN, Color(0.66, 0.74, 0.72), false)
	make("patient_3", M, 1.01, H.SHORT, BLACK, p, Color(0.7, 0.76, 0.74), p, Color(0.6, 0.66, 0.66), O.GOWN, Color(0.66, 0.74, 0.72), false)
	print("looks ok")
	quit()
