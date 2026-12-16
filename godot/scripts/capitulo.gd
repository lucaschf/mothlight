extends Node2D
## Capítulo da Dona Espiral: acolher sombras, pegadas que só existem no escuro, ponte de reflexo,
## a lembrança da leitora e a escolha da Brasa.
## Os lugares (reflexo, leitora, pegadas, janela) vêm dos metadados da cena, escritos por ferramentas/gera_praca.py.

const T_PORTA := ["Não adianta bater, querida. Sem a voz dela, os livros não falam.",
	"Ela saía toda noite pela beira do canal. As pegadas dela ainda devem estar lá, mas eu não enxergo nada no escuro."]
const T_MEMORIA := ["— Capítulo três. Você lê o dragão, eu leio a princesa.",
	"— Amanhã a gente termina. Não leia o final sem mim."]
const T_PORTA2 := ["Você viu ela, não viu? Eu senti daqui.",
	"Eu nunca li o final. Achei que, se não lesse, ela ainda ia voltar pra terminar."]
const T_ACENDE := ["A janela... está quente de novo.", "Vou ler o final em voz alta. Pra ela, e pra quem quiser ouvir."]
const T_ESCURO := ["Fica um pouco, então. A gente lê no escuro mesmo, baixinho.",
	"Vou pendurar uma luzinha na janela. Só pra mesa, só pra mim."]
const FRAGS := ["...e ela marcava a página com uma fita vermelha.",
	"Duas vozes lendo a mesma história, uma de cada lado da mesa.",
	"\"Não leia o final sem mim\", ela dizia.",
	"A água subiu numa terça. Ninguém leu nada naquela noite.",
	"Os livros ficaram esperando a outra voz."]
const OBJETIVOS := ["Vá até a biblioteca, do outro lado do canal, a noroeste.",
	"Pendure o lampião num gancho e siga as pegadas no escuro.",
	"Volte com o lampião e acolha a sombra da leitora.",
	"Volte à porta da biblioteca.", ""]
const FALAS := {
	"bergamota": ["Bergamota", ["Hoje não, querida. Minhas mãos ainda tremem.",
		"Volte outra noite. Quem sabe eu tenha coragem de acender o fogão."]],
	"tique": ["Tique", ["Tic... e nada de tac.", "O ponteiro está parado de propósito. Volte quando a água baixar."]],
}
const CENA_SOMBRA := preload("res://scenes/sombra.tscn")
const TEX_LEITORA := preload("res://assets/pecas/sombra-leitora.png")
const Mariposa := preload("res://scripts/mariposa.gd")
const PEGADA := preload("res://assets/pecas/pegada.png")
const SOM_ACOLHER := preload("res://assets/sons/acolher.wav")
const PEGADA_TAM := 15.0          # comprimento da pegada no mundo

var etapa := 0
var brasas := 5
var escolha := ""
var mariposas := 0
var reflexo := Rect2()
var leitora_pos := Vector2.ZERO
var _pegadas: Array = []        # [posição, ângulo]
var _dicas := {}
var _respingos := 0
var _janela: Polygon2D
var _luz_janela: Array[PointLight2D] = []
var _som_acolher: AudioStreamPlayer
@onready var lume: CharacterBody2D = $"../Mundo/Lume"
@onready var hud: Control = $"../HUD/Painel"
@onready var mundo: Node2D = $"../Mundo"


