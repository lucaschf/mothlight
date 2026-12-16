extends Node2D
## Luzes da cidade (fonte, postes): cada Marker2D filho vira uma luz com metadados raio e energia.
## Ficam sem sombra porque a lâmpada está no alto, acima dos objetos.


# lâmpada de rua: um pouco mais alaranjada que o lampião, para a poça no chão não sair cinza
const COR := Color(1.0, 0.72, 0.42)


func _ready() -> void:
	for m in get_children():
		var luzes := Luz.par(m, m.get_meta("raio", 150.0), m.get_meta("energia", 0.9))
		for l in luzes:
			l.shadow_enabled = false
			l.color = COR
		Luz.halo(luzes[0], m.get_meta("raio", 150.0) * 0.55, 0.5)
