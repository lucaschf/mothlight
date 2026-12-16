extends "res://scripts/lateral_capitulo_1.gd"
## Capítulo da Bergamota, de lado. As falas e as lembranças são as de capitulo_2.gd.
## As três sombras das ervas ficam em cantos que pedem pulo e asas: o beco escuro, o toldo da barraca
## e uma pilha de caixotes no cais da biblioteca. A chama quente vai da fonte até o fogão, na frente da
## botica, e só se recupera debaixo dos abrigos (a fonte, o beiral da casa azul, o arco da torre e a barraca).

const C2 := preload("res://scripts/capitulo_2.gd")
const CALOR_T := 3.2              # segundos que a chama aguenta na chuva (de lado o caminho é reto: menos folga)
const FOGAO_X := 2630.0
const ABRIGOS := [Vector2(880, 1280), Vector2(1815, 1985), Vector2(2080, 2280), Vector2(2320, 2460)]
const ERVAS := [Vector2(150, -14), Vector2(2390, -164), Vector2(4200, -132)]

var ervas := 0
var _fogao: Sprite2D
var _fogao_aceso := false
var _abrigada := true
var _explicou := false


func _montar_capitulo() -> void:
	var p = plataforma
	inicio = Vector2(1180, 0)
	# os abrigos: beirais e o arco da torre (a fonte e a barraca já cobrem a Lume)
	p.beiral(1815, 1985, -158)
	p.beiral(2080, 2280, -150)          # começa logo depois dos caixotes: subir neles é na chuva
	# os caixotes do cais, onde a sombra do mel se esconde
	p.obstaculo("caixotes", Vector2(4200, 0), 118.0, 0.85)
	_fogao = p.peca("fogareiro-apagado", Vector2(FOGAO_X, -2), 56.0, "mundo")
	_fogao.light_mask = 2
	for i in 3:
		var s: Node2D = p.sombra("erva", ERVAS[i], 56.0, i)
		s.modulate = Color(0.78, 1.0, 0.82)
		var icone := Sprite2D.new()
		icone.texture = C2.ITENS[i][1]
		var ei := 26.0 / icone.texture.get_height()
		icone.scale = Vector2(ei, ei)
		icone.position = Vector2(0, -74)
		icone.modulate = Color(1, 1, 1, 0.85)
		s.add_child(icone)
	for i in 3:
		var x: float = [700.0, 1700.0, 3560.0][i]
		p.sombra("miuda", Vector2(x, -14), 58.0, i)


func _ready() -> void:
	super._ready()
	if Progresso.escolhas.get("biblioteca", "") != "":
		_acender_janela.call_deferred(Progresso.escolhas["biblioteca"] == "acendeu")


func _ajuda() -> void:
	pass                                  # os controles já foram mostrados no capítulo 1


func objetivo() -> String:
	if etapa == 1:
		return tr(C2.OBJETIVOS_2[1]) % ervas
	if etapa == 2 and not _explicou:
		return "Leve as ervas para a Bergamota."
	return C2.OBJETIVOS_2[mini(etapa, C2.OBJETIVOS_2.size() - 1)]


func _passo(dt: float) -> void:
	if lume.chama:
		_cuidar_chama(dt)


## A chama esfria na chuva e se recupera debaixo dos abrigos; no fogão, acende.
func _cuidar_chama(dt: float) -> void:
	var p := lume.global_position
	if not lume.lampiao_na_mao:
		lume.definir_chama(false)
		hud.mostrar("A chama quente ficou no gancho e se apagou. Volte à fonte.", 4.0)
		return
	if absf(p.x - FOGAO_X) < 60.0 and p.y > -40.0:
		_acender_fogao()
		return
	var abrigada := _abrigado(p)
	if abrigada:
		lume.calor = minf(1.0, lume.calor + dt * 0.9)
	else:
		lume.calor -= dt / CALOR_T
	if abrigada and not _abrigada:
		dica("abrigo", "Debaixo do abrigo a chama se recupera.", 3.0)
	_abrigada = abrigada
	if lume.calor <= 0.0:
		lume.definir_chama(false)
		print("a chuva apagou a chama em x=", roundi(p.x))
		hud.mostrar("A chuva apagou a chama quente. Pegue outra na fonte.", 4.0)
	elif lume.calor < 0.35:
		dica("frio", "A chama está fraca! Corra para um abrigo.", 2.5)


## Debaixo de um abrigo: dentro do trecho dele e abaixo do telhado (em cima do toldo chove).
func _abrigado(p: Vector2) -> bool:
	for a in ABRIGOS:
		if p.x > a.x and p.x < a.y and p.y > -100.0:
			return true
	return false


func _perto_da_fonte() -> bool:
	for f in get_tree().get_nodes_in_group("fonte"):
		if f.has_meta("aviso"):
			continue                    # o lampião do cais enche o óleo, mas a chama quente só sai da fonte
		if absf(lume.global_position.x - f.global_position.x) < 160.0 and lume.global_position.y > -60.0:
			return true
	return false


## O balão de ação do HUD: pegar a chama na fonte.
func acao_extra() -> Array:
	if etapa == 2 and _explicou and not lume.chama and lume.lampiao_na_mao and _perto_da_fonte():
		for f in get_tree().get_nodes_in_group("fonte"):
			if not f.has_meta("aviso"):
				return [f.global_position + Vector2(0, -170), "pegar a chama"]
	return []


