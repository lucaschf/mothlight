extends "res://scripts/lateral_capitulo_1.gd"
## Epílogo de lado. As falas, as contas e os finais são os de epilogo.gd.
## Quem a Lume acompanhou espera na porta da biblioteca; quem recebeu a Brasa ficou em casa.
## A sombra da enchente fica na beira do canal, do lado da biblioteca, onde ela esperou o chá.
## Quando a Lume chega perto, quem veio fica em volta, e o abraço leva menos tempo.

const E := preload("res://scripts/epilogo.gd")
const SOMBRA_X := 3530.0
const LUGAR := {"bergamota": 3800.0, "tique": 3880.0}

var juntos := 0
var _veio := {}
var _sombra: Node2D
var _reuniu := false


func _montar_capitulo() -> void:
	var p = plataforma
	inicio = Vector2(1700, 0)
	for i in 3:
		var x: float = [700.0, 2560.0, 4200.0][i]
		p.sombra("miuda", Vector2(x, -14), 58.0, -1)


func _ready() -> void:
	super._ready()
	var e: Dictionary = Progresso.escolhas
	_veio = {"bergamota": e.get("botica", "junto") == "junto", "tique": e.get("torre", "junto") == "junto"}
	juntos = int(e.get("biblioteca", "escuro") == "escuro") + int(_veio["bergamota"]) + int(_veio["tique"])
	_espiral.visible = true
	for n in _veio:
		if _veio[n]:
			plataforma.mundo.get_node(n).position.x = LUGAR[n]
	if e.get("biblioteca", "") != "":
		_acender_janela.call_deferred(e["biblioteca"] == "acendeu")
	plataforma.amanhecer.call_deferred(0.12, 0.1)   # a noite já está no fim: um fio de claridade


func _ajuda() -> void:
	pass


func objetivo() -> String:
	return E.OBJETIVOS_E[mini(etapa, E.OBJETIVOS_E.size() - 1)]


func _passo(_dt: float) -> void:
	if _sombra and is_instance_valid(_sombra):
		var p := lume.global_position
		if not _reuniu and absf(p.x - _sombra.global_position.x) < 260.0 and p.y > -60.0:
			_reunir()
		if lume.facho_cobre(_sombra.global_position + Vector2(0, -80)):
			dica("enchente", "A luz forte só assusta. Chegue perto sem o facho, e fique.", 4.0)


## Ao chegar perto da sombra, quem veio se aproxima também: companhia encurta o abraço.
func _reunir() -> void:
	_reuniu = true
	var k := 0
	for n in ["espiral", "bergamota", "tique"]:
		if n == "espiral" or _veio[n]:
			var m: Node2D = plataforma.mundo.get_node(n)
			var t := create_tween()
			t.tween_property(m, "position:x", _sombra.global_position.x + 150.0 + k * 75.0, 2.2).set_trans(Tween.TRANS_SINE)
			m.scale.x = -absf(m.scale.x)          # viradas para a sombra
			k += 1
	if juntos > 0:
		hud.mostrar("Elas vieram junto. Ninguém precisa chegar perto sozinha.", 4.0)
	else:
		hud.mostrar("Só a Dona Espiral veio. Vai demorar.", 4.0)


func _falar(quem: String) -> void:
	if quem != "espiral":
		await hud.dizer({"tique": "Tique", "bergamota": "Bergamota"}.get(quem, quem),
			["Estamos aqui. Pode ir."] if etapa < 2 else ["Olha o céu."])
		return
	match etapa:
		0:
			var linhas := ["Você veio. A noite está acabando, mas a água ainda não deixou o canal."]
			if _veio["bergamota"]:
				linhas.append("A Bergamota trouxe chá. Quatro xícaras hoje.")
			if _veio["tique"]:
				linhas.append("E a Tique trouxe as horas. Já passa da meia-noite, finalmente.")
			if juntos == 0:
				linhas.append("Chamei as outras, mas ninguém respondeu. Acho que cada uma ficou com o que guardava.")
			linhas.append("Tem uma sombra grande na beira do canal, bem onde ela esperou. Ninguém tem coragem de chegar perto.")
			await hud.dizer("Dona Espiral", linhas)
			for n in _veio:
				if not _veio[n]:
					hud.mostrar(E.AUSENTE[n], 4.5)
					break
			_criar_sombra()
			etapa = 1
		1:
			await hud.dizer("Dona Espiral", ["Ela está ali, no caminho das pegadas. Vá sem pressa."])
		2:
			await _final()
		_:
			await hud.dizer("Dona Espiral", ["Obrigada por ficar."])


