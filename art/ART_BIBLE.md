# BÍBLIA DE ARTE: *LAMPIÃO*
**Diretoria de Arte | Versão 1.0**  
**Público-alvo técnico:** Programação HTML5 / Canvas 2D / CSS  
**Resolução Lógica Base:** 960 × 540 px (16:9), escalonada com integer scaling ou letterboxing limpo.

---

## 1. Pilares Visuais

1. **Aconchego na Penumbra (*Cozy-Gloomy*):** O mundo é frio, encharcado e melancólico, mas nunca hostil sem motivo; cada ponto de luz parece uma xícara de chá quente num dia de tempestade.
2. **Ilustração de Livro Infantil Pintada:** Nada de visual vetorial "flash" ou linhas perfeitamente geométricas; tudo tem textura sutil de papel de algodão, bordas orgânicas e tinta nanquim fluida.
3. **Luz é Vida, Luz é Recurso:** O cenário é afogado em tons frios dessaturados; o calor cromático (amarelos solares, laranjas âmbar) existe quase que exclusivamente onde o fogo do lampião ou de janelas acolhedoras toca.
4. **Olhares Cansados, Corações Vivos:** Silhuetas compactas (chibi melancólico), olheiras arroxeadas pelo cansaço da enchente, bochechas coradas pelo frio e expressões doces.

---

## 2. Paleta de Cores

Evite preto puro (`#000000`) e branco puro (`#FFFFFF`). A iluminação e as sombras usam tons ricos de nanquim e âmbar.

```
+-------------------------------------------------------------------------+
| PALETA OFICIAL "LAMPIÃO"                                                |
+-------------------+--------------------+--------------------------------+
| Token             | Hex                | Uso Principal                  |
+-------------------+--------------------+--------------------------------+
| --ink-black       | #18141e            | Contornos, olhos, nanquim      |
| --night-abyss     | #12151f            | Fundo do mundo, água profunda  |
| --slate-deep      | #1f2733            | Cenário distante, chuva densa  |
| --slate-mid       | #333f4d            | Paredes, telhados molhados     |
| --paper-parchment | #dfd5be            | Textura de fundo, pergaminho   |
| --paper-shadow    | #b8ab91            | Dobras do papel, UI recuada    |
| --wine-cloak      | #6e2735            | Capa da Lume, destaque aliado  |
| --wine-shadow     | #451520            | Sombras do vinho e olheiras    |
| --moss-green      | #3e4a38            | Avental da Bergamota, musgo    |
| --rust-fur        | #a35339            | Pêlo da Bergamota, tijolos     |
| --amber-glow      | #ffb833            | Fogo do lampião, janelas acesas|
| --amber-core      | #fff2a8            | Centro da chama, faíscas       |
| --shadow-husk     | #1d1829            | Corpo dos inimigos Sombra      |
| --shadow-eye      | #d6e2eb            | Olhos assustados das Sombras   |
| --ui-border       | #4f4237            | Molduras de janelas e caixas   |
| --ui-parchment    | #eee6d3            | Fundo de caixas de diálogo     |
+-------------------+--------------------+--------------------------------+
```

### Estados de Interface e Combate
* **Vida/Óleo Cheio:** `--amber-glow` (`#ffb833`)
* **Óleo Baixo (Perigo):** Laranja-queimado estalando (`#cc4e2a`)
* **Inimigo Atordoado pela Luz:** Violeta desbotado translúcido (`rgba(130, 110, 160, 0.6)`)
* **Superfície Alagada/Reflexo:** Azul-petróleo escuro (`#1a2a36`) com reflexo especular âmbar (`rgba(255, 184, 51, 0.15)`)

---

## 3. Tipografia

Fontes gratuitas via **Google Fonts**. Importação recomendada:
```html
<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link href="https://fonts.googleapis.com/css2?family=Averia+Serif+Libre:ital,wght@0,400;0,700;1,400&family=Quicksand:wght@500;700&display=swap" rel="stylesheet">
```

