shader_type canvas_item;
// Chuva acesa perto das luzes: longe delas as gotas ficam fracas e frias; perto, mais fortes
// e mornas. As gotas vivem numa camada de tela, então praca.gd passa a posição de cada
// lâmpada na tela (0–1) a cada quadro.

const int MAX_LUZES = 16;
uniform vec2 luzes[MAX_LUZES];
uniform int quantas = 0;
uniform float raio = 0.12;          // em fração da altura da tela
uniform float aspecto = 1.78;       // largura / altura da tela
uniform float longe = 0.7;          // gotas longe das luzes (a crítica pedia ~0,36; com menos que 0,7 a chuva some)
uniform float perto = 1.5;
uniform vec3 cor_longe : source_color = vec3(0.565, 0.639, 0.753);   // #90A3C0
uniform vec3 cor_perto : source_color = vec3(1.0, 0.843, 0.627);     // #FFD7A0

void fragment() {
	vec4 c = COLOR;   // no Godot 4 o COLOR do fragment já vem multiplicado pela textura
	float m = 0.0;
	for (int i = 0; i < MAX_LUZES; i++) {
		if (i >= quantas) {
			break;
		}
		vec2 d = (SCREEN_UV - luzes[i]) * vec2(aspecto, 1.0);
		m += 1.0 - smoothstep(0.0, raio, length(d));
	}
	m = min(m, 1.0);   // várias luzes juntas não estouram as gotas
	vec3 tom = mix(cor_longe, mix(cor_longe, cor_perto, 0.3), m);
	COLOR = vec4(tom * 1.15, c.a * mix(longe, perto, m));
}
