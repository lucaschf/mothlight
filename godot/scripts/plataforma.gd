extends Node2D
## Modo plataforma: a mesma história vista de lado. Esta cena monta a rua por código, a partir do que o
## capítulo pede (`montar()` do roteiro chama as funções daqui): chão, canal, fachadas, objetos em que
## se pode subir, postes, ganchos, moradoras e sombras. O chão fica em y = 0 e o que está acima é negativo.
## Rode `-- --plataforma` para jogar e `-- --plataforma --capitulo` para o roteiro automático.

const CENA_LUME := preload("res://scenes/lume.tscn")
const CENA_GANCHO := preload("res://scenes/gancho.tscn")
const CENA_SOMBRA := preload("res://scenes/sombra.tscn")
const ROTEIROS := {1: preload("res://scripts/lateral_capitulo_1.gd"), 2: preload("res://scripts/lateral_capitulo_2.gd"),
	3: preload("res://scripts/lateral_capitulo_3.gd"), 4: preload("res://scripts/lateral_capitulo_4.gd")}
const PECAS := "res://assets/pecas/"
const COR_POSTE := Color(1.0, 0.68, 0.38)
const MURO := preload("res://assets/pecas/beira-canal.png")
const MURO_ALTURA := 300.0        # a textura do paredão (904 px) cobre 300 px do mundo: a faixa de água fica abaixo da câmera

var largura := 4400.0
var lume: CharacterBody2D
var cap: Node2D
var _clima: Clima
var _demo_rodando := false
var _agua: Array[Polygon2D] = []
@onready var mundo: Node2D = $Mundo
@onready var cenario: Node2D = $Cenario
@onready var frente: Node2D = $Frente
@onready var fundo: Node2D = $Fundo


func _enter_tree() -> void:
	Progresso.preparar()


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	_demo_rodando = "--capitulo" in args or "--demo" in args or "--mapa" in args
	if _demo_rodando:
		for acao in InputMap.get_actions():
			if not str(acao).begins_with("ui_"):
				InputMap.action_erase_events(acao)
	lume = CENA_LUME.instantiate()
	lume.set_script(preload("res://scripts/lume_lateral.gd"))
	var forma := CapsuleShape2D.new()
	forma.radius = 13.0
	forma.height = 70.0
	var col: CollisionShape2D = lume.get_node("Colisao")
	col.shape = forma
	col.position = Vector2(0, -35)
	lume.name = "Lume"
	var roteiro: GDScript = ROTEIROS.get(Progresso.capitulo, ROTEIROS[1])
	cap = Node2D.new()
	cap.name = "Capitulo"
	cap.set_script(roteiro)
	cap.plataforma = self
	cap.montar()                    # o roteiro monta a rua e diz onde a Lume começa
	lume.position = cap.inicio
	mundo.add_child(lume)
	add_child(cap)
	var cam: Camera2D = lume.get_node("Camera")
	cam.position = Vector2(0, -90)
	cam.limit_left = 0
	cam.limit_right = int(largura)
	cam.limit_top = -900
	cam.limit_bottom = 200
	cam.drag_vertical_enabled = true
	cam.drag_top_margin = 0.25
	cam.drag_bottom_margin = 0.1
	_clima = Clima.new()
	add_child(_clima)
	add_child(preload("res://scripts/menu.gd").new())
	if "--mapa" in args:
		_demo_mapa()
	elif "--capitulo" in args:
		if Progresso.capitulo == 2:
			_demo_capitulo_2()
		elif Progresso.capitulo == 3:
			_demo_capitulo_3()
		elif Progresso.capitulo == 4:
			_demo_epilogo()
		else:
			_demo_capitulo_1()


func _process(dt: float) -> void:
	for a in _agua:
		a.texture_offset.x -= dt * 30.0


