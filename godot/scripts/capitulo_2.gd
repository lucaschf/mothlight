extends "res://scripts/capitulo.gd"
## Capítulo da Bergamota: três sombras guardam as ervas do chá, a chama quente vai da fonte até o
## fogão da botica passando de abrigo em abrigo, e a escolha da Brasa.
## Reaproveita o capítulo 1 (sombras, mariposas, ponte de reflexo, falas); a praça troca o roteiro em
## praca.gd. Os lugares (fogão, abrigos, ervas, calçada) são marcadores escritos por gera_praca.py.

const OBJETIVOS_2 := ["Fale com a Bergamota, na botica.",
	"Encontre as sombras que guardam as ervas do chá (%d de 3).",
	"Leve a chama quente da fonte até o fogão da botica.",
	"Fale com a Bergamota.",
	"Fale com a Bergamota.", ""]
const T_BERG_1 := ["Ah, é você. Desculpa a bagunça. Faz tempo que eu não abro a botica.",
	"Minhas mãos não param de tremer desde a enchente. O fogão esfriou, e a receita do chá ficou no escuro.",
	"As sombras levaram as ervas: a casca de bergamota, a hortelã e o mel. Elas têm medo de luz forte."]
const T_BERG_ERVAS := ["Você trouxe tudo... Agora falta o fogo.",
	"Fogo de fósforo não serve. Esse fogão só acende com a chama quente do lampião da fonte.",
	"Mas a chuva apaga a chama no caminho. Ande de abrigo em abrigo: debaixo dos toldos e beirais ela se recupera."]
const T_BERG_FOGO := ["Está estalando... Faz tanto tempo.",
	"Senta aqui enquanto a água esquenta. Eu te conto uma coisa."]
const T_BERG_CHA := ["Ela batia na minha janela toda noite às nove. Duas xícaras, uma de cada lado da mesa.",
	"Naquela terça eu me atrasei. Ela foi esperar o chá na beira do canal... e a água subiu.",
	"Ninguém sabe. Nem a Dona Espiral. Eu nunca mais acendi o fogão."]
const T_BRASA := ["As minhas mãos... pararam. Obrigada, querida.",
	"Vou fazer o chá de toda noite de novo. Mas isso que eu te contei fica entre nós, tá?"]
const T_JUNTO := ["Ainda tremem. Mas segurando junto não derrama, né?",
	"Vou levar uma xícara pra Dona Espiral. E vou contar tudo pra ela. Já está na hora."]
const FRAGS_2 := ["Duas xícaras na janela, às nove. Uma de cada lado da mesa.",
	"A chaleira apitou, e ninguém veio buscar.",
	"O chá esfriou na mesa, esperando a outra mão."]
const ITENS := [["casca de bergamota", preload("res://assets/pecas/casca-bergamota.png")],
	["hortelã", preload("res://assets/pecas/hortela.png")],
	["pote de mel", preload("res://assets/pecas/pote-mel.png")]]
const FOGO_APAGADO := preload("res://assets/pecas/fogareiro-apagado.png")
const FOGO_ACESO := preload("res://assets/pecas/fogareiro-aceso.png")
const CALOR_T := 5.5            # segundos que a chama aguenta na chuva
const RAIO_ABRIGO := 90.0

var ervas := 0
var _fogao: Sprite2D
var _fogao_pos := Vector2.ZERO
var _abrigos: Array[Vector2] = []
var _calcada_y := 770.0
var _berg: Node2D
var _abrigada := true
var _explicou := false           # a Bergamota já contou da chama quente


