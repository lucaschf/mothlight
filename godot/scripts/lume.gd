extends CharacterBody2D
## Lume: movimento com inércia, bater de asas, lampião (halo), facho mirado e gancho.

signal oleo_mudou(valor: float)
signal aviso(texto: String)

const VEL := 145.0
const ASAS_VEL := 500.0
const ASAS_T := 0.18
const ASAS_RECARGA := 0.6
const ALTURA := 97.0           # altura da Lume na tela, da antena à bota
const Q := preload("res://scripts/lume_quadros.gd")
const TEXTURAS := {
	"lume-8": preload("res://assets/pecas/lume-8.png"),
	"lume-maos-8": preload("res://assets/pecas/lume-maos-8.png"),
	"lume-acoes": preload("res://assets/pecas/lume-acoes.png"),
	"lume-asas-maos": preload("res://assets/pecas/lume-asas-maos.png"),
	"lume-asas-costas": preload("res://assets/pecas/lume-asas-costas.png"),
	"lume-pulo": preload("res://assets/pecas/lume-pulo.png"),
}
const PASSADA := 112.0          # pixels andados por ciclo de 8 quadros (cerca de 1,3 ciclo por segundo)
## quadros em que a bota toca o chão, por direção (frente, lado, costas); de lado, medido pela abertura das pernas
const CONTATOS := [[0, 4], [3, 7], [0, 4]]
const ASAS_ANIM := 0.34         # o bater de asas dura um pouco mais que o impulso
const PASSOS := [preload("res://assets/sons/passo-1.wav"), preload("res://assets/sons/passo-2.wav"),
	preload("res://assets/sons/passo-3.wav"), preload("res://assets/sons/passo-4.wav"),
	preload("res://assets/sons/passo-5.wav"), preload("res://assets/sons/passo-6.wav")]
const PASSOS_POCA := [preload("res://assets/sons/passo-poca-1.wav"), preload("res://assets/sons/passo-poca-2.wav"),
	preload("res://assets/sons/passo-poca-3.wav")]
const FACHO_ALCANCE := 300.0
const FACHO_ABERTURA := 0.3

var oleo := 100.0
var _enchendo := false          # já avisou que a fonte está enchendo o lampião
var _avisou_pouco := false      # já avisou que o óleo está no fim (volta a valer depois de encher)
var lampiao_na_mao := true
var gancho: Node2D = null       # onde o lampião está pendurado
var ultima_dir := Vector2.DOWN
var face := 1.0
var dir_sprite := 0             # 0 frente, 1 lado, 2 costas
var andar := 0.0                # fase da caminhada, em ciclos
var _erguer_t := 0.0            # tempo que ainda falta com o cajado erguido
var _erguer_total := 0.0
var _pendurando := false
var _asas_anim := 0.0
var _folha := ""
var _escala := 1.0
var _inclina := 0.0
var _mola := 0.0                # amassa e estica ao começar e parar
var _mola_v := 0.0
var _andava := false
var _lamp_alvo := Vector2.ZERO
var _vel_base := Vector2.ZERO
var _asas_t := 0.0
var _asas_cd := 0.0
var _asas_vel := Vector2.ZERO
var _segura := Vector2.ZERO
var _inv := 0.0
var _frio := 0.0
var mira_forcada := Vector2.ZERO   # usada pelo modo de demonstração
var facho_ativo := false
var chama := false               # capítulo 2: leva a chama quente da fonte; sem facho e gasta o dobro
var calor := 1.0                 # quanto a chama aguenta na chuva (o capítulo controla)
var facho_dir := Vector2.DOWN
var so_lado := false              # modo plataforma: sempre de perfil (lume_lateral.gd)

@onready var sprite: Sprite2D = $Sprite
@onready var lampiao: Node2D = $Lampiao
@onready var facho: Node2D = $Facho
var _halo: Array[PointLight2D]
var _cone: Array[PointLight2D]
var _brilho: Array[PointLight2D]
var _som_passo: AudioStreamPlayer
var _quadro_antes := -1
var _ultimo_passo := -1


