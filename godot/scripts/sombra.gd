extends CharacterBody2D
## Sombras. A miúda vagueia, foge do facho e persegue a Lume no escuro ou sem óleo.
## A grudenta fica na porta da biblioteca; a leitora espera sentada; a da erva (capítulo 2) guarda
## um ingrediente do chá num canto escuro e só se deixa acolher com a Lume parada. A da enchente
## (epílogo) é enorme, não foge do facho (só desfaz o abraço) e leva o tempo que o capítulo mandar.
## Ficar perto com o lampião aceso e sem o facho acolhe a sombra: ela vira mariposa.

@export var textura: Texture2D
@export var altura := 62.0
@export_enum("miuda", "grudenta", "leitora", "erva", "enchente") var tipo: String = "miuda"
@export var frag := -1            # fragmento de lembrança que a miúda guarda
@export var vagar := Vector2(110, 80)   # quanto a miúda passeia em volta da casa (de lado, quase nada em y)

const TEMPO := {"miuda": 2.0, "grudenta": 3.0, "leitora": 4.0, "erva": 2.5, "enchente": 10.0}
var tempo_proprio := 0.0          # se > 0, substitui o TEMPO do tipo
var abraco := 0.0
var cresce := 1.0                 # o facho assusta a miúda e ela incha: fica mais difícil de acolher
var _atingida := 0.0
var _casa := Vector2.ZERO
var _alvo := Vector2.ZERO
var _t := randf() * 9.0
var _esc := 1.0
var _anel: Node2D
@onready var sprite: Sprite2D = $Sprite


func _ready() -> void:
	add_to_group("sombras")
	_casa = global_position
	_alvo = _casa
	if textura:
		sprite.texture = textura
	if tipo == "leitora":
		cresce = 1.5
	_esc = altura / sprite.texture.get_height()
	sprite.offset = Vector2(0, -sprite.texture.get_height() / 2.0)
	_anel = Node2D.new()
	_anel.z_index = 3
	var m := CanvasItemMaterial.new()
	m.light_mode = CanvasItemMaterial.LIGHT_MODE_UNSHADED
	_anel.material = m
	_anel.draw.connect(_desenhar_anel)
	add_child(_anel)


func precisa() -> float:
	return (tempo_proprio if tempo_proprio > 0.0 else TEMPO[tipo]) * cresce


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.35))
	draw_circle(Vector2.ZERO, 18, Color(0.06, 0.05, 0.08, 0.45))


func _desenhar_anel() -> void:
	if abraco <= 0.0:
		return
	var f := minf(1.0, abraco / precisa())
	_anel.draw_arc(Vector2(0, -altura * 0.55), maxf(30.0, altura * 0.42), -PI / 2, -PI / 2 + TAU * f, 40, Color(1.0, 0.84, 0.55, 0.85), 3.0, true)


func _physics_process(dt: float) -> void:
	_t += dt
	var lume := get_tree().get_first_node_in_group("lume")
	var cap := get_tree().get_first_node_in_group("capitulo")
	var v := Vector2.ZERO
	if lume:
		var d: Vector2 = lume.global_position - global_position
		var dist := d.length()
		if lume.facho_cobre(global_position + Vector2(0, -20)) and tipo != "leitora":
			v = Vector2.ZERO if tipo == "enchente" else -d.normalized() * 150.0
			abraco = 0.0
			if _atingida <= 0.0 and tipo == "miuda":
				cresce = minf(1.6, cresce + 0.15)
			_atingida = 1.2
		else:
			_atingida -= dt
			var parada: bool = lume.velocity.length() < 25.0
			var alcance := 75.0 if tipo != "enchente" else 120.0
			if lume.halo_aceso() and dist < alcance and (tipo not in ["miuda", "erva", "enchente"] or parada):
				abraco += dt
				lume.erguer(0.25)       # ergue o lampião enquanto acolhe
				if tipo == "miuda" and cap:
					cap.dica("acolher", "Fique parada perto dela, sem o facho, para acolher.", 4.0)
				if abraco >= precisa() and cap:
					set_physics_process(false)
					cap.acolher(self)
					return
			else:
				abraco = maxf(0.0, abraco - dt * 1.5)
			if tipo == "miuda":
				v = _miuda(lume, d, dist, parada)
			else:
				var e := _casa - global_position
				if e.length() > 2.0:
					v = e.normalized() * 60.0
	velocity = v
	move_and_slide()
	var e2 := _esc * (cresce if tipo == "miuda" else 1.0)
	sprite.flip_h = lume != null and lume.global_position.x < global_position.x
	sprite.scale = Vector2(e2, e2 * (1.0 + sin(_t * 5.0) * 0.05))
	_anel.queue_redraw()


func _miuda(lume: Node, d: Vector2, dist: float, parada: bool) -> Vector2:
	if lume.halo_aceso() and dist < 170.0 and parada:
		return d.normalized() * 35.0 if dist > 48.0 else Vector2.ZERO   # chega perto, curiosa
	if (lume.no_escuro() or lume.oleo <= 0.0) and dist < 220.0:
		if dist < 24.0:
			lume.tocar_sombra(global_position)
			_casa = global_position - d.normalized() * 160.0
			_alvo = _casa
		return d.normalized() * 80.0
	if global_position.distance_to(_alvo) < 8.0:
		_alvo = _casa + Vector2(randf_range(-vagar.x, vagar.x), randf_range(-vagar.y, vagar.y))
	return (_alvo - global_position).normalized() * 30.0
