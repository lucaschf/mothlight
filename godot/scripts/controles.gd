extends Node
## Cria as ações de entrada (teclado, mouse e controle) ao iniciar.
## Ficam em código para o projeto funcionar sem configurar nada no editor.

func _enter_tree() -> void:
	_acao("esquerda", [KEY_A, KEY_LEFT], [JOY_BUTTON_DPAD_LEFT], JOY_AXIS_LEFT_X, -1.0)
	_acao("direita", [KEY_D, KEY_RIGHT], [JOY_BUTTON_DPAD_RIGHT], JOY_AXIS_LEFT_X, 1.0)
	_acao("cima", [KEY_W, KEY_UP], [JOY_BUTTON_DPAD_UP], JOY_AXIS_LEFT_Y, -1.0)
	_acao("baixo", [KEY_S, KEY_DOWN], [JOY_BUTTON_DPAD_DOWN], JOY_AXIS_LEFT_Y, 1.0)
	_acao("asas", [KEY_SHIFT, KEY_K], [JOY_BUTTON_B, JOY_BUTTON_LEFT_SHOULDER])
	_acao("pular", [KEY_SPACE], [JOY_BUTTON_A])          # só no modo plataforma; Espaço e A também interagem na praça
	_acao("facho", [KEY_Q, KEY_F], [JOY_BUTTON_RIGHT_SHOULDER], JOY_AXIS_TRIGGER_RIGHT, 1.0, MOUSE_BUTTON_LEFT)
	_acao("interagir", [KEY_E, KEY_SPACE, KEY_ENTER], [JOY_BUTTON_A, JOY_BUTTON_X])
	_acao("recomecar", [KEY_R], [JOY_BUTTON_BACK])
	_acao("menu", [KEY_ESCAPE, KEY_P], [JOY_BUTTON_START])
	_acao("tela_cheia", [KEY_F11], [])


func _acao(nome: String, teclas: Array, botoes: Array, eixo := -1, lado := 0.0, mouse := 0) -> void:
	if InputMap.has_action(nome):
		return
	InputMap.add_action(nome, 0.25)
	for t in teclas:
		var e := InputEventKey.new()
		e.physical_keycode = t
		InputMap.action_add_event(nome, e)
	for b in botoes:
		var e := InputEventJoypadButton.new()
		e.button_index = b
		InputMap.action_add_event(nome, e)
	if eixo >= 0:
		var e := InputEventJoypadMotion.new()
		e.axis = eixo
		e.axis_value = lado
		InputMap.action_add_event(nome, e)
	if mouse:
		var e := InputEventMouseButton.new()
		e.button_index = mouse
		InputMap.action_add_event(nome, e)