1. **Títulos, Nomes de Personagens e Diálogos Narrativos:**
   * **Fonte:** `'Averia Serif Libre', cursive`
   * **Sensação:** Curvas orgânicas, parece impresso em livro antigo com tinta levemente espalhada.
   * **Escala:**
     * Título de Menu: `32px` (peso 700)
     * Nome de NPCs (over-head / caixa): `18px` (peso 700)
     * Corpo de Diálogo: `16px` (peso 400, line-height `1.4`)

2. **Interface Numérica, Botões de Ação e Tooltips:**
   * **Fonte:** `'Quicksand', sans-serif`
   * **Sensação:** Bordas arredondadas, fofa, leitura imediata em telas pequenas/mobile.
   * **Escala:**
     * Nível/Contador de Óleo: `14px` (peso 700, tracking `0.5px`)
     * Rótulos de Botão / Dicas rápidas: `12px` (peso 700, uppercase)

---

## 4. Interface (UI)

A UI deve parecer montada com **etiquetas de papel antigo coladas numa vitrine molhada**, com bordas duplas finas desenhadas a mão.

### Tokens CSS (`:root`)
```css
:root {
  --color-ink: #18141e;
  --color-parchment: #eee6d3;
  --color-parchment-dim: #cfc4ac;
  --color-border: #524438;
  --color-amber: #ffb833;
  --color-amber-glow: rgba(255, 184, 51, 0.35);
  --color-danger: #a63228;

  --font-story: 'Averia Serif Libre', Georgia, serif;
  --font-ui: 'Quicksand', sans-serif;

  --ease-snappy: cubic-bezier(0.2, 0.8, 0.2, 1);
  --ease-bounce: cubic-bezier(0.34, 1.56, 0.64, 1);
  --ease-fade: cubic-bezier(0.4, 0, 0.2, 1);
}
```

### Componentes de UI

#### 1. Caixa de Diálogo (Bottom Panel)
* **Estrutura:** Caixa de papel centralizada na parte inferior (largura max: `720px`, altura: `130px`).
* **Visual:** Fundo `--color-parchment`, borda sólida de `2px` em `--color-ink`, sombra deslocada sólida sem blur: `box-shadow: 4px 4px 0px #18141e;`. Cantos levemente arredondados: `border-radius: 4px`.
* **Retrato:** Círculo ou janela oval à esquerda com contorno preto grosso de `3px`, fundo em tom pastel do personagem.

#### 2. Medidor de Óleo do Lampião (HUD Superior Esquerdo)
* Não use barra de vida comum de ficção científica. Use um **ícone de ampola/frasco de vidro com fluido dourado**.
* **Canvas / CSS:** Gradiente vertical de `--color-amber` para `#e67e22`. Um leve `filter: drop-shadow(0 0 6px var(--color-amber-glow))`.
* Quando o óleo cai abaixo de 20%, o medidor ganha um tremor sutil (`shake` de 1px a cada 80ms) e o brilho passa a pulsar intermitente.

#### 3. Botões Interativos (Desktop Hover & Mobile Touch)
* **Base:** Fundo `--color-parchment`, texto `--color-ink`, borda `2px solid var(--color-ink)`, sombra `0 3px 0 var(--color-ink)`.
* **Hover (Desktop):** Sobe `2px`, sombra vira `0 5px 0 var(--color-ink)`, cor de fundo ganha leve tingimento âmbar.
* **Active / Tap (Mobile):** Desce `3px` (`transform: translateY(3px)`), sombra vira `0 0 0`, fundo escurece para `--color-parchment-dim`. Transição: `60ms var(--ease-snappy)`.

---

## 5. Movimento e Animações

* **Regra Fundamental de Acessibilidade:** Em `@media (prefers-reduced-motion: reduce)`, elimine tremores de câmera e oscilações de flutuação; reduza durações a transições simples de opacidade de `120ms`.

