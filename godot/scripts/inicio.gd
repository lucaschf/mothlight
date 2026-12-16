extends Node
## Cena de entrada: abre a praça ou a plataforma, conforme o modo salvo (Progresso.modo).


func _ready() -> void:
	get_tree().change_scene_to_file.call_deferred(Progresso.cena())
