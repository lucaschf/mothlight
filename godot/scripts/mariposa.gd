extends Node2D
## Mariposa pálida: uma sombra acolhida. Segue a Lume em roda, com um brilho fraco.

const TEX := preload("res://assets/pecas/mariposa.png")
const ALTURA := 26.0
var indice := 0
var _spr: Sprite2D
var _esc := 1.0


func _ready() -> void:
	add_to_group("mariposas")
	z_index = 2
	_spr = Sprite2D.new()
	_spr.texture = TEX
	_esc = ALTURA / TEX.get_height()
	_spr.scale = Vector2.ONE * _esc
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_spr.material = m
	add_child(_spr)
	Luz.par(self, 55.0, 0.3, Color(0.9, 0.92, 1.0))


func _process(dt: float) -> void:
	var lume := get_tree().get_first_node_in_group("lume") as Node2D
	if lume == null:
		return
	var t := Time.get_ticks_msec() / 1000.0
	var n := maxi(1, get_tree().get_nodes_in_group("mariposas").size())
	var ang := t * 0.8 + indice * TAU / n
	var r := 44.0 + (indice % 2) * 14.0
	var alvo := lume.global_position + Vector2(cos(ang) * r, -70.0 + sin(ang) * r * 0.45 + sin(t * 3.0 + indice) * 5.0)
	global_position = global_position.lerp(alvo, minf(1.0, dt * maxf(0.8, 2.5 - indice * 0.15)))
	_spr.scale.x = _esc * (0.7 + 0.3 * absf(sin(t * 9.0 + indice)))   # bater de asas