## Epílogo: a noite clareia e a chuva afina. forca 0 = como está, 1 = parou de chover e amanheceu.
func amanhecer(forca: float, tempo := 6.0) -> void:
	var noite := Color(0.15, 0.18, 0.31)
	var manha := Color(0.839, 0.863, 0.886)          # o mesmo #D6DCE2 da praça
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	t.tween_property($Noite, "color", noite.lerp(manha, forca), tempo)
	_clima.clarear(t, forca, tempo)
	for m in $LuzesFixas.get_children():
		for l in m.get_children():
			if l is PointLight2D:
				if not l.has_meta("energia_noite"):
					l.set_meta("energia_noite", l.energy)
				t.tween_property(l, "energy", lerpf(l.get_meta("energia_noite"), l.get_meta("energia_noite") * 0.22, forca), tempo)


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("recomecar") and not _demo_rodando:
		get_tree().reload_current_scene()


# ---------------- peças da rua ----------------

func _tex(nome: String) -> Texture2D:
	return load(PECAS + nome + ".png")


## Um bloco sólido (camada de física 1). `fino` = só segura de cima (dá para subir por baixo).
func solido(r: Rect2, fino := false) -> StaticBody2D:
	var c := StaticBody2D.new()
	c.collision_layer = 1
	var f := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = r.size
	f.shape = s
	f.position = r.get_center()
	f.one_way_collision = fino
	c.add_child(f)
	add_child(c)
	return c


## Chão de rua de x0 a x1: o paredão de pedra de frente, com as pedras de cima no nível y = 0.
func chao(x0: float, x1: float) -> void:
	var p := Polygon2D.new()
	p.polygon = PackedVector2Array([Vector2(x0, 0), Vector2(x1, 0), Vector2(x1, 700), Vector2(x0, 700)])
	p.texture = MURO
	p.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	var esc := MURO.get_height() / MURO_ALTURA
	p.texture_scale = Vector2(esc, esc)
	frente.add_child(p)
	solido(Rect2(x0, 0, x1 - x0, 700))


## Calçada do fundo, entre as fachadas e a beira: uma faixa escura de pedra.
func calcada(x0: float, x1: float) -> void:
	var p := Polygon2D.new()
	p.polygon = PackedVector2Array([Vector2(x0, -34), Vector2(x1, -34), Vector2(x1, 2), Vector2(x0, 2)])
	p.texture = _tex("chao-paralelepipedo")
	p.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	p.texture_scale = Vector2(6, 14)          # achatada: o calçamento visto quase de lado
	p.color = Color(0.72, 0.72, 0.76)
	cenario.add_child(p)


## Canal entre x0 e x1: o paredão do outro lado, mais escuro, e a água correndo a `nivel` abaixo da rua.
func canal(x0: float, x1: float, nivel := 95.0) -> void:
	var muro := Polygon2D.new()
	# o paredão do outro lado sobe até atrás das fachadas (o céu não aparece pelo vão) e some numa sombra
	# no alto, sem borda de cima: assim o vão não lê como chão
	muro.polygon = PackedVector2Array([Vector2(x0, -40), Vector2(x1, -40), Vector2(x1, 700), Vector2(x0, 700)])
	muro.texture = MURO
	muro.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	var esc := MURO.get_height() / (MURO_ALTURA * 0.8)
	muro.texture_scale = Vector2(esc, esc)
	muro.texture_offset = Vector2(0, 60)
	# o fundo do canal fica longe das luzes da rua: sem luz ele some no preto, então ignora as luzes
	# (a noite do CanvasModulate ainda escurece: a cor aqui é a de antes da noite)
	muro.color = Color(0.42, 0.47, 0.62)
	muro.material = _sem_luz()
	cenario.add_child(muro)
	var sombra_vao := Polygon2D.new()
	sombra_vao.polygon = PackedVector2Array([Vector2(x0, -40), Vector2(x1, -40), Vector2(x1, 80), Vector2(x0, 80)])
	var escuro := Color(0.03, 0.04, 0.07, 1.0)
	sombra_vao.vertex_colors = PackedColorArray([escuro, escuro, Color(escuro, 0.0), Color(escuro, 0.0)])
	cenario.add_child(sombra_vao)
	quina(x0, -1.0, nivel)
	quina(x1, 1.0, nivel)
	var agua := Polygon2D.new()
	agua.polygon = PackedVector2Array([Vector2(x0, nivel), Vector2(x1, nivel), Vector2(x1, 700), Vector2(x0, 700)])
	agua.texture = _tex("chao-agua")
	agua.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	agua.texture_scale = Vector2(5, 9)
	agua.color = Color(0.8, 1.0, 1.35)
	agua.material = _sem_luz()
	frente.add_child(agua)
	_agua.append(agua)
	var borda := Line2D.new()
	borda.points = PackedVector2Array([Vector2(x0, nivel), Vector2(x1, nivel)])
	borda.width = 2.0
	borda.default_color = Color(0.75, 0.85, 1.0, 0.35)
	frente.add_child(borda)


