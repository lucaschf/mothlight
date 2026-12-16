extends Node2D
## Praça da fonte: chuva, recomeçar e um modo de demonstração (rode com `-- --demo`).

@onready var lume: CharacterBody2D = $Mundo/Lume
var _gotas: CPUParticles2D
var _som_chuva: AudioStreamPlayer
var _vinheta: TextureRect
const VINHETA_NOITE := 0.4    # cantos com ~22% de escuro (crítica de luz r1: deixar ver bancos e bordas)
var _demo_rodando := false


## Antes dos filhos ficarem prontos: nos capítulos 2, 3 e no epílogo o nó Capitulo troca de roteiro.
func _enter_tree() -> void:
	Progresso.preparar()
	if Progresso.capitulo == 2:
		$Capitulo.set_script(preload("res://scripts/capitulo_2.gd"))
	elif Progresso.capitulo == 3:
		$Capitulo.set_script(preload("res://scripts/capitulo_3.gd"))
	elif Progresso.capitulo == 4:
		$Capitulo.set_script(preload("res://scripts/epilogo.gd"))


func _ready() -> void:
	$Fonte.add_to_group("fonte")
	for p in $Pocas.get_children():
		p.add_to_group("pocas")
	_criar_chuva()
	_criar_vinheta()
	_criar_agua()
	add_child(preload("res://scripts/menu.gd").new())
	if preload("res://scripts/toque.gd").precisa():
		var camada_toque := CanvasLayer.new()
		camada_toque.layer = 20
		camada_toque.add_child(preload("res://scripts/toque.gd").new())
		add_child(camada_toque)
	var cam: Camera2D = lume.get_node("Camera")
	var tam: Vector2 = get_meta("tamanho", Vector2(2040, 1148))
	cam.limit_right = int(tam.x)
	cam.limit_bottom = int(tam.y)
	var args := OS.get_cmdline_user_args()
	if "--4k" in args:
		get_window().size = Vector2i(3840, 2160)
	_demo_rodando = "--demo" in args or "--capitulo" in args or "--anim" in args or "--mapa" in args or "--toque" in args
	if _demo_rodando:
		# na demonstração, teclado, mouse e controle de verdade não fazem nada: só o roteiro mexe na Lume
		for acao in InputMap.get_actions():
			if not str(acao).begins_with("ui_"):
				InputMap.action_erase_events(acao)
	if "--demo" in args:
		_demo()
	elif "--capitulo" in args:
		if Progresso.capitulo == 2:
			_demo_capitulo_2()
		elif Progresso.capitulo == 3:
			_demo_capitulo_3()
		elif Progresso.capitulo == 4:
			_demo_epilogo()
		else:
			_demo_capitulo()
	elif "--anim" in args:
		_demo_anim()
	elif "--mapa" in args:
		_demo_mapa()
	elif "--toque" in args:
		_demo_toque()


func _process(dt: float) -> void:
	# a água do canal corre devagar para o leste
	$Chao/Agua.texture_offset.x -= dt * 22.0
	_acender_chuva()


## Passa para o shader da chuva onde estão as luzes acesas na tela (chuva.gdshader).
func _acender_chuva() -> void:
	var mat := _gotas.material as ShaderMaterial
	var tela := get_viewport().get_visible_rect().size
	var zoom := get_viewport().get_canvas_transform().get_scale().y
	var pontos := PackedVector2Array()
	for b in get_tree().get_nodes_in_group("brilho"):
		if not b.ligada or pontos.size() >= 16:
			continue
		var p: Vector2 = b.luz.get_global_transform_with_canvas().origin / tela
		if p.x > -0.3 and p.x < 1.3 and p.y > -0.3 and p.y < 1.3:
			pontos.append(p)
	var quantas := pontos.size()
	pontos.resize(16)              # o uniform do shader tem tamanho fixo
	mat.set_shader_parameter("luzes", pontos)
	mat.set_shader_parameter("quantas", quantas)
	mat.set_shader_parameter("aspecto", tela.x / tela.y)
	mat.set_shader_parameter("raio", 220.0 * zoom / tela.y)   # 220 px do mundo (a borda é suave: acende de fato uns 140)


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("recomecar") and not _demo_rodando:
		get_tree().reload_current_scene()