### Tabela de Durações e Easing
| Ação | Duração | Curva de Easing | Comportamento |
| :--- | :--- | :--- | :--- |
| **Hover de Botão** | 120ms | `--ease-snappy` | Elevação de 2px no eixo Y |
| **Clique / Tap** | 60ms | `--ease-snappy` | Compressão imediata |
| **Abertura de Menu** | 220ms | `--ease-bounce` | Scale de 0.92 para 1.0 + fade in |
| **Fechamento de Menu**| 140ms | `--ease-fade` | Fade out + scale para 0.96 |
| **Impacto de Luz na Sombra** | 300ms | Linear | Recuo instantâneo (100ms) + dissolução em fumaça (200ms) |
| **Dano no Jogador** | 180ms | `--ease-snappy` | Flash vermelho-vinho (`#7c2d3c`) + camera shake (amplitude 4px) |
| **Flicker do Lampião** | 800ms | Loop aleatório | Ruído suave na intensidade da luz (entre 88% e 100%) |

---

## 6. Personagens e Sprites

### O Problema da Arte Atual (Captura)
A imagem do protótipo tem 4 falhas graves que matam o clima:
1. **Linha uniforme e redonda demais:** Feita com primitivas vetoriais puras, parece emoji de mensageiro.
2. **Cores chapadas e saturadas:** Falta contraste de luz e sombra; o olho não foca no lampião.
3. **Olhos brancos e vazios:** Falta expressão dramática, olheiras e vida no brilho da pupila.
4. **Falta de peso:** Não há dobras de tecido, peso de gola ou silhueta marcante.

### Proporções Globais
* **Proporção Chibi Melancólica:** 2.2 a 2.5 cabeças de altura total.
  * A cabeça ocupa ~42% da altura do personagem.
  * Tronco curto e pernas compactas (pés sem separação de dedos, estilo "gota" ou botinhas arredondadas).
* **Face:**
  * Olhos enormes ocupando 40% da altura do rosto, posicionados na metade inferior da cabeça.
  * **Olheiras obrigatórias:** Um semicírculo suave cor de ameixa/vinho desbotado (`#523642` com 40% de opacidade) logo abaixo dos olhos.
  * Bochechas coradas com mancha texturizada difusa em rosa-queimado (`#b35a68`).
  * Pupilas grandes, escuras (`--ink-black`), com dois pequenos pontos de brilho quente (reflexo do lampião).

### Silhuetas e Design dos Personagens

```
        LUME                DONA ESPIRAL             BERGAMOTA               TIQUE
   (Heroína Mariposa)         (Caracol)           (Panda-Vermelho)          (Morcego)
         /\_/\                  _  _                   /\_/\                 /|   |\
        ( *.* )  [Lampião]     (o)(o)                 ( -.- )               (  . .  )
        /| v |\====(o)         /|===\ [Livros]        /| U |\                /|  w  |\
       / |_|_| \              (  (@) )               / |___| \==[Caudão]    / /|___|\ \
         d   b                 \____/                  d   b               (v) d   b (v)
   Silhueta: Triângulo       Silhueta: Domo        Silhueta: Trapézio     Silhueta: Losango invertido
   com asas e vara           horizontal pesado     com cauda balanceada   com pontas de asa/manto
```

1. **Lume (Heroína):**
   * **Silhueta:** Capa vinho em formato de sino; gola fofa volumosa bege-creme ao redor do pescoço; duas antenas plumosas escuras no topo; asas cor de marfim/areia dobradas nas costas com um círculo bordô em cada uma.
   * **Vara do Lampião:** Haste de madeira levemente torta segurada com as duas mãos ou apoiada no ombro.
   * **Vistas (Plataforma vs. 3/4):** 
     * *Plataforma:* Perfil 2D com asas semiabertas atrás, capa balançando com o movimento.
     * *Vista 3/4:* Capa vista por trás/cima, antenas apontando para frente, a luz projeta sombra do próprio corpo no chão.

2. **Dona Espiral (Caracol Bibliotecária):**
   * **Silhueta:** Concha gigante espiralada servindo de estante, com 3 a 4 livros amarrados por barbante de couro no topo. Antenas longas com pontas arredondadas e óculos redondos de aro grosso.

3. **Bergamota (Panda-Vermelho Boticária):**
   * **Silhueta:** Avental rústico verde-musgo com bolsos cheios de frascos de vidro e ervas secas. Cauda anelada grossa e felpuda que arrasta levemente no chão úmido.

