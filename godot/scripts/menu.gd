extends CanvasLayer
## Menu de pausa (Esc ou Start), no espírito do Favo Fundo: uma lista só, sobre um painel pintado.
## ↑ ↓ escolhe, ← → ajusta (volumes, capítulo, tela cheia, idioma), Enter/E/A confirma, Esc/B volta.
## Mouse e toque: passar por cima escolhe, clicar confirma (no capítulo: troca, ou vai até o escolhido);
## a seta ▸ avança e clicar na barra do volume ajusta.

const AMBAR := Color(1.0, 0.75, 0.32)
const AMBAR_CLARO := Color(1.0, 0.84, 0.45)
const CREME := Color(0.94, 0.89, 0.81)
const APAGADO := Color(0.72, 0.66, 0.6)
const PAINEL := preload("res://assets/pecas/painel-menu.png")
const LANTERNA := preload("res://assets/pecas/painel-menu-lanterna.png")
const LARG := 500.0
const LINHA := 27.0
const VOLUMES := [["geral", "Volume geral"], ["ambiente", "Chuva e ambiente"], ["efeitos", "Passos e efeitos"]]

var _tela: Control
var _sel := 0
var _cap_escolhido := 1          # capítulo mostrado na linha "Capítulo" (Enter vai até ele)
var _pausado_antes := false
var _itens: Array = []           # [tipo, rótulo, dado]; tipo: acao, capitulo, volume, tela, idioma, espaco
var _caixa := Rect2()
var _y0 := 0.0


func _ready() -> void:
	layer = 30
	add_to_group("menu")
	process_mode = Node.PROCESS_MODE_ALWAYS
	_tela = Control.new()
	_tela.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tela.mouse_filter = Control.MOUSE_FILTER_STOP
	_tela.draw.connect(_desenhar)
	_tela.gui_input.connect(_mouse)
	add_child(_tela)
	_itens = [["acao", "Continuar", fechar],
		["capitulo", "Capítulo", null],
		["modo", "Jogo", null],
		["acao", "Recomeçar o capítulo", _recomecar],
		["espaco", "", null]]
	for v in VOLUMES:
		_itens.append(["volume", v[1], v[0]])
	_itens.append(["tela", "Tela cheia", null])
	_itens.append(["idioma", "Idioma", null])
	if not OS.has_feature("web"):           # no navegador, fechar a aba é o sair
		_itens.append(["espaco", "", null])
		_itens.append(["acao", "Sair do jogo", func(): get_tree().quit()])
	visible = false


func abrir() -> void:
	_pausado_antes = get_tree().paused     # um diálogo pode já estar pausando o jogo
	_sel = 0
	_cap_escolhido = Progresso.capitulo
	visible = true
	get_tree().paused = true
	_tela.queue_redraw()


func fechar() -> void:
	visible = false
	get_tree().paused = _pausado_antes


func _recomecar() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _unhandled_input(e: InputEvent) -> void:
	if not visible and e.is_action_pressed("menu"):
		abrir()
		get_viewport().set_input_as_handled()


func _input(e: InputEvent) -> void:
	if not visible or e is InputEventMouse:
		return
	var usou := true
	if e.is_action_pressed("menu", false) or e.is_action_pressed("ui_cancel"):
		fechar()
	elif e.is_action_pressed("ui_up", true):
		_mover(-1)
	elif e.is_action_pressed("ui_down", true):
		_mover(1)
	elif e.is_action_pressed("ui_left", true):
		_ajustar(-1)
	elif e.is_action_pressed("ui_right", true):
		_ajustar(1)
	elif e.is_action_pressed("ui_accept") or e.is_action_pressed("interagir"):
		_confirmar()
	else:
		usou = false
	if usou:
		get_viewport().set_input_as_handled()
		_tela.queue_redraw()


func _mover(d: int) -> void:
	for _i in _itens.size():
		_sel = posmod(_sel + d, _itens.size())
		if _itens[_sel][0] != "espaco":
			return