func _ready() -> void:
	add_to_group("lume")
	_escala = ALTURA / Q.ALTURA_PERSONAGEM
	sprite.centered = true
	_usar_folha("lume-8")
	_halo = Luz.par(lampiao, 160.0, 1.15)
	Luz.halo(_halo[0], 60.0, 0.42)
	_cone = Luz.par(facho, FACHO_ALCANCE, 1.55, Luz.COR_LAMPIAO, Luz.cone(FACHO_ABERTURA))
	for l in _cone:
		l.texture_scale = FACHO_ALCANCE / 128.0
	_brilho = Luz.par(self, 42.0, 0.35, Color(0.75, 0.82, 1.0))
	for l in _brilho:
		l.position = Vector2(0, -40)
	_segura = global_position
	_som_passo = AudioStreamPlayer.new()
	_som_passo.max_polyphony = 3
	_som_passo.bus = "Efeitos"
	add_child(_som_passo)
	queue_redraw()


const SOMBRA_PES := preload("res://assets/pecas/sombra-contato.png")


func _draw() -> void:
	# sombra dos pés
	# a mesma mancha macia das moradoras e das coisas da praça (art/ambiente.py)
	var t := SOMBRA_PES
	draw_texture_rect(t, Rect2(-42, -11, 84, 26), false)
	draw_texture_rect(t, Rect2(-26, -6, 52, 15), false)   # mais escuro bem embaixo dos pés
	draw_texture_rect(t, Rect2(-16, -4, 32, 10), false)   # o apoio: núcleo bem escuro entre os pés


func _physics_process(dt: float) -> void:
	var entrada := Input.get_vector("esquerda", "direita", "cima", "baixo")
	if entrada.length() > 0.1:
		ultima_dir = entrada.normalized()
		if absf(entrada.x) > 0.2:
			face = signf(entrada.x)
	var escorrega := _em_poca()
	var tau := 0.06 if entrada.length() > 0.1 else (0.16 if escorrega else 0.05)
	_vel_base = _vel_base.lerp(entrada.limit_length(1.0) * VEL, 1.0 - exp(-dt / tau))

	_asas_cd -= dt
	var cap := _cap()
	# perto da ponte de reflexo com o facho aceso, a água deixa de ser parede: quem decide é o facho
	var no_reflexo: bool = cap != null and cap.perto_do_reflexo(global_position) and cap.ponte_acesa()
	if Input.is_action_just_pressed("asas"):
		bater_asas()
	if _asas_t > 0.0:
		_asas_t -= dt
		velocity = _asas_vel
		collision_mask = 1          # durante o impulso, passa por cima da água
	else:
		velocity = _vel_base
		collision_mask = 1 if no_reflexo else 1 | 2
	move_and_slide()
	if _asas_t <= 0.0 and _na_agua(global_position) and not (cap and cap.sobre_reflexo(global_position)):
		global_position = _segura
		_vel_base = Vector2.ZERO
		_gastar(10.0)
		if cap:
			cap.respingo()
		else:
			aviso.emit("Splash!")
	elif not _na_agua(global_position):
		_segura = global_position

	_atualizar_facho()
	_atualizar_oleo(dt)
	_inv -= dt
	_frio = maxf(0.0, _frio - dt * 0.5)
	if Input.is_action_just_pressed("interagir"):
		interagir()
	_animar(dt)


func bater_asas() -> void:
	if _asas_cd > 0.0:
		return
	var d := _vel_base.normalized() if _vel_base.length() > 20.0 else ultima_dir
	_asas_t = ASAS_T
	_asas_anim = ASAS_ANIM
	_asas_cd = ASAS_RECARGA
	_erguer_t = 0.0
	_asas_vel = d * ASAS_VEL


