extends CanvasLayer
## Menu de pausa (Esc ou Start): volumes, tela cheia, recomeçar e sair.
## Funciona com mouse, teclado (setas mudam o foco e os volumes) e controle.

const AMBAR := Color(1.0, 0.75, 0.32)
const CREME := Color(0.94, 0.89, 0.81)

var _painel: PanelContainer
var _primeiro: Control
var _pausado_antes := false


func _ready() -> void:
	layer = 30
	add_to_group("menu")
	process_mode = Node.PROCESS_MODE_ALWAYS
	var fundo := ColorRect.new()
	fundo.color = Color(0.02, 0.02, 0.05, 0.6)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)
	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	fundo.add_child(centro)
	_painel = PanelContainer.new()
	_painel.theme = _tema()
	centro.add_child(_painel)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	_painel.add_child(col)
	var titulo := Label.new()
	titulo.text = "Pausa"
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 28)
	titulo.add_theme_color_override("font_color", AMBAR)
	col.add_child(titulo)
	var grade := GridContainer.new()
	grade.columns = 3
	grade.add_theme_constant_override("h_separation", 16)
	grade.add_theme_constant_override("v_separation", 10)
	col.add_child(grade)
	for par in [["geral", "Volume geral"], ["ambiente", "Chuva e ambiente"], ["efeitos", "Passos e efeitos"]]:
		_linha_volume(grade, par[0], par[1])
	var cheia := CheckButton.new()
	cheia.text = "Tela cheia (F11)"
	cheia.button_pressed = Opcoes.tela_cheia
	cheia.toggled.connect(Opcoes.definir_tela_cheia)
	visibility_changed.connect(func(): cheia.set_pressed_no_signal(Opcoes.tela_cheia))
	col.add_child(cheia)
	var linha_idioma := HBoxContainer.new()
	linha_idioma.add_theme_constant_override("separation", 16)
	var rotulo_idioma := Label.new()
	rotulo_idioma.text = "Idioma"
	linha_idioma.add_child(rotulo_idioma)
	var idioma := OptionButton.new()
	idioma.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	idioma.add_item("Português")
	idioma.add_item("English")
	idioma.selected = 1 if Opcoes.idioma == "en" else 0
	idioma.item_selected.connect(func(i: int): Opcoes.definir_idioma("en" if i == 1 else "pt"))
	linha_idioma.add_child(idioma)
	col.add_child(linha_idioma)
	for par in [["Continuar", fechar], ["Recomeçar o capítulo", _recomecar], ["Sair do jogo", func(): get_tree().quit()]]:
		var b := Button.new()
		b.text = par[0]
		b.pressed.connect(par[1])
		col.add_child(b)
	visible = false


func _linha_volume(grade: GridContainer, chave: String, rotulo: String) -> void:
	var l := Label.new()
	l.text = rotulo
	grade.add_child(l)
	var s := HSlider.new()
	s.min_value = 0
	s.max_value = 100
	s.step = 5
	s.value = Opcoes.volumes[chave]
	s.custom_minimum_size = Vector2(220, 24)
	s.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	grade.add_child(s)
	var n := Label.new()
	n.text = "%d%%" % s.value
	n.custom_minimum_size = Vector2(52, 0)
	grade.add_child(n)
	s.value_changed.connect(func(v: float):
		Opcoes.definir_volume(chave, v)
		n.text = "%d%%" % v)
	if _primeiro == null:
		_primeiro = s


func _unhandled_input(e: InputEvent) -> void:
	if e.is_action_pressed("menu"):
		if visible:
			fechar()
		else:
			abrir()
		get_viewport().set_input_as_handled()


func abrir() -> void:
	_pausado_antes = get_tree().paused     # um diálogo pode já estar pausando o jogo
	visible = true
	get_tree().paused = true
	_primeiro.grab_focus()


func fechar() -> void:
	visible = false
	get_tree().paused = _pausado_antes


func _recomecar() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _tema() -> Theme:
	var t := Theme.new()
	t.default_font_size = 18
	var painel := StyleBoxFlat.new()
	painel.bg_color = Color(0.06, 0.05, 0.08, 0.95)
	painel.border_color = Color(0.94, 0.85, 0.66, 0.45)
	painel.set_border_width_all(2)
	painel.set_corner_radius_all(6)
	painel.set_content_margin_all(28)
	t.set_stylebox("panel", "PanelContainer", painel)
	for tipo in ["Label", "Button", "CheckButton"]:
		t.set_color("font_color", tipo, CREME)
	for tipo in ["Button", "CheckButton"]:
		t.set_color("font_hover_color", tipo, AMBAR)
		t.set_color("font_focus_color", tipo, AMBAR)
		t.set_color("font_pressed_color", tipo, AMBAR)
	var botao := StyleBoxFlat.new()
	botao.bg_color = Color(0.12, 0.11, 0.16)
	botao.set_corner_radius_all(4)
	botao.set_content_margin_all(8)
	var foco := botao.duplicate()
	foco.bg_color = Color(0.2, 0.17, 0.22)
	foco.border_color = AMBAR
	foco.set_border_width_all(1)
	t.set_stylebox("normal", "Button", botao)
	t.set_stylebox("hover", "Button", foco)
	t.set_stylebox("focus", "Button", foco)
	t.set_stylebox("pressed", "Button", foco)
	var trilho := StyleBoxFlat.new()
	trilho.bg_color = Color(0.2, 0.19, 0.25)
	trilho.set_content_margin_all(3)
	trilho.set_corner_radius_all(3)
	var cheio := trilho.duplicate()
	cheio.bg_color = AMBAR
	t.set_stylebox("slider", "HSlider", trilho)
	t.set_stylebox("grabber_area", "HSlider", cheio)
	t.set_stylebox("grabber_area_highlight", "HSlider", cheio)
	var foco_s := StyleBoxFlat.new()
	foco_s.draw_center = false
	foco_s.border_color = AMBAR
	foco_s.set_border_width_all(1)
	foco_s.set_expand_margin_all(4)
	t.set_stylebox("focus", "HSlider", foco_s)
	return t
