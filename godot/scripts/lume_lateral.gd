extends "res://scripts/lume.gd"
## A Lume de lado (modo plataforma). Reaproveita tudo da Lume da praça (lampião, óleo, facho, gancho,
## acolher, sons e animação) e troca só o movimento: corre, pula (Espaço/A), bate as asas no ar uma vez
## por salto (Shift/B, ou pular de novo no ar) e plana segurando o pulo ou as asas.
## Tempos de folga: o pulo vale até COYOTE depois de sair da beirada e fica guardado por BUFFER antes de pousar.

const CORRE := 200.0
const GRAV := 1500.0
const PULO := 560.0             # ~105 px de altura
const PULO_ASA := 470.0         # o segundo impulso, das asas
const CORTE := 2.2              # soltar o pulo cedo encurta o salto (gravidade extra enquanto sobe)
const QUEDA_MAX := 640.0
const PLANA := 95.0             # queda máxima planando
const COYOTE := 0.1
const BUFFER := 0.12
const SOMBRA_PES2 := preload("res://assets/pecas/sombra-contato.png")

var entrada_forcada := 0.0      # demonstração: -1, 0 ou 1
var pulo_forcado := false       # demonstração: pula neste quadro
var segura_forcado := false     # demonstração: segura o pulo (planar)
var _no_ar_t := 0.0
var _buffer := 0.0
var _asa_disponivel := true
var _chao_seguro := Vector2.ZERO
var _planando := false
var _pouso := 0.0                 # agachada por um instante ao tocar o chão


func _ready() -> void:
	super()
	so_lado = true
	dir_sprite = 1
	motion_mode = CharacterBody2D.MOTION_MODE_GROUNDED
	floor_snap_length = 10.0
	floor_max_angle = deg_to_rad(50.0)
	collision_mask = 1
	_chao_seguro = global_position


func _physics_process(dt: float) -> void:
	var cap := _cap()
	var livre: bool = cap == null or cap.livre()
	var x := Input.get_axis("esquerda", "direita")
	if entrada_forcada != 0.0:
		x = entrada_forcada
	if not livre:
		x = 0.0
	if absf(x) > 0.2:
		face = signf(x)
	# sem mouse nem alavanca, o facho sai para a frente; cima e baixo inclinam
	ultima_dir = Vector2(face, Input.get_axis("cima", "baixo") * 0.9).normalized()

	var no_chao := is_on_floor()
	var tau := (0.06 if absf(x) > 0.1 else 0.05) if no_chao else 0.14
	velocity.x = lerpf(velocity.x, x * CORRE, 1.0 - exp(-dt / tau))
	if no_chao:
		if _no_ar_t > 0.25:
			_pouso = 0.09
		_no_ar_t = 0.0
		_asa_disponivel = true
	else:
		_no_ar_t += dt

	var pediu := (Input.is_action_just_pressed("pular") or pulo_forcado) and livre
	pulo_forcado = false
	if pediu:
		_buffer = BUFFER
	_buffer -= dt
	if _buffer > 0.0 and _no_ar_t < COYOTE:
		velocity.y = -PULO
		_buffer = 0.0
		_no_ar_t = COYOTE
		_mola_v -= 1.4                       # amassa ao tomar impulso
	elif pediu and _no_ar_t >= COYOTE:
		bater_asas()
	if Input.is_action_just_pressed("asas") and livre:
		bater_asas()

	var segura := Input.is_action_pressed("pular") or Input.is_action_pressed("asas") or segura_forcado
	var g := GRAV
	if velocity.y < 0.0 and not segura:
		g *= CORTE
	velocity.y = minf(velocity.y + g * dt, QUEDA_MAX)
	_planando = not no_chao and segura and velocity.y > PLANA and _no_ar_t > 0.2 and lampiao_na_mao
	if _planando:
		velocity.y = move_toward(velocity.y, PLANA, GRAV * 2.0 * dt)
	move_and_slide()

	if is_on_floor() and (cap == null or not cap.has_method("chao_seguro") or cap.chao_seguro(global_position)):
		_chao_seguro = global_position
	if cap and cap.has_method("caiu") and cap.caiu(global_position):
		global_position = _chao_seguro
		velocity = Vector2.ZERO
		_gastar(10.0)
		cap.respingo()

	_vel_base = Vector2(velocity.x, 0.0) if is_on_floor() else Vector2.ZERO
	_atualizar_facho()
	_atualizar_oleo(dt)
	_inv -= dt
	_frio = maxf(0.0, _frio - dt * 0.5)
	# Espaço e A são do pulo aqui; interagir fica com E, Enter e X
	if Input.is_action_just_pressed("interagir") and not Input.is_action_just_pressed("pular"):
		interagir()
	_animar(dt)
	queue_redraw()


## No ar: um bater de asas por salto. No chão, as asas são um pulo.
func bater_asas() -> void:
	if is_on_floor() or _no_ar_t < COYOTE:
		_buffer = BUFFER
		return
	if not _asa_disponivel:
		return
	_asa_disponivel = false
	velocity.y = -PULO_ASA
	velocity.x += face * 40.0
	_asas_anim = ASAS_ANIM
	_erguer_t = 0.0


func _animar(dt: float) -> void:
	if _planando and _asas_anim <= 0.0:
		_asas_anim = ASAS_ANIM          # planando, as asas batem devagar sem parar
	_pouso = maxf(0.0, _pouso - dt)
	super(dt)


## No ar: subindo, no alto e caindo (folha lume-pulo); ao pousar, um instante agachada.
func _quadro_proprio() -> Array:
	if _asas_anim > 0.0 or _erguer_t > 0.0 or not lampiao_na_mao:
		return []
	if is_on_floor():
		return ["lume-pulo", 0] if _pouso > 0.0 else []
	if velocity.y < -220.0:
		return ["lume-pulo", 1]
	if velocity.y < 220.0:
		return ["lume-pulo", 2]
	return ["lume-pulo", 3]


func _draw() -> void:
	# sombra só quando os pés estão no chão (no ar ela ficaria flutuando)
	if not is_on_floor():
		return
	var t := SOMBRA_PES2
	draw_texture_rect(t, Rect2(-34, -7, 68, 14), false)
	draw_texture_rect(t, Rect2(-18, -4, 36, 8), false)
