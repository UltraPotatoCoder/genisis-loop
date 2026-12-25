extends SceneTree
## Aplica a lista de tools/face_book.gd a todos os aspetos de characters/looks/ (cara e cor da pele).
const FaceBook := preload("face_book.gd")
const DIR := "res://characters/looks/"

func _initialize() -> void:
	for f in DirAccess.get_files_at(DIR):
		var look: CharacterLook = load(DIR + f)
		FaceBook.dress(look, f.get_basename())
		if ResourceSaver.save(look, DIR + f) != OK:
			push_error(f)
	print("caras ok")
	quit()