func interagir() -> void:
	var cap := _cap()
	if cap and not cap.livre():
		return
	var g := _gancho_perto()
	if g == null:
		if cap:
			cap.interagir_perto(global_position)
		return
	if lampiao_na_mao:
		if _pendurando:
			return
		_pendurando = true
		erguer(0.5)                 # ergue o lampião até o gancho e só então solta
		await get_tree().create_timer(0.3, false).timeout
		_pendurando = false
		if not lampiao_na_mao:
			return
		g.pendurar()
		gancho = g
		lampiao_na_mao = false
		_erguer_t = 0.0
		aviso.emit("Sem o lampião, o escuro mostra o que a luz esconde.")
	elif g == gancho:
		g.soltar()
		gancho = null
		lampiao_na_mao = true
		erguer(0.45)


## Ergue o cajado com o lampião no alto (acolher, falar, pegar do gancho). Chamadas seguidas só prolongam.
func erguer(tempo := 0.8) -> void:
	if not lampiao_na_mao:
		return
	if _erguer_t <= 0.0:
		_erguer_total = 0.0
	_erguer_t = maxf(_erguer_t, tempo)


## Lampião na mão, aceso e sem facho: é assim que se acolhe uma sombra.
func halo_aceso() -> bool:
	return lampiao_na_mao and not facho_ativo and oleo > 0.0


func _cap() -> Node:
	return get_tree().get_first_node_in_group("capitulo")


func no_escuro() -> bool:
	return not lampiao_na_mao and gancho != null and gancho.global_position.distance_to(global_position) > 170.0


## O facho cobre este ponto do mundo?
func facho_cobre(p: Vector2) -> bool:
	if not facho_ativo:
		return false
	var o := facho.global_position
	var d := p - o
	if d.length() < 30.0:
		return true
	if d.length() > FACHO_ALCANCE:
		return false
	return absf(angle_difference(facho_dir.angle(), d.angle())) < FACHO_ABERTURA


func tocar_sombra(de: Vector2) -> void:
	if _inv > 0.0:
		return
	_inv = 1.2
	_frio = 1.5
	_gastar(20.0)
	aviso.emit("Uma sombra bebeu um pouco do óleo. Que frio.")


func frio() -> float:
	return _frio


func _gancho_perto() -> Node2D:
	for g in get_tree().get_nodes_in_group("ganchos"):
		if g.global_position.distance_to(global_position) < 55.0:
			return g
	return null


func _atualizar_facho() -> void:
	var pad := Vector2(Input.get_joy_axis(0, JOY_AXIS_RIGHT_X), Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y))
	var quer := Input.is_action_pressed("facho") or pad.length() > 0.45 or mira_forcada != Vector2.ZERO
	facho_ativo = quer and lampiao_na_mao and oleo > 0.0 and not chama
	if facho_ativo:
		if mira_forcada != Vector2.ZERO:
			facho_dir = mira_forcada.normalized()
		elif pad.length() > 0.45:
			facho_dir = pad.normalized()
		elif Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			facho_dir = (get_global_mouse_position() - facho.global_position).normalized()
		else:
			facho_dir = ultima_dir
	facho.visible = facho_ativo
	facho.rotation = facho_dir.angle()
	lampiao.visible = lampiao_na_mao
	for l in _brilho:
		l.visible = not lampiao_na_mao


