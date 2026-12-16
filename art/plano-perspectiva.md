# Plano de perspectiva (críticas do Gemini e do ChatGPT, 2026-12-15)

Críticas completas: `art/critica-perspectiva-gemini.md` e `art/critica-perspectiva-chatgpt.md`.

## Onde os dois concordam
1. **O calçamento lê como parede.** Pedras grandes demais e juntas muito contrastadas. Os dois pedem pedras 20–30% menores. O ChatGPT também pede compressão vertical de 20–25%.
2. **A escala das portas não bate.** As portas das casas azul, creme e de pedra ficam na altura da Lume (~1,0–1,1 H). O alvo é ~1,4–1,6 H; a loja verde já está certa. A porta da torre e o barril também estão fora.
3. **A fonte é frontal demais.** As bacias precisam de elipse com 0,50–0,65 de proporção.
4. **Canal e ponte.** A ponte parece rampa ou escada. Faltam cabeceiras na cota das margens, laterais paralelas, espessura, apoios e sombra na água. Falta também uma linha escura no contato da água com o muro.
5. **Pouco contato com o chão.** Faltam sombras sob os pés dos bancos e na base das fachadas (faixa de 4–16 px).
6. **Parallax e névoa.** As camadas de fundo devem andar bem mais devagar: o ChatGPT sugere 0,30, 0,12 e 0,02; o Gemini, 0,55–0,65, 0,25–0,35 e 0,05–0,10. O fundo deve ficar com menos contraste e mais névoa fria.

Só o ChatGPT apontou que a noite apaga as massas dos prédios e sugeriu devolver um pouco de luz fria às fachadas. Só o Gemini pediu um luar fixo, com sombras numa direção só.

## Ordem proposta
| # | Mudança | Como | Custo |
|---|---------|------|-------|
| A | Calçamento menor e achatado, juntas mais suaves | `texture_scale` diferente em x e y no `gera_praca.py`, mais um ajuste de contraste no `pecas.py` | baixo |
| B | Escala das casas de porta baixa (azul, enxaimel, pedra), da porta da torre e do barril | escala por peça no `gera_praca.py`, conferida contra a altura da Lume | baixo |
| C | Parallax mais lento e fundo com menos contraste | fatores 0,35 / 0,15 / 0,03 e névoa #283548 | baixo |
| D | Base das fachadas e pés dos objetos ancorados | faixa de oclusão de 10–16 px e sombras de contato sob bancos e postes | baixo |
| E | Luz fria leve nas fachadas, à noite | uma luz de fachada (máscara 2) bem fraca, ou modulate | baixo |
| F | Fonte nova, com elipse de 0,55 e peças separadas | pedir ao Gemini (imagem) | médio |
| G | Ponte nova (plana, cabeceiras, apoios) e linha d'água no canal | pedir ao Gemini e ajustar no gerador | médio |