## Água do canal com ondulação que reflete as luzes (agua.gdshader).
func _criar_agua() -> void:
	var ruido := FastNoiseLite.new()
	ruido.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	ruido.frequency = 0.012
	ruido.fractal_octaves = 3
	var ondas := NoiseTexture2D.new()
	ondas.width = 256
	ondas.height = 256
	ondas.seamless = true
	ondas.as_normal_map = true
	ondas.bump_strength = 6.0
	ondas.generate_mipmaps = true
	ondas.noise = ruido
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://scripts/agua.gdshader")
	mat.set_shader_parameter("ondas", ondas)
	$Chao/Agua.material = mat


## Cantos da tela um pouco mais escuros: puxa o olho para a Lume e dá fundo à cena.
func _criar_vinheta() -> void:
	var camada := CanvasLayer.new()
	camada.layer = 5
	var v := TextureRect.new()
	v.texture = preload("res://assets/pecas/vinheta.png")
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	v.stretch_mode = TextureRect.STRETCH_SCALE
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.modulate.a = VINHETA_NOITE
	_vinheta = v
	camada.add_child(v)
	add_child(camada)


func _criar_chuva() -> void:
	var camada := CanvasLayer.new()
	camada.layer = 5
	camada.process_mode = Node.PROCESS_MODE_ALWAYS   # a chuva continua durante os diálogos
	add_child(camada)
	var img := Image.create(2, 16, false, Image.FORMAT_RGBA8)
	for y in 16:
		img.set_pixel(0, y, Color(0.8, 0.86, 1.0, 0.1 + 0.4 * y / 16.0))
		img.set_pixel(1, y, Color(0.8, 0.86, 1.0, 0.05 + 0.2 * y / 16.0))
	var p := CPUParticles2D.new()
	p.texture = ImageTexture.create_from_image(img)
	p.amount = 400
	p.lifetime = 0.9
	p.preprocess = 1.0
	p.position = Vector2(960, -20)          # cobre telas largas (21:9 e 32:9): a área visível cresce para os lados
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(1000, 10)
	p.direction = Vector2(-0.12, 1)
	p.spread = 2.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = 620.0
	p.initial_velocity_max = 760.0
	p.particle_flag_align_y = true
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://scripts/chuva.gdshader")
	p.material = mat
	camada.add_child(p)
	_gotas = p
	# som da chuva em loop; continua durante os diálogos, junto com as gotas
	var som := AudioStreamPlayer.new()
	var chuva: AudioStreamWAV = load("res://assets/sons/chuva.wav")
	chuva.loop_mode = AudioStreamWAV.LOOP_FORWARD
	chuva.loop_begin = 0
	chuva.loop_end = int(chuva.get_length() * chuva.mix_rate)
	som.stream = chuva
	som.volume_db = -15.0
	som.bus = "Ambiente"
	som.autoplay = true
	camada.add_child(som)
	_som_chuva = som


## Epílogo: a noite clareia e a chuva afina. forca 0 = como está, 1 = parou de chover e amanheceu.
func amanhecer(forca: float, tempo := 6.0) -> void:
	var noite := Color(0.15, 0.18, 0.31)
	var manha := Color(0.839, 0.863, 0.886)          # #D6DCE2: manhã nublada e fria, clara de verdade (crítica de luz r1)
	var t := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	t.tween_property($Noite, "color", noite.lerp(manha, forca), tempo)
	t.tween_property(_gotas, "modulate:a", maxf(0.0, 1.0 - forca), tempo)   # CPUParticles2D não tem amount_ratio
	t.tween_property(_som_chuva, "volume_db", lerpf(-15.0, -60.0, forca), tempo)
	t.tween_property(_vinheta, "modulate:a", lerpf(VINHETA_NOITE, 0.06, forca), tempo)
	# de dia as lâmpadas da rua quase não aparecem
	for m in $LuzesFixas.get_children():
		for l in m.get_children():
			if l is PointLight2D:
				if not l.has_meta("energia_noite"):
					l.set_meta("energia_noite", l.energy)
				t.tween_property(l, "energy", lerpf(l.get_meta("energia_noite"), l.get_meta("energia_noite") * 0.22, forca), tempo)


