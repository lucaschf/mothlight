extends "res://scripts/capitulo.gd"
## Epílogo: a manhã. As escolhas dos três capítulos decidem quem vem até a biblioteca, quanto custa
## acolher a sombra da enchente e se amanhece de verdade. As Brasas gastas não voltam: o que a Lume
## esqueceu volta como história, contado por quem estava lá.
##   junto = ficar no escuro com a Dona Espiral, segurar a xícara com a Bergamota, levar o relógio parado.
##   3 juntos: para de chover. 1 ou 2: a chuva afina. Nenhum: continua chovendo, mas a noite acaba.

const OBJETIVOS_E := ["Volte à biblioteca: a Dona Espiral chamou todo mundo.",
	"Acolha a sombra da enchente, na beira do canal.",
	"Volte à Dona Espiral.", ""]
const SOMBRA_POS := Vector2(1000, 905)          # no caminho das pegadas, entre a biblioteca e o canal
const LUGAR := {"bergamota": Vector2(830, 742), "tique": Vector2(650, 742)}
const ESQUECEU := {
	"biblioteca": ["Dona Espiral", "Você esqueceu o cheiro da primeira chama que viu? Era cera derretida e chuva. Você me contou na primeira noite, sentada no degrau."],
	"botica": ["Bergamota", "O céu antes da chuva era cor de chá com leite. Daqui a pouco você vê de novo, e aí não precisa mais lembrar."],
	"torre": ["Tique", "A música que você cantava pra dormir? Eu ouvia da torre. Tic, tac, tic... era assim, devagarinho."],
}
const AUSENTE := {"bergamota": "A botica continua fechada. O segredo da Bergamota ficou lá dentro, com ela.",
	"tique": "A torre anda, mas a Tique não desceu. O relógio de bolso continua no bolso dela."}

var juntos := 0                   # quantas vezes a Lume escolheu ficar junto em vez de gastar uma Brasa
var _veio := {}                   # moradora -> veio até a biblioteca?
var _sombra: Node2D
var _reuniu := false


func _ready() -> void:
	super._ready()
	_pegadas = []
	brasas = Progresso.brasas
	var e: Dictionary = Progresso.escolhas
	_veio = {"bergamota": e.get("botica", "junto") == "junto", "tique": e.get("torre", "junto") == "junto"}
	juntos = int(e.get("biblioteca", "escuro") == "escuro") + int(_veio["bergamota"]) + int(_veio["tique"])
	mundo.get_node("espiral").visible = true
	for s in get_tree().get_nodes_in_group("sombras"):
		if s.tipo != "miuda":
			s.queue_free()
	# quem você acompanhou veio para a porta da biblioteca; quem recebeu a Brasa ficou em casa
	for n in _veio:
		if _veio[n]:
			mundo.get_node(n).global_position = LUGAR[n]
	if e.get("biblioteca", "") != "":
		_acender_janela.call_deferred(e["biblioteca"] == "acendeu")
	get_parent().amanhecer.call_deferred(0.12, 0.1)   # a noite já está no fim: um fio de claridade


func objetivo() -> String:
	return OBJETIVOS_E[mini(etapa, OBJETIVOS_E.size() - 1)]


func _process(_dt: float) -> void:
	var p := lume.global_position
	if absf(p.x - reflexo.get_center().x) < 80.0 and (absf(p.y - reflexo.position.y) < 40.0 or absf(p.y - reflexo.end.y - 20.0) < 40.0):
		dica("ponte", "A água brilha aqui. Mire o facho na água: enquanto a luz estiver nela, a ponte de reflexo aparece.", 4.5)
	if _sombra and is_instance_valid(_sombra):
		if not _reuniu and p.distance_to(_sombra.global_position) < 220.0:
			_reunir()
		if lume.facho_cobre(_sombra.global_position + Vector2(0, -40)):
			dica("enchente", "A luz forte só assusta. Chegue perto sem o facho, e fique.", 4.0)
	queue_redraw()


## Ao chegar perto da sombra, quem veio se aproxima também: companhia encurta o abraço.
func _reunir() -> void:
	_reuniu = true
	var lados := [Vector2(-110, 30), Vector2(110, 30), Vector2(0, -90)]
	var k := 0
	for n in ["espiral", "bergamota", "tique"]:
		if n == "espiral" or _veio[n]:
			var t := create_tween()
			t.tween_property(mundo.get_node(n), "global_position", _sombra.global_position + lados[k], 2.2).set_trans(Tween.TRANS_SINE)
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
					hud.mostrar(AUSENTE[n], 4.5)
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
	_sombra = CENA_SOMBRA.instantiate()
	_sombra.tipo = "enchente"
	_sombra.altura = 170.0
	_sombra.tempo_proprio = 10.0 - 2.5 * juntos       # 10 s sozinha, 2,5 s com as três escolhas juntas
	_sombra.position = SOMBRA_POS
	_sombra.modulate = Color(0.7, 0.72, 0.95)
	mundo.add_child(_sombra)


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
		mundo.add_child(m)
		m.global_position = s.global_position + Vector2(randf_range(-60, 60), randf_range(-120, -20))
	s.queue_free()
	_sombra = null
	await hud.dizer("Lembrança", ["Ela esperou o chá olhando para a torre parada, e sorriu. Disse que voltava.",
		"A água subiu mais rápido que qualquer relógio. Não foi o chá, nem o relógio, nem a janela."])
	get_parent().amanhecer([0.3, 0.6, 0.75, 1.0][juntos], 7.0)
	etapa = 2
	hud.mostrar("Está clareando. Volte à Dona Espiral." if juntos > 0 else "A noite acabou, mas ainda chove. Volte à Dona Espiral.", 5.0)


func _final() -> void:
	var e: Dictionary = Progresso.escolhas
	await hud.dizer("Dona Espiral", ["Obrigada, querida. Eu não ia conseguir chegar perto sozinha.",
		"Ninguém teve culpa. A gente só precisava dizer isso em voz alta, juntas."] if juntos > 0
		else ["Obrigada, querida. Cada uma ficou com o seu pedaço da noite.", "Talvez um dia a gente junte tudo."])
	# o que a Lume esqueceu volta como história, contado por quem estava perto
	var esquecidos := []
	if e.get("biblioteca", "") == "acendeu":
		esquecidos.append("biblioteca")
	if e.get("botica", "") == "brasa":
		esquecidos.append("botica")
	if e.get("torre", "") == "brasa":
		esquecidos.append("torre")
	for k in esquecidos:
		await hud.dizer(ESQUECEU[k][0], [ESQUECEU[k][1]])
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