## Feito (2026-12-15)
A a E aplicados; detalhes em `godot/LEIA-ME.md`. A E virou modulate nas fachadas em vez de luz. F (fonte) e G (ponte e linha d'água do canal) feitos depois, com arte nova do Gemini.

# Rodada 2 (2026-12-15): notas 6,8 (Gemini) e 7 (ChatGPT)
Críticas: `art/critica-perspectiva-r2-gemini.md` e `art/critica-perspectiva-r2-chatgpt.md`.

Os dois dizem que resolveu: portas das casas, meio-fio, ponte sem afunilar, linha d'água, desenho da fonte.

Os dois apontam:
- **Sombras de contato** fracas (pés, barris, caixas, base da fonte e da torre).
- **Torre**: porta apertada e base sem apoio no chão. O ChatGPT quer o vão 20–25% maior e um embasamento com topo visível; o Gemini quer a torre 8–12% menor.
- **Fundo** ainda parece faixa: véu fraco, limites duros, contraste alto nos telhados.
- **Calçamento** ainda faz ruído fora da luz: juntas com mais 15–35% menos contraste e variação de ladrilhos (sem mudar o tamanho).
- **Canal e ponte**: a ponte ainda lê como escada. Faltam desembarques, face frontal, montantes e sombra sob o vão, e a face de cima do muro tem pouca espessura.

Só o ChatGPT apontou:
- os tampos dos barris (elipse 0,30–0,40 contra 0,55 da fonte);
- os becos virando retângulos pretos de dia (quer 50–80 px de chão recuando e paredes laterais);
- a porta da loja verde grande demais.

Só o Gemini pede de novo unificar ~32° nas fachadas. O ChatGPT diz que fachada frontal é válida nessa projeção. Sigo o ChatGPT.

| # | Mudança | Como | Custo |
|---|---------|------|-------|
| A2 | Sombras de contato mais fortes e localizadas | `gera_praca.py` e `lume.gd` (Lume 28×10, barris e caixas 2–4 px fortes, faixa na fonte e na torre) | baixo |
| B2 | Fundo: véu mais forte, bordas suaves, menos contraste | `fileira()` no gerador | baixo |
| C2 | Calçamento: juntas mais suaves e manchas de variação | `ambiente.py` (manter 0,68 → ~0,56) e decalques | baixo |
| D2 | Becos com chão recuando e parede lateral curta | degradê do beco e faixas laterais no gerador | baixo |
| E2 | Ponte: sombra sob o vão, contato nas cabeceiras; muro com topo mais legível | gerador (sprites de sombra) | baixo |
| F2 | Barris e caixotes com tampos a 0,55 | Gemini (nova folha de objetos) | médio |
| G2 | Torre com base e porta maiores (e porta da loja) | Gemini (edição das peças) | médio |

# Rodada 3 (2026-12-15): notas 7,2 (Gemini) e 8 (ChatGPT)
Críticas: `art/critica-perspectiva-r3-gemini.md` e `art/critica-perspectiva-r3-chatgpt.md`. Resolveram, para os dois: sombras de contato, calçamento, ponte, barris e caixotes, torre.

**Casa azul de teste:** o ChatGPT manda manter; o Gemini manda voltar, dizendo que as vizinhas são frontais. A comparação de todas as fachadas (`art/shots/fachadas-todas.jpg`) mostra o contrário: a casa de pedra, a biblioteca, a botica e a enxaimel já mostram o telhado visto de cima. A casa azul antiga era a única de empena frontal. Decisão: manter o teste. Os dois concordam que a porta dela ficou pequena.

**Outras fachadas:** não precisam do redesenho, porque o telhado já está no mesmo ângulo.

Próximos passos:
- porta da casa azul 30% mais alta e 10–15% mais larga;
- becos com 80–100 px de chão e um retorno de parede no fundo;
- telhados do fundo 10–15% mais luminosos à noite;
- borda do mapa com névoa de 80–120 px (Gemini).

**Feito (rodada 3):**
- Porta da casa azul: o Gemini aumentou a porta ~12% e a casa cresceu 10%, chegando a ~1,3–1,4 H. O alvo era 1,4–1,6.
- Becos com 85 px de chão e parede em penumbra no fundo.
- Telhados do fundo 12% mais claros.
- Névoa de 100 px na borda do mundo.

No mapa geral, as faixas do fundo em parallax ainda terminam retas fora do mundo. A câmera do jogo não chega lá.

# Rodada 4 (2026-12-15): notas 7,8 (Gemini) e 8,5 (ChatGPT)
Detalhes em `art/critica-perspectiva-r4.md`. Os dois encerram a perspectiva e indicam a iluminação como próxima área.

Ajustes que sobram da perspectiva:
- névoa da borda mais larga (140–220 px) e mais fraca à noite;
- base das calçadas das fachadas alinhada em ±2–3 px.

Para a iluminação:
- facho com o pico mais fraco e a borda mais suave;
- luz no destino da missão (porta da biblioteca).

**Feito (rodada 4):**
- bases das calçadas alinhadas;
- névoa da borda com 180 px e alfa 0,5;
- facho 18% mais fraco e com a borda mais macia;
- lanterna da biblioteca: acende só no final da Brasa. Acesa desde o começo, ela quebrava a história (a biblioteca está apagada, e reacender custa uma Brasa).

As portas das construções secundárias ficaram como estão: o ChatGPT considerou 1,3–1,4 H adequado. Ponto de restauração em `art/restauracao/antes-r4/`.