## Roteiro automático para gravar e conferir o jogo sem teclado.
func _demo() -> void:
	var espera := func(s: float): await get_tree().create_timer(s).timeout
	await espera.call(1.0)
	_foto("godot-praca")
	var menu := get_tree().get_first_node_in_group("menu")
	menu.abrir()
	await espera.call(0.3)
	_foto("godot-menu")
	# navegação pelo teclado: desce até o volume geral, abaixa e devolve (não muda o que está salvo)
	var apertar := func(acao: String):
		var ev := InputEventAction.new()
		ev.action = acao
		ev.pressed = true
		Input.parse_input_event(ev)
		await espera.call(0.12)
	var antes: float = Opcoes.volumes["geral"]
	for i in 3:
		await apertar.call("ui_down")
	await apertar.call("ui_left")
	print("menu: linha ", menu._sel, " volume ", antes, " -> ", Opcoes.volumes["geral"])
	_foto("godot-menu-nav")
	await apertar.call("ui_right")
	await apertar.call("ui_cancel")
	print("menu: fechou ", not menu.visible, " volume ", Opcoes.volumes["geral"])
	lume.global_position = Vector2(1100, 1820)
	Input.action_press("direita")
	await espera.call(0.8)
	Input.action_release("direita")
	Input.action_press("asas")
	await espera.call(0.05)
	Input.action_release("asas")
	await espera.call(0.6)
	_foto("godot-inicio")
	# facho na direção da fonte: a fonte projeta sombra no chão
	lume.global_position = Vector2(1330, 1760)
	lume.mira_forcada = Vector2(-1, -0.5)
	await espera.call(1.6)
	_foto("godot-facho")
	lume.mira_forcada = Vector2.ZERO
	await espera.call(0.3)
	_foto("godot-facho-off")
	# rua do norte, biblioteca e canal
	lume.global_position = Vector2(820, 860)
	await espera.call(1.2)
	_foto("godot-rua")
	lume.global_position = Vector2(585, 1100)
	await espera.call(1.0)
	_foto("godot-ponte")
	lume.global_position = Vector2(2150, 1975)
	await espera.call(1.0)
	_foto("godot-torre")
	# pendura no gancho e anda no escuro
	var berg: Node2D = $Mundo.get_node("bergamota")
	lume.global_position = berg.global_position + Vector2(-45, 15)
	await espera.call(0.6)
	_foto("godot-tecla-falar")
	lume.global_position = Vector2(1035, 1890)
	await espera.call(0.4)
	_foto("godot-tecla-gancho")
	lume.interagir()
	await espera.call(0.8)
	_foto("godot-gancho")
	Input.action_press("esquerda")
	await espera.call(1.6)
	Input.action_release("esquerda")
	await espera.call(1.0)
	_foto("godot-escuro")
	get_tree().quit()


