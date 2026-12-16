extends "res://scripts/capitulo.gd"
## Capítulo da Tique: o relógio da torre parou às nove e sete. O facho no mostrador faz o tempo andar;
## a cada hora o sino espanta uma sombra que guarda uma lembrança, e a Lume a acolhe (sem facho).
## À meia-noite a Tique conta o segredo do relógio de bolso, e vem a escolha da Brasa.
## Os ponteiros são desenhados aqui, por cima do mostrador limpo da torre (art/pecas.py apaga os pintados).

const OBJETIVOS_3 := ["Fale com a Tique, na torre do relógio.",
	"Ilumine o relógio da torre com o facho para o tempo andar (%d de 3).",
	"Fale com a Tique.", ""]
const T_TIQUE_1 := ["Tic... e nada de tac. Fui eu que parei o relógio, sabia? Às nove e sete.",
	"Se o ponteiro andar, a noite da enchente acaba. E aí ela vira ontem.",
	"Mas a cidade inteira ficou presa nessa hora. Você acende o mostrador pra mim? Com luz forte o mecanismo destrava."]
const T_TIQUE_SEGREDO := ["Meia-noite. Fazia tanto tempo que eu não ouvia esse sino.",
	"Ela me deixou o relógio de bolso pra consertar. Eu prometi pra terça. Não ficou pronto.",
	"Sem relógio ela não viu a hora passar, lá na beira do canal. Eu parei a torre pra ela não ter se atrasado."]
const T_LUME := ["A Bergamota acha que foi o chá. Você acha que foi o relógio.",
	"Não foi o chá, nem o relógio. Foi a água."]
const T_BRASA := ["Tic... tac. Ele anda. Vou guardar com cuidado, do lado do meu.",
	"Um dia eu conto pra Dona Espiral. Hoje não."]
const T_JUNTO := ["Parado mesmo, ele é dela. A Dona Espiral tem que receber do jeito que ficou.",
	"Vem comigo até a biblioteca? Eu não sei bater naquela porta sozinha."]
const FRAGS_3 := ["Às nove ela passou aqui embaixo olhando o pulso vazio, e perguntou as horas para a torre.",
	"O relógio de bolso dela ficou na minha bancada, aberto, esperando uma peça.",
	"Ela disse que ia buscar o chá e voltava para pegar o relógio."]
const LUGARES := ["perto da torre", "do outro lado da praça, a oeste", "no canto de baixo, perto do poste apagado"]
const SOM_SINO := preload("res://assets/sons/sino.wav")
const INICIO := 9 * 60 + 7.0       # nove e sete, em minutos
const RITMO := 9.0                # minutos do relógio por segundo de facho no mostrador

var horas := 0                    # sombras das horas já acolhidas
var minutos := INICIO
var _pendente := false            # o sino espantou uma sombra que ainda não foi acolhida
var _aceso := 0.0                 # brilho do mostrador (sobe com o facho em cima)
var _centro := Vector2.ZERO       # centro do mostrador no mundo
var _ponteiros: Node2D
var _som_sino: AudioStreamPlayer
var _tique: Node2D
var _luzes: Array[PointLight2D] = []   # o mostrador acende quando o facho chega nele


func _ready() -> void:
	super._ready()
	_pegadas = []
	brasas = Progresso.brasas
	_tique = mundo.get_node("tique")
	mundo.get_node("espiral").visible = true
	for s in get_tree().get_nodes_in_group("sombras"):
		if s.tipo != "miuda":
			s.queue_free()
	_som_sino = AudioStreamPlayer.new()
	_som_sino.stream = SOM_SINO
	_som_sino.volume_db = -4.0
	_som_sino.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_som_sino)
	# os ponteiros moram dentro da torre, no espaço da textura: escala e luz vêm junto
	var torre: Sprite2D = mundo.get_node("Torre")
	_ponteiros = Node2D.new()
	_ponteiros.position = Vector2(483, 1433 - torre.texture.get_height())
	_ponteiros.use_parent_material = true
	_ponteiros.light_mask = torre.light_mask
	_ponteiros.draw.connect(_desenhar_ponteiros)
	torre.add_child(_ponteiros)
	_centro = torre.to_global(_ponteiros.position)
	var ponto := Node2D.new()
	ponto.position = _centro
	mundo.add_child(ponto)
	_luzes = Luz.par(ponto, 110.0, 0.0)
	for l in _luzes:
		l.shadow_enabled = false
	if Progresso.escolhas.get("biblioteca", "") != "":
		_acender_janela.call_deferred(Progresso.escolhas["biblioteca"] == "acendeu")


