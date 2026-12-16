extends Node
## O que passa de um capítulo para o outro, salvo em user://progresso.cfg:
## o capítulo em jogo, até onde já foi liberado e, para cada capítulo, as Brasas e escolhas com que ele começa.
## Toda vez que a praça carrega, o capítulo começa do seu ponto de partida: recomeçar ou jogar de novo
## não leva junto uma Brasa gasta no meio da tentativa anterior.
## `-- --cap2`, `-- --cap3` e `-- --cap4` (epílogo) começam direto num capítulo; nesses modos de teste
## nada é lido nem salvo.
## Cada modo (a praça vista de cima e a plataforma, de lado) tem o seu progresso, numa seção própria do arquivo;
## `-- --plataforma` começa no modo plataforma.

const ARQUIVO := "user://progresso.cfg"
const ULTIMO := 4
const NOMES := ["A biblioteca", "A botica", "A torre", "Epílogo"]
const CENAS := {"praca": "res://scenes/praca.tscn", "plataforma": "res://scenes/plataforma.tscn"}
const PRONTOS := {"praca": 4, "plataforma": 2}    # capítulos que cada modo já tem

var modo := "praca"

var capitulo := 1
var liberado := 1                 # o maior capítulo que já dá para escolher no menu
var brasas := 5
var escolhas := {}
var inicios := {}                 # capítulo -> {"brasas", "escolhas"} com que ele começa (4 = depois do último)
var _teste := false


func _enter_tree() -> void:
	var args := OS.get_cmdline_user_args()
	for a in ["--demo", "--capitulo", "--anim", "--mapa", "--toque", "--cap2", "--cap3", "--cap4"]:
		if a in args:
			_teste = true
	if not _teste:
		_carregar()
	if "--plataforma" in args:
		modo = "plataforma"
	if "--cap2" in args:
		capitulo = 2
	if "--cap3" in args:
		capitulo = 3
	if "--cap4" in args:
		capitulo = 4
		# para testar os finais: --brasas (gastou as três Brasas) ou --misto (só a biblioteca no escuro)
		var e := {"biblioteca": "escuro", "botica": "junto", "torre": "junto"}
		var b := 5
		if "--brasas" in args:
			e = {"biblioteca": "acendeu", "botica": "brasa", "torre": "brasa"}
			b = 2
		elif "--misto" in args:
			e = {"biblioteca": "escuro", "botica": "brasa", "torre": "junto"}
			b = 4
		inicios[4] = {"brasas": b, "escolhas": e}
	liberado = maxi(liberado, capitulo)
	_limitar()


## O último capítulo que este modo já tem.
func ultimo() -> int:
	return PRONTOS[modo]


func cena() -> String:
	return CENAS[modo]


func _limitar() -> void:
	liberado = clampi(liberado, 1, ultimo())
	capitulo = clampi(capitulo, 1, liberado)


## Menu: troca entre a praça e a plataforma. Cada modo continua de onde parou.
func trocar_modo() -> void:
	salvar()
	modo = "plataforma" if modo == "praca" else "praca"
	capitulo = 1
	liberado = 1
	inicios = {}
	if not _teste:
		_carregar_secao()
	_limitar()
	salvar()
	get_tree().paused = false
	get_tree().change_scene_to_file(cena())


## Chamado pela praça antes de montar o capítulo.
func preparar() -> void:
	var i: Dictionary = inicios.get(capitulo, {})
	brasas = int(i.get("brasas", 5))
	escolhas = (i.get("escolhas", {}) as Dictionary).duplicate()


## Fim de capítulo: guarda o ponto de partida do próximo (Brasas e escolhas de agora) e libera ele no menu.
func concluir(seguinte: int) -> void:
	inicios[seguinte] = {"brasas": brasas, "escolhas": escolhas.duplicate()}
	if seguinte <= ULTIMO:
		capitulo = seguinte
		liberado = maxi(liberado, seguinte)
	salvar()
	_limitar()           # o modo plataforma ainda não tem todos: repete o último que tem


## Menu: pula para um capítulo já liberado, começando do ponto de partida dele.
func jogar(n: int) -> void:
	capitulo = clampi(n, 1, liberado)
	salvar()
	get_tree().paused = false
	get_tree().reload_current_scene()


func salvar() -> void:
	if _teste:
		return
	var cfg := ConfigFile.new()
	cfg.load(ARQUIVO)                # mantém a seção do outro modo
	cfg.set_value("geral", "modo", modo)
	cfg.set_value(_secao(), "capitulo", capitulo)
	cfg.set_value(_secao(), "liberado", liberado)
	cfg.set_value(_secao(), "inicios", inicios)
	cfg.save(ARQUIVO)


## A praça guarda na seção "progresso" (como antes dos modos); a plataforma, na "plataforma".
func _secao() -> String:
	return "progresso" if modo == "praca" else "plataforma"


func _carregar() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(ARQUIVO) != OK:
		return
	modo = str(cfg.get_value("geral", "modo", "praca"))
	if not CENAS.has(modo):
		modo = "praca"
	_carregar_secao()


func _carregar_secao() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(ARQUIVO) != OK:
		return
	var sec := _secao()
	liberado = clampi(int(cfg.get_value(sec, "liberado", 1)), 1, ULTIMO)
	capitulo = clampi(int(cfg.get_value(sec, "capitulo", 1)), 1, liberado)
	var lidos = cfg.get_value(sec, "inicios", {})
	if lidos is Dictionary:
		inicios = lidos
	if inicios.has(4):              # terminou a torre numa versão sem epílogo: ele já fica liberado
		liberado = maxi(liberado, 4)