## Joga o capítulo da Dona Espiral do começo ao fim, tirando fotos de cada passo.
func _demo_capitulo() -> void:
	var cap := $Capitulo
	var hud := $HUD/Painel
	var espera := func(s: float): await get_tree().create_timer(s).timeout
	var apertar := func(acao: String):
		Input.action_press(acao)
		await get_tree().process_frame
		await get_tree().process_frame
		Input.action_release(acao)
	var ler_tudo := func(foto: String):
		await espera.call(0.9)
		if foto != "":
			_foto(foto)
		while hud.em_dialogo() and not hud.tem_opcoes():
			hud.avancar()
			await espera.call(0.25)
	var ir := func(p: Vector2):
		lume.global_position = p
		lume._segura = p
	await espera.call(1.0)
	# 1. acolher a grudenta na porta da biblioteca
	ir.call(Vector2(600, 760))
	await espera.call(1.6)
	_foto("cap-acolher")
	while not hud.em_dialogo():
		await espera.call(0.2)
	await ler_tudo.call("cap-porta")
	print("etapa ", cap.etapa, " mariposas ", cap.mariposas)
	# 2. pendurar o lampião no gancho da rua e ver as pegadas
	ir.call(Vector2(565, 800))
	await espera.call(0.3)
	lume.interagir()
	ir.call(Vector2(960, 885))
	await espera.call(1.2)
	_foto("cap-pegadas")
	# 3. pegar o lampião e atravessar pela ponte de reflexo
	ir.call(Vector2(565, 800))
	await espera.call(0.3)
	lume.interagir()
	ir.call(Vector2(1155, 975))
	lume.mira_forcada = Vector2(0, 1)
	Input.action_press("baixo")
	await espera.call(0.9)
	_foto("cap-reflexo")
	await espera.call(1.2)
	Input.action_release("baixo")
	print("depois da ponte: ", lume.global_position.round())
	# e de volta para o norte, mirando para a frente (era aqui que a Lume caía)
	lume.mira_forcada = Vector2(0, -1)
	Input.action_press("cima")
	await espera.call(0.8)
	_foto("cap-reflexo-norte")
	await espera.call(1.3)
	Input.action_release("cima")
	print("ponte para o norte: ", lume.global_position.round(), " respingos ", cap._respingos)
	lume.mira_forcada = Vector2.ZERO
	# 4. pendurar no gancho da praça e seguir as pegadas até a leitora
	ir.call(Vector2(1025, 1890))
	await espera.call(0.3)
	lume.interagir()
	ir.call(Vector2(700, 1540))
	await espera.call(1.0)
	ir.call(Vector2(640, 1580))
	await espera.call(1.5)
	_foto("cap-leitora")
	print("etapa ", cap.etapa)
	# 5. voltar com o lampião e acolher a leitora
	ir.call(Vector2(1025, 1890))
	await espera.call(0.3)
	lume.interagir()
	lume.oleo = 100.0
	ir.call(Vector2(640, 1620))
	await espera.call(3.0)
	_foto("cap-acolher-leitora")
	while not hud.em_dialogo():
		await espera.call(0.2)
	await ler_tudo.call("cap-lembranca")
	print("etapa ", cap.etapa, " mariposas ", cap.mariposas)
	# 6. a escolha da Brasa
	ir.call(Vector2(680, 745))
	await espera.call(0.5)
	lume.interagir()
	await ler_tudo.call("cap-espiral")
	await espera.call(2.0)
	_foto("cap-escolha")
	hud.avancar()
	await ler_tudo.call("")
	await espera.call(1.6)
	_foto("cap-janela")
	await espera.call(4.5)
	_foto("cap-fim")
	print("etapa ", cap.etapa, " escolha ", cap.escolha, " brasas ", cap.brasas)
	await espera.call(4.0)   # deixa o painel do fim na tela um pouco antes de fechar
	get_tree().quit()


## Joga o capítulo da Bergamota do começo ao fim (rode com `-- --cap2 --capitulo`).
func _demo_capitulo_2() -> void:
	var cap := $Capitulo
	var hud := $HUD/Painel
	var berg: Node2D = $Mundo.get_node("bergamota")
	var espera := func(s: float): await get_tree().create_timer(s).timeout
	var ler_tudo := func(foto: String):
		await espera.call(0.9)
		if foto != "":
			_foto(foto)
		while hud.em_dialogo() and not hud.tem_opcoes():
			hud.avancar()
			await espera.call(0.25)
	var ir := func(p: Vector2):
		lume.global_position = p
		lume._segura = p
		lume._vel_base = Vector2.ZERO
	var falar_berg := func(foto: String):
		ir.call(berg.global_position + Vector2(-50, 16))
		await espera.call(0.4)
		lume.interagir()
		await ler_tudo.call(foto)
	await espera.call(1.0)
	await falar_berg.call("cap2-bergamota")
	print("etapa ", cap.etapa)
	for i in 3:
		ir.call(get_node("Erva%d" % i).global_position + Vector2(-46, 10))
		var t := 0.0
		while cap.ervas <= i and t < 8.0:
			await espera.call(0.2)
			t += 0.2
			if i == 0 and is_equal_approx(t, 1.2):
				_foto("cap2-erva")
		await ler_tudo.call("cap2-lembranca" if i == 0 else "")
	print("etapa ", cap.etapa, " ervas ", cap.ervas)
	await falar_berg.call("")
	# a chama quente: pegar na fonte, esfriar na chuva, recuperar na barraca, acender o fogão
	ir.call($Fonte.global_position + Vector2(0, 150))
	await espera.call(0.8)
	_foto("cap2-fonte")
	lume.interagir()
	await espera.call(0.5)
	print("chama ", lume.chama)
	ir.call(Vector2(1460, 1720))
	await espera.call(2.0)
	_foto("cap2-chuva")
	print("calor na chuva ", snappedf(lume.calor, 0.01))
	ir.call($Abrigo0.global_position + Vector2(0, 30))
	await espera.call(1.5)
	_foto("cap2-abrigo")
	print("calor no abrigo ", snappedf(lume.calor, 0.01))
	ir.call($Fogao.global_position + Vector2(60, 10))
	await espera.call(0.3)
	while not hud.em_dialogo():
		await espera.call(0.2)
	await ler_tudo.call("cap2-fogao")
	print("etapa ", cap.etapa)
	await espera.call(1.0)
	hud._sel = 1
	await espera.call(0.6)
	_foto("cap2-escolha")
	hud.avancar()
	await ler_tudo.call("")
	await espera.call(5.0)
	_foto("cap2-fim")
	print("etapa ", cap.etapa, " escolha ", cap.escolha, " brasas ", cap.brasas)
	get_tree().quit()