func _ready() -> void:
	super._ready()
	_pegadas = []                       # as pegadas eram do capítulo 1
	brasas = Progresso.brasas
	_berg = mundo.get_node("bergamota")
	mundo.get_node("espiral").visible = true
	for s in get_tree().get_nodes_in_group("sombras"):
		if s.tipo != "miuda":
			s.queue_free()
	_fogao_pos = get_node("../Fogao").global_position
	_calcada_y = get_node("../Calcada").global_position.y
	for m in get_parent().get_children():
		if m.name.begins_with("Abrigo"):
			_abrigos.append(m.global_position)
	_fogao = Sprite2D.new()
	_fogao.texture = FOGO_APAGADO
	_fogao.light_mask = 2
	var e := 46.0 / FOGO_APAGADO.get_height()
	_fogao.scale = Vector2(e, e)
	_fogao.offset = Vector2(0, -FOGO_APAGADO.get_height() / 2.0)
	_fogao.position = _fogao_pos
	mundo.add_child(_fogao)
	for i in 3:
		var p: Vector2 = get_node("../Erva%d" % i).global_position
		var s := CENA_SOMBRA.instantiate()
		s.tipo = "erva"
		s.frag = i
		s.altura = 56.0
		s.position = p
		s.modulate = Color(0.78, 1.0, 0.82)
		mundo.add_child(s)
		var icone := Sprite2D.new()
		icone.texture = ITENS[i][1]
		var ei := 26.0 / icone.texture.get_height()
		icone.scale = Vector2(ei, ei)
		icone.position = Vector2(0, -74)
		icone.modulate = Color(1, 1, 1, 0.85)
		s.add_child(icone)
	if Progresso.escolhas.get("biblioteca", "") != "":
		_acender_janela.call_deferred(Progresso.escolhas["biblioteca"] == "acendeu")


func objetivo() -> String:
	if etapa == 1:
		return tr(OBJETIVOS_2[1]) % ervas
	if etapa == 2 and not _explicou:
		return "Leve as ervas para a Bergamota."
	return OBJETIVOS_2[mini(etapa, OBJETIVOS_2.size() - 1)]


func _process(dt: float) -> void:
	var p := lume.global_position
	if absf(p.x - reflexo.get_center().x) < 80.0 and (absf(p.y - reflexo.position.y) < 40.0 or absf(p.y - reflexo.end.y - 20.0) < 40.0):
		dica("ponte", "A água brilha aqui. Mire o facho na água: enquanto a luz estiver nela, a ponte de reflexo aparece.", 4.5)
	if lume.chama:
		_cuidar_chama(dt)
	queue_redraw()


## A chama esfria na chuva e se recupera debaixo dos abrigos; no fogão, acende.
func _cuidar_chama(dt: float) -> void:
	var p := lume.global_position
	if not lume.lampiao_na_mao:
		lume.definir_chama(false)
		hud.mostrar("A chama quente ficou no gancho e se apagou. Volte à fonte.", 4.0)
		return
	if p.distance_to(_fogao_pos) < 70.0:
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
		hud.mostrar("A chuva apagou a chama quente. Pegue outra na fonte.", 4.0)
	elif lume.calor < 0.35:
		dica("frio", "A chama está fraca! Corra para um abrigo.", 2.5)


func _abrigado(p: Vector2) -> bool:
	if p.y < _calcada_y:              # debaixo dos beirais das casas
		return true
	for f in get_tree().get_nodes_in_group("fonte"):
		if p.distance_to(f.global_position) < 200.0:
			return true
	for a in _abrigos:
		if p.distance_to(a) < RAIO_ABRIGO:
			return true
	return false


func _perto_da_fonte() -> bool:
	for f in get_tree().get_nodes_in_group("fonte"):
		if lume.global_position.distance_to(f.global_position) < 200.0:
			return true
	return false


