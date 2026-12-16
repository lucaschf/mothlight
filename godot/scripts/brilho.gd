extends CanvasLayer
## Brilho no ar em volta de uma luz: a chuva e a névoa acesas perto da lâmpada.
## Fica numa camada própria que acompanha a câmera, fora do escurecer da noite (CanvasModulate),
## e copia da luz a posição, a cor, a força e o tamanho. Some quando a luz apaga ou some.
## Crie com Luz.halo().

var luz: PointLight2D
var tamanho := 100.0      # raio da névoa, em px do mundo
var forca := 0.5
var _nucleo: Sprite2D
var _nevoa: Sprite2D
var _escala_base := 1.0
var _noite: CanvasModulate
var ligada := false
const MIOLO := Color(1.0, 0.94, 0.8)
const AR := Color(1.0, 0.733, 0.44)


func _ready() -> void:
	add_to_group("brilho")          # praca.gd acende a chuva perto de cada um
	layer = 1                       # acima do mundo, abaixo da chuva e da vinheta (5)
	follow_viewport_enabled = true  # mesmas coordenadas do mundo, com zoom e tudo
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_nevoa = _sprite(mat)
	_nucleo = _sprite(mat)
	_escala_base = maxf(luz.texture_scale, 0.001)
	var cena := get_tree().current_scene
	if cena:
		_noite = cena.get_node_or_null("Noite")


func _sprite(mat: Material) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = Luz.textura_halo()
	s.material = mat
	add_child(s)
	return s


func _process(_dt: float) -> void:
	if not is_instance_valid(luz):
		queue_free()
		return
	ligada = luz.enabled and luz.is_visible_in_tree() and luz.energy > 0.001
	_nucleo.visible = ligada
	_nevoa.visible = ligada
	if not ligada:
		return
	# de dia (no fim do epílogo) quase não se vê brilho no ar
	var escuro := 1.0
	if _noite:
		escuro = clampf(1.0 - _noite.color.get_luminance() * 1.15, 0.12, 1.0)
	var a := forca * minf(luz.energy, 1.3) * escuro
	# miolo claro (#FFF0CC) e ar âmbar (#FFBB70), puxados para a cor da luz (a chama quente é mais laranja)
	var c := luz.color
	var miolo := MIOLO.lerp(Color(c.r, c.g, c.b), 0.25)
	var ar := AR.lerp(Color(c.r, c.g, c.b), 0.3)
	_nucleo.modulate = Color(miolo.r, miolo.g, miolo.b, a * 0.85)
	_nevoa.modulate = Color(ar.r, ar.g, ar.b, a * 0.32)
	var s := luz.texture_scale / _escala_base
	var px := Luz.textura_halo().get_width() / 2.0
	_nucleo.scale = Vector2.ONE * tamanho * 0.18 * s / px
	_nevoa.scale = Vector2(1.0, 0.8) * tamanho * s / px    # névoa 20% achatada, como o chão
	_nucleo.global_position = luz.global_position
	_nevoa.global_position = luz.global_position + Vector2(0, tamanho * 0.08)
