extends Node
## Chuva (gotas, som e o brilho delas perto das luzes) e a vinheta dos cantos da tela.
## Serve à praça e ao modo plataforma: `add_child(Clima.new())` e pronto.
class_name Clima

const VINHETA_NOITE := 0.4    # cantos com ~22% de escuro (crítica de luz r1: deixar ver bancos e bordas)
const VOLUME_CHUVA := -15.0

var gotas: CPUParticles2D
var som_chuva: AudioStreamPlayer
var vinheta: TextureRect


func _ready() -> void:
	_criar_chuva()
	_criar_vinheta()


func _process(_dt: float) -> void:
	_acender_chuva()


## Clareia: forca 0 = noite de chuva, 1 = parou de chover (a vinheta quase some).
func clarear(t: Tween, forca: float, tempo: float) -> void:
	t.tween_property(gotas, "modulate:a", maxf(0.0, 1.0 - forca), tempo)   # CPUParticles2D não tem amount_ratio
	t.tween_property(som_chuva, "volume_db", lerpf(VOLUME_CHUVA, -60.0, forca), tempo)
	t.tween_property(vinheta, "modulate:a", lerpf(VINHETA_NOITE, 0.06, forca), tempo)


func _criar_vinheta() -> void:
	var camada := CanvasLayer.new()
	camada.layer = 5
	var v := TextureRect.new()
	v.texture = preload("res://assets/pecas/vinheta.png")
	v.set_anchors_preset(Control.PRESET_FULL_RECT)
	v.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	v.stretch_mode = TextureRect.STRETCH_SCALE
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.modulate.a = VINHETA_NOITE
	vinheta = v
	camada.add_child(v)
	add_child(camada)


func _criar_chuva() -> void:
	var camada := CanvasLayer.new()
	camada.layer = 5
	camada.process_mode = Node.PROCESS_MODE_ALWAYS   # a chuva continua durante os diálogos
	add_child(camada)
	var img := Image.create(2, 16, false, Image.FORMAT_RGBA8)
	for y in 16:
		img.set_pixel(0, y, Color(0.8, 0.86, 1.0, 0.1 + 0.4 * y / 16.0))
		img.set_pixel(1, y, Color(0.8, 0.86, 1.0, 0.05 + 0.2 * y / 16.0))
	var p := CPUParticles2D.new()
	p.texture = ImageTexture.create_from_image(img)
	p.amount = 400
	p.lifetime = 0.9
	p.preprocess = 1.0
	p.position = Vector2(960, -20)          # cobre telas largas (21:9 e 32:9): a área visível cresce para os lados
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(1000, 10)
	p.direction = Vector2(-0.12, 1)
	p.spread = 2.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = 620.0
	p.initial_velocity_max = 760.0
	p.particle_flag_align_y = true
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://scripts/chuva.gdshader")
	p.material = mat
	camada.add_child(p)
	gotas = p
	# som da chuva em loop; continua durante os diálogos, junto com as gotas
	var som := AudioStreamPlayer.new()
	var chuva: AudioStreamWAV = load("res://assets/sons/chuva.wav")
	chuva.loop_mode = AudioStreamWAV.LOOP_FORWARD
	chuva.loop_begin = 0
	chuva.loop_end = int(chuva.get_length() * chuva.mix_rate)
	som.stream = chuva
	som.volume_db = VOLUME_CHUVA
	som.bus = "Ambiente"
	som.autoplay = true
	camada.add_child(som)
	som_chuva = som


## Passa para o shader da chuva onde estão as luzes acesas na tela (chuva.gdshader).
func _acender_chuva() -> void:
	var mat := gotas.material as ShaderMaterial
	var tela := get_viewport().get_visible_rect().size
	var zoom := get_viewport().get_canvas_transform().get_scale().y
	var pontos := PackedVector2Array()
	for b in get_tree().get_nodes_in_group("brilho"):
		if not b.ligada or pontos.size() >= 16:
			continue
		var p: Vector2 = b.luz.get_global_transform_with_canvas().origin / tela
		if p.x > -0.3 and p.x < 1.3 and p.y > -0.3 and p.y < 1.3:
			pontos.append(p)
	var quantas := pontos.size()
	pontos.resize(16)              # o uniform do shader tem tamanho fixo
	mat.set_shader_parameter("luzes", pontos)
	mat.set_shader_parameter("quantas", quantas)
	mat.set_shader_parameter("aspecto", tela.x / tela.y)
	mat.set_shader_parameter("raio", 220.0 * zoom / tela.y)   # 220 px do mundo (a borda é suave: acende de fato uns 140)
