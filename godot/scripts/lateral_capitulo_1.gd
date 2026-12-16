extends Node2D
## Capítulo da Dona Espiral, de lado. A mesma história e as mesmas falas de capitulo.gd, numa rua só:
##   beco escuro (a leitora) · praça da fonte (gancho, Bergamota) · rua (barril, caixotes, toldo, Tique)
##   · canal (a ponte de reflexo é o único jeito de atravessar) · cais da biblioteca (gancho, a porta).
## As pegadas saem da porta da biblioteca, atravessam o canal onde a água brilha e terminam no beco.

const C1 := preload("res://scripts/capitulo.gd")
const Mariposa := preload("res://scripts/mariposa.gd")
const PEGADA := preload("res://assets/pecas/pegada.png")
const SOM_ACOLHER := preload("res://assets/sons/acolher.wav")
const TEX_GRUDENTA := preload("res://assets/pecas/sombra-grudenta.png")
const TEX_LEITORA := preload("res://assets/pecas/sombra-leitora.png")
const OBJETIVOS := ["Vá até a biblioteca, à direita, do outro lado do canal.",
	"Pendure o lampião num gancho e siga as pegadas no escuro.",
	"Volte com o lampião e acolha a sombra da leitora.",
	"Volte à porta da biblioteca.", ""]
const CANAL := Vector2(2900, 3420)       # de onde a onde vai a água
const PONTE_FOLGA := 0.35
const BERGAMOTA_X := 2700.0
const TORRE_X := 2210.0

var plataforma: Node                     # a cena, com as funções que montam a rua
var inicio := Vector2(1180, 0)
var etapa := 0
var brasas := 5
var escolha := ""
var mariposas := 0
var porta_x := 3985.0
var leitora_pos := Vector2(230, -12)
var gancho_praca: Node2D
var gancho_biblioteca: Node2D
var _pegadas: Array = []                 # [posição, pé direito?]
var _dicas := {}
var _respingos := 0
var _ponte: StaticBody2D
var _ponte_ate := -1.0
var _ponte_desde := -1.0
var _janela: Sprite2D
var _luz_janela: Array[PointLight2D] = []
var _lanterna: Node2D
var _espiral: Sprite2D
var _torre: Sprite2D
var _som_acolher: AudioStreamPlayer
var lume: CharacterBody2D
var hud: Control


## Monta a rua e o que é do capítulo. Chamado pela plataforma antes da Lume e deste nó entrarem na árvore.
func montar() -> void:
	_montar_rua()
	_montar_capitulo()


