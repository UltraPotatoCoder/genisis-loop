@tool
class_name CharacterLook
extends Resource
## Aspeto de um personagem: corpo, rosto, cabelo e roupa.
## Guarda-se como .tres em characters/looks/ e pode ser partilhado por vários personagens.
## Para pôr uma cara real, arrasta uma foto (rosto centrado, de frente) para face_texture.

enum BodyType { MALE, FEMALE }
enum Hair { SHORT, CAP, LONG, BALD }
enum Bottom { TROUSERS, SKIRT }
enum Outfit { CASUAL, LANYARD, TIE, SUIT, APRON, COAT, VEST, GOWN }

@export var body_type: BodyType = BodyType.MALE:
	set(v): body_type = v; emit_changed()
@export_range(0.85, 1.15) var height := 1.0:
	set(v): height = v; emit_changed()
@export_group("Rosto e pele")
@export var face_texture: Texture2D:
	set(v): face_texture = v; emit_changed()
@export var skin_color := Color(0.86, 0.68, 0.56):
	set(v): skin_color = v; emit_changed()
@export_group("Cabelo")
@export var hair: Hair = Hair.SHORT:
	set(v): hair = v; emit_changed()
@export var hair_color := Color(0.15, 0.1, 0.07):
	set(v): hair_color = v; emit_changed()
@export_group("Roupa")
@export var top_texture: Texture2D:
	set(v): top_texture = v; emit_changed()
@export var top_color := Color(1, 1, 1):
	set(v): top_color = v; emit_changed()
@export var long_sleeves := true:
	set(v): long_sleeves = v; emit_changed()
@export var bottom: Bottom = Bottom.TROUSERS:
	set(v): bottom = v; emit_changed()
@export var bottom_texture: Texture2D:
	set(v): bottom_texture = v; emit_changed()
@export var bottom_color := Color(1, 1, 1):
	set(v): bottom_color = v; emit_changed()
## Meias ou collants, quando usa saia.
@export var legwear_color := Color(0.1, 0.1, 0.1):
	set(v): legwear_color = v; emit_changed()
@export var shoe_color := Color(0.12, 0.09, 0.07):
	set(v): shoe_color = v; emit_changed()
@export_group("Escritório")
## Roupa de trabalho: cartão ao pescoço, gravata, ou casaco com camisa e gravata (com cartão da Meridian);
## avental, bata branca, colete refletor ou bata de doente (accent_color é a cor da peça).
@export var outfit: Outfit = Outfit.CASUAL:
	set(v): outfit = v; emit_changed()
## Cor da gravata ou da fita do cartão.
@export var accent_color := Color(0.5, 0.12, 0.1):
	set(v): accent_color = v; emit_changed()
## Camisa por baixo do casaco.
@export var shirt_color := Color(0.85, 0.83, 0.76):
	set(v): shirt_color = v; emit_changed()