func _criar_sombra() -> void:
	_sombra = plataforma.sombra("enchente", Vector2(SOMBRA_X, -14), 230.0)
	_sombra.tempo_proprio = 10.0 - 2.5 * juntos       # 10 s sozinha, 2,5 s com as três escolhas juntas
	_sombra.modulate = Color(0.7, 0.72, 0.95, 0.0)
	create_tween().tween_property(_sombra, "modulate:a", 1.0, 1.5)


func acolher(s: Node2D) -> void:
	if s.tipo != "enchente":
		await super.acolher(s)
		return
	lume.erguer(1.2)
	_som_acolher.pitch_scale = 0.8
	_som_acolher.play()
	for i in 12:                                       # a sombra grande vira um bando de mariposas
		var m := Mariposa.new()
		m.indice = mariposas
		mariposas += 1
		plataforma.mundo.add_child(m)
		m.global_position = s.global_position + Vector2(randf_range(-70, 70), randf_range(-200, -30))
	s.queue_free()
	_sombra = null
	await hud.dizer("Lembrança", ["Ela esperou o chá olhando para a torre parada, e sorriu. Disse que voltava.",
		"A água subiu mais rápido que qualquer relógio. Não foi o chá, nem o relógio, nem a janela."])
	plataforma.amanhecer([0.3, 0.6, 0.75, 1.0][juntos], 7.0)
	etapa = 2
	hud.mostrar("Está clareando. Volte à Dona Espiral." if juntos > 0 else "A noite acabou, mas ainda chove. Volte à Dona Espiral.", 5.0)


func _final() -> void:
	var e: Dictionary = Progresso.escolhas
	await hud.dizer("Dona Espiral", ["Obrigada, querida. Eu não ia conseguir chegar perto sozinha.",
		"Ninguém teve culpa. A gente só precisava dizer isso em voz alta, juntas."] if juntos > 0
		else ["Obrigada, querida. Cada uma ficou com o seu pedaço da noite.", "Talvez um dia a gente junte tudo."])
	var esquecidos := []
	if e.get("biblioteca", "") == "acendeu":
		esquecidos.append("biblioteca")
	if e.get("botica", "") == "brasa":
		esquecidos.append("botica")
	if e.get("torre", "") == "brasa":
		esquecidos.append("torre")
	for k in esquecidos:
		await hud.dizer(E.ESQUECEU[k][0], [E.ESQUECEU[k][1]])
	if not esquecidos.is_empty():
		await hud.dizer("Lume", ["Eu não lembro mais. Mas agora eu sei."])
	else:
		await hud.dizer("Lume", ["Eu lembro de tudo. Até da chuva."])
	etapa = 3
	Progresso.concluir(5)
	await get_tree().create_timer(2.5).timeout
	var titulo: String = ["Ainda chove", "Quase manhã", "Quase manhã", "A manhã"][juntos]
	var linha: String = [
		"A noite acabou, mas a chuva continua. Cada uma guardou o seu segredo.",
		"A chuva afinou. Nem todo mundo veio, mas a porta da biblioteca ficou aberta.",
		"A chuva afinou. Quase todo mundo veio, e a porta da biblioteca ficou aberta.",
		"A chuva parou. As quatro tomaram chá na biblioteca, com o relógio parado em cima da mesa.",
	][juntos]
	hud.fim(titulo, [linha,
		tr("Lembranças que a Lume perdeu: %d   ·   Brasas: %d de 5") % [esquecidos.size(), brasas],
		"Fim."], "E ou Espaço para jogar de novo")