## A rua é a mesma em todos os capítulos (a cidade é uma só); muda o que cada capítulo põe nela.
func _montar_rua() -> void:
	var p = plataforma
	p.largura = 4400.0
	p.horizonte()
	# fachadas, da esquerda para a direita (o beco fica escuro: nenhum poste perto)
	p.peca("casa-pedra", Vector2(230, -26), 330.0, "cenario", false, Color(0.7, 0.72, 0.8))
	p.peca("casa-enxaimel", Vector2(610, -26), 400.0)
	p.peca("casa-pedra", Vector2(1560, -26), 330.0, "cenario", true)
	p.peca("casa-azul", Vector2(1900, -26), 420.0)
	_torre = p.peca("torre", Vector2(TORRE_X, -26), 720.0)
	p.peca("botica", Vector2(2600, -26), 430.0)     # perto do canal: a chama quente tem um caminho de verdade
	p.peca("casa-azul", Vector2(3610, -26), 420.0, "cenario", true)
	p.peca("biblioteca", Vector2(3980, -26), 440.0)
	p.peca("casa-enxaimel", Vector2(4290, -26), 400.0, "cenario", true)
	p.calcada(0, CANAL.x)           # no canal não há chão: a travessia é pela ponte de reflexo
	p.calcada(CANAL.y, 4400)
	p.chao(-200, CANAL.x)
	p.chao(CANAL.y, 4600)
	p.canal(CANAL.x, CANAL.y)
	p.solido(Rect2(-60, -1200, 60, 1200))          # fim do beco
	p.solido(Rect2(4400, -1200, 60, 1200))         # fim do cais
	# a praça: a fonte enche o lampião
	var fonte: Sprite2D = p.peca("fonte-lado", Vector2(1080, -6), 185.0)
	var ponto_fonte := Node2D.new()
	ponto_fonte.position = Vector2(1080, -40)
	ponto_fonte.add_to_group("fonte")
	p.add_child(ponto_fonte)
	fonte.light_mask = 1
	p.peca("banco", Vector2(1330, -2), 52.0, "mundo")
	p.poste(860)
	p.poste(1440)
	gancho_praca = p.gancho(1250)
	# a rua: barril e caixotes formam um degrau (o caixote pede as asas); o toldo segura por cima
	p.obstaculo("barril", Vector2(1988, 0), 72.0, 0.75)   # encostado nos caixotes: vão estreito prende a Lume
	p.obstaculo("caixotes", Vector2(2040, 0), 118.0, 0.85)
	p.obstaculo("barraca", Vector2(2390, 0), 150.0, 0.8, true)
	p.peca("carrinho", Vector2(1720, -2), 70.0, "mundo")
	p.poste(2330)
	p.poste(2840, 0.8)
	# o cais da biblioteca
	p.poste(3470, 0.8)
	# o lampião do cais também enche o lampião: sem ele, quem atravessa com pouco óleo não volta,
	# porque a ponte de reflexo só aparece com o facho e a fonte fica do outro lado
	var cais := Node2D.new()
	cais.position = Vector2(3470, -40)
	cais.add_to_group("fonte")
	cais.set_meta("aviso", "O lampião do cais enche o seu de novo.")
	p.add_child(cais)
	gancho_biblioteca = p.gancho(3700)
	p.peca("vasos", Vector2(4120, -2), 46.0, "mundo")
	# quem mora aqui
	p.moradora("bergamota", BERGAMOTA_X, 108.0)
	p.moradora("tique", 2260, 104.0)
	_espiral = p.moradora("espiral", porta_x + 30.0, 112.0)
	# a ponte de reflexo: só segura enquanto o facho estiver na água
	_ponte = p.solido(Rect2(CANAL.x - 4, 0, CANAL.y - CANAL.x + 8, 12), true)
	_ponte.get_child(0).disabled = true


func _montar_capitulo() -> void:
	var p = plataforma
	_espiral.visible = false                  # fica atrás da porta até a lembrança voltar
	# sombras: a grudenta na porta e as miúdas com os fragmentos da lembrança
	p.sombra("grudenta", Vector2(porta_x, -12), 70.0, -1, TEX_GRUDENTA)
	for i in 5:
		var x: float = [700.0, 1780.0, 2560.0, 3560.0, 4230.0][i]
		p.sombra("miuda", Vector2(x, -14), 58.0, i)
	# as pegadas: da porta, pela beira, através do canal, pela praça até o beco
	var x := porta_x - 30.0
	var k := 0
	while x > leitora_pos.x + 30.0:
		_pegadas.append([Vector2(x, 7.0 + (3.0 if k % 2 else -1.0)), k % 2 == 1])
		x -= 26.0
		k += 1


func _ready() -> void:
	add_to_group("capitulo")
	lume = plataforma.lume
	brasas = Progresso.brasas
	hud = plataforma.get_node("HUD/Painel")
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = m
	z_index = 2
	_som_acolher = AudioStreamPlayer.new()
	_som_acolher.stream = SOM_ACOLHER
	_som_acolher.bus = "Efeitos"
	_som_acolher.volume_db = -6.0
	_som_acolher.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_som_acolher)
	for n in ["espiral", "bergamota", "tique"]:
		plataforma.mundo.get_node(n).add_to_group("moradoras")
	_montar_janela()
	_ajuda.call_deferred()


func _ajuda() -> void:
	await get_tree().create_timer(0.3).timeout
	if Progresso.modo == "plataforma":
		hud.mostrar("Espaço: pular.  Shift ou pular no ar: asas.  Segure para planar.  Mouse ou Q: facho.  E: interagir.", 7.0)