func objetivo() -> String:
	if etapa == 1:
		if _pendente:
			return tr("O sino espantou uma sombra %s. Acolha-a.") % tr(LUGARES[horas])
		return tr(OBJETIVOS_3[1]) % horas
	return OBJETIVOS_3[mini(etapa, OBJETIVOS_3.size() - 1)]


func _process(dt: float) -> void:
	var p := lume.global_position
	if absf(p.x - reflexo.get_center().x) < 80.0 and (absf(p.y - reflexo.position.y) < 40.0 or absf(p.y - reflexo.end.y - 20.0) < 40.0):
		dica("ponte", "A água brilha aqui. Mire o facho na água: enquanto a luz estiver nela, a ponte de reflexo aparece.", 4.5)
	var no_relogio := facho_no_relogio()
	_aceso = move_toward(_aceso, 1.0 if no_relogio else 0.0, dt * 3.0)
	for l in _luzes:
		l.energy = _aceso * 1.2
	if etapa == 1 and not _pendente and livre():
		if no_relogio:
			_andar(dt)
		elif lume.facho_ativo and p.distance_to(_centro) < 700.0:
			dica("mirar", "Mire o facho no mostrador, lá no alto da torre.", 3.5)
	# o mostrador fica bem acima da Lume: com o facho nele, a câmera sobe para mostrar os ponteiros
	var cam: Camera2D = lume.get_node("Camera")
	var alvo := Vector2(0.0, minf(0.0, _centro.y - p.y + 330.0)) if _aceso > 0.0 else Vector2.ZERO
	cam.offset = cam.offset.lerp(alvo, minf(1.0, dt * 2.5))
	_ponteiros.queue_redraw()
	queue_redraw()


## O facho aponta para o mostrador? O relógio fica alto: vale de longe, desde que a mira esteja certa.
func facho_no_relogio() -> bool:
	if not lume.facho_ativo:
		return false
	var d: Vector2 = _centro - lume.facho.global_position
	return d.length() < 760.0 and absf(angle_difference(lume.facho_dir.angle(), d.angle())) < 0.2


func _andar(dt: float) -> void:
	var antes := minutos
	minutos += dt * RITMO
	var proxima := INICIO + 53.0 + horas * 60.0          # dez, onze e meia-noite
	if antes < proxima and minutos >= proxima:
		minutos = proxima
		_badalar()


func _badalar() -> void:
	_som_sino.play()
	_pendente = true
	var i := horas
	var s := CENA_SOMBRA.instantiate()
	s.tipo = "erva"
	s.frag = i
	s.altura = 56.0
	s.position = get_node("../Erva%d" % i).global_position
	s.modulate = Color(0.85, 0.8, 1.0)
	mundo.add_child(s)
	hud.mostrar(tr("Dong! O sino espantou uma sombra %s.") % tr(LUGARES[i]), 4.5)