4. **Tique (Morcego Relojoeira):**
   * **Silhueta:** Orelhas pontudas compridas, manto rasgado que imita asas de morcego fechadas, segurando uma corrente com um relógio de bolso dourado que brilha levemente no escuro.

5. **Sombras (Inimigos):**
   * Não são fantasmas fofos de lençol. São **gotas densas de óleo/tinta nanquim viva**.
   * Borda inferior pingando e se arrastando. Dois olhos brancos assustados, sem boca.
   * Sob a luz do lampião: encolhem, borbulham partículas de nanquim e evaporam em névoa lilás.

### Receita de Contorno e Textura para Sprites
* **Linha:** Traço de 2px a 3px em cor nanquim (`--ink-black`), com espessura variável (mais grossa na base do corpo, mais fina no rosto e olhos).
* **Sombreado:** *Cel-shading* de 1 nível com transição levemente aerografada (não 100% dura). A sombra sempre puxa para o azul-ardósia frio (`#2b2b3d`), enquanto o lado iluminado recebe amarelo âmbar (`#ffe082`).

---

## 7. Mapa, Cenários e Superfícies

A arte deve funcionar tanto para **plataforma lateral** quanto para **visão 3/4 superior**. O segredo está em módulos isométricos neutros e planos de profundidade.

### Sistema de Camadas para Plataforma (Side-Scroller)
1. **Camada 0 (Fundo Distante):** Silhuetas de sótãos, torres sineiras e chaminés submersas em `#161c26`, névoa cinzenta espessa com opacidade 60%.
2. **Camada 1 (Fundo Médio):** Fachadas de casas vitorianas de madeira podre e tijolo escuro (`#252f3d`), janelas isoladas com brilho âmbar fraco.
3. **Camada 2 (Plano de Ação):** Plataformas de paralelepípedo molhado, pontes de tábuas de madeira tortas com musgo. Contorno em `#18141e`, topo das superfícies com brilho branco-azulado de umidade.
4. **Camada 3 (Primeiro Plano/Foreground):** Postes de ferro apagados, grades, folhas de salgueiro chorão passando perto da tela com desfoque e silhueta escura translúcida.

### Sistema para Vista Superior em 3/4 (Top-Down)
* **Piso:** Blocos de pedra irregular com poças de água entre as fendas.
* **Reflexos:** As poças usam um canvas secundário desenhando a silhueta invertida de Lume com opacidade `0.25` e um leve distúrbio senoidal no eixo X (`Math.sin(tempo) * 2px`).
* **Paredes:** Mostram o topo com telhas escuras ou beirais de madeira e a face frontal com textura de reboco descascado e tijolo exposto.

### Superfícies e Respostas Visuais
* **Água Rasa / Poça:**
  * Base: Azul-ardósia escuro (`#1a2430`).
  * Ao pisar: Dispara 2 anéis elípticos concêntricos finos (`ctx.ellipse`) que expandem e perdem alfa de 0.8 para 0 em 400ms.
* **Madeira Molhada:**
  * Tom marrom-acinzentado (`#3a322d`), com pequenos brilhos horizontais de 1px simulando verniz ensopado.
* **Paralelepípedo / Rocha:**
  * Manchas de musgo verde-escuro (`--moss-green`) concentradas nos cantos onde a água acumula.

---

## 8. Efeitos e Partículas no Canvas 2D

### 1. Sistema de Iluminação Dinâmica (O Efeito Chave)
Não pinte luz fixa nos sprites. Renderize a luz usando o Canvas 2D com operações de composição:

