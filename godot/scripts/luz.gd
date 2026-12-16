class_name Luz
## Fábrica de luzes. Toda fonte de luz é um par:
## uma luz que ilumina o chão (camada 1) e projeta sombras nas paredes,
## e outra mais fraca, sem sombra, para quem está de pé (camada 2).

const COR_LAMPIAO := Color(1.0, 0.75, 0.44)
static var _radial: Texture2D
static var _cone: Texture2D


static func radial() -> Texture2D:
	if _radial == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		# miolo cheio como antes e borda longa, sem o "disco" (crítica de luz r1): 1 → 0,9 → 0,62 → 0,25 → 0
		g.add_point(0.3, Color(1, 1, 1, 0.9))
		g.add_point(0.6, Color(1, 1, 1, 0.62))
		g.add_point(0.85, Color(1, 1, 1, 0.25))
		var t := GradientTexture2D.new()
		t.gradient = g
		t.width = 512
		t.height = 512
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		_radial = t
	return _radial


## Cone com a ponta no centro da textura, abrindo para a direita (gire a luz para mirar).
static func cone(abertura := 0.3) -> Texture2D:
	if _cone == null:
		var n := 256
		var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
		var c := Vector2(n / 2.0, n / 2.0)
		for y in n:
			for x in n:
				var d := Vector2(x, y) - c
				var r := d.length() / (n / 2.0)
				var a := absf(d.angle())
				var v := 0.0
				if r < 1.0 and a < abertura:
					var borda := clampf((abertura - a) / 0.1, 0.0, 1.0)   # borda 25% mais macia (rodada 4)
					v = (1.0 - pow(r, 2.4)) * borda
				img.set_pixel(x, y, Color(1, 1, 1, v))
		_cone = ImageTexture.create_from_image(img)
	return _cone


static func par(pai: Node2D, raio: float, energia := 1.1, cor := COR_LAMPIAO, textura: Texture2D = null) -> Array[PointLight2D]:
	var tex := textura if textura else radial()
	var chao := PointLight2D.new()
	chao.name = "LuzChao"
	chao.texture = tex
	chao.color = cor
	chao.energy = energia
	chao.range_item_cull_mask = 1
	chao.shadow_enabled = true
	# borda bem macia e sombra que não chega ao preto: perto das coisas a luz é pontual e
	# os raios saem retos, então o que evita o "recorte" é a penumbra larga
	chao.shadow_filter = PointLight2D.SHADOW_FILTER_PCF13
	chao.shadow_filter_smooth = 6.0
	chao.shadow_color = Color(0.02, 0.02, 0.05, 0.8)
	var corpo := PointLight2D.new()
	corpo.name = "LuzCorpo"
	corpo.texture = tex
	corpo.color = cor
	corpo.energy = energia * 0.75
	corpo.range_item_cull_mask = 2
	for l in [chao, corpo]:
		pai.add_child(l)
	ajustar(chao, corpo, raio)
	return [chao, corpo]


static var _halo_tex: Texture2D


## Brilho no ar (camada sem a noite) que segue a luz. tamanho: raio da névoa em px do mundo.
static func halo(luz: PointLight2D, tamanho: float, forca := 0.5) -> void:
	var b := preload("res://scripts/brilho.gd").new()
	b.luz = luz
	b.tamanho = tamanho
	b.forca = forca
	luz.add_child(b)


## Miolo forte e cauda longa, para a borda nunca aparecer.
static func textura_halo() -> Texture2D:
	if _halo_tex == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		g.add_point(0.1, Color(1, 1, 1, 0.55))
		g.add_point(0.4, Color(1, 1, 1, 0.16))
		g.add_point(0.7, Color(1, 1, 1, 0.04))
		var t := GradientTexture2D.new()
		t.gradient = g
		t.width = 256
		t.height = 256
		t.fill = GradientTexture2D.FILL_RADIAL
		t.fill_from = Vector2(0.5, 0.5)
		t.fill_to = Vector2(1.0, 0.5)
		_halo_tex = t
	return _halo_tex


static func ajustar(chao: PointLight2D, corpo: PointLight2D, raio: float) -> void:
	# a cauda da textura vai 15% além do raio: a poça se desfaz em vez de terminar num disco
	var s := raio * 1.15 / 256.0
	chao.texture_scale = s
	corpo.texture_scale = s
