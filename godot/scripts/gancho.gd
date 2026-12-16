extends Node2D
## Gancho de parede: segura o lampião e mantém uma área acesa sem gastar óleo.

var com_lampiao := false
var _luz: Array[PointLight2D]


const BRACO := Vector2(31, -92)    # onde o lampião fica pendurado
const LAMPIAO := preload("res://assets/pecas/lampiao.png")


func _ready() -> void:
	add_to_group("ganchos")
	var poste := Sprite2D.new()
	poste.texture = preload("res://assets/pecas/gancho.png")
	poste.light_mask = 2
	poste.centered = false
	poste.scale = Vector2(0.2, 0.2)
	poste.offset = Vector2(-poste.texture.get_width() * 0.12, -poste.texture.get_height())
	poste.show_behind_parent = true
	add_child(poste)
	var ponto := Node2D.new()
	ponto.position = BRACO + Vector2(0, 18)
	add_child(ponto)
	_luz = Luz.par(ponto, 190.0, 1.1)
	Luz.halo(_luz[0], 70.0, 0.42)
	for l in _luz:
		l.visible = false


func pendurar() -> void:
	com_lampiao = true
	for l in _luz:
		l.visible = true
	queue_redraw()


func soltar() -> void:
	com_lampiao = false
	for l in _luz:
		l.visible = false
	queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.4))
	draw_circle(Vector2.ZERO, 10, Color(0.06, 0.05, 0.08, 0.4))
	draw_set_transform(Vector2.ZERO)
	if com_lampiao:
		var t := Time.get_ticks_msec() / 1000.0
		draw_set_transform(BRACO, sin(t * 2.2) * 0.08, Vector2.ONE * 0.016)
		draw_texture(LAMPIAO, Vector2(-LAMPIAO.get_width() / 2.0, 0))
