# Crítica de iluminação, rodada 1 (2026-12-16)

Imagens: `E:\mothlight-build\shots\critica-luz-r1-1.jpg` (antes e depois: praça, facho na água, ponte) e `critica-luz-r1-2.jpg` (só depois: vista geral, botica, rua da biblioteca, manhã do epílogo). As capturas ficam no E: porque o C: está quase cheio. **Notas: Gemini 7,4 e ChatGPT 7,8.**

Mudanças avaliadas (v0.8.0): halo aditivo no ar em volta das lâmpadas, água do canal com ondulação e reflexo especular, e luz dos postes mais alaranjada.

## Gemini (7,4)
- **Gostou:** a ponte de reflexo com o facho na água tem leitura e contraste imediatos. A manhã do epílogo mostra que a arte base é boa quando a luz não a esmaga.
- **Problemas, por prioridade:**
  1. Luz branco-amarelada lavada, com penumbra cinza. Pede o `CanvasModulate` em #0a1026 (noite mais densa) e as luzes em #ffb833 com energia 1,15, mais um miolo #fff2a8.
  2. Halos parecem névoa cinza e leitosa. Pede o gradiente 0% rgba(255,200,100,0,45) → 40% rgba(255,160,40,0,18) → 100% transparente, com o halo 20% mais achatado.
  3. Fora do escopo (é interface): caixa de diálogo com cara de papel, como na bíblia de arte.
  4. Queda da luz no chão linear e curta demais ("pizza" clara). Pede atenuação mais suave e o raio do lampião de 180 para 260 px.

## ChatGPT (7,8)
- **Melhorou:** a água é o maior avanço. O brilho do lampião na mão mostra de onde vem a luz. Os postes ganharam calor (a botica é a melhor cena). Os halos estão contidos e não cobrem a pintura.
- **Piorou ou não mudou:**
  - o especular do facho ficou branco e contínuo demais, chama mais atenção que o lampião e apaga a textura da água;
  - na praça o chão iluminado continua bege acinzentado;
  - a biblioteca e os trechos entre os postes continuam fechados demais;
  - a manhã parece uma noite clareada.
- **Correções, por prioridade:**
  1. Abrir um pouco as sombras: `CanvasModulate` #2D3551 e vinheta com alfa máximo 0,12 só nos 30% de fora. O contraste do enigma das pegadas tem que continuar.
  2. Calor nas superfícies, com hierarquia entre as fontes:

     | Fonte | Cor | Energia | Raio | Halo (raio / alfa) |
     |---|---|---|---|---|
     | poste | #FFC58A | 0,90 | 150 px | 28 px / 0,10 |
     | lampião | #FFD7A0 | 0,80 | 105 px | 18 px / 0,14 |
     | gancho, fogareiro | #FFBF78 | 0,65 | 80 px | 22 px / 0,12 |

     Halos em #FFBB70 com miolo de 3–5 px em #FFF0CC. Textura da luz com 1,0 no centro, 0,35 na metade do raio e 0 na borda.
  3. Reflexo: ganho especular 0,6× o atual; 0,20–0,25 para reflexos comuns e 0,45–0,55 para o do facho, em #FFE2AE, quebrado em segmentos de 4–8 px.
  4. Chuva acesa perto das luzes: alfa `mix(0.08, 0.22, máscara)`, cor #90A3C0, com 30% de #FFD7A0 num raio de 120–150 px das fontes quentes.
  5. Manhã de verdade: `CanvasModulate` #D6DCE2, vinheta 0,02–0,04, postes e lampiões com energia 0,15–0,25.

## Onde os dois concordam
- A água com reflexo funcionou.
- A luz no chão ainda sai cinza ou bege: falta cor quente nas superfícies, não só na lâmpada.
- Os halos precisam de um miolo pequeno e claro com cauda âmbar, sem véu acinzentado.
- A queda da luz é curta demais: as poças viram discos.

## Onde discordam
- Escuridão da noite: o Gemini quer mais escuro (#0a1026), o ChatGPT quer um pouco mais aberto (#2D3551). O atual é #262E4F. Proposta: manter o tom e abrir só a vinheta, porque o enigma das pegadas depende do escuro.
- Facho na água: o Gemini aprovou, o ChatGPT achou branco demais. Proposta: seguir o ChatGPT (reflexo mais quente e quebrado), porque deixa a leitura da ponte e tira o branco.

## Próximas mudanças propostas
1. Cores das luzes pela tabela do ChatGPT, com textura radial 1,0 → 0,35 → 0 (queda mais longa).
2. Halo em #FFBB70 com miolo #FFF0CC, mais achatado.
3. Reflexo da água mais quente (#FFE2AE), mais fraco e quebrado em segmentos.
4. Vinheta mais leve (alfa máximo 0,12 nas bordas).
5. Manhã do epílogo com `CanvasModulate` #D6DCE2 e lâmpadas fracas.
6. Depois, se der: chuva acesa perto das luzes.

## Feito (2026-12-16)
Capturas em `E:\mothlight-build\shots\luz-r2\` e as pranchas da rodada 1 contra esta em `critica-luz-r2-1.jpg` e `critica-luz-r2-2.jpg`.
1. **Luzes:** a textura radial agora cai 1 → 0,9 → 0,62 → 0,25 → 0 e vai 15% além do raio, então a poça se desfaz em vez de terminar num disco. Os postes estão em (1,0; 0,68; 0,38), com 92% da energia anterior; o lampião em (1,0; 0,75; 0,44); o fogareiro em (1,0; 0,66; 0,36), energia 0,65. Os raios não mudaram, porque os do lampião e do gancho fazem parte do jogo.
   - A primeira tentativa (1 → 0,7 → 0,4 → 0,15) escureceu demais: a luz do lampião quase sumia na rua. O miolo voltou ao que era e só a borda ficou mais longa.
2. **Halos:** miolo #FFF0CC com 18% do tamanho, ar âmbar #FFBB70, os dois puxados 25–30% para a cor da luz (a chama quente sai mais laranja). Névoa 20% achatada.
3. **Água:** reflexo em 0,6× o anterior, no tom #FFE2AE, quebrado em pedaços horizontais por ruído que anda devagar.
4. **Vinheta:** 40% da textura (cantos com ~22% de escuro). Na manhã cai para 6%.
5. **Manhã:** `CanvasModulate` #D6DCE2 e postes com 22% da energia da noite.
6. **Chuva:** `chuva.gdshader`. As gotas ficam com 70% do alfa longe das luzes e 150% perto delas, misturando 30% de #FFD7A0, num raio de 220 px do mundo com borda suave. A crítica pedia ~36% longe, mas com menos de 70% a chuva some.
   - Armadilha: no Godot 4 o `COLOR` do fragment já vem multiplicado pela textura. Multiplicar de novo deixava o alfa ao quadrado, e a chuva sumia.

Não mudou: o tom da noite (#262E4F). O Gemini queria mais escuro e o ChatGPT mais aberto; ficou no meio, com a vinheta mais leve.