## O balão de ação do HUD: pegar a chama na fonte.
func acao_extra() -> Array:
	if etapa == 2 and _explicou and not lume.chama and lume.lampiao_na_mao and _perto_da_fonte():
		for f in get_tree().get_nodes_in_group("fonte"):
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
	_fogao.texture = FOGO_ACESO
	var ponto := Node2D.new()
	ponto.position = _fogao_pos + Vector2(0, -20)
	mundo.add_child(ponto)
	var par := Luz.par(ponto, 130.0, 0.0)
	Luz.halo(par[0], 60.0, 0.45)
	for l in par:
		l.shadow_enabled = false
		l.color = Color(1.0, 0.66, 0.36)
		create_tween().tween_property(l, "energy", 0.65, 1.0)
	_som_acolher.play()
	etapa = 3
	# a água esquenta enquanto elas conversam: nada de ficar esperando parada
	await get_tree().create_timer(0.6).timeout
	await hud.dizer("Bergamota", T_BERG_FOGO)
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
			await hud.dizer("Bergamota", T_BERG_1)
			etapa = 1
		1:
			await hud.dizer("Bergamota", ["Ainda faltam ervas. Procure nos cantos escuros da praça."])
		2:
			if not _explicou:
				_explicou = true
				await hud.dizer("Bergamota", T_BERG_ERVAS)
			else:
				await hud.dizer("Bergamota", ["A chama quente está no lampião da fonte. Cuidado com a chuva."])
		3, 4:
			pass
		_:
			await hud.dizer("Bergamota", ["Volte amanhã. Vai ter chá."])


func _escolha() -> void:
	await hud.dizer("Bergamota", T_BERG_CHA)
	var k: int = await hud.dizer("Bergamota", ["Minhas mãos não param. Você gastaria uma Brasa por elas?"],
		["Gastar uma Brasa (Lume esquece algo)", "Segurar a xícara junto com ela"])
	escolha = "brasa" if k == 0 else "junto"
	if escolha == "brasa":
		brasas -= 1
	await hud.dizer("Bergamota", T_BRASA if escolha == "brasa" else T_JUNTO)
	if escolha == "brasa":
		hud.mostrar(tr("Lume esqueceu a cor do céu antes da chuva. Restam %d Brasas.") % brasas, 4.5)
	etapa = 5
	Progresso.brasas = brasas
	Progresso.escolhas["botica"] = escolha
	Progresso.concluir(3)           # salva; o painel do fim recarrega a praça já no capítulo da Tique
	await get_tree().create_timer(4.2).timeout
	hud.fim("A botica", [
		"As mãos da Bergamota pararam de tremer, e o segredo ficou guardado." if escolha == "brasa"
			else "As mãos ainda tremem, mas agora ela não serve o chá sozinha.",
		tr("Mariposas acolhidas: %d   ·   Brasas: %d de 5") % [mariposas, brasas],
		"Na torre, o relógio parou às nove e sete."], "E ou Espaço para continuar")


func acolher(s: Node2D) -> void:
	if s.tipo != "erva":
		await super.acolher(s)
		return
	var i: int = s.frag
	lume.erguer(0.9)
	_som_acolher.pitch_scale = randf_range(0.97, 1.03)
	_som_acolher.play()
	var m := Mariposa.new()
	m.indice = mariposas
	mariposas += 1
	mundo.add_child(m)
	m.global_position = s.global_position + Vector2(0, -30)
	s.queue_free()
	ervas += 1
	await hud.dizer("Lembrança", [FRAGS_2[i]])
	hud.mostrar(tr("Lume pegou: %s.") % tr(ITENS[i][0]), 3.5)
	if ervas >= 3:
		etapa = 2
		hud.mostrar("Todas as ervas. Volte à Bergamota.", 4.0)


func _draw() -> void:
	super._draw()
	if _fogao and _fogao.texture == FOGO_ACESO:
		# vapor da chaleira: três fiozinhos que sobem e somem
		var t := Time.get_ticks_msec() / 1000.0
		for i in 3:
			var f := fmod(t * 0.6 + i / 3.0, 1.0)
			var p := _fogao_pos + Vector2(6 + sin(t * 2.0 + i) * 5.0, -44 - f * 34.0)
			draw_circle(p, 3.0 + f * 5.0, Color(0.9, 0.9, 0.95, 0.28 * (1.0 - f)))