func _ready() -> void:
	_som_acolher = AudioStreamPlayer.new()
	_som_acolher.stream = SOM_ACOLHER
	_som_acolher.bus = "Efeitos"
	_som_acolher.volume_db = -6.0
	_som_acolher.process_mode = Node.PROCESS_MODE_ALWAYS   # continua tocando quando o diálogo pausa o jogo
	add_child(_som_acolher)
	add_to_group("capitulo")
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	material = m
	reflexo = get_meta("reflexo")
	leitora_pos = get_meta("leitora")
	var pts: PackedVector2Array = get_meta("pegadas")
	var k := 0
	for i in pts.size() - 1:
		var a := pts[i]
		var ang := (pts[i + 1] - a).angle()
		var d := 0.0
		while d < a.distance_to(pts[i + 1]):
			var lado := 5.0 if k % 2 else -5.0
			_pegadas.append([a + Vector2.from_angle(ang) * d + Vector2.from_angle(ang + PI / 2) * lado, ang, lado > 0.0])
			d += 24.0
			k += 1
	for n in ["espiral", "bergamota", "tique"]:
		mundo.get_node(n).add_to_group("moradoras")
	mundo.get_node("espiral").visible = false     # fica atrás da porta até a lembrança voltar
	_montar_janela.call_deferred()


func _montar_janela() -> void:
	var r: Rect2 = get_meta("janela")
	_janela = Polygon2D.new()
	_janela.position = Vector2(0, r.end.y + 105)       # logo depois da fachada da biblioteca na ordem de desenho
	var o := -_janela.position
	_janela.polygon = PackedVector2Array([r.position + o, Vector2(r.end.x, r.position.y) + o, r.end + o, Vector2(r.position.x, r.end.y) + o])
	_janela.color = Color(1.0, 0.68, 0.3, 0.0)
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	mat.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_janela.material = mat
	mundo.add_child(_janela)
	_luz_janela = Luz.par(_janela, 240.0, 0.0)
	for l in _luz_janela:
		l.position = r.get_center() + o


func _process(_dt: float) -> void:
	var p := lume.global_position
	if absf(p.x - reflexo.get_center().x) < 80.0 and (absf(p.y - reflexo.position.y) < 40.0 or absf(p.y - reflexo.end.y - 20.0) < 40.0):
		dica("ponte", "A água brilha aqui. Mire o facho na água: enquanto a luz estiver nela, a ponte de reflexo aparece.", 4.5)
	if etapa == 1 and lume.no_escuro() and p.distance_to(leitora_pos) < 90.0:
		_surgir_leitora()
	queue_redraw()


func objetivo() -> String:
	return OBJETIVOS[etapa]


## A Lume pode agir? (fora de diálogo e não logo depois de fechar um)
func livre() -> bool:
	return not hud.ocupado()


func dica(chave: String, texto: String, tempo := 4.0) -> void:
	if _dicas.has(chave) or hud.ocupado():
		return
	_dicas[chave] = true
	hud.mostrar(texto, tempo)


## A ponte de reflexo aparece inteira enquanto o facho bate nela, em qualquer ponto, e some um
## instante depois que a luz sai. (Antes só existia o pedaço dentro do cone: como o cone sai do
## lampião, na ponta da vara, os pés da Lume ficavam atrás dele e ela caía mesmo com a ponte acesa.)
const PONTE_FOLGA := 0.35
var _ponte_ate := -1.0
var _ponte_desde := -1.0


func ponte_acesa() -> bool:
	var agora := Time.get_ticks_msec() / 1000.0
	if lume.facho_ativo:
		for i in 12:
			var q := Vector2(reflexo.get_center().x, reflexo.position.y + reflexo.size.y * (i + 0.5) / 12.0)
			if lume.facho_cobre(q) or lume.facho_cobre(q + Vector2(-35, 0)) or lume.facho_cobre(q + Vector2(35, 0)):
				if agora > _ponte_ate:
					_ponte_desde = agora
				_ponte_ate = agora + PONTE_FOLGA
				break
	return agora < _ponte_ate


func sobre_reflexo(p: Vector2) -> bool:
	return reflexo.has_point(p) and ponte_acesa()


func perto_do_reflexo(p: Vector2) -> bool:
	return reflexo.grow(30.0).has_point(p)


