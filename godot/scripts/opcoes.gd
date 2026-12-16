extends Node
## Opções do jogador (volumes e tela cheia), salvas em user://opcoes.cfg.
## Cria os canais de som: Ambiente (chuva) e Efeitos (passos e o resto), ambos ligados ao Master.

const ARQUIVO := "user://opcoes.cfg"
const CANAIS := {"geral": "Master", "ambiente": "Ambiente", "efeitos": "Efeitos"}

var volumes := {"geral": 80.0, "ambiente": 70.0, "efeitos": 40.0}
var tela_cheia := false
var idioma := ""                 # "pt" ou "en"; vazio = segue o sistema


func _enter_tree() -> void:
	for nome in ["Ambiente", "Efeitos"]:
		if AudioServer.get_bus_index(nome) < 0:
			AudioServer.add_bus()
			var i := AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, nome)
			AudioServer.set_bus_send(i, "Master")
	var cfg := ConfigFile.new()
	if cfg.load(ARQUIVO) == OK:
		for k in volumes:
			volumes[k] = float(cfg.get_value("som", k, volumes[k]))
		tela_cheia = bool(cfg.get_value("tela", "cheia", false))
		idioma = str(cfg.get_value("jogo", "idioma", ""))
	var en := Translation.new()
	en.locale = "en"
	var textos: Dictionary = preload("res://scripts/textos_en.gd").EN
	for pt in textos:
		en.add_message(pt, textos[pt])
	TranslationServer.add_translation(en)
	if idioma == "":
		idioma = "pt" if OS.get_locale_language() == "pt" else "en"
	for l in ["pt", "en"]:
		if "--" + l in OS.get_cmdline_user_args():   # para testar e tirar fotos num idioma
			idioma = l
	TranslationServer.set_locale(idioma)
	for k in volumes:
		_aplicar_volume(k)
	if tela_cheia:
		_aplicar_tela.call_deferred()


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("tela_cheia"):
		definir_tela_cheia(not tela_cheia)


func definir_volume(k: String, valor: float) -> void:
	volumes[k] = clampf(valor, 0.0, 100.0)
	_aplicar_volume(k)
	salvar()


func definir_tela_cheia(sim: bool) -> void:
	tela_cheia = sim
	_aplicar_tela()
	salvar()


func definir_idioma(l: String) -> void:
	idioma = l
	TranslationServer.set_locale(l)
	salvar()


func salvar() -> void:
	var cfg := ConfigFile.new()
	for k in volumes:
		cfg.set_value("som", k, volumes[k])
	cfg.set_value("tela", "cheia", tela_cheia)
	cfg.set_value("jogo", "idioma", idioma)
	cfg.save(ARQUIVO)


func _aplicar_volume(k: String) -> void:
	var i := AudioServer.get_bus_index(CANAIS[k])
	var v: float = volumes[k] / 100.0
	AudioServer.set_bus_mute(i, v <= 0.001)
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.001)))


func _aplicar_tela() -> void:
	get_window().mode = Window.MODE_FULLSCREEN if tela_cheia else Window.MODE_WINDOWED