func _desenhar_ponteiros() -> void:
	var n := _ponteiros
	if _aceso > 0.0:
		n.draw_circle(Vector2.ZERO, 200.0, Color(1.0, 0.82, 0.45, 0.22 * _aceso))
	var tinta := Color(0.1, 0.09, 0.12)
	var am := fmod(minutos, 60.0) / 60.0 * TAU - PI / 2.0
	var ah := fmod(minutos / 60.0, 12.0) / 12.0 * TAU - PI / 2.0
	var vh := Vector2.from_angle(ah)
	var vm := Vector2.from_angle(am)
	n.draw_line(-vh * 22.0, vh * 105.0, tinta, 16.0)
	n.draw_colored_polygon(PackedVector2Array([vh * 128.0, vh * 100.0 + vh.orthogonal() * 14.0, vh * 100.0 - vh.orthogonal() * 14.0]), tinta)
	n.draw_line(-vm * 28.0, vm * 150.0, tinta, 10.0)
	n.draw_colored_polygon(PackedVector2Array([vm * 168.0, vm * 144.0 + vm.orthogonal() * 10.0, vm * 144.0 - vm.orthogonal() * 10.0]), tinta)
	n.draw_circle(Vector2.ZERO, 16.0, tinta)
	n.draw_circle(Vector2.ZERO, 6.0, Color(0.75, 0.6, 0.3))


func _falar(quem: String) -> void:
	match quem:
		"tique":
			await _falar_tique()
		"espiral":
			var botica: String = Progresso.escolhas.get("botica", "")
			await hud.dizer("Dona Espiral",
				["A Tique trouxe o relógio dela. Parado nas nove e sete. Do jeitinho que ela deixou."] if etapa >= 3 and escolha == "junto"
				else (["A Bergamota me contou tudo. Agora eu sei por que ela foi pela beira do canal."] if botica == "junto"
				else ["Escutou? O relógio da torre está parado desde aquela noite."]))
		"bergamota":
			await hud.dizer("Bergamota", ["Passa na botica depois. Tem chá."])
		_:
			await super._falar(quem)


func _falar_tique() -> void:
	match etapa:
		0:
			await hud.dizer("Tique", T_TIQUE_1)
			etapa = 1
		1:
			await hud.dizer("Tique", ["Mire o facho no mostrador, lá em cima. Cada hora que passa, o sino espanta uma lembrança."])
		2:
			await _escolha()
		_:
			await hud.dizer("Tique", ["Tic... tac."])


func _escolha() -> void:
	await hud.dizer("Tique", T_TIQUE_SEGREDO)
	await hud.dizer("Lume", T_LUME)
	await hud.dizer("Tique", ["...Foi a água."])
	var k: int = await hud.dizer("Tique", ["O relógio dela ainda está parado. Gastaria uma Brasa por ele?"],
		["Gastar uma Brasa (Lume esquece algo)", "Levar o relógio parado até a Dona Espiral"])
	escolha = "brasa" if k == 0 else "junto"
	if escolha == "brasa":
		brasas -= 1
	await hud.dizer("Tique", T_BRASA if escolha == "brasa" else T_JUNTO)
	if escolha == "brasa":
		hud.mostrar(tr("Lume esqueceu a música que cantava para dormir. Restam %d Brasas.") % brasas, 4.5)
	else:
		_som_sino.play()
	etapa = 3
	Progresso.brasas = brasas
	Progresso.escolhas["torre"] = escolha
	Progresso.concluir(4)           # salva; o painel do fim recarrega a praça já no epílogo
	await get_tree().create_timer(4.2).timeout
	hud.fim("A torre", [
		"O relógio de bolso voltou a andar, e a Tique o guardou em silêncio." if escolha == "brasa"
			else "A Tique levou o relógio parado até a biblioteca, e o sino tocou meia-noite para a cidade inteira.",
		tr("Mariposas acolhidas: %d   ·   Brasas: %d de 5") % [mariposas, brasas],
		"Falta pouco para amanhecer. A Dona Espiral chamou todo mundo."], "E ou Espaço para continuar")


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
	horas += 1
	_pendente = false
	await hud.dizer("Lembrança", [FRAGS_3[i]])
	if horas >= 3:
		etapa = 2
		_som_sino.play()
		hud.mostrar("Meia-noite. Volte à Tique.", 4.0)
	else:
		hud.mostrar("Ilumine o relógio de novo para a próxima hora.", 3.5)