func respingo() -> void:
	_respingos += 1
	var perto := perto_do_reflexo(lume.global_position) or perto_do_reflexo(lume._segura)
	hud.mostrar("Splash! A ponte de reflexo some quando a luz sai de cima." if perto and _respingos < 3 else "Splash!", 3.0)


func interagir_perto(p: Vector2) -> void:
	for m in get_tree().get_nodes_in_group("moradoras"):
		if m.visible and m.global_position.distance_to(p) < 70.0:
			lume.erguer(0.9)
			_falar(m.name)
			return


func _falar(quem: String) -> void:
	if quem != "espiral":
		await hud.dizer(FALAS[quem][0], FALAS[quem][1])
		return
	if etapa != 3:
		await hud.dizer("Dona Espiral", ["Obrigada por ficar. Vou ler mais um pouco."])
		return
	await hud.dizer("Dona Espiral", T_PORTA2)
	var k: int = await hud.dizer("Dona Espiral", ["Você gastaria uma Brasa para reacender a janela da biblioteca?"],
		["Acender (Lume esquece algo)", "Ficar com ela no escuro"])
	escolha = "acendeu" if k == 0 else "escuro"
	if escolha == "acendeu":
		brasas -= 1
	_acender_janela(escolha == "acendeu")
	await hud.dizer("Dona Espiral", T_ACENDE if escolha == "acendeu" else T_ESCURO)
	if escolha == "acendeu":
		hud.mostrar(tr("Lume esqueceu o cheiro da primeira chama que viu. Restam %d Brasas.") % brasas, 4.5)
	etapa = 4
	Progresso.brasas = brasas
	Progresso.escolhas["biblioteca"] = escolha
	Progresso.concluir(2)           # salva; o painel do fim recarrega a praça já no capítulo da Bergamota
	await get_tree().create_timer(4.2).timeout
	hud.fim("A biblioteca", [
		"A janela voltou a brilhar. Lume esqueceu uma lembrança." if escolha == "acendeu" else "A janela ficou escura, com uma luzinha só para a mesa.",
		tr("Mariposas acolhidas: %d   ·   Brasas: %d de 5") % [mariposas, brasas],
		"Na botica, alguém deixou o fogão esfriar."], "E ou Espaço para continuar")


func _acender_janela(forte: bool) -> void:
	var t := create_tween().set_parallel()
	t.tween_property(_janela, "color:a", 0.5 if forte else 0.14, 1.2)
	if forte:
		# a lanterna de parede ao lado da porta acende junto com a janela (fica apagada no outro final)
		var m := get_node_or_null("../LanternaBiblioteca")
		if m:
			var par := Luz.par(m, 150.0, 0.0)
			Luz.halo(par[0], 80.0, 0.6)
			for l in par:
				l.shadow_enabled = false
				t.tween_property(l, "energy", 0.55 if l.name == "LuzChao" else 0.41, 1.2)
	for l in _luz_janela:
		t.tween_property(l, "energy", (1.1 if forte else 0.4) * (1.0 if l.shadow_enabled else 0.75), 1.2)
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
	mundo.add_child(m)
	m.global_position = s.global_position + Vector2(0, -30)
	s.queue_free()
	match tipo:
		"miuda":
			if frag >= 0 and frag < FRAGS.size():
				hud.mostrar(FRAGS[frag], 4.5)
		"grudenta":
			await hud.dizer("Dona Espiral (atrás da porta)", T_PORTA)
			etapa = maxi(etapa, 1)
			hud.mostrar("Pendure o lampião num gancho e ande no escuro para ver as pegadas.", 5.0)
		"leitora":
			await hud.dizer("Lembrança", T_MEMORIA)
			etapa = 3
			mundo.get_node("espiral").visible = true
			hud.mostrar("A porta da biblioteca rangeu.", 3.5)