## A janela da biblioteca e a lanterna de parede, apagadas até a escolha.
func _montar_janela() -> void:
	# a janela saliente dos livros, embaixo à esquerda da porta (medida no desenho da fachada)
	var r := Rect2(porta_x - 99, -165, 88, 76)
	_janela = Sprite2D.new()
	var brilho := GradientTexture2D.new()
	brilho.fill = GradientTexture2D.FILL_RADIAL
	brilho.fill_from = Vector2(0.5, 0.5)
	brilho.fill_to = Vector2(1.0, 0.5)
	brilho.width = 128
	brilho.height = 128
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(0.55, Color(1, 1, 1, 0.55))
	brilho.gradient = g
	_janela.texture = brilho
	_janela.position = r.get_center()
	_janela.scale = r.size * 1.5 / 128.0                # passa um pouco da moldura e some suave
	_janela.modulate = Color(1.0, 0.68, 0.3, 0.0)
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_janela.material = mat
	plataforma.cenario.add_child(_janela)
	var centro := Node2D.new()
	centro.position = r.get_center()
	plataforma.cenario.add_child(centro)
	_luz_janela = Luz.par(centro, 240.0, 0.0)
	for l in _luz_janela:
		l.shadow_enabled = false          # a sombra recortava a luz em quinas retas na fachada
	_lanterna = Node2D.new()
	_lanterna.position = Vector2(porta_x + 100, -158)       # a lanterna de parede à direita da porta
	plataforma.cenario.add_child(_lanterna)


func _process(dt: float) -> void:
	var p := lume.global_position
	if p.x > CANAL.x - 160 and p.x < CANAL.x + 20 or p.x > CANAL.y - 20 and p.x < CANAL.y + 160:
		dica("ponte", "A água brilha aqui. Mire o facho na água à frente: enquanto a luz estiver nela, a ponte de reflexo segura você.", 5.0)
	_ponte.get_child(0).set_deferred("disabled", not ponte_acesa())
	_passo(dt)
	queue_redraw()


## O que é só deste capítulo, a cada quadro.
func _passo(_dt: float) -> void:
	if etapa == 1 and lume.no_escuro() and absf(lume.global_position.x - leitora_pos.x) < 110.0:
		_surgir_leitora()


func objetivo() -> String:
	return OBJETIVOS[etapa]


func livre() -> bool:
	return not hud.ocupado()


func dica(chave: String, texto: String, tempo := 4.0) -> void:
	if _dicas.has(chave) or hud.ocupado():
		return
	_dicas[chave] = true
	hud.mostrar(texto, tempo)


## A ponte aparece inteira enquanto o facho bate em qualquer ponto dela (ou da água logo abaixo)
## e some um instante depois que a luz sai.
func ponte_acesa() -> bool:
	var agora := Time.get_ticks_msec() / 1000.0
	if lume.facho_ativo:
		for i in 16:
			var x := lerpf(CANAL.x, CANAL.y, (i + 0.5) / 16.0)
			if lume.facho_cobre(Vector2(x, -10)) or lume.facho_cobre(Vector2(x, 40)) or lume.facho_cobre(Vector2(x, 90)):
				if agora > _ponte_ate:
					_ponte_desde = agora
				_ponte_ate = agora + PONTE_FOLGA
				break
	return agora < _ponte_ate


## Caiu no canal?
func caiu(p: Vector2) -> bool:
	return p.y > 70.0


## Só guarda como "chão seguro" o que não é a ponte de reflexo.
func chao_seguro(p: Vector2) -> bool:
	return p.x < CANAL.x - 10.0 or p.x > CANAL.y + 10.0


func respingo() -> void:
	_respingos += 1
	hud.mostrar("Splash! A ponte de reflexo some quando a luz sai de cima." if _respingos < 3 else "Splash!", 3.0)


func interagir_perto(p: Vector2) -> void:
	for m in get_tree().get_nodes_in_group("moradoras"):
		if m.visible and m.global_position.distance_to(p) < 70.0:
			lume.erguer(0.9)
			_falar(m.name)
			return