```javascript
// Pseudo-código de implementação no render loop
function renderLighting(ctx, width, height, lumeX, lumeY, lanternRadius, oilRatio) {
  // 1. Cria camada de escuridão profunda (slate-deep translúcido)
  lightingCtx.globalCompositeOperation = 'source-over';
  lightingCtx.fillStyle = 'rgba(18, 21, 31, 0.88)'; // Escuridão chuvosa
  lightingCtx.fillRect(0, 0, width, height);

  // 2. Abre a "abertura" de luz quente com destination-out
  lightingCtx.globalCompositeOperation = 'destination-out';
  
  // Raio oscila suavemente (flicker)
  const flicker = Math.sin(Date.now() * 0.008) * 4 + (Math.random() * 2);
  const currentRadius = (lanternRadius * oilRatio) + flicker;

  const lightGrad = lightingCtx.createRadialGradient(
    lumeX, lumeY, currentRadius * 0.1,
    lumeX, lumeY, currentRadius
  );
  lightGrad.addColorStop(0, 'rgba(0, 0, 0, 1.0)');     // 100% transparente (luz total)
  lightGrad.addColorStop(0.6, 'rgba(0, 0, 0, 0.7)');   // Penumbra acolhedora
  lightGrad.addColorStop(1, 'rgba(0, 0, 0, 0.0)');     // Borda da escuridão

  lightingCtx.fillStyle = lightGrad;
  lightingCtx.beginPath();
  lightingCtx.arc(lumeX, lumeY, currentRadius, 0, Math.PI * 2);
  lightingCtx.fill();

  // 3. Aplica cor âmbar quente no centro usando 'lighter' ou 'source-over'
  lightingCtx.globalCompositeOperation = 'source-over';
  const amberGrad = lightingCtx.createRadialGradient(
    lumeX, lumeY, 0,
    lumeX, lumeY, currentRadius * 0.7
  );
  amberGrad.addColorStop(0, 'rgba(255, 184, 51, 0.35)');
  amberGrad.addColorStop(1, 'rgba(255, 184, 51, 0.0)');
  lightingCtx.fillStyle = amberGrad;
  lightingCtx.beginPath();
  lightingCtx.arc(lumeX, lumeY, currentRadius * 0.7, 0, Math.PI * 2);
  lightingCtx.fill();

  // 4. Desenha a máscara sobre o mundo do jogo
  ctx.drawImage(lightingCanvas, 0, 0);
}
```

### 2. Chuva Contínua e Névoa
* **Chuva:** Linhas diagonais finas (`1px` de largura, `12px` a `18px` de comprimento) em cor azul-acinzentada semi-translúcida (`rgba(180, 200, 220, 0.25)`). Velocidade Y: `14px/frame`, velocidade X: `-3px/frame`.
* **Respingo de Gota (Splash):** Ao atingir o chão/plataforma, gera 2 partículas de `1px` que sobem em arco invertido por 100ms.
* **Névoa Volumétrica:** 3 a 5 círculos grandes desfocados (`raio 80px`, alfa `0.04`, cor `#c4d5e0`) deslizando lentamente na base da tela (velocidade horizontal `0.2px/frame`).

### 3. Textura de Papel / Granulação (Noise Overlay)
Para transformar o gráfico digital em pintura viva, renderize no topo de todo o jogo (inclusive UI) um padrão de ruído de papel com opacidade fixa baixa:
```css
/* No container do jogo */
.game-viewport::after {
  content: "";
  position: absolute;
  inset: 0;
  pointer-events: none;
  background-image: url("data:image/svg+xml,%3Csvg viewBox='0 0 200 200' xmlns='http://www.w3.org/2000/svg'%3E%3Cfilter id='noiseFilter'%3E%3CfeTurbulence type='fractalNoise' baseFrequency='0.8' numOctaves='3' stitchTiles='stitch'/%3E%3C/filter%3E%3Crect width='100%25' height='100%25' filter='url(%23noiseFilter)' opacity='0.06'/%3E%3C/svg%3E");
  mix-blend-mode: multiply;
}
```

---

## 9. O Que é Proibido (Anti-Patterns Visuais)