## Joga o capítulo da Tique do começo ao fim (rode com `-- --cap3 --capitulo`).
func _demo_capitulo_3() -> void:
	var cap := $Capitulo
	var hud := $HUD/Painel
	var tique: Node2D = $Mundo.get_node("tique")
	var espera := func(s: float): await get_tree().create_timer(s).timeout
	var ler_tudo := func(foto: String):
		await espera.call(0.9)
		if foto != "":
			_foto(foto)
		while hud.em_dialogo() and not hud.tem_opcoes():
			hud.avancar()
			await espera.call(0.25)
	var ir := func(p: Vector2):
		lume.global_position = p
		lume._segura = p
		lume._vel_base = Vector2.ZERO
	var falar_tique := func(foto: String):
		ir.call(tique.global_position + Vector2(-60, 14))
		await espera.call(0.4)
		lume.interagir()
		await ler_tudo.call(foto)
	await espera.call(1.0)
	_foto("cap3-inicio")
	await falar_tique.call("cap3-tique")
	print("etapa ", cap.etapa)
	for i in 3:
		ir.call(tique.global_position + Vector2(-110, 14))
		await espera.call(0.5)
		lume.mira_forcada = (cap._centro - lume.facho.global_position).normalized()
		var t := 0.0
		while not cap._pendente and t < 12.0:
			await espera.call(0.2)
			t += 0.2
			if i == 0 and is_equal_approx(t, 3.0):
				_foto("cap3-facho")
		lume.mira_forcada = Vector2.ZERO
		print("hora ", i, " minutos ", int(cap.minutos), " pendente ", cap._pendente, " oleo ", int(lume.oleo))
		if i == 0:
			await espera.call(0.6)
			_foto("cap3-sino")
		ir.call(get_node("Erva%d" % i).global_position + Vector2(-46, 10))
		t = 0.0
		while cap.horas <= i and t < 8.0:
			await espera.call(0.2)
			t += 0.2
		await ler_tudo.call("cap3-lembranca" if i == 0 else "")
		lume.oleo = 100.0
	print("etapa ", cap.etapa, " horas ", cap.horas)
	await falar_tique.call("cap3-segredo")
	await espera.call(1.0)
	hud._sel = 1
	await espera.call(0.6)
	_foto("cap3-escolha")
	hud.avancar()
	await ler_tudo.call("")
	await espera.call(5.0)
	_foto("cap3-fim")
	print("etapa ", cap.etapa, " escolha ", cap.escolha, " brasas ", cap.brasas)
	get_tree().quit()