func _falar(quem: String) -> void:
	if quem != "espiral":
		await hud.dizer(C1.FALAS[quem][0], C1.FALAS[quem][1])
		return
	if etapa != 3:
		await hud.dizer("Dona Espiral", ["Obrigada por ficar. Vou ler mais um pouco."])
		return
	await hud.dizer("Dona Espiral", C1.T_PORTA2)
	var k: int = await hud.dizer("Dona Espiral", ["Você gastaria uma Brasa para reacender a janela da biblioteca?"],
		["Acender (Lume esquece algo)", "Ficar com ela no escuro"])
	escolha = "acendeu" if k == 0 else "escuro"
	if escolha == "acendeu":
		brasas -= 1
	_acender_janela(escolha == "acendeu")
	await hud.dizer("Dona Espiral", C1.T_ACENDE if escolha == "acendeu" else C1.T_ESCURO)
	if escolha == "acendeu":
		hud.mostrar(tr("Lume esqueceu o cheiro da primeira chama que viu. Restam %d Brasas.") % brasas, 4.5)
	etapa = 4
	Progresso.brasas = brasas
	Progresso.escolhas["biblioteca"] = escolha
	Progresso.concluir(2)
	await get_tree().create_timer(4.2).timeout
	hud.fim("A biblioteca", [
		"A janela voltou a brilhar. Lume esqueceu uma lembrança." if escolha == "acendeu" else "A janela ficou escura, com uma luzinha só para a mesa.",
		tr("Mariposas acolhidas: %d   ·   Brasas: %d de 5") % [mariposas, brasas],
		"Na botica, alguém deixou o fogão esfriar."], "E ou Espaço para continuar")


func _acender_janela(forte: bool) -> void:
	var t := create_tween().set_parallel()
	t.tween_property(_janela, "modulate:a", 0.55 if forte else 0.16, 1.2)
	if forte:
		var par := Luz.par(_lanterna, 150.0, 0.0)
		Luz.halo(par[0], 80.0, 0.6)
		for l in par:
			l.shadow_enabled = false
			t.tween_property(l, "energy", 0.55 if l.name == "LuzChao" else 0.41, 1.2)
	for l in _luz_janela:
		t.tween_property(l, "energy", (1.1 if forte else 0.4) * (1.0 if l.name == "LuzChao" else 0.75), 1.2)
	if not forte:
		Luz.ajustar(_luz_janela[0], _luz_janela[1], 90.0)


func acolher(s: Node2D) -> void:
	var tipo: String = s.tipo
	var frag: int = s.frag
	lume.erguer(0.9)
	_som_acolher.pitch_scale = randf_range(0.97, 1.03)
	_som_acolher.play()
	var m := Mariposa.new()
	m.indice = mariposas
	mariposas += 1
	plataforma.mundo.add_child(m)
	m.global_position = s.global_position + Vector2(0, -30)
	s.queue_free()
	match tipo:
		"miuda":
			if frag >= 0 and frag < C1.FRAGS.size():
				hud.mostrar(C1.FRAGS[frag], 4.5)
		"grudenta":
			await hud.dizer("Dona Espiral (atrás da porta)", C1.T_PORTA)
			etapa = maxi(etapa, 1)
			hud.mostrar("Pendure o lampião num gancho e ande no escuro para ver as pegadas.", 5.0)
		"leitora":
			await hud.dizer("Lembrança", C1.T_MEMORIA)
			etapa = 3
			_espiral.visible = true
			hud.mostrar("A porta da biblioteca rangeu.", 3.5)


func _surgir_leitora() -> void:
	etapa = 2
	var s: Node2D = plataforma.sombra("leitora", leitora_pos, 92.0, -1, TEX_LEITORA)
	s.modulate.a = 0.0
	create_tween().tween_property(s, "modulate:a", 1.0, 1.2)
	hud.mostrar("As pegadas terminam numa sombra sentada, com um livro no colo.", 4.5)