func _ajustar(d: int) -> void:
	var it: Array = _itens[_sel]
	match it[0]:
		"volume":
			Opcoes.definir_volume(it[2], Opcoes.volumes[it[2]] + 10.0 * d)
		"capitulo":
			_cap_escolhido = clampi(_cap_escolhido + d, 1, Progresso.liberado)
		"tela":
			Opcoes.definir_tela_cheia(not Opcoes.tela_cheia)
		"idioma":
			Opcoes.definir_idioma("pt" if Opcoes.idioma == "en" else "en")
		"modo":
			Progresso.trocar_modo()


func _confirmar() -> void:
	var it: Array = _itens[_sel]
	match it[0]:
		"acao":
			it[2].call()
		"capitulo":
			if _cap_escolhido == Progresso.capitulo:
				_ajustar(1 if _cap_escolhido < Progresso.liberado else 1 - Progresso.liberado)
			else:
				Progresso.jogar(_cap_escolhido)
		"modo":
			Progresso.trocar_modo()
		"tela", "idioma":
			_ajustar(1)
		"volume":
			_ajustar(1 if Opcoes.volumes[it[2]] < 100.0 else -10)


## Texto do valor de cada linha ajustável.
func _valor(it: Array) -> String:
	match it[0]:
		"capitulo":
			return "%d. %s" % [_cap_escolhido, tr(Progresso.NOMES[_cap_escolhido - 1])]
		"modo":
			return tr("Praça, de cima") if Progresso.modo == "praca" else tr("Plataforma, de lado")
		"tela":
			return tr("ligada") if Opcoes.tela_cheia else tr("desligada")
		"idioma":
			return "Português" if Opcoes.idioma != "en" else "English"
	return ""


func _altura(it: Array) -> float:
	return 9.0 if it[0] == "espaco" else LINHA