## Joga o epílogo do começo ao fim (rode com `-- --cap4 --capitulo`; `--brasas` ou `--misto` mudam o final).
func _demo_epilogo() -> void:
	var cap := $Capitulo
	var hud := $HUD/Painel
	var espiral: Node2D = $Mundo.get_node("espiral")
	var espera := func(s: float): await get_tree().create_timer(s).timeout
	var ler_tudo := func(foto: String):
		await espera.call(0.9)
		if foto != "":
			_foto(foto)
		while hud.em_dialogo() and not hud.tem_opcoes():
			hud.avancar()
			await espera.call(0.25)
	var ir := func(p: Vector2):
		lume.global_position = p
		lume._segura = p
		lume._vel_base = Vector2.ZERO
	var sufixo := "-brasas" if "--brasas" in OS.get_cmdline_user_args() else ("-misto" if "--misto" in OS.get_cmdline_user_args() else "")
	await espera.call(1.0)
	_foto("epi-inicio" + sufixo)
	ir.call(espiral.global_position + Vector2(-20, 40))
	await espera.call(0.4)
	lume.interagir()
	await ler_tudo.call("epi-espiral" + sufixo)
	print("etapa ", cap.etapa, " juntos ", cap.juntos, " tempo ", cap._sombra.tempo_proprio)
	ir.call(cap.SOMBRA_POS + Vector2(-40, 60))
	await espera.call(2.5)
	_foto("epi-sombra" + sufixo)
	var t := 0.0
	while cap.etapa < 2 and t < 15.0:
		await espera.call(0.25)
		t += 0.25
		if hud.em_dialogo():
			await ler_tudo.call("")
	print("acolheu em ", t, " s, etapa ", cap.etapa)
	await espera.call(6.0)
	_foto("epi-manha" + sufixo)
	ir.call(espiral.global_position + Vector2(-20, 40))
	await espera.call(0.4)
	lume.interagir()
	await ler_tudo.call("epi-final" + sufixo)
	await espera.call(4.0)
	_foto("epi-fim" + sufixo)
	print("etapa ", cap.etapa, " brasas ", cap.brasas)
	get_tree().quit()


## A praça inteira de uma vez, à noite e com luz de dia (para achar emendas): art/shots/mapa-*.png
func _demo_mapa() -> void:
	var espera := func(s: float): await get_tree().create_timer(s).timeout
	var cam: Camera2D = lume.get_node("Camera")
	var tam: Vector2 = get_meta("tamanho", Vector2(2400, 2000))
	cam.limit_right = 100000
	cam.limit_bottom = 100000
	cam.limit_left = -100000
	cam.limit_top = -100000
	cam.position_smoothing_enabled = false
	for c in $Fundo.get_children():     # no mapa inteiro o fundo fica onde foi montado
		c.set_process(false)
		c.position = Vector2.ZERO
	var vis := get_viewport().get_visible_rect().size
	cam.zoom = Vector2.ONE * minf(vis.x / tam.x, vis.y / tam.y)
	lume.global_position = tam / 2
	await espera.call(1.0)
	_foto("mapa-noite")
	$Noite.color = Color(1, 1, 1)
	await espera.call(0.5)
	_foto("mapa-dia")
	# recortes de perto, de dia
	cam.zoom = Vector2(1, 1)
	for p in [Vector2(480, 520), Vector2(1440, 520), Vector2(2000, 560), Vector2(1200, 1000), Vector2(480, 1500), Vector2(1900, 1650)]:
		lume.global_position = p
		await espera.call(0.4)
		_foto("mapa-perto-%d-%d" % [p.x, p.y])
	# de noite, como no jogo: a Lume tenta subir no vão entre as casas e o fundo anda em parallax
	$Noite.color = Color(0.15, 0.18, 0.31)
	cam.limit_left = 0
	cam.limit_top = 0
	for c in $Fundo.get_children():
		c.set_process(true)
	for x in [1640.0, 1180.0]:
		lume.global_position = Vector2(x, 790)
		for i in 40:
			lume.move_and_collide(Vector2(0, -4))
		await espera.call(0.6)
		print("mapa: lume subiu até y=", lume.global_position.y)
		_foto("mapa-fachadas-%d" % x)
	# sombras da luz da Lume de perto: encostada na fonte, na torre e nos caixotes
	cam.zoom = Vector2(2, 2)
	for p in [Vector2(1075, 1600), Vector2(1120, 1700), Vector2(2010, 1890), Vector2(1700, 800), Vector2(1470, 740), Vector2(620, 745)]:
		lume.global_position = p
		await espera.call(0.6)
		_foto("mapa-sombra-%d-%d" % [p.x, p.y])
	get_tree().quit()