func _surgir_leitora() -> void:
	etapa = 2
	var s := CENA_SOMBRA.instantiate()
	s.textura = TEX_LEITORA
	s.altura = 92.0
	s.tipo = "leitora"
	s.position = leitora_pos
	s.modulate.a = 0.0
	mundo.add_child(s)
	create_tween().tween_property(s, "modulate:a", 1.0, 1.2)
	hud.mostrar("As pegadas terminam numa sombra sentada, com um livro no colo.", 4.5)


# ---------- o que brilha por cima do escuro: pegadas, ponte de reflexo, sombras ----------
## A ponte de reflexo: tábuas de luz azulada com corrimão, que se desenham de uma ponta à outra
## quando a luz chega e piscam quando ela está para sumir.
func _desenhar_ponte(t: float) -> void:
	var agora := Time.get_ticks_msec() / 1000.0
	var nasce := clampf((agora - _ponte_desde) / 0.35, 0.0, 1.0)      # se estende em 0,35 s
	var some := clampf((_ponte_ate - agora) / PONTE_FOLGA, 0.0, 1.0)  # esmaece quando a luz sai
	var a := (0.55 + 0.45 * some) * (1.0 if some > 0.99 else 0.6 + 0.4 * sin(t * 40.0))
	var r := reflexo.grow_individual(-12.0, 0.0, -12.0, 0.0)
	var fim_y := r.position.y + r.size.y * nasce
	draw_rect(Rect2(r.position, Vector2(r.size.x, fim_y - r.position.y)), Color(0.55, 0.7, 1.0, 0.12 * a))
	var y := r.position.y + 4.0
	var k := 0
	while y + 9.0 < fim_y:
		var torto := sin(k * 1.7) * 2.0                                # tábuas levemente desalinhadas
		var brilho := 0.5 + 0.15 * sin(t * 3.0 + k * 0.8)
		draw_rect(Rect2(r.position.x + 4.0 + torto, y, r.size.x - 8.0, 9.0), Color(0.82, 0.9, 1.0, brilho * a))
		draw_rect(Rect2(r.position.x + 4.0 + torto, y + 9.0, r.size.x - 8.0, 2.0), Color(0.3, 0.42, 0.7, 0.35 * a))
		y += 14.0
		k += 1
	for lado in [r.position.x, r.end.x]:
		draw_line(Vector2(lado, r.position.y), Vector2(lado, fim_y), Color(0.95, 0.98, 1.0, 0.85 * a), 3.0)
		var py := r.position.y
		while py < fim_y:                                              # pilares do corrimão
			draw_circle(Vector2(lado, py), 3.5, Color(0.95, 0.98, 1.0, 0.9 * a))
			py += 42.0


func _draw() -> void:
	var p := lume.global_position
	var t := Time.get_ticks_msec() / 1000.0
	var escuro: bool = lume.no_escuro()
	if escuro and etapa < 3:
		for pg in _pegadas:
			var d: float = p.distance_to(pg[0])
			if d > 260.0:
				continue
			var e := PEGADA_TAM / PEGADA.get_height()
			# a ponta do pé aponta para onde ela andava; pé esquerdo e direito espelhados
			draw_set_transform(pg[0], pg[1] + PI / 2, Vector2(-e if pg[2] else e, e))
			draw_texture(PEGADA, -PEGADA.get_size() / 2, Color(1, 1, 1, (1.0 - d / 260.0) * 0.9))
		draw_set_transform(Vector2.ZERO)
	if escuro:
		for s in get_tree().get_nodes_in_group("sombras"):
			draw_circle(s.global_position + Vector2(0, -30), 28.0, Color(0.63, 0.7, 1.0, 0.08))
	if ponte_acesa():
		_desenhar_ponte(t)
	else:
		for i in 4:
			var sy := reflexo.position.y + 50.0 + fmod(t * 30.0 + i * 47.0, 140.0)
			draw_rect(Rect2(reflexo.position.x + 14 + i * 17, sy, 2, 2), Color(0.86, 0.92, 1.0, 0.25 + 0.2 * sin(t * 4.0 + i)))
