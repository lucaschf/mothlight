shader_type canvas_item;
// Água do canal: ondulação animada (duas camadas de normais correndo em sentidos diferentes)
// e reflexo da luz. Toda luz que chega na água (postes, lampião, facho) acende brilhos na
// ondulação, mais fortes quando a luz está "atrás" do ponto, como se a câmera visse o reflexo.

uniform sampler2D ondas : repeat_enable, filter_linear_mipmap;  // mapa de normais sem emenda
uniform float escala = 220.0;     // tamanho da onda, em px do mundo
uniform float forca_onda = 0.9;
uniform float altura_luz = 90.0;  // a luz fica acima da água, em px
uniform float brilho = 0.66;   // 0,6× a rodada anterior (crítica de luz r1)
uniform float dureza = 48.0;

varying vec2 mundo;
const vec3 TOM_REFLEXO = vec3(1.0, 0.886, 0.682);   // #FFE2AE: reflexo quente, nunca branco

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	// ondas achatadas na vertical: a água é vista de lado, como o chão
	vec2 p = mundo / escala * vec2(1.0, 2.4);
	vec3 a = texture(ondas, p + vec2(TIME * 0.035, TIME * 0.012)).rgb * 2.0 - 1.0;
	vec3 b = texture(ondas, p * 1.7 + vec2(-TIME * 0.05, TIME * 0.02)).rgb * 2.0 - 1.0;
	NORMAL = normalize(vec3((a.xy + b.xy) * forca_onda, 1.0));
}

void light() {
	// luz comum, igual à de qualquer outra coisa (a ondulação não muda o difuso)
	vec3 difuso = LIGHT_COLOR.rgb * COLOR.rgb * LIGHT_ENERGY;
	// reflexo: a câmera está ao sul e no alto
	vec3 l = normalize(vec3(LIGHT_POSITION.xy - LIGHT_VERTEX.xy, altura_luz));
	vec3 v = normalize(vec3(0.0, 0.75, 0.66));
	vec3 h = normalize(l + v);
	float s = pow(max(dot(NORMAL, h), 0.0), dureza);
	// brilho sem a cor escura da água: é a luz voltando, não a água acesa
	// luz forte (o facho) não vira placa branca: o brilho cresce devagar com a energia
	// quebrado em pedaços horizontais (4–8 px de altura) que andam devagar, como luz em ondas
	float quebra = texture(ondas, vec2(mundo.x / 70.0 + TIME * 0.06, mundo.y / 7.0)).r;
	s *= mix(0.15, 1.0, smoothstep(0.42, 0.62, quebra));
	vec3 reflexo = LIGHT_COLOR.rgb * TOM_REFLEXO * sqrt(LIGHT_ENERGY) * s * brilho;
	LIGHT = vec4(difuso + reflexo, LIGHT_COLOR.a);
}
