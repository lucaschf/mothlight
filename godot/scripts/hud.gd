extends Control
## Óleo, Brasas, objetivo, avisos, o frio quando uma sombra toca a Lume, diálogos com retrato e escolhas,
## e o painel de fim de capítulo. Durante diálogo e painel o resto do jogo fica pausado.

signal dialogo_fim(escolha: int)

const RETRATOS := {
	"Lume": preload("res://assets/pecas/retrato-lume.png"),
	"Dona Espiral": preload("res://assets/pecas/retrato-espiral.png"),
	"Dona Espiral (atrás da porta)": preload("res://assets/pecas/retrato-espiral.png"),
	"Bergamota": preload("res://assets/pecas/retrato-bergamota.png"),
	"Tique": preload("res://assets/pecas/retrato-tique.png"),
}
const CREME := Color(0.94, 0.89, 0.81)
const MEDIDOR := preload("res://assets/pecas/medidor-oleo.png")
const MIOLO := Rect2(350, 98, 1630, 237)       # o vidro por dentro do tubo, em pixels da peça
const BRASA_ACESA := preload("res://assets/pecas/brasa-acesa.png")
const BRASA_APAGADA := preload("res://assets/pecas/brasa-apagada.png")
const AMBAR := Color(1.0, 0.75, 0.32)

var oleo := 100.0
var _aviso := ""
var _aviso_t := 0.0
var _lume: Node
var _cap: Node
# diálogo
var _nome := ""
var _paginas: Array = []
var _opcoes: Array = []
var _pag := 0
var _letras := 0.0
var _sel := 0
var _aberto_t := 0.0
var _fechou_ms := -10000
var _avanco_pedido := false      # usado pelo modo de demonstração no lugar da tecla
var _no_controle := false        # último aparelho usado: muda a tecla mostrada (E ou A)
# fim
var _fim_titulo := ""
var _fim_linhas: Array = []
var _fim_rodape := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	await get_tree().process_frame
	_lume = get_tree().get_first_node_in_group("lume")
	_cap = get_tree().get_first_node_in_group("capitulo")
	if _lume:
		_lume.oleo_mudou.connect(func(v): oleo = v)
		_lume.aviso.connect(mostrar)
	if preload("res://scripts/toque.gd").precisa():
		mostrar("Esquerda: andar.  Segure à direita para mirar o facho.  E: interagir.", 6.0)
	else:
		mostrar("Segure o botão do mouse (ou Q) para mirar o facho.  Shift: asas.  E: interagir.  Esc: menu.", 5.0)


func _input(ev: InputEvent) -> void:
	if ev is InputEventJoypadButton or (ev is InputEventJoypadMotion and absf(ev.axis_value) > 0.5):
		_no_controle = true
	elif ev is InputEventKey or ev is InputEventMouseButton:
		_no_controle = false


## O que a Lume pode usar agora: [posição no mundo, verbo], ou vazio.
func _alvo_acao() -> Array:
	if not _lume or not _cap or em_dialogo() or _fim_titulo != "" or not _cap.livre():
		return []
	if _cap.has_method("acao_extra"):
		var extra: Array = _cap.acao_extra()
		if not extra.is_empty():
			return extra
	var g: Node2D = _lume._gancho_perto()
	if g:
		var verbo := "pegar" if g.com_lampiao else ("pendurar" if _lume.lampiao_na_mao else "")
		return [g.global_position + Vector2(20, -118), verbo] if verbo != "" else []
	for m in get_tree().get_nodes_in_group("moradoras"):
		if m.visible and m.global_position.distance_to(_lume.global_position) < 70.0:
			return [m.global_position + Vector2(0, -125), "falar"]
	return []


