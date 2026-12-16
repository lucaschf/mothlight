extends Control
## Controles de toque (celular e tablet): joystick que aparece onde o dedo encosta na metade
## esquerda, segurar na metade direita mira o facho para aquele ponto, e botões de interagir,
## asas e menu. Só é criado quando há tela de toque (ou com `-- --toque` para testar).

const RAIO := 58.0
const AMBAR := Color(1.0, 0.75, 0.32)
const CREME := Color(0.94, 0.89, 0.81)

var _lume: Node2D
var _hud: Node
var _stick_dedo := -1
var _stick_centro := Vector2.ZERO
var _stick_pos := Vector2.ZERO
var _mira_dedo := -1
var _mira_tela := Vector2.ZERO
var _botao_dedo := {}          # dedo -> ação apertada por ele


static func precisa() -> bool:
	return DisplayServer.is_touchscreen_available() or "--toque" in OS.get_cmdline_user_args()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# o toque vira clique do mouse para os menus funcionarem, mas o clique não deve acender o facho
	for e in InputMap.action_get_events("facho"):
		if e is InputEventMouseButton:
			InputMap.action_erase_event("facho", e)
	await get_tree().process_frame
	_lume = get_tree().get_first_node_in_group("lume")
	_hud = get_node_or_null("/root/Praca/HUD/Painel")
	if _hud == null:
		_hud = get_tree().current_scene.get_node_or_null("HUD/Painel")


func _botoes() -> Dictionary:
	var t := get_viewport_rect().size
	return {
		"interagir": [Vector2(t.x - 78, t.y - 86), 40.0, "E"],
		"asas": [Vector2(t.x - 168, t.y - 58), 32.0, tr("asas")],
		"menu": [Vector2(t.x - 34, 104), 22.0, "| |"],
	}


func _em_menu() -> bool:
	var m := get_tree().get_first_node_in_group("menu") as CanvasLayer
	return m != null and m.visible


func _input(ev: InputEvent) -> void:
	if not (ev is InputEventScreenTouch or ev is InputEventScreenDrag) or _em_menu():
		return
	var p: Vector2 = get_global_transform_with_canvas().affine_inverse() * ev.position
	var dedo: int = ev.index
	if ev is InputEventScreenTouch and ev.pressed:
		for acao in _botoes():
			var b: Array = _botoes()[acao]
			if p.distance_to(b[0]) < b[1] + 12.0:
				if acao == "menu":
					var m := get_tree().get_first_node_in_group("menu")
					if m:
						m.abrir()
					return
				_botao_dedo[dedo] = acao
				Input.action_press(acao)
				return
		if _hud and _hud.has_method("em_dialogo") and _hud.em_dialogo():
			# no diálogo, tocar em qualquer lugar avança
			_botao_dedo[dedo] = "interagir"
			Input.action_press("interagir")
			return
		if p.x < get_viewport_rect().size.x * 0.45:
			if _stick_dedo < 0:
				_stick_dedo = dedo
				_stick_centro = p
				_stick_pos = p
		elif _mira_dedo < 0:
			_mira_dedo = dedo
			_mira_tela = ev.position
			_mirar()
	elif ev is InputEventScreenTouch:
		if _botao_dedo.has(dedo):
			Input.action_release(_botao_dedo[dedo])
			_botao_dedo.erase(dedo)
		if dedo == _stick_dedo:
			_stick_dedo = -1
			_mover(Vector2.ZERO)
		if dedo == _mira_dedo:
			_mira_dedo = -1
			if _lume:
				_lume.mira_forcada = Vector2.ZERO
	elif ev is InputEventScreenDrag:
		if dedo == _stick_dedo:
			_stick_pos = p
			var d := (p - _stick_centro).limit_length(RAIO)
			if (p - _stick_centro).length() > RAIO * 1.6:      # o joystick acompanha o dedo
				_stick_centro = p - d
			_mover(d / RAIO)
		elif dedo == _mira_dedo:
			_mira_tela = ev.position


func _mover(v: Vector2) -> void:
	for par in [["esquerda", -v.x], ["direita", v.x], ["cima", -v.y], ["baixo", v.y]]:
		if par[1] > 0.15:
			Input.action_press(par[0], minf(1.0, par[1]))
		else:
			Input.action_release(par[0])


func _mirar() -> void:
	if _lume == null:
		return
	var mundo: Vector2 = get_viewport().get_canvas_transform().affine_inverse() * _mira_tela
	var d: Vector2 = mundo - _lume.facho.global_position
	_lume.mira_forcada = d if d.length() > 4.0 else _lume.ultima_dir


func _process(_dt: float) -> void:
	if _mira_dedo >= 0:
		_mirar()
	queue_redraw()


func _draw() -> void:
	if _em_menu():
		return
	var fonte := ThemeDB.fallback_font
	if _stick_dedo >= 0:
		draw_circle(_stick_centro, RAIO, Color(0.05, 0.04, 0.07, 0.35))
		draw_arc(_stick_centro, RAIO, 0, TAU, 40, Color(CREME, 0.45), 2.0)
		draw_circle(_stick_centro + (_stick_pos - _stick_centro).limit_length(RAIO), 24.0, Color(CREME, 0.55))
	else:
		var t := get_viewport_rect().size
		draw_arc(Vector2(110, t.y - 100), RAIO, 0, TAU, 40, Color(CREME, 0.18), 2.0)
	for acao in _botoes():
		var b: Array = _botoes()[acao]
		var apertado: bool = acao in _botao_dedo.values()
		draw_circle(b[0], b[1], Color(0.05, 0.04, 0.07, 0.6 if apertado else 0.42))
		draw_arc(b[0], b[1], 0, TAU, 40, Color(AMBAR, 0.9 if apertado else 0.55), 2.0)
		var tam := 22 if acao == "interagir" else 14
		var w := fonte.get_string_size(b[2], HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
		draw_string(fonte, b[0] + Vector2(-w / 2, tam * 0.36), b[2], HORIZONTAL_ALIGNMENT_LEFT, -1, tam, CREME)
