extends Node2D
## Camada de fundo que anda mais devagar que a câmera: quanto menor o fator, mais longe parece.
## Na referência (câmera no meio da rua de cima) a camada fica exatamente onde foi montada.

@export var fator := 0.8
const REF := Vector2(1200, 680)


func _process(_dt: float) -> void:
	var cam := get_viewport().get_camera_2d()
	if cam:
		position = ((cam.get_screen_center_position() - REF) * (1.0 - fator)).round()
