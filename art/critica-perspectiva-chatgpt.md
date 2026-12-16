# Crítica de perspectiva: ChatGPT (chatgpt.com, 2026-12-15, ~4 min de raciocínio)

Imagens enviadas: art/shots/critica-perspectiva-1.jpg e critica-perspectiva-2.jpg. H = altura da protagonista (exemplos com H = 96 px).

Diagnóstico geral: fachadas e objetos parecem recortados sobre um tapete de pedras. O piso sugere uma vista mais alta, enquanto fachadas, fonte e alguns objetos são frontais demais. Guia adotado: vista a 30–35°, em que um círculo no chão vira uma elipse com altura de 50–57% da largura. Isso vale para os desenhos; a Camera2D não deve ser girada.

Já está coerente: as verticais de prédios e postes, o relógio numa fachada frontal e a parede da margem distante do canal.

1. **O calçamento parece uma superfície levantada (alta).** Pedras grandes e juntas contrastadas, e cada pedra parece um volume frontal. Correção: pedras 20–30% menores e mais 20–25% comprimidas na vertical. Com H = 96 px, pedras de 18–26 px e juntas de 1–2 px. Juntas com 30% menos contraste. Padrão constante no mapa todo.
2. **A fonte está frontal demais (alta).** Bacias com elipse de 0,50–0,57: para uma abertura de 240 px, 120–137 px de profundidade. Não esticar o sprite inteiro. Separar base, corpo e água.
3. **Fachadas com pouca implantação no chão (média).** Patamares com 0,25–0,40 H de profundidade (24–38 px) e frente de degrau de 0,05–0,08 H. Cornijas e soleiras com espessura. A torre precisa de uma base mais larga.
4. **Portas com escalas incompatíveis (alta).** Portas das casas azul e creme ≈ 1,0–1,1 H, alvo 1,45–1,65 H. A loja verde (~1,5 H) serve de referência. Porta da torre ≈ 1,2–1,3 H, alvo 1,4–1,6 H. Barril junto da torre ≈ 1 H, alvo 0,65–0,85 H. Postes (3,3–3,8 H) e bancos estão aceitáveis.
5. **Contato insuficiente (alta).** Sombras de contato de 28–36 × 8–12 px, #070B12, 35–50%, embaixo dos pés, de cada pé de banco e da base da fonte. Faixa irregular de 4–8 px na base das fachadas.
6. **A luz não separa os planos (média).** Máscaras de luz separadas para piso, fachadas, personagens e água. Banho de luz elíptico no chão (300 × 165 px), cor #D7B579.
7. **A noite apaga a profundidade (média).** Recuperar as massas dos prédios com um preenchimento frio (#53617A, 10–15%). Fundo com 40–60% menos contraste e névoa #283548.
8. **Os vãos entre as casas parecem buracos (alta).** Piso que avança 0,5–1 H, retorno de parede ou muro baixo e névoa no fundo. *(Avaliado antes da correção dos becos; conferir de novo.)*
9. **O parallax deve começar depois dessa transição (média).** scroll_scale sugerido: rua 1,0, cidade intermediária 0,30, telhados remotos 0,12, céu 0,02. Testar em movimento.
10. **O canal precisa de contato e oclusão (alta).** Manter a parede distante. Na margem próxima, a borda deve tampar a água atrás dela, sem paredão. Faixa escura de 3–6 px na linha d'água. Reflexos de 1–3 px (#46616A). Ondas com elipse de 0,50–0,57.
11. **A ponte parece rampa ou escada (alta).** Laterais paralelas (variação < 3%), tábuas com espaçamento constante, cabeceiras na cota das margens, 6–10 px de espessura, apoios e sombra na água. Largura de 1,3–1,6 H.
12. **Comprovar a sobreposição (alta, verificar em movimento).** Origem do y-sort no pé. Tabuleiro da ponte separado das partes verticais. Testar passando atrás da fonte, da torre e entre banco e poste.

## As 5 de maior impacto
1. Refazer o calçamento: pedras menores, comprimidas na vertical, juntas mais suaves.
2. Padronizar os planos horizontais: bacias da fonte, poças, patamares e bases.
3. Corrigir as portas e o térreo das casas azul e creme, usando a loja verde como referência.
4. Resolver a seção canal–ponte: cabeceiras, laterais paralelas, espessura, apoios e oclusão da água.
5. Ancorar a montagem: sombras de contato, sobreposição correta e vãos preenchidos até a névoa.