## A beira de pedra onde o chão acaba (no canal): uma coluna de blocos com cantos arredondados, para o
## paredão não terminar num corte reto no meio das pedras. `lado` = 1 se o chão fica à direita de x.
func quina(x: float, lado: float, ate: float) -> void:
	var alturas := [30.0, 38.0, 26.0, 34.0, 40.0, 28.0]
	var y := 0.0
	var i := 0
	while y < ate + 30.0:
		var h: float = 22.0 if i == 0 else alturas[i % alturas.size()]
		var w: float = 38.0 if i == 0 else (30.0 if i % 2 == 0 else 24.0)
		var sai: float = 5.0 if i == 0 else 0.0          # a pedra de cima sobra um pouco sobre o canal
		var x_fora := x - lado * sai
		var r := Rect2(minf(x_fora, x_fora + lado * w), y, w, h)
		var pedra := Polygon2D.new()
		pedra.polygon = _retangulo_redondo(r, 7.0 if i == 0 else 4.0)
		var tom := 0.4 if i == 0 else (0.32 if i % 2 == 0 else 0.28)
		pedra.color = Color(tom, tom + 0.03, tom + 0.09)
		frente.add_child(pedra)
		var contorno := Line2D.new()
		contorno.points = pedra.polygon
		contorno.closed = true
		contorno.width = 2.0
		contorno.default_color = Color(0.13, 0.13, 0.17)
		frente.add_child(contorno)
		if i == 0:                                     # luz da chuva no alto da pedra
			var brilho := Line2D.new()
			brilho.points = PackedVector2Array([Vector2(r.position.x + 7, r.position.y + 2.5), Vector2(r.end.x - 7, r.position.y + 2.5)])
			brilho.width = 2.0
			brilho.default_color = Color(0.7, 0.76, 0.88, 0.35)
			frente.add_child(brilho)
		y += h
		i += 1