func _atualizar_oleo(dt: float) -> void:
	if not lampiao_na_mao:
		return
	var perto_fonte: Node = null
	for f in get_tree().get_nodes_in_group("fonte"):
		if f.global_position.distance_to(global_position) < 220.0:
			perto_fonte = f
	if perto_fonte:
		if not _enchendo and oleo < 95.0:
			aviso.emit(perto_fonte.get_meta("aviso", "A fonte enche o lampião de novo."))
		_enchendo = true
		oleo = minf(100.0, oleo + 25.0 * dt)
		if oleo > 60.0:
			_avisou_pouco = false
	else:
		_enchendo = false
		if oleo < 25.0 and not _avisou_pouco:
			_avisou_pouco = true
			aviso.emit("O óleo está no fim. A fonte da praça e o lampião do cais enchem o seu." if so_lado
				else "O óleo está no fim. Volte à fonte da praça para encher o lampião.")
		oleo = maxf(0.0, oleo - (3.0 if facho_ativo else 1.0) * (2.0 if chama else 1.0) * dt)
	var raio := 70.0 + oleo * 1.3 if oleo > 0.0 else 30.0
	Luz.ajustar(_halo[0], _halo[1], raio * (1.0 + sin(Time.get_ticks_msec() / 110.0) * 0.03))
	oleo_mudou.emit(oleo)


## A chama quente deixa o lampião mais alaranjado e um pouco mais forte.
func definir_chama(sim: bool) -> void:
	chama = sim
	calor = 1.0
	for l in _halo:
		l.color = Color(1.0, 0.62, 0.3) if sim else Luz.COR_LAMPIAO
	lampiao.modulate = Color(1.25, 1.0, 0.8) if sim else Color.WHITE


func _gastar(q: float) -> void:
	oleo = maxf(0.0, oleo - q)
	oleo_mudou.emit(oleo)


func _usar_folha(nome: String) -> void:
	if nome == _folha:
		return
	_folha = nome
	sprite.frame = 0
	var f: Dictionary = Q.FOLHAS[nome]
	sprite.texture = TEXTURAS[nome]
	sprite.hframes = f.grade[0]
	sprite.vframes = f.grade[1]
	# o centro do quadro vai para cima dos pés: a origem do nó fica na bota
	sprite.offset = Vector2(f.quadro[0] / 2.0 - f.pes[0], f.quadro[1] / 2.0 - f.pes[1])