func _desenhar_acao(fonte: Font) -> void:
	var alvo := _alvo_acao()
	if alvo.is_empty():
		return
	var p: Vector2 = get_viewport().get_canvas_transform() * (alvo[0] as Vector2)
	p.y += sin(Time.get_ticks_msec() / 260.0) * 3.0
	var tecla := "A" if _no_controle else "E"
	var verbo: String = tr(alvo[1])
	var wv := fonte.get_string_size(verbo, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
	var caixa := Rect2(p.x - (34 + 8 + wv + 12) / 2, p.y - 17, 34 + 8 + wv + 12, 34)
	var fundo := StyleBoxFlat.new()
	fundo.bg_color = Color(0.05, 0.04, 0.07, 0.8)
	fundo.set_corner_radius_all(17)
	draw_style_box(fundo, caixa)
	var tecla_r := Rect2(caixa.position + Vector2(4, 4), Vector2(26, 26))
	var cap := StyleBoxFlat.new()
	cap.bg_color = AMBAR if not _no_controle else Color(0.45, 0.78, 0.42)
	cap.set_corner_radius_all(13 if _no_controle else 6)
	draw_style_box(cap, tecla_r)
	var wt := fonte.get_string_size(tecla, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
	draw_string(fonte, Vector2(tecla_r.get_center().x - wt / 2, tecla_r.end.y - 7), tecla, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(0.08, 0.06, 0.08))
	draw_string(fonte, Vector2(tecla_r.end.x + 8, caixa.end.y - 11), verbo, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, CREME)


func mostrar(texto: String, tempo := 3.5) -> void:
	_aviso = tr(texto)
	_aviso_t = tempo


## Mesmo efeito de apertar interagir no diálogo (para o roteiro de demonstração).
func avancar() -> void:
	_avanco_pedido = true


func tem_opcoes() -> bool:
	return em_dialogo() and not _opcoes.is_empty()


func em_dialogo() -> bool:
	return not _paginas.is_empty()


## Diálogo aberto, painel de fim ou acabou de fechar um (a mesma tecla não deve agir de novo).
func ocupado() -> bool:
	return em_dialogo() or _fim_titulo != "" or Time.get_ticks_msec() - _fechou_ms < 250


## Mostra as páginas e devolve a opção escolhida (0 quando não há opções).
func dizer(nome: String, paginas: Array, opcoes: Array = []) -> int:
	_nome = nome
	_paginas = paginas.map(func(p): return tr(p))
	_opcoes = opcoes.map(func(o): return tr(o))
	_pag = 0
	_letras = 0.0
	_sel = 0
	_aberto_t = 0.0
	get_tree().paused = true
	return await dialogo_fim


func fim(titulo: String, linhas: Array, rodape := "E ou Espaço para jogar de novo") -> void:
	_fim_rodape = rodape
	_fim_titulo = tr(titulo)
	_fim_linhas = linhas.map(func(l): return tr(l))
	_aberto_t = 0.0
	get_tree().paused = true


func _process(dt: float) -> void:
	_aviso_t -= dt
	_aberto_t += dt
	var menu := get_tree().get_first_node_in_group("menu") as CanvasLayer
	if menu and menu.visible:
		pass                              # com o menu aberto, as teclas são do menu
	elif em_dialogo():
		_avancar_dialogo(dt)
	elif _fim_titulo != "" and _aberto_t > 0.8 and Input.is_action_just_pressed("interagir"):
		get_tree().paused = false
		get_tree().reload_current_scene()
	queue_redraw()


func _avancar_dialogo(dt: float) -> void:
	var texto: String = _paginas[_pag]
	_letras = minf(texto.length(), _letras + dt * 45.0)
	var ultima := _pag == _paginas.size() - 1
	if ultima and _letras >= texto.length() and not _opcoes.is_empty():
		if Input.is_action_just_pressed("cima"):
			_sel = posmod(_sel - 1, _opcoes.size())
		if Input.is_action_just_pressed("baixo"):
			_sel = posmod(_sel + 1, _opcoes.size())
	if _aberto_t < 0.15 or not (Input.is_action_just_pressed("interagir") or _avanco_pedido):
		return
	_avanco_pedido = false
	if _letras < texto.length():
		_letras = texto.length()
	elif not ultima:
		_pag += 1
		_letras = 0.0
	else:
		_paginas = []
		_fechou_ms = Time.get_ticks_msec()
		get_tree().paused = false
		dialogo_fim.emit(_sel)


func _draw() -> void:
	var fonte := ThemeDB.fallback_font
	var tam := get_viewport_rect().size
	if _lume and _lume.frio() > 0.0:
		draw_rect(Rect2(Vector2.ZERO, tam), Color(0.27, 0.39, 0.67, 0.18 * _lume.frio()))
	_desenhar_medidor()
	if _cap:
		# Brasas: acesas na frente, as gastas apagadas no fim da fila
		var e := 24.0 / BRASA_ACESA.get_height()
		for i in 5:
			var tex: Texture2D = BRASA_ACESA if i < _cap.brasas else BRASA_APAGADA
			var pulso := 1.0 + (0.04 * sin(Time.get_ticks_msec() / 260.0 + i) if i < _cap.brasas else 0.0)
			var tam_b := tex.get_size() * e * pulso
			draw_texture_rect(tex, Rect2(Vector2(34 + i * 27, 72) - tam_b / 2, tam_b), false)
		draw_string(fonte, Vector2(170, 77), tr("brasas"), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.78, 0.8, 0.86))
		if _lume and _lume.chama:
			# capítulo 2: quanto a chama quente ainda aguenta na chuva
			var c: float = clampf(_lume.calor, 0.0, 1.0)
			var piscar := c < 0.35 and int(Time.get_ticks_msec() / 180) % 2 == 0
			var tam_c := BRASA_ACESA.get_size() * (26.0 / BRASA_ACESA.get_height())
			draw_texture_rect(BRASA_ACESA, Rect2(Vector2(34, 108) - tam_c / 2, tam_c), false, Color(1, 1, 1, 0.5 if piscar else 1.0))
			draw_rect(Rect2(56, 101, 150, 14), Color(0.05, 0.04, 0.07, 0.75))
			draw_rect(Rect2(58, 103, 146 * c, 10), Color(1.0, 0.55 + 0.25 * c, 0.25))
			draw_rect(Rect2(56, 101, 150, 14), Color(0.94, 0.85, 0.66, 0.5), false, 1.5)
			draw_string(fonte, Vector2(216, 113), tr("chama quente"), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.78, 0.8, 0.86))
		var obj: String = tr(_cap.objetivo())
		if obj != "":
			var w := fonte.get_string_size(obj, HORIZONTAL_ALIGNMENT_LEFT, -1, 15).x
			draw_string(fonte, Vector2(tam.x - 24 - w, 36), obj, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color(0.85, 0.87, 0.93, 0.9))
		if _cap.mariposas > 0:
			var t := tr("mariposas: %d") % _cap.mariposas
			var w2 := fonte.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
			draw_string(fonte, Vector2(tam.x - 24 - w2, 58), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color(0.9, 0.92, 1.0, 0.75))
	_desenhar_acao(fonte)
	if _aviso_t > 0.0 and not em_dialogo():
		var w := fonte.get_string_size(_aviso, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x + 40
		var r := Rect2(tam.x / 2 - w / 2, tam.y - 72, w, 34)
		draw_rect(r, Color(0.05, 0.04, 0.07, 0.75))
		draw_string(fonte, Vector2(r.position.x + 20, r.position.y + 23), _aviso, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, CREME)
	if em_dialogo():
		_desenhar_dialogo(fonte, tam)
	if _fim_titulo != "":
		_desenhar_fim(fonte, tam)


## Tubo de vidro com o óleo dentro: o líquido é pintado primeiro e o vidro e a moldura vão por cima.
func _desenhar_medidor() -> void:
	var e := 250.0 / MEDIDOR.get_width()
	var o := Vector2(16, 10)
	var miolo := Rect2(o + MIOLO.position * e, MIOLO.size * e)
	var frac := clampf(oleo / 100.0, 0.0, 1.0)
	if frac > 0.0:
		var baixo := oleo < 25.0
		var cor := Color(0.95, 0.42, 0.22) if baixo else Color(1.0, 0.68, 0.2)
		if baixo:
			cor = cor.lightened(0.15 * (0.5 + 0.5 * sin(Time.get_ticks_msec() / 160.0)))
		var r := Rect2(miolo.position, Vector2(miolo.size.x * frac, miolo.size.y))
		draw_rect(r, cor.darkened(0.25))
		draw_rect(Rect2(r.position + Vector2(0, r.size.y * 0.18), Vector2(r.size.x, r.size.y * 0.45)), cor)
		draw_rect(Rect2(r.position + Vector2(0, r.size.y * 0.22), Vector2(r.size.x, r.size.y * 0.12)), cor.lightened(0.45))
		# a superfície do óleo balança um pouquinho
		var borda := r.end.x
		draw_rect(Rect2(borda - 1.5, r.position.y + sin(Time.get_ticks_msec() / 300.0) * 1.0, 1.5, r.size.y), cor.lightened(0.3))
	draw_texture_rect(MEDIDOR, Rect2(o, MEDIDOR.get_size() * e), false, Color.WHITE if oleo > 0.0 else Color(0.6, 0.6, 0.7))


func _desenhar_dialogo(fonte: Font, tam: Vector2) -> void:
	var caixa := Rect2(110, tam.y - 168, tam.x - 220, 148)
	draw_rect(caixa, Color(0.05, 0.04, 0.07, 0.92))
	draw_rect(caixa, Color(0.94, 0.85, 0.66, 0.45), false, 2.0)
	var x := caixa.position.x + 22
	var ret: Texture2D = RETRATOS.get(_nome)
	if ret:
		var quadro := Rect2(caixa.position.x + 14, caixa.position.y + 14, 120, 120)
		draw_rect(quadro, Color(0.12, 0.11, 0.16))
		draw_texture_rect(ret, quadro, false)
		draw_rect(quadro.grow(1), Color(0.08, 0.06, 0.08), false, 3.0)
		draw_rect(quadro.grow(3), Color(0.94, 0.85, 0.66, 0.55), false, 1.5)
		x = quadro.end.x + 18
	var largura := caixa.end.x - 22 - x
	draw_string(fonte, Vector2(x, caixa.position.y + 32), tr(_nome), HORIZONTAL_ALIGNMENT_LEFT, -1, 17, AMBAR)
	var texto: String = _paginas[_pag]
	draw_multiline_string(fonte, Vector2(x, caixa.position.y + 62), texto.substr(0, int(_letras)),
		HORIZONTAL_ALIGNMENT_LEFT, largura, 18, -1, CREME)
	var pronto := _letras >= texto.length()
	if pronto and _pag == _paginas.size() - 1 and not _opcoes.is_empty():
		for i in _opcoes.size():
			var y := caixa.position.y + 98 + i * 24
			var cor := AMBAR if i == _sel else Color(0.7, 0.7, 0.78)
			draw_string(fonte, Vector2(x + 10, y), ("▸  " if i == _sel else "    ") + str(_opcoes[i]), HORIZONTAL_ALIGNMENT_LEFT, -1, 17, cor)
	elif pronto and int(Time.get_ticks_msec() / 400) % 2 == 0:
		draw_string(fonte, Vector2(caixa.end.x - 34, caixa.end.y - 14), "▾", HORIZONTAL_ALIGNMENT_LEFT, -1, 18, AMBAR)


func _desenhar_fim(fonte: Font, tam: Vector2) -> void:
	draw_rect(Rect2(Vector2.ZERO, tam), Color(0.03, 0.03, 0.06, minf(0.75, _aberto_t)))
	var y := tam.y / 2 - 70
	var w := fonte.get_string_size(_fim_titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 32).x
	draw_string(fonte, Vector2(tam.x / 2 - w / 2, y), _fim_titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 32, AMBAR)
	var linhas: Array = _fim_linhas + [tr(_fim_rodape)]
	for i in linhas.size():
		var t: String = linhas[i]
		var wl := fonte.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 18).x
		draw_string(fonte, Vector2(tam.x / 2 - wl / 2, y + 50 + i * 30), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 18,
			CREME if i < linhas.size() - 1 else Color(0.7, 0.7, 0.78))