func _retangulo_redondo(r: Rect2, raio: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var cantos := [[r.position + Vector2(raio, raio), PI], [Vector2(r.end.x - raio, r.position.y + raio), PI * 1.5],
		[r.end - Vector2(raio, raio), 0.0], [Vector2(r.position.x + raio, r.end.y - raio), PI * 0.5]]
	for c in cantos:
		for k in 5:
			var a: float = c[1] + k * PI / 8.0
			pts.append(c[0] + Vector2(cos(a), sin(a)) * raio)
	return pts


func _sem_luz() -> CanvasItemMaterial:
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	return m


## Uma peça desenhada com a base em `pe` e a altura pedida. `camada`: "fundo" (fachadas), "mundo" ou "frente".
func peca(nome: String, pe: Vector2, altura: float, camada := "cenario", espelhar := false, cor := Color.WHITE) -> Sprite2D:
	var s := Sprite2D.new()
	s.texture = _tex(nome)
	var e := altura / s.texture.get_height()
	s.scale = Vector2(-e if espelhar else e, e)
	s.offset = Vector2(0, -s.texture.get_height() / 2.0)
	s.position = pe
	s.modulate = cor
	{"cenario": cenario, "mundo": mundo, "frente": frente, "fundo": fundo}[camada].add_child(s)
	return s


## Objeto em que dá para subir: a peça e um bloco do tamanho dela (largura útil em `fator`).
func obstaculo(nome: String, pe: Vector2, altura: float, fator := 0.8, fino := false) -> Sprite2D:
	var s := peca(nome, pe, altura, "mundo")
	var w := s.texture.get_width() * absf(s.scale.x) * fator
	if fino:
		solido(Rect2(pe.x - w / 2.0, pe.y - altura, w, 10), true)
	else:
		solido(Rect2(pe.x - w / 2.0, pe.y - altura + 4, w, altura - 4))
	return s


## Poste aceso: a peça, um par de luzes na lanterna e o halo.
func poste(x: float, energia := 0.95) -> Node2D:
	var s := peca("poste-aceso", Vector2(x, -18), 235.0)
	var ponto := Node2D.new()
	ponto.position = Vector2(x, -18 - 235.0 * 0.86)
	$LuzesFixas.add_child(ponto)
	var luzes := Luz.par(ponto, 300.0, energia, COR_POSTE)
	for l in luzes:
		l.shadow_enabled = false
	Luz.halo(luzes[0], 70.0, 0.5)
	return s


## Beiral de madeira preso na fachada, de x0 a x1 na altura y: um abrigo da chuva (capítulo da botica).
func beiral(x0: float, x1: float, y: float) -> void:
	var b := Polygon2D.new()
	b.polygon = PackedVector2Array([Vector2(x0 - 12, y + 10), Vector2(x1 + 12, y + 10), Vector2(x1 + 6, y - 6), Vector2(x0 - 6, y - 6)])
	b.color = Color(0.46, 0.33, 0.24)
	frente.add_child(b)
	var borda := Line2D.new()
	borda.points = PackedVector2Array([Vector2(x0 - 12, y + 10), Vector2(x1 + 12, y + 10)])
	borda.width = 3.0
	borda.default_color = Color(0.26, 0.18, 0.13)
	frente.add_child(borda)
	for x in [x0 + 8.0, x1 - 8.0]:                   # mãos-francesas
		var m := Line2D.new()
		m.points = PackedVector2Array([Vector2(x, y + 10), Vector2(x + (14.0 if x < (x0 + x1) / 2.0 else -14.0), y + 34)])
		m.width = 4.0
		m.default_color = Color(0.3, 0.21, 0.15)
		cenario.add_child(m)


func gancho(x: float) -> Node2D:
	var g := CENA_GANCHO.instantiate()
	g.position = Vector2(x, -10)
	mundo.add_child(g)
	return g


## Uma moradora parada (Dona Espiral, Bergamota, Tique). O nome do nó é o que o roteiro usa.
func moradora(nome: String, x: float, altura := 110.0) -> Sprite2D:
	var s := peca(nome, Vector2(x, -2), altura, "mundo")
	s.name = nome
	s.light_mask = 2
	return s


func sombra(tipo: String, pe: Vector2, altura := 62.0, frag := -1, textura: Texture2D = null) -> Node2D:
	var s := CENA_SOMBRA.instantiate()
	s.tipo = tipo
	s.altura = altura
	s.frag = frag
	if textura:
		s.textura = textura
	s.position = pe
	s.vagar = Vector2(110, 12)          # de lado, a miúda passeia pela rua e flutua só um pouco
	mundo.add_child(s)
	return s


## Fundo em paralaxe: telhados e casas longe, mais escuros, andando mais devagar que a câmera.
func horizonte() -> void:
	# o céu: um painel no mundo (e não a cor de fundo da janela), para a noite escurecer e a manhã clarear junto
	var ceu := Polygon2D.new()
	ceu.polygon = PackedVector2Array([Vector2(-2000, -2400), Vector2(largura + 2000, -2400), Vector2(largura + 2000, 300), Vector2(-2000, 300)])
	ceu.vertex_colors = PackedColorArray([Color(0.46, 0.53, 0.7), Color(0.46, 0.53, 0.7), Color(0.78, 0.74, 0.72), Color(0.78, 0.74, 0.72)])
	var fixo := Parallax2D.new()
	fixo.scroll_scale = Vector2(0.0, 0.3)          # quase parado: está muito longe
	fixo.add_child(ceu)
	fundo.add_child(fixo)
	# telhados longe: escuros e azulados, com a base escondida atrás das casas de perto
	var longe := Parallax2D.new()
	longe.scroll_scale = Vector2(0.3, 1.0)
	longe.repeat_size = Vector2(2100, 0)
	longe.repeat_times = 4
	fundo.add_child(longe)
	var n := ["telhado-1", "telhado-2", "telhado-3", "telhado-4", "telhado-5", "telhado-6"]
	for i in 14:
		var s := Sprite2D.new()
		s.texture = _tex(n[i % n.size()])
		var e := (180.0 + (i * 37) % 80) / s.texture.get_height()
		s.scale = Vector2(e * (-1.0 if i % 2 else 1.0), e)
		s.offset = Vector2(0, -s.texture.get_height() / 2.0)
		s.position = Vector2(i * 150.0, -150.0 - (i * 53) % 50)
		s.modulate = Color(0.26, 0.3, 0.43)
		longe.add_child(s)
	# casas de perto: mais escuras que a rua e encostadas umas nas outras, sobre uma faixa de sombra,
	# para o céu não descer até o chão entre elas
	var perto := Parallax2D.new()
	perto.scroll_scale = Vector2(0.6, 1.0)
	perto.repeat_size = Vector2(2070, 0)
	perto.repeat_times = 4
	fundo.add_child(perto)
	var base := Polygon2D.new()
	base.polygon = PackedVector2Array([Vector2(-150, -170), Vector2(2220, -170), Vector2(2220, 40), Vector2(-150, 40)])
	base.color = Color(0.12, 0.13, 0.2)
	perto.add_child(base)
	var casas := ["casa-pedra", "casa-enxaimel", "casa-azul", "casa-pedra", "casa-enxaimel", "casa-azul", "casa-enxaimel", "casa-pedra", "casa-azul"]
	for i in casas.size():
		var s := Sprite2D.new()
		s.texture = _tex(casas[i])
		var e := (290.0 + (i * 41) % 70) / s.texture.get_height()
		s.scale = Vector2(e * (-1.0 if i % 3 == 1 else 1.0), e)
		s.offset = Vector2(0, -s.texture.get_height() / 2.0)
		s.position = Vector2(i * 230.0, -10.0)
		s.modulate = Color(0.36, 0.4, 0.55)
		perto.add_child(s)


# ---------------- roteiro automático ----------------

func _foto(nome: String) -> void:
	var pasta := OS.get_environment("FOTOS")
	if pasta == "":
		pasta = ProjectSettings.globalize_path("res://").path_join("../art/shots")
	DirAccess.make_dir_recursive_absolute(pasta)
	get_viewport().get_texture().get_image().save_png(pasta.path_join(nome + ".png"))
	print("foto ", nome, " lume=", lume.global_position.round(), " oleo=", snappedf(lume.oleo, 0.1))


## Anda até x (pulando quando bate em algo) e para.
func _andar_ate(x: float, tempo_max := 12.0) -> void:
	var t := 0.0
	var preso := 0.0
	while absf(lume.global_position.x - x) > 12.0 and t < tempo_max:
		lume.entrada_forcada = signf(x - lume.global_position.x)
		if lume.is_on_wall() and lume.is_on_floor():
			lume.pulo_forcado = true
			preso = 0.7
		lume.segura_forcado = preso > 0.0     # segura o pulo: soltar cedo encurta o salto
		if preso > 0.0:
			preso -= get_physics_process_delta_time()
			if not lume.is_on_floor() and lume.velocity.y > -80.0:
				lume.bater_asas()                  # no alto do pulo, as asas levam por cima
		await get_tree().physics_frame
		t += get_physics_process_delta_time()
	lume.entrada_forcada = 0.0
	lume.segura_forcado = false
	await get_tree().create_timer(0.35).timeout


func _demo_capitulo_1() -> void:
	var hud := $HUD/Painel
	var espera := func(s: float): await get_tree().create_timer(s).timeout
	var ler_tudo := func(foto: String):
		await espera.call(0.9)
		if foto != "":
			_foto(foto)
		while hud.em_dialogo() and not hud.tem_opcoes():
			hud.avancar()
			await espera.call(0.25)
	await espera.call(1.2)
	_foto("lado-inicio")
	# pulo e asas por cima do barril e dos caixotes
	await _andar_ate(1880.0)
	lume.pulo_forcado = true
	lume.entrada_forcada = 1.0
	await espera.call(0.3)
	_foto("lado-pulo")
	lume.bater_asas()
	await espera.call(0.15)
	_foto("lado-asas")
	lume.segura_forcado = true
	await espera.call(0.5)
	_foto("lado-planar")
	lume.segura_forcado = false
	await _andar_ate(2860.0, 20.0)
	print("rua: ", lume.global_position.round())
	# a ponte de reflexo: facho na água à frente, e atravessa
	lume.mira_forcada = Vector2(1, 0.45)
	await espera.call(0.4)
	_foto("lado-ponte")
	await _andar_ate(3480.0)
	lume.mira_forcada = Vector2.ZERO
	print("depois da ponte: ", lume.global_position.round(), " respingos ", cap._respingos)
	# a grudenta na porta da biblioteca
	await _andar_ate(cap.porta_x - 40.0)
	await espera.call(1.0)
	_foto("lado-acolher")
	while not hud.em_dialogo():
		await espera.call(0.2)
	await ler_tudo.call("lado-porta")
	print("etapa ", cap.etapa, " mariposas ", cap.mariposas)
	# pendurar o lampião e ver as pegadas descendo para o canal
	await _andar_ate(cap.gancho_biblioteca.position.x)
	lume.interagir()
	await espera.call(0.6)
	await _andar_ate(3460.0)
	await espera.call(0.6)
	_foto("lado-pegadas")
	await _andar_ate(cap.gancho_biblioteca.position.x)
	lume.interagir()
	await espera.call(0.6)
	# de volta pela ponte, mirando para a frente e para baixo
	lume.mira_forcada = Vector2(-1, 0.45)
	await _andar_ate(2840.0)
	lume.mira_forcada = Vector2.ZERO
	# pendura na praça e segue as pegadas até o beco
	await _andar_ate(cap.gancho_praca.position.x)
	lume.interagir()
	await espera.call(0.6)
	lume.oleo = 100.0
	await _andar_ate(cap.leitora_pos.x + 70.0, 20.0)
	await espera.call(1.6)
	_foto("lado-leitora")
	print("etapa ", cap.etapa)
	await _andar_ate(cap.gancho_praca.position.x, 20.0)
	lume.interagir()
	lume.oleo = 100.0
	await espera.call(0.6)
	await _andar_ate(cap.leitora_pos.x + 60.0, 20.0)
	await espera.call(4.5)
	_foto("lado-acolher-leitora")
	while not hud.em_dialogo():
		await espera.call(0.2)
	await ler_tudo.call("lado-lembranca")
	print("etapa ", cap.etapa, " mariposas ", cap.mariposas)
	# volta à biblioteca para a escolha
	lume.oleo = 100.0
	await _andar_ate(2860.0, 25.0)
	lume.mira_forcada = Vector2(1, 0.45)
	await _andar_ate(3480.0)
	lume.mira_forcada = Vector2.ZERO
	await _andar_ate(cap.porta_x - 10.0)
	lume.interagir()
	await ler_tudo.call("lado-espiral")
	await espera.call(1.5)
	_foto("lado-escolha")
	hud.avancar()
	await ler_tudo.call("")
	await espera.call(2.0)
	_foto("lado-janela")
	await espera.call(4.5)
	_foto("lado-fim")
	print("etapa ", cap.etapa, " escolha ", cap.escolha, " brasas ", cap.brasas)
	await espera.call(2.0)
	get_tree().quit()


## Joga o capítulo da botica de lado (rode com `-- --plataforma --cap2 --capitulo`).
func _demo_capitulo_2() -> void:
	var hud := $HUD/Painel
	var espera := func(s: float): await get_tree().create_timer(s).timeout
	var ler_tudo := func(foto: String):
		await espera.call(0.9)
		if foto != "":
			_foto(foto)
		while hud.em_dialogo() and not hud.tem_opcoes():
			hud.avancar()
			await espera.call(0.25)
	var berg_x: float = cap.BERGAMOTA_X
	await espera.call(1.0)
	# 1. a Bergamota pede as ervas
	await _andar_ate(berg_x - 40.0, 20.0)
	lume.interagir()
	await ler_tudo.call("lado2-bergamota")
	print("etapa ", cap.etapa)
	# 2. as três sombras das ervas (o roteiro leva a Lume até cada canto; o caminho a pé já foi testado)
	for i in 3:
		var alvo: Vector2 = cap.ERVAS[i] + Vector2(40, 12)
		lume.global_position = alvo
		lume.velocity = Vector2.ZERO
		lume.oleo = 100.0
		await espera.call(3.6)
		if i == 1:
			_foto("lado2-erva-toldo")
		while not hud.em_dialogo():
			await espera.call(0.2)
		await ler_tudo.call("lado2-erva-%d" % i if i != 1 else "")
	print("etapa ", cap.etapa, " ervas ", cap.ervas)
	# 3. de volta à Bergamota, que explica a chama quente
	lume.global_position = Vector2(berg_x - 40.0, 0)
	await espera.call(0.6)
	lume.interagir()
	await ler_tudo.call("")
	# 4. a chama da fonte e o caminho de abrigo em abrigo
	lume.global_position = Vector2(1080, 0)
	await espera.call(0.5)
	lume.interagir()
	await espera.call(0.5)
	print("chama ", lume.chama)
	await _andar_ate(1500.0)
	_foto("lado2-chuva")
	print("calor no meio do caminho ", snappedf(lume.calor, 0.01))
	await _andar_ate(1900.0)
	await espera.call(0.8)
	_foto("lado2-abrigo")
	await _andar_ate(2210.0)
	await espera.call(0.6)
	await _andar_ate(2390.0)
	await espera.call(0.6)
	print("calor antes do fogão ", snappedf(lume.calor, 0.01), " chama ", lume.chama)
	await _andar_ate(cap.FOGAO_X)
	await ler_tudo.call("lado2-fogao")
	await ler_tudo.call("")
	await espera.call(1.0)
	_foto("lado2-escolha")
	hud.avancar()
	await ler_tudo.call("")
	await espera.call(4.8)
	_foto("lado2-fim")
	print("etapa ", cap.etapa, " escolha ", cap.escolha, " brasas ", cap.brasas)
	await espera.call(1.5)
	get_tree().quit()


## Joga o capítulo da torre de lado (rode com `-- --plataforma --cap3 --capitulo`).
func _demo_capitulo_3() -> void:
	var hud := $HUD/Painel
	var espera := func(s: float): await get_tree().create_timer(s).timeout
	var ler_tudo := func(foto: String):
		await espera.call(0.9)
		if foto != "":
			_foto(foto)
		while hud.em_dialogo() and not hud.tem_opcoes():
			hud.avancar()
			await espera.call(0.25)
	await espera.call(1.0)
	await _andar_ate(2300.0, 20.0)
	lume.interagir()
	await ler_tudo.call("lado3-tique")
	print("etapa ", cap.etapa)
	# a subida de verdade: do toldo da barraca ao beiral da torre, e do beiral à varanda
	lume.global_position = Vector2(2400, -152)
	lume.velocity = Vector2.ZERO
	await espera.call(0.5)
	for alvo in [cap.DEGRAU, cap.VARANDA]:
		lume.entrada_forcada = -1.0
		lume.pulo_forcado = true
		lume.segura_forcado = true
		var t := 0.0
		while t < 1.2:
			await get_tree().physics_frame
			t += get_physics_process_delta_time()
			if t > 0.15 and lume.velocity.y > -60.0 and lume._asa_disponivel:
				lume.bater_asas()
			if lume.is_on_floor() and t > 0.2:
				break
			if lume.global_position.x < alvo.get_center().x:
				lume.entrada_forcada = 0.0
		lume.entrada_forcada = 0.0
		lume.segura_forcado = false
		await espera.call(0.4)
		print("subiu até ", lume.global_position.round(), " (", "ok" if absf(lume.global_position.y - alvo.position.y) < 4.0 else "não chegou", ")")
	_foto("lado3-varanda")
	if absf(lume.global_position.y - cap.VARANDA.position.y) > 4.0:
		lume.global_position = Vector2(2200, cap.VARANDA.position.y)
	var fotografou := false
	for i in 3:
		lume.oleo = 100.0
		while not cap._pendente:
			lume.mira_forcada = cap._centro - lume.facho.global_position
			await get_tree().physics_frame
			if i == 0 and not fotografou and cap._aceso > 0.99 and cap.minutos > cap.C3.INICIO + 20.0:
				fotografou = true
				_foto("lado3-relogio")
		lume.mira_forcada = Vector2.ZERO
		await espera.call(0.6)
		_foto("lado3-sino-%d" % i)
		lume.global_position = cap.SOMBRAS_HORA[i] + Vector2(45, 14)
		lume.velocity = Vector2.ZERO
		await espera.call(3.5)
		while not hud.em_dialogo():
			await espera.call(0.2)
		await ler_tudo.call("lado3-lembranca-%d" % i)
		print("horas ", cap.horas, " etapa ", cap.etapa)
		if i < 2:
			lume.global_position = Vector2(2200, cap.VARANDA.position.y)
			await espera.call(0.5)
	lume.global_position = Vector2(2300, 0)
	await espera.call(0.6)
	lume.interagir()
	await ler_tudo.call("lado3-segredo")
	await espera.call(1.0)
	_foto("lado3-escolha")
	hud.avancar()
	await ler_tudo.call("")
	await espera.call(4.8)
	_foto("lado3-fim")
	print("etapa ", cap.etapa, " escolha ", cap.escolha, " brasas ", cap.brasas)
	await espera.call(1.5)
	get_tree().quit()


## Joga o epílogo de lado (rode com `-- --plataforma --cap4 --capitulo`; `--brasas` ou `--misto` mudam as escolhas).
func _demo_epilogo() -> void:
	var hud := $HUD/Painel
	var espera := func(s: float): await get_tree().create_timer(s).timeout
	var ler_tudo := func(foto: String):
		await espera.call(0.9)
		if foto != "":
			_foto(foto)
		while hud.em_dialogo() and not hud.tem_opcoes():
			hud.avancar()
			await espera.call(0.25)
	var args := OS.get_cmdline_user_args()
	var sufixo := "-brasas" if "--brasas" in args else ("-misto" if "--misto" in args else "")
	var espiral: Node2D = mundo.get_node("espiral")
	await espera.call(1.0)
	_foto("lado4-inicio" + sufixo)
	# atravessa a rua e o canal até a biblioteca
	await _andar_ate(2860.0, 25.0)
	lume.mira_forcada = Vector2(1, 0.45)
	await _andar_ate(3480.0)
	lume.mira_forcada = Vector2.ZERO
	await _andar_ate(espiral.position.x - 40.0)
	lume.interagir()
	await ler_tudo.call("lado4-espiral" + sufixo)
	print("etapa ", cap.etapa, " juntos ", cap.juntos, " tempo ", cap._sombra.tempo_proprio)
	await _andar_ate(cap.SOMBRA_X + 70.0)
	await espera.call(2.5)
	_foto("lado4-sombra" + sufixo)
	var t := 0.0
	while cap.etapa < 2 and t < 15.0:
		await espera.call(0.25)
		t += 0.25
		if hud.em_dialogo():
			await ler_tudo.call("")
	print("acolheu em ", t, " s, etapa ", cap.etapa)
	await espera.call(6.5)
	_foto("lado4-manha" + sufixo)
	await _andar_ate(espiral.position.x - 40.0)
	lume.interagir()
	await ler_tudo.call("lado4-final" + sufixo)
	await espera.call(3.5)
	_foto("lado4-fim" + sufixo)
	print("etapa ", cap.etapa, " brasas ", cap.brasas)
	get_tree().quit()


## A rua de ponta a ponta, em fotos (rode com `-- --plataforma --mapa`): mapa-lado-*.png
func _demo_mapa() -> void:
	var espera := func(t: float): await get_tree().create_timer(t).timeout
	$HUD.visible = false
	lume.set_physics_process(false)          # a Lume só segura a câmera: não cai no canal
	lume.visible = false
	await espera.call(0.5)
	var i := 0
	for x in range(300, int(largura), 600):
		lume.global_position = Vector2(x, -2)
		lume.velocity = Vector2.ZERO
		await espera.call(1.2)
		_foto("mapa-lado-%02d" % i)
		i += 1
	get_tree().quit()