# ---------- o que brilha por cima do escuro: pegadas e a ponte de reflexo ----------

## As pegadas vistas de lado: marcas achatadas no alto do paredão, só perto da Lume e no escuro.
func _desenhar_pegadas() -> void:
	var p := lume.global_position
	var e := 15.0 / PEGADA.get_height()
	for pg in _pegadas:
		var d: float = absf(p.x - pg[0].x)
		if d > 280.0:
			continue
		var pos: Vector2 = pg[0]
		var sobre_agua := pos.x > CANAL.x and pos.x < CANAL.y
		if sobre_agua:
			pos.y = 4.0                              # em cima da ponte que ainda não existe
		draw_set_transform(pos, -PI / 2, Vector2(e * 0.45, e))   # deitada: o pé aponta para a esquerda
		draw_texture(PEGADA, -PEGADA.get_size() / 2, Color(1, 1, 1, (1.0 - d / 280.0) * (0.55 if sobre_agua else 0.9)))
	draw_set_transform(Vector2.ZERO)


## Tábuas de luz azulada sobre a água, com corrimão, que se estendem quando a luz chega.
func _desenhar_ponte(t: float) -> void:
	var agora := Time.get_ticks_msec() / 1000.0
	var nasce := clampf((agora - _ponte_desde) / 0.35, 0.0, 1.0)
	var some := clampf((_ponte_ate - agora) / PONTE_FOLGA, 0.0, 1.0)
	var a := (0.55 + 0.45 * some) * (1.0 if some > 0.99 else 0.6 + 0.4 * sin(t * 40.0))
	var x0 := CANAL.x
	var largura := (CANAL.y - CANAL.x) * nasce
	# a ponte cresce a partir do lado em que a Lume está
	if lume.global_position.x > (CANAL.x + CANAL.y) / 2.0:
		x0 = CANAL.y - largura
	draw_rect(Rect2(x0, -4, largura, 16), Color(0.55, 0.7, 1.0, 0.14 * a))
	var x := x0 + 3.0
	var k := 0
	while x + 11.0 < x0 + largura:
		var brilho := 0.5 + 0.15 * sin(t * 3.0 + k * 0.8)
		draw_rect(Rect2(x, -1.0 + sin(k * 1.7), 11.0, 7.0), Color(0.82, 0.9, 1.0, brilho * a))
		draw_rect(Rect2(x, 6.0, 11.0, 2.0), Color(0.3, 0.42, 0.7, 0.35 * a))
		x += 14.0
		k += 1
	draw_line(Vector2(x0, -38), Vector2(x0 + largura, -38), Color(0.95, 0.98, 1.0, 0.8 * a), 2.5)
	var px := x0
	while px <= x0 + largura:
		draw_line(Vector2(px, -38), Vector2(px, 0), Color(0.95, 0.98, 1.0, 0.6 * a), 2.0)
		draw_circle(Vector2(px, -38), 3.0, Color(0.95, 0.98, 1.0, 0.9 * a))
		px += 52.0
	# o reflexo da ponte na água, mais fraco
	draw_rect(Rect2(x0, 98, largura, 5), Color(0.75, 0.85, 1.0, 0.22 * a))


func _draw() -> void:
	var t := Time.get_ticks_msec() / 1000.0
	if lume.no_escuro() and etapa < 3:
		_desenhar_pegadas()
	if lume.no_escuro():
		for s in get_tree().get_nodes_in_group("sombras"):
			draw_circle(s.global_position + Vector2(0, -30), 28.0, Color(0.63, 0.7, 1.0, 0.08))
	if ponte_acesa():
		_desenhar_ponte(t)
	else:
		# a água brilha onde a ponte pode nascer: pontinhos subindo
		for i in 7:
			var sx := CANAL.x + 30.0 + i * 70.0 + sin(t + i) * 6.0
			var sy := 92.0 - fmod(t * 18.0 + i * 13.0, 40.0)
			draw_rect(Rect2(sx, sy, 2, 2), Color(0.86, 0.92, 1.0, 0.25 + 0.2 * sin(t * 4.0 + i)))
