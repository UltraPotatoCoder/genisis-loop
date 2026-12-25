extends RefCounted
## Quem tem que cara. As oito caras estão em textures/faces/ (feitas por tools/faces_tex.py) e a pele do corpo
## vem do canto da textura, que é a cor média da pele da foto.
## A man_3 é só do Eli e a girl_2 é só da Mara: nos Atos 2 e 3 a cidade fica com a cara do Eli, e tem de se notar.
## Os geradores de aspetos (town_looks, office_looks, act3_props) usam dress(); tools/faces.gd aplica a lista a todos.

const FACES := {
	"man_3": ["eli", "eli_gown", "outer_eli"],
	"girl_2": ["mara"],
	"man_1": ["male_02", "male_03", "office_male_02", "office_male_03", "office_male_06", "outer_2", "outer_6",
		"town_barman", "town_cleaner", "town_docker_1", "town_grey_coat", "town_patient_3", "town_student"],
	"man_2": ["male_04", "office_male_04", "office_male_07", "office_supervisor", "outer_4", "outer_8",
		"town_docker_2", "town_drunk", "town_fisherman", "town_old_man", "town_sailor", "town_watchmaker"],
	"man_4": ["male_01", "office_male_01", "office_male_05", "outer_0",
		"town_docker_3", "town_foreman", "town_patient_1", "town_pharmacist", "town_reed", "town_tobacconist"],
	"girl_1": ["female_01", "female_02", "office_female_03", "office_female_05", "outer_1", "outer_7",
		"town_green_knit", "town_laundress", "town_nurse_2", "town_pharmacist_2"],
	"girl_3": ["female_04", "office_female_02", "office_female_04", "outer_3", "outer_9",
		"town_barista", "town_clerk", "town_old_woman"],
	"girl_4": ["female_03", "office_female_01", "office_female_06", "outer_5",
		"town_nurse_1", "town_patient_2", "town_red_coat"],
}

static func dress(look: CharacterLook, name_: String) -> void:
	for face: String in FACES:
		if name_ in FACES[face]:
			look.face_texture = load("res://textures/faces/%s.png" % face)
			look.skin_color = look.face_texture.get_image().get_pixel(0, 0)
			return
	push_error("%s não tem cara em tools/face_book.gd" % name_)