* **PROIBIDO:** Usar preto absoluto (`#000000`) nas sombras ou contornos. O nanquim deve sempre carregar um subtom quente ou azulado profundo (`#18141e`).
* **PROIBIDO:** Olhos perfeitamente redondos e pupilas centradas sem expressão de peso/sono. Os personagens estão cansados e encharcados; precisam de pálpebras caídas, olheiras e sobrancelhas expressivas.
* **PROIBIDO:** Cores fluorescentes, néon ou efeitos cibernéticos. O único brilho intenso é a chama incandescente do fogo e reflexos em vidro molhado.
* **PROIBIDO:** Linhas perfeitamente vetoriais sem variação de peso. Nada no mundo pode parecer vetor de Illustrator ou ícone de app mobile moderno.
* **PROIBIDO:** Cenários secos ou ensolarados. Mesmo em interiores, as janelas mostram chuva batendo e há goteiras em bacias ou canecas de porcelana.
* **PROIBIDO:** Sexualização ou proporções realistas de anatomia. O foco é fofura melancólica de conto de fadas ilustrado.

---

## 10. Prioridades: 5 Mudanças de Maior Impacto

Se você tiver apenas uma tarde para transformar a captura atual na direção de arte oficial, faça exatamente isto, nesta ordem:

1. **Substituir o Fundo Bege Chapado pela Máscara de Noite Chuvosa:**
   * Mude o fundo para o tom profundo `--night-abyss` (`#12151f`), adicione a camada de chuva e faça o Canvas calcular o círculo de luz âmbar ao redor de Lume. O contraste entre mundo escuro e lâmpada quente cria instantaneamente a atmosfera do jogo.
2. **Redesenhar o Rosto da Lume (Olhos, Expressão e Olheiras):**
   * Remova os olhos de bolinha estática da imagem. Faça olhos grandes com base oval, adicione a olheira cor de ameixa por baixo, a bochecha rosada esfumada e a franja texturizada com contorno nanquim. Ela precisa parecer uma menina-mariposa fofa e exausta.
3. **Substituir Contornos Geométricos por Traço Orgânico Nanquim:**
   * Troque a linha uniforme de 1px preta por traços em `--ink-black` (`#18141e`) que variam de 2px a 3.5px com leve granulação/rugosidade nas bordas dos sprites.
4. **Adicionar o Lampião Físico com Brilho Real:**
   * Substitua o quadradinho amarelo que Lume segura por um lampião de ferro trabalhado pendurado numa vara de galho torto. Desenhe o fogo interno amarelo-esbranquiçado emitindo partículas de fagulha tênues.
5. **Aplicar a Camada de Granulação de Papel (SVG Noise Overlay):**
   * Aplique a folha de ruído e textura de pergaminho sobre a tela. Ela unifica instantaneamente personagens, UI e cenário, eliminando qualquer aspecto de "arte tosca programada em código".
## Metas de cor medidas (dezembro de 2026)

Medido localmente nas imagens de inspiração (nenhuma foi enviada a serviço externo) e comparado com os primeiros assets gerados. O problema dos primeiros assets não era falta de saturação, e sim tom sépia geral e falta de contraste.

| Medida | Inspiração | Assets antes | Meta |
|---|---|---|---|
| Traço realmente escuro (luminância < 0,12) | 6% dos pixels | 2% | 5–7% |
| Tom quente nos meios-tons (R − B) | 0,10 | 0,23 | ≤ 0,12 |
| Tom quente nas sombras (R − B) | 0,04 | 0,15 | ≤ 0,05, sombras neutras ou frias |
| Contraste global dos cenários (desvio da luminância) | 0,24 | 0,11 | ≥ 0,20 |
| Ponto mais claro dos cenários (98%) | 0,94 | 0,56 | ≥ 0,90: janelas e lampiões estouram |

Regras que saem disso:
- Nos pedidos de imagem, não usar mais "paleta apagada". Pedir: "contorno nanquim quase preto, sombras neutras ou azuladas, sem filtro sépia, cores locais limpas, brilhos quentes fortes só nas fontes de luz".
- A escuridão do jogo é azul-noite (`rgba(10,16,38)`), nunca preto ou cinza: o frio do escuro é o que faz o âmbar das luzes valer.
- Todo asset novo passa pelo ajuste em `corrige.py` (sprites: tira sépia, aprofunda o traço; cenários: níveis e curva S). Os originais ficam em `art/assets/orig/`.
