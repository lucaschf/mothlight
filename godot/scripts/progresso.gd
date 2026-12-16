extends Node
## O que passa de um capítulo para o outro, salvo em user://progresso.cfg:
## o capítulo em jogo, até onde já foi liberado e, para cada capítulo, as Brasas e escolhas com que ele começa.
## Toda vez que a praça carrega, o capítulo começa do seu ponto de partida: recomeçar ou jogar de novo
## não leva junto uma Brasa gasta no meio da tentativa anterior.
## `-- --cap2` e `-- --cap3` começam direto num capítulo; nesses modos de teste nada é lido nem salvo.

const ARQUIVO := "user://progresso.cfg"
const ULTIMO := 3
const NOMES := ["A biblioteca", "A botica", "A torre"]

var capitulo := 1
var liberado := 1                 # o maior capítulo que já dá para escolher no menu
var brasas := 5
var escolhas := {}
var inicios := {}                 # capítulo -> {"brasas", "escolhas"} com que ele começa (4 = depois do último)
var _teste := false


func _enter_tree() -> void:
	var args := OS.get_cmdline_user_args()
	for a in ["--demo", "--capitulo", "--anim", "--mapa", "--toque", "--cap2", "--cap3"]:
		if a in args:
			_teste = true
	if not _teste:
		_carregar()
	if "--cap2" in args:
		capitulo = 2
	if "--cap3" in args:
		capitulo = 3
	liberado = maxi(liberado, capitulo)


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
	cfg.set_value("progresso", "capitulo", capitulo)
	cfg.set_value("progresso", "liberado", liberado)
	cfg.set_value("progresso", "inicios", inicios)
	cfg.save(ARQUIVO)


func _carregar() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(ARQUIVO) != OK:
		return
	liberado = clampi(int(cfg.get_value("progresso", "liberado", 1)), 1, ULTIMO)
	capitulo = clampi(int(cfg.get_value("progresso", "capitulo", 1)), 1, liberado)
	var lidos = cfg.get_value("progresso", "inicios", {})
	if lidos is Dictionary:
		inicios = lidos