func _desenhar() -> void:
	var t := _tela
	var tam := t.size
	var fonte := ThemeDB.fallback_font
	t.draw_rect(Rect2(Vector2.ZERO, tam), Color(0.02, 0.02, 0.05, 0.62))
	var alt := 0.0
	for it in _itens:
		alt += _altura(it)
	# moldura: lanterna e título em cima, a lista, a ajuda embaixo
	var lt := LANTERNA.get_size() * 0.82
	var moldura := Rect2((tam.x - LARG) / 2.0 - 18.0, 0.0, LARG + 36.0, lt.y + 40.0 + alt + 62.0)
	moldura.position.y = (tam.y - moldura.size.y) / 2.0
	_caixa = moldura.grow(-18.0)
	var est := StyleBoxTexture.new()
	est.texture = PAINEL
	est.set_texture_margin_all(46.0)
	t.draw_style_box(est, moldura)
	var cx := moldura.get_center().x
	# a lanterna do topo, na proporção dela (a moldura estica, ela não)
	t.draw_texture_rect(LANTERNA, Rect2(Vector2(cx - lt.x / 2.0, moldura.position.y + 1.0), lt), false)
	_texto(fonte, tr("Pausa"), Vector2(cx, moldura.position.y + lt.y + 22.0), 26, AMBAR, true)
	_y0 = moldura.position.y + lt.y + 34.0
	var y := _y0
	for i in _itens.size():
		var it: Array = _itens[i]
		var a := _altura(it)
		if it[0] == "espaco":
			t.draw_line(Vector2(cx - 150, y + a / 2), Vector2(cx + 150, y + a / 2), Color(0.94, 0.85, 0.66, 0.18), 1.0)
			y += a
			continue
		var sel := i == _sel
		var faixa := Rect2(_caixa.position.x + 44.0, y + 2.0, LARG - 88.0, a - 4.0)
		if sel:
			t.draw_rect(faixa, Color(1.0, 0.71, 0.15, 0.16))
			t.draw_rect(Rect2(faixa.position, Vector2(3, faixa.size.y)), AMBAR)
		var cor := AMBAR_CLARO if sel else CREME
		var base := y + a / 2.0 + 6.0
		if it[0] == "acao":
			_texto(fonte, tr(it[1]), Vector2(cx, base), 17, cor, true)
		else:
			_texto(fonte, tr(it[1]), Vector2(faixa.position.x + 18.0, base), 16, cor, false)
			var dir := faixa.end.x - 18.0
			if it[0] == "volume":
				var v: float = Opcoes.volumes[it[2]]
				var pct := "%d%%" % v
				_texto(fonte, pct, Vector2(dir, base), 15, cor if sel else APAGADO, false, true)
				var barra := _barra(faixa)
				t.draw_rect(barra, Color(0.2, 0.18, 0.24))
				t.draw_rect(Rect2(barra.position, Vector2(barra.size.x * v / 100.0, barra.size.y)), AMBAR if sel else Color(0.78, 0.6, 0.32))
			else:
				var val := _valor(it)
				var w := fonte.get_string_size(val, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
				var setas: bool = sel and not (it[0] == "capitulo" and Progresso.liberado == 1)
				_texto(fonte, ("◂  " if setas else "") + val + ("  ▸" if setas else ""), Vector2(dir, base), 16, cor, false, true)
				if it[0] == "capitulo" and _cap_escolhido != Progresso.capitulo and sel:
					_texto(fonte, tr("Enter para ir"), Vector2(dir - w - 40.0, base), 13, APAGADO, false, true)
		y += a
	var ajuda := tr("↑ ↓ escolhe  ·  ← → ajusta  ·  Enter confirma  ·  Esc volta")
	_texto(fonte, ajuda, Vector2(cx, y + 26.0), 12, Color(0.9, 0.78, 0.6), true)


## A barra do volume, entre o rótulo e a porcentagem.
func _barra(faixa: Rect2) -> Rect2:
	return Rect2(faixa.position.x + 196.0, faixa.get_center().y - 4.0, faixa.size.x - 196.0 - 70.0, 8.0)


func _texto(fonte: Font, s: String, p: Vector2, tam: int, cor: Color, centro: bool, direita := false) -> void:
	var w := fonte.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
	var x := p.x - (w / 2.0 if centro else (w if direita else 0.0))
	_tela.draw_string(fonte, Vector2(x + 1, p.y + 1), s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, Color(0, 0, 0, 0.55))
	_tela.draw_string(fonte, Vector2(x, p.y), s, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, cor)


## Linha da lista debaixo de um ponto da tela (-1 se nenhuma).
func _linha_em(p: Vector2) -> int:
	if p.x < _caixa.position.x + 44.0 or p.x > _caixa.end.x - 44.0:
		return -1
	var y := _y0
	for i in _itens.size():
		var a := _altura(_itens[i])
		if p.y >= y and p.y < y + a:
			return -1 if _itens[i][0] == "espaco" else i
		y += a
	return -1


func _mouse(e: InputEvent) -> void:
	if e is InputEventMouseMotion:
		var i := _linha_em(e.position)
		if i >= 0 and i != _sel:
			_sel = i
			_tela.queue_redraw()
	elif e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
		var i := _linha_em(e.position)
		if i < 0:
			return
		_sel = i
		var it: Array = _itens[i]
		var faixa_dir := _caixa.end.x - 44.0
		if it[0] == "volume":
			var barra := _barra(Rect2(_caixa.position.x + 44.0, 0, LARG - 88.0, 0))
			var f := clampf((e.position.x - barra.position.x) / barra.size.x, 0.0, 1.0)
			Opcoes.definir_volume(it[2], snappedf(f * 100.0, 5.0))
		elif it[0] in ["capitulo", "tela", "idioma"] and e.position.x > faixa_dir - 40.0:
			_ajustar(1)                   # a seta ▸
		else:
			_confirmar()
		_tela.queue_redraw()
