# Crítica de perspectiva: Gemini (gemini.google.com, 2026-12-15)

Imagens enviadas: art/shots/critica-perspectiva-1.jpg e critica-perspectiva-2.jpg.

Resumo do diagnóstico: a perspectiva hoje é uma colagem de ângulos incompatíveis. Há vista frontal pura misturada a 3/4 e a um chão com inclinação exagerada.

## 1. Coerência do ângulo
- **Ponte (alta).** Vista de muito mais cima que o muro do canal. Correção: padronizar ~30–35°. Laterais e corrimão com 18–25% do comprimento visível. Sombra de 8–12 px na água (#0b0e17).
- **Torre (alta).** Elevação frontal achatada. Correção: torre de 220–280 px para uma personagem de ~52 px, porta de 56–68 px. Topo visto a ~30°. Sombra de 16–24 px à frente da base.
- **Fachadas e degraus (alta).** Fachadas a 0–10° (quase frontais), calçamento como se visto a 45–55°. Degraus estreitos demais. Correção: mostrar 6–14 px do topo dos beirais. Patamares com 14–22 px de profundidade.
- **Fonte, bancos, barris, vasos e postes (média).** Elipses inconsistentes. Correção: eixo menor 0,55–0,65× o maior. Âncora do y-sort na base.
- **Personagens (média).** Parecem flutuar. Correção: sombra de contato de 24–32 × 8–12 px, #090c14, alfa 0,55–0,70.

## 2. Escala
- **Portas e janelas (alta).** Porta = 1,35–1,55× a personagem. Peitoril da janela do térreo a 0,75–0,95×.
- **Barris e caixotes (média).** 0,65–0,85× a personagem. Vasos de calçada a 0,35–0,55×.
- **Torre (média).** 1,6–2,0× a altura das casas vizinhas.

## 3. Chão × parede
- **Calçamento parece parede (alta).** Pedras grandes e de alto contraste. Correção: valores em #242c3a–#364152, #435063 na luz. Pedra 20–30% menor no chão que no muro.
- **Chão → fachada (alta).** Junção brusca. Correção: faixa de oclusão de 10–16 px (#0d111a, 0,65–0,80) e soleira de 6–10 px com destaque em #58677a.
- **Fachada → fundo (média).** Fatores de parallax: rua 1,0, segunda fileira 0,55–0,65, névoa 0,25–0,35, céu 0,05–0,10. Véu de névoa #182232 com alfa 0,25–0,45.

## 4. Profundidade
- **Sombras (alta).** Luar fixo (de cima à esquerda, ~35°). Sombras para baixo à direita de 12–28 px, #0a0e17, alfa 0,35–0,60. Luzes quentes (#ffb454, #ff9b3d) só nas fontes reais.
- **Valores (média).** Do outro lado do canal e no fundo, menos saturação, ardósia fria (#1b2434–#2a364a). Névoa horizontal sobre a água com alfa 0,15–0,30.
- **Oclusão (média).** Elementos que cruzam bordas: beirais, fios, galhos, névoa baixa.

## 5. Canal e ponte
- **Borda do canal (alta).** Cais em degrau de 24–36 px: crista de 6–10 px (#4d5b6e), parede de 14–22 px com juntas e sombra na linha d'água (#0c1018, 0,65). Água em #101926–#182638.
- **Ponte (alta).** Achatar a rampa. Cabeceiras de 8–12 px nas duas margens. Corrimão baixo. Sombra do tabuleiro na água, 10–18 px.

## As 5 de maior impacto
1. Unificar a câmera em ~30–35° em todos os sprites: fachadas, ponte e torre.
2. Refazer a borda do canal e o encaixe da ponte: cais de 24–36 px, linha d'água e cabeceiras.
3. Suavizar o padrão e o contraste do calçamento, com sombra de contato.
4. Padronizar a escala pela personagem: porta ~1,4×, barris ~0,7×.
5. Mais profundidade atmosférica e parallax, com luz quente só nas fontes reais.
