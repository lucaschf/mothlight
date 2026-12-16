extends "res://scripts/lateral_capitulo_1.gd"
## Capítulo da Tique, de lado. As falas e as lembranças são as de capitulo_3.gd.
## Daqui de baixo o facho não chega ao mostrador: a Lume sobe pela barraca e por um beiral da torre até a
## varanda, e de lá o facho faz o tempo andar. A cada hora o sino espanta uma sombra para um canto da rua
## (embaixo da torre, a praça da fonte, o cais da biblioteca), e ela só se acolhe sem facho.

const C3 := preload("res://scripts/capitulo_3.gd")
const LUGARES := ["embaixo da torre", "na praça da fonte", "no cais da biblioteca, do outro lado do canal"]
const SOMBRAS_HORA := [Vector2(2080, -14), Vector2(900, -14), Vector2(3800, -14)]
const VARANDA := Rect2(2160, -354, 100, 10)
const DEGRAU := Rect2(2282, -255, 64, 10)
const ALCANCE := 330.0             # do lampião até o mostrador
const ABERTURA := 0.45             # folga da mira (de perto, um pouco de folga basta)

var horas := 0
var minutos := C3.INICIO
var _pendente := false
var _aceso := 0.0
var _centro := Vector2.ZERO
var _ponteiros: Node2D
var _som_sino: AudioStreamPlayer
var _luzes: Array[PointLight2D] = []


func _montar_capitulo() -> void:
	var p = plataforma
	inicio = Vector2(1700, 0)
	# a subida: o toldo da barraca já segura por cima; um beiral na torre e a varanda
	p.beiral(DEGRAU.position.x, DEGRAU.end.x, DEGRAU.position.y + 6)
	p.solido(DEGRAU, true)
	p.solido(VARANDA, true)
	for i in 3:
		var x: float = [700.0, 1500.0, 4150.0][i]
		p.sombra("miuda", Vector2(x, -14), 58.0, -1)


func _ready() -> void:
	super._ready()
	_espiral.visible = true
	_som_sino = AudioStreamPlayer.new()
	_som_sino.stream = C3.SOM_SINO
	_som_sino.volume_db = -4.0
	_som_sino.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_som_sino)
	# os ponteiros moram dentro da torre, no espaço da textura (o mesmo ponto da praça: 483, 1433)
	var tex := _torre.texture
	_ponteiros = Node2D.new()
	_ponteiros.position = Vector2(483 - tex.get_width() / 2.0, 1433 - tex.get_height())
	_ponteiros.draw.connect(_desenhar_ponteiros)
	_torre.add_child(_ponteiros)
	_centro = _torre.to_global(_ponteiros.position)
	var ponto := Node2D.new()
	ponto.position = _centro
	plataforma.cenario.add_child(ponto)
	_luzes = Luz.par(ponto, 110.0, 0.0)
	for l in _luzes:
		l.shadow_enabled = false
	if Progresso.escolhas.get("biblioteca", "") != "":
		_acender_janela.call_deferred(Progresso.escolhas["biblioteca"] == "acendeu")


func _ajuda() -> void:
	pass


func objetivo() -> String:
	if etapa == 1:
		if _pendente:
			return tr("O sino espantou uma sombra %s. Acolha-a.") % tr(LUGARES[horas])
		return tr(C3.OBJETIVOS_3[1]) % horas
	return C3.OBJETIVOS_3[mini(etapa, C3.OBJETIVOS_3.size() - 1)]


func _passo(dt: float) -> void:
	var no_relogio := facho_no_relogio()
	_aceso = move_toward(_aceso, 1.0 if no_relogio else 0.0, dt * 3.0)
	for l in _luzes:
		l.energy = _aceso * 1.2
	if etapa == 1 and not _pendente and livre():
		if no_relogio:
			_andar(dt)
		elif lume.facho_ativo and absf(lume.global_position.x - TORRE_X) < 450.0:
			if lume.global_position.y > -300.0:
				dica("subir", "Daqui o facho não chega. Suba pela barraca e pelo beiral até a varanda da torre.", 4.5)
			else:
				dica("mirar", "Mire o facho no mostrador, logo acima.", 3.5)
	_ponteiros.queue_redraw()


func facho_no_relogio() -> bool:
	if not lume.facho_ativo:
		return false
	var d: Vector2 = _centro - lume.facho.global_position
	return d.length() < ALCANCE and absf(angle_difference(lume.facho_dir.angle(), d.angle())) < ABERTURA


func _andar(dt: float) -> void:
	var antes := minutos
	minutos += dt * C3.RITMO
	var proxima: float = C3.INICIO + 53.0 + horas * 60.0
	if antes < proxima and minutos >= proxima:
		minutos = proxima
		_badalar()


func _badalar() -> void:
	_som_sino.play()
	_pendente = true
	var i := horas
	var s: Node2D = plataforma.sombra("erva", SOMBRAS_HORA[i], 56.0, i)
	s.modulate = Color(0.85, 0.8, 1.0)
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
			await hud.dizer("Tique", C3.T_TIQUE_1)
			etapa = 1
			hud.mostrar("Daqui o facho não chega. Suba pela barraca e pelo beiral até a varanda da torre.", 5.0)
		1:
			await hud.dizer("Tique", ["Mire o facho no mostrador, lá em cima. Cada hora que passa, o sino espanta uma lembrança."])
		2:
			await _escolha()
		_:
			await hud.dizer("Tique", ["Tic... tac."])


func _escolha() -> void:
	await hud.dizer("Tique", C3.T_TIQUE_SEGREDO)
	await hud.dizer("Lume", C3.T_LUME)
	await hud.dizer("Tique", ["...Foi a água."])
	var k: int = await hud.dizer("Tique", ["O relógio dela ainda está parado. Gastaria uma Brasa por ele?"],
		["Gastar uma Brasa (Lume esquece algo)", "Levar o relógio parado até a Dona Espiral"])
	escolha = "brasa" if k == 0 else "junto"
	if escolha == "brasa":
		brasas -= 1
	await hud.dizer("Tique", C3.T_BRASA if escolha == "brasa" else C3.T_JUNTO)
	if escolha == "brasa":
		hud.mostrar(tr("Lume esqueceu a música que cantava para dormir. Restam %d Brasas.") % brasas, 4.5)
	else:
		_som_sino.play()
	etapa = 3
	Progresso.brasas = brasas
	Progresso.escolhas["torre"] = escolha
	Progresso.concluir(4)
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
	plataforma.mundo.add_child(m)
	m.global_position = s.global_position + Vector2(0, -30)
	s.queue_free()
	horas += 1
	_pendente = false
	await hud.dizer("Lembrança", [C3.FRAGS_3[i]])
	if horas >= 3:
		etapa = 2
		_som_sino.play()
		hud.mostrar("Meia-noite. Volte à Tique.", 4.0)
	else:
		hud.mostrar("Ilumine o relógio de novo para a próxima hora.", 3.5)