## Câmera de perto na Lume, fotos em sequência de cada animação (art/shots/anim-*.png).
func _demo_anim() -> void:
	var espera := func(s: float): await get_tree().create_timer(s).timeout
	lume.get_node("Camera").zoom = Vector2(2.2, 2.2)
	await espera.call(1.0)
	var serie := func(nome: String, n: int, passo: float):
		for i in n:
			_foto("anim-%s-%d" % [nome, i])
			await espera.call(passo)
	for d in [["direita", Vector2(900, 1820)], ["baixo", Vector2(1100, 1500)], ["cima", Vector2(1100, 1800)]]:
		lume.global_position = d[1]
		Input.action_press(d[0])
		await espera.call(0.7)
		await serie.call(d[0], 8, 0.06)
		Input.action_release(d[0])
	await espera.call(0.25)
	await serie.call("parar", 4, 0.05)
	await espera.call(0.8)
	await serie.call("parada", 4, 0.3)
	lume.global_position = Vector2(900, 1820)
	Input.action_press("direita")
	await espera.call(0.4)
	Input.action_press("asas")
	await espera.call(0.02)
	Input.action_release("asas")
	await serie.call("asas", 6, 0.05)
	Input.action_release("direita")
	await espera.call(0.6)
	lume.global_position = Vector2(1100, 1820)
	Input.action_press("baixo")
	await espera.call(0.05)
	Input.action_press("asas")
	await espera.call(0.02)
	Input.action_release("asas")
	await serie.call("asas-frente", 6, 0.05)
	Input.action_release("baixo")
	await espera.call(0.6)
	lume.erguer(1.2)
	await serie.call("erguer", 4, 0.1)
	await espera.call(1.0)
	lume.global_position = Vector2(1100, 1800)
	Input.action_press("cima")
	await espera.call(0.3)
	Input.action_press("asas")
	await espera.call(0.02)
	Input.action_release("asas")
	await serie.call("asas-costas", 6, 0.05)
	Input.action_release("cima")
	await espera.call(0.7)
	# sem o lampião: asas de lado e de costas
	lume.lampiao_na_mao = false
	for d in [["direita", Vector2(900, 1820)], ["cima", Vector2(1100, 1800)]]:
		lume.global_position = d[1]
		Input.action_press(d[0])
		await espera.call(0.3)
		Input.action_press("asas")
		await espera.call(0.02)
		Input.action_release("asas")
		await serie.call("asas-maos-" + d[0], 6, 0.05)
		Input.action_release(d[0])
		await espera.call(0.7)
	lume.lampiao_na_mao = true
	await espera.call(1.0)
	get_tree().quit()


## Simula dedos na tela: anda pelo joystick e mira o facho segurando à direita.
func _demo_toque() -> void:
	var tela := get_viewport().get_visible_rect().size
	var toque := func(i: int, p: Vector2, apertado: bool):
		var e := InputEventScreenTouch.new()
		e.index = i
		e.position = p
		e.pressed = apertado
		Input.parse_input_event(e)
	var arrasta := func(i: int, p: Vector2):
		var e := InputEventScreenDrag.new()
		e.index = i
		e.position = p
		Input.parse_input_event(e)
	await get_tree().create_timer(1.0).timeout
	var antes := lume.global_position
	toque.call(0, Vector2(120, tela.y - 110), true)
	arrasta.call(0, Vector2(175, tela.y - 110))
	await get_tree().create_timer(0.8).timeout
	toque.call(1, Vector2(tela.x * 0.8, tela.y * 0.25), true)
	await get_tree().create_timer(0.5).timeout
	_foto("toque")
	print("andou ", (lume.global_position - antes).round(), " facho ", lume.facho_ativo)
	toque.call(0, Vector2(175, tela.y - 110), false)
	toque.call(1, Vector2(tela.x * 0.8, tela.y * 0.25), false)
	await get_tree().create_timer(0.3).timeout
	print("parou facho ", lume.facho_ativo)
	get_tree().quit()


func _foto(nome: String) -> void:
	# FOTOS muda a pasta (o C: anda cheio; as capturas vão para o E:)
	var pasta := OS.get_environment("FOTOS")
	if pasta == "":
		pasta = ProjectSettings.globalize_path("res://").path_join("../art/shots")
	DirAccess.make_dir_recursive_absolute(pasta)
	get_viewport().get_texture().get_image().save_png(pasta.path_join(nome + ".png"))
	print("foto ", nome, " lume=", lume.global_position.round(), " oleo=", snappedf(lume.oleo, 0.1), " tela=", lume.get_global_transform_with_canvas().origin.round())