func _animar(dt: float) -> void:
	var v := velocity
	var rapidez := _vel_base.length()
	var anda := rapidez > 14.0 and _asas_t <= 0.0
	if v.length() > 14.0:
		dir_sprite = 1 if absf(v.x) > absf(v.y) * 0.8 else (2 if v.y < 0.0 else 0)
	elif facho_ativo:
		dir_sprite = 1 if absf(facho_dir.x) > absf(facho_dir.y) else (2 if facho_dir.y < 0.0 else 0)
		if absf(facho_dir.x) > 0.2:
			face = signf(facho_dir.x)
	if so_lado:
		dir_sprite = 1
	var t := Time.get_ticks_msec() / 1000.0

	# começar e parar dão um pequeno tranco de mola (amassa ao arrancar, estica ao frear)
	if anda != _andava:
		_mola_v += -2.2 if anda else 1.6
	_andava = anda
	_mola_v += (-_mola * 260.0 - _mola_v * 18.0) * dt
	_mola += _mola_v * dt

	_asas_anim = maxf(0.0, _asas_anim - dt)
	if _erguer_t > 0.0:
		_erguer_t -= dt
		_erguer_total += dt
	var quadro := 0
	var subida := 0.0
	var respira := 0.0
	if _asas_anim > 0.0:
		# bater de asas: 4 quadros, com ou sem o lampião, de lado, de frente e de costas
		var k := clampi(int((1.0 - _asas_anim / ASAS_ANIM) * 4.0), 0, 3)
		subida = sin((1.0 - _asas_anim / ASAS_ANIM) * PI) * 12.0
		if lampiao_na_mao and dir_sprite == 2:
			_usar_folha("lume-asas-costas")
			quadro = k
		elif lampiao_na_mao:
			_usar_folha("lume-acoes")
			quadro = (0 if dir_sprite == 1 else 4) + k
		else:
			_usar_folha("lume-asas-maos")
			quadro = [4, 0, 8][dir_sprite] + k
	elif _erguer_t > 0.0 and lampiao_na_mao:
		_usar_folha("lume-acoes")
		match dir_sprite:
			0: quadro = 8 if _erguer_total < 0.12 else 9
			1: quadro = 10
			_: quadro = 11
		subida = minf(_erguer_total / 0.12, 1.0) * 2.0
	else:
		_usar_folha("lume-8" if lampiao_na_mao else "lume-maos-8")
		if anda:
			andar += dt * rapidez / PASSADA
			var k := int(andar * 8.0) % 8
			quadro = dir_sprite * 8 + k
			if k != _quadro_antes and k in CONTATOS[dir_sprite]:
				_tocar_passo()
			_quadro_antes = k
			subida = absf(sin(andar * TAU)) * 1.6       # um leve balanço a cada passo
		else:
			_quadro_antes = -1
			quadro = dir_sprite * 8
			respira = sin(t * 2.4) * 0.014          # respira quando parada
	var outro := _quadro_proprio()
	if not outro.is_empty():
		_usar_folha(outro[0])
		quadro = outro[1]
		subida = 0.0
	sprite.frame = quadro

	# corpo inclina um pouco para onde anda e volta suave
	var alvo_inc := clampf(_vel_base.x / VEL, -1.0, 1.0) * 0.05 if anda else 0.0
	if _asas_anim > 0.0:
		alvo_inc = clampf(_asas_vel.x / ASAS_VEL, -1.0, 1.0) * 0.12
	_inclina = lerpf(_inclina, alvo_inc, 1.0 - exp(-dt * 10.0))
	var lado := -1.0 if dir_sprite == 1 and face < 0.0 else 1.0
	var sy := _escala * (1.0 + respira - _mola * 0.06)
	var sx := _escala * (1.0 - respira * 0.5 + _mola * 0.05)
	sprite.scale = Vector2(sx * lado, sy)
	sprite.rotation = _inclina
	sprite.position = Vector2(0, -subida)
	sprite.modulate.a = 0.4 if _inv > 0.0 and int(Time.get_ticks_msec() / 70) % 2 == 0 else 1.0

	# o lampião segue o quadro (balança junto com o cajado) e desliza até lá sem tremer
	var lp = Q.FOLHAS[_folha].lampiao[sprite.frame]
	if lp != null:
		_lamp_alvo = (Vector2(lp[0] * sx * lado, lp[1] * sy)).rotated(_inclina) + sprite.position
	lampiao.position = lampiao.position.lerp(_lamp_alvo, 1.0 - exp(-dt * 22.0))
	facho.position = lampiao.position     # o facho sai do vidro do lampião, em qualquer quadro


## Um quadro de outra folha no lugar do que a Lume escolheu ([folha, quadro]); vazio = nenhum.
## O modo plataforma usa para o pulo e a queda.
func _quadro_proprio() -> Array:
	return []


func _tocar_passo() -> void:
	var poca := _em_poca()
	var lista: Array = PASSOS_POCA if poca else PASSOS
	var i := randi() % lista.size()
	if i == _ultimo_passo and lista.size() > 1:
		i = (i + 1) % lista.size()       # não repete o mesmo som duas vezes seguidas
	_ultimo_passo = i
	_som_passo.stream = lista[i]
	_som_passo.pitch_scale = randf_range(0.92, 1.08)
	_som_passo.volume_db = randf_range(-9.0, -6.0) + (1.5 if poca else 0.0)
	_som_passo.play()


func _na_agua(p: Vector2) -> bool:
	var q := PhysicsPointQueryParameters2D.new()
	q.position = p
	q.collision_mask = 2
	return not get_world_2d().direct_space_state.intersect_point(q, 1).is_empty()


func _em_poca() -> bool:
	for p in get_tree().get_nodes_in_group("pocas"):
		if p.global_position.distance_to(global_position) < p.get_meta("raio", 60.0):
			return true
	return false