func interagir_perto(p: Vector2) -> void:
	if not acao_extra().is_empty():
		lume.erguer(0.9)
		lume.definir_chama(true)
		hud.mostrar("A chama quente pulou para o lampião. Sem facho até o fogão!", 4.0)
		return
	super.interagir_perto(p)


func _acender_fogao() -> void:
	lume.definir_chama(false)
	lume.erguer(0.9)
	_fogao.texture = C2.FOGO_ACESO
	_fogao_aceso = true
	var ponto := Node2D.new()
	ponto.position = Vector2(FOGAO_X, -26)
	plataforma.mundo.add_child(ponto)
	var par := Luz.par(ponto, 150.0, 0.0)
	Luz.halo(par[0], 60.0, 0.45)
	for l in par:
		l.shadow_enabled = false
		l.color = Color(1.0, 0.66, 0.36)
		create_tween().tween_property(l, "energy", 0.65, 1.0)
	_som_acolher.play()
	etapa = 3
	await get_tree().create_timer(0.6).timeout
	await hud.dizer("Bergamota", C2.T_BERG_FOGO)
	await _escolha()


func _falar(quem: String) -> void:
	match quem:
		"bergamota":
			await _falar_bergamota()
		"espiral":
			await hud.dizer("Dona Espiral", ["Ela sempre trazia chá da botica, sabia? Duas xícaras, toda noite."]
				if etapa < 5 else ["A Bergamota veio aqui. A gente chorou um pouco, e depois leu."])
		_:
			await super._falar(quem)


func _falar_bergamota() -> void:
	match etapa:
		0:
			await hud.dizer("Bergamota", C2.T_BERG_1)
			etapa = 1
		1:
			await hud.dizer("Bergamota", ["Ainda faltam ervas. Procure nos cantos escuros da praça."])
		2:
			if not _explicou:
				_explicou = true
				await hud.dizer("Bergamota", C2.T_BERG_ERVAS)
			else:
				await hud.dizer("Bergamota", ["A chama quente está no lampião da fonte. Cuidado com a chuva."])
		3, 4:
			pass
		_:
			await hud.dizer("Bergamota", ["Volte amanhã. Vai ter chá."])


func _escolha() -> void:
	await hud.dizer("Bergamota", C2.T_BERG_CHA)
	var k: int = await hud.dizer("Bergamota", ["Minhas mãos não param. Você gastaria uma Brasa por elas?"],
		["Gastar uma Brasa (Lume esquece algo)", "Segurar a xícara junto com ela"])
	escolha = "brasa" if k == 0 else "junto"
	if escolha == "brasa":
		brasas -= 1
	await hud.dizer("Bergamota", C2.T_BRASA if escolha == "brasa" else C2.T_JUNTO)
	if escolha == "brasa":
		hud.mostrar(tr("Lume esqueceu a cor do céu antes da chuva. Restam %d Brasas.") % brasas, 4.5)
	etapa = 5
	Progresso.brasas = brasas
	Progresso.escolhas["botica"] = escolha
	Progresso.concluir(3)
	await get_tree().create_timer(4.2).timeout
	hud.fim("A botica", [
		"As mãos da Bergamota pararam de tremer, e o segredo ficou guardado." if escolha == "brasa"
			else "As mãos ainda tremem, mas agora ela não serve o chá sozinha.",
		tr("Mariposas acolhidas: %d   ·   Brasas: %d de 5") % [mariposas, brasas],
		"Na torre, o relógio parou às nove e sete."], "E ou Espaço para continuar")


func acolher(s: Node2D) -> void:
	if s.tipo != "erva":
		if s.tipo == "miuda":                 # as miúdas daqui guardam as lembranças da botica
			s.frag = -1
		await super.acolher(s)
		return
	var i: int = s.frag
	lume.erguer(0.9)
	_som_acolher.pitch_scale = randf_range(0.97, 1.03)
	_som_acolher.play()
	var m := Mariposa.new()
	m.indice = mariposas
	mariposas += 1
	plataforma.mundo.add_child(m)
	m.global_position = s.global_position + Vector2(0, -30)
	s.queue_free()
	ervas += 1
	await hud.dizer("Lembrança", [C2.FRAGS_2[i]])
	hud.mostrar(tr("Lume pegou: %s.") % tr(C2.ITENS[i][0]), 3.5)
	if ervas >= 3:
		etapa = 2
		hud.mostrar("Todas as ervas. Volte à Bergamota.", 4.0)


func _draw() -> void:
	super._draw()
	var t := Time.get_ticks_msec() / 1000.0
	if _fogao_aceso:
		# vapor da chaleira: três fiozinhos que sobem e somem
		for i in 3:
			var f := fmod(t * 0.6 + i / 3.0, 1.0)
			var p := Vector2(FOGAO_X + 6 + sin(t * 2.0 + i) * 5.0, -56 - f * 34.0)
			draw_circle(p, 3.0 + f * 5.0, Color(0.9, 0.9, 0.95, 0.28 * (1.0 - f)))
	if lume.chama:
		# o chão seco debaixo de cada abrigo, para achar o próximo de longe
		for a in ABRIGOS:
			draw_rect(Rect2(a.x, -3, a.y - a.x, 4), Color(1.0, 0.75, 0.4, 0.18 + 0.06 * sin(t * 3.0)))
