# Mothlight (antes "Lampião") em Godot

Projeto Godot 4.8 (renderizador Compatibility, roda em qualquer placa de vídeo e exporta para web e celular).

## Abrir

1. Abra o Godot (menu Iniciar: "Godot"), clique em **Importar** e escolha `godot/project.godot`.
2. Aperte **F5** para jogar.

Rodar a demonstração automática, que salva capturas em `art/shots/godot-*.png` (a segunda linha captura em 4K):

```
godot --path godot -- --demo
godot --path godot --resolution 3840x2160 -- --demo --4k
godot --path godot -- --capitulo
godot --path godot -- --anim
godot --path godot -- --mapa
```

A terceira joga o capítulo da Dona Espiral inteiro sozinha e salva `art/shots/cap-*.png`. A quarta aproxima a câmera da Lume e fotografa cada animação em sequência (`art/shots/anim-*.png`). A quinta mostra a praça inteira, à noite e com luz de dia, alguns recortes de perto e a Lume empurrando a parede das fachadas (`art/shots/mapa-*.png`), para achar emendas. Durante as demonstrações o jogo ignora teclado, mouse e controle, e fecha sozinho no fim.

## Modo plataforma

A história de lado, no mesmo jogo (`art/plataforma.md`). A linha **Jogo** do menu troca o modo; `scenes/inicio.tscn` abre a cena do modo salvo. Cada modo salva numa seção própria de `user://progresso.cfg` ("progresso" para a praça, "plataforma" para a de lado).

- `scenes/plataforma.tscn` + `scripts/plataforma.gd`: monta a rua por código (chão, canal, fachadas, obstáculos, postes, ganchos, moradoras, sombras, fundo em paralaxe). O chão fica em y = 0.
- `scripts/lateral_capitulo_1.gd`: o roteiro do capítulo 1 de lado. Reaproveita as falas de `capitulo.gd`. `_montar_rua()` põe a rua, que é a mesma em todos os capítulos, e `_montar_capitulo()` põe o que é só do capítulo.
- `scripts/lateral_capitulo_2.gd`: a botica de lado. Estende o capítulo 1 como `capitulo_2.gd` estende `capitulo.gd`. Os abrigos são trechos de x (`ABRIGOS`); `-- --plataforma --cap2 --capitulo` joga sozinho.
- `scripts/lateral_capitulo_3.gd`: a torre de lado. A varanda e o beiral são blocos finos (`VARANDA`, `DEGRAU`); o facho só move o relógio a até `ALCANCE` do mostrador. `-- --plataforma --cap3 --capitulo` joga sozinho e faz a subida de verdade.
- `scripts/lateral_capitulo_4.gd`: o epílogo de lado. As falas, as contas e os finais vêm de `epilogo.gd`; `plataforma.amanhecer()` clareia a noite, o céu e a chuva e baixa os postes. `-- --plataforma --cap4 --capitulo` joga sozinho (`--brasas` e `--misto` mudam as escolhas).
- `scripts/lume_lateral.gd`: estende `lume.gd` e troca só o movimento (pulo com folga antes e depois, asas como segundo pulo, planar).
- `scripts/clima.gd`: a chuva, o som dela e a vinheta, usados pelos dois modos.
- `-- --plataforma` abre de lado; `-- --plataforma --capitulo` joga o capítulo sozinho e salva `lado-*.png`.
- `-- --plataforma --mapa` passa a câmera pela rua de ponta a ponta e salva `mapa-lado-*.png` (para achar emendas no cenário) e `mapa-pulo-*.png` (a Lume no pulo).

## Capítulo da Dona Espiral

1. Na porta da biblioteca, do outro lado do canal, há uma sombra grudenta. Fique perto dela com o lampião aceso e sem o facho até o anel fechar: ela vira mariposa e a Dona Espiral fala de trás da porta.
2. Pendure o lampião num gancho (E) e se afaste: no escuro aparecem as pegadas da companheira dela, saindo da porta pela beira do canal.
3. As pegadas atravessam a água onde ela brilha: com o facho apontado para a frente, a ponte de reflexo aparece só onde a luz bate. Se a luz sair de cima, splash.
4. Do outro lado, pendure o lampião no gancho da praça e siga as pegadas até a sombra leitora. Volte com o lampião e acolha ela: a lembrança volta.
5. A Dona Espiral abre a porta. Gastar uma Brasa reacende a janela da biblioteca, mas a Lume esquece algo; ou fique com ela no escuro.

As sombras miúdas guardam fragmentos da lembrança. Acolhê-las exige ficar parada; o facho as assusta e as faz inchar, e no escuro elas bebem o óleo. Em diálogo, E avança e as setas escolhem; o jogo pausa.

## Arte em peças e 4K

O jogo tem 960×540 unidades de área lógica, mas o Godot desenha na resolução do monitor. Para ficar nítida em 4K, cada peça tem cerca de 4 pixels de textura por unidade (a escala do sprite fica em 0,25 ou menos). O filtro com mipmaps cuida de telas menores.

- Originais do Gemini: `art/assets/pecas/orig/`. Personagens não passam pela correção de cor (ela puxa o vinho da capa para o roxo).
- `python -E art/pecas.py`: recorta o magenta, separa as folhas, deixa as texturas emendáveis, corrige a cor e grava em `godot/assets/pecas/` (com `medidas.json`).
- A Lume tem três folhas: `lume-8` (caminhada de 8 quadros com o cajado, frente, lado e costas), `lume-maos-8` (a mesma sem o lampião) e `lume-acoes` (bater de asas de lado e de frente; cajado erguido) , `lume-asas-maos` (bater de asas de mãos vazias, de lado, de frente e de costas) e `lume-asas-costas` (bater de asas de costas com o lampião). O `pecas.py` alinha os quadros pelos pés, iguala o tamanho e acha o vidro do lampião em cada quadro; isso vai para `scripts/lume_quadros.gd`, que a luz do lampião segue.
- `python -E art/ambiente.py`: texturas de ambiente feitas por script: sombra de contato, manchas escuras do chão, musgo e grama de borda esfarelada e a vinheta.
- Profundidade da praça (no `gera_praca.py`): atrás das fachadas, um fundo em parallax (`scripts/parallax.gd`): céu, uma fileira de telhados longe (fator 0,55) e a rua de trás (0,78), com os telhados `telhado-1..6` (folha `pecas-telhados`) afundando numa névoa escura; sombra de contato sob tudo que toca o chão; manchas grandes que quebram a repetição do calçamento; o norte, mais longe, mais escuro e azulado; e a vinheta nos cantos da tela (`scripts/praca.gd`). São camadas escuras por cima do chão, não multiplicação nem shader: assim a noite e as luzes continuam funcionando.
- `python -E godot/ferramentas/gera_praca.py`: monta `scenes/praca.tscn` com as peças. Depois disso, edite no Godot; rodar de novo apaga as mudanças.

## Sons

`python -E art/sons.py` sintetiza os sons em `godot/assets/sons/` (sem banco de sons): a chuva em loop de 24 s, seis passos em pedra molhada e três em poça. A chuva toca em `scripts/praca.gd` (a -15 dB); os passos em `scripts/lume.gd`, quando o pé toca o chão na animação, com tom e volume variando um pouco.

## Menu e tela

Esc (ou Start no controle) abre a pausa: volume geral, chuva e ambiente, passos e efeitos, tela cheia, recomeçar e sair. As opções ficam salvas em `user://opcoes.cfg` (no Windows, `%APPDATA%\Godot\app_userdata\Lampião`). F11 alterna a tela cheia. Recomeçar é R ou Back/Select. A tela se estende para os lados em monitores largos (21:9, 32:9), mostrando mais da cidade; a altura visível é sempre a mesma.

## Como está montado

- `scenes/praca.tscn`: a praça (2400×2000). Chão em peças (`Chao`: paralelepípedo, água que corre, margens do canal, musgo, pontes e detalhes), paredes e água (colisões), polígonos que projetam sombra (`SombrasProjetadas`), poças, luzes fixas e o `Mundo`, que ordena tudo pela altura.
- `scenes/lume.tscn` + `scripts/lume.gd`: movimento com inércia, bater de asas, halo, facho e gancho. A animação junta os quadros com movimento por código: balanço a cada passo, inclinação para onde anda, respiração parada, um tranco de mola ao começar e parar, e o cajado erguido (`erguer()`) ao acolher, ao falar com as moradoras e ao usar o gancho.
- `scripts/luz.gd`: toda luz é um par. Uma ilumina o chão e projeta sombras (camada de luz 1); a outra, sem sombra, ilumina quem está de pé (camada 2).
- `scripts/opcoes.gd` (autoload: canais de som Ambiente e Efeitos, volumes, tela cheia) e `scripts/menu.gd` (a pausa).
- `scripts/capitulo.gd`: etapas do capítulo, textos, pegadas, ponte de reflexo, a leitora e a janela. Os lugares vêm dos metadados do nó `Capitulo` (escritos por `gera_praca.py`).
- `scripts/sombra.gd` (miúda, grudenta e leitora, e o acolher), `scripts/mariposa.gd`, `scripts/hud.gd` (óleo, Brasas, objetivo, diálogo com retrato, escolhas e fim), `scripts/gancho.gd`, `scripts/controles.gd` (teclado, mouse e controle).

## Ainda falta

- Outros sons: o lampião, as asas, o acolher, splash e música.
- Salvar o progresso e as Brasas entre capítulos; hoje o capítulo recomeça do zero.
- Próximos capítulos (Bergamota e Tique só têm falas de espera).

- Sombras projetadas: os obstáculos de luz são elipses no pé de cada coisa, um pouco para dentro do desenho (sem quinas, a sombra não ganha borda reta), e toda luz usa PCF13 com borda larga e sombra que não chega ao preto. Antes eram retângulos, e a luz da Lume, colada neles, desenhava recortes retos no chão. As moradoras também têm um pé que segura a luz e, como a Lume, uma mancha de contato forte (de noite, mancha fraca some). O `--mapa` fotografa a Lume encostada na fonte, na torre, nos caixotes e ao lado das moradoras (`mapa-sombra-*.png`).
- O facho sai do vidro do lampião (segue o lampião em cada quadro da animação), e a mira e o teste do que o facho cobre partem do mesmo ponto.
- Entre as fachadas, o calçamento entra no beco e some num degradê (`beco-escuro.png`, de `art/ambiente.py`) da cor da névoa da rua de trás; a rua de trás fica mais alta no quadro, saindo da névoa. Degradê por vértice com transparência não apareceu no Godot aqui; use textura.
- Perspectiva (críticas em `art/plano-perspectiva.md`, mudanças A a E):
  - Calçamento com pedras 25% menores e achatadas 20% na vertical (`CALC_X`/`CALC_Y` no gerador), usando `chao-paralelepipedo-suave.png` (contraste local reduzido, de `art/ambiente.py`).
  - Casas de porta baixa maiores (`ESCALA_CASA`): porta perto de 1,4× a altura da Lume, com a botica de referência. Barris um pouco menores.
  - Parallax com fator = velocidade aparente: céu 0,05, telhados longe 0,2, rua de trás 0,4, e um véu #283548 por cima de cada fileira.
  - Meio-fio escuro (`rodape.png`) onde a calçada das casas encontra a rua; contato dos objetos mais forte.
  - Fachadas com tom frio mais claro (`LUAR_FACHADA`). Luz direcional não serve: no renderer Compatibility ela ignora a máscara de luz e clareia o chão junto.
- Fonte e ponte novas (F e G do plano de perspectiva), geradas no Gemini com as antigas como referência de estilo. Os originais estão em `art/assets/pecas/orig/pecas-fonte-2.webp` e `pecas-ponte-2.webp`; os de antes continuam lá.
  - A ponte vinha mais larga embaixo (lia como rampa). `paralela()` em `art/pecas.py` estica cada linha até as laterais ficarem paralelas.
  - A fonte ordena pelo centro da bacia (`SUBIR_FONTE`), e não pela borda da frente: quem está do lado, na metade da frente, aparece na frente dela. A luz fica no lampião do topo.
  - Linha d'água no canal: o pé do muro escurece (`PeDoMuro`) e a água logo abaixo fica na sombra (`SombraNaAgua`).
- Rodada 2 de perspectiva (`art/plano-perspectiva.md`; ponto de restauração em `art/restauracao/antes-r2/`):
  - Sombras de contato em dobro nos objetos (uma larga e uma estreita e forte colada na base). A Lume ganhou um núcleo escuro entre os pés.
  - Fundo com véu mais forte (Longe 0,65, Perto 0,45). Calçamento com as juntas mais suaves (`manter=0.56`).
  - Becos: o chão entra ~50 px e escurece aos poucos. As paredes das casas fazem sombra nas laterais (`parede-lateral.png`, que some para cima para não virar coluna).
  - Ponte: sombra na água embaixo do vão e linha de contato onde a madeira pousa na pedra das cabeceiras.
  - Arte nova do Gemini: barril e caixotes com o tampo visto a 0,55 (`pecas-objetos-2`), torre com porta maior, base e degraus (`pecas-torre-2`). Os dois mantêm a largura antiga no jogo.
  - Teste da fachada a ~33° (sugestão do Gemini): `casa-azul-teste`, ligado por `CASA_TESTE` no gerador. Para voltar à casa antiga, apague `casa-azul-teste` do `medidas.json` (ou mude a linha para `False`) e gere a cena de novo.
- Rodada 3 de perspectiva (notas 7,2 no Gemini e 8 no ChatGPT; `art/plano-perspectiva.md`):
  - Casa azul de teste mantida, agora com a porta maior (`pecas-casa-azul-porta`, editada pelo Gemini) e a casa 10% maior. A porta fica em ~1,3–1,4 vez a altura da Lume.
  - Becos: o chão aparece por ~85 px (`beco()` em `ambiente.py`). O fim do beco é uma parede em penumbra (`FundoBeco`), não preto chapado.
  - Telhados do fundo ~12% mais claros. O véu continua igual.
  - Borda do mundo: névoa de 100 px nas laterais e embaixo (`BordaNevoa`, z 20).
- Óleo: o lampião enche a até 220 px do centro da bacia da fonte (marcador `Fonte`, em volta toda). Antes o marcador ficava abaixo da borda da frente da fonte nova e só enchia pela frente. Avisos: "A fonte enche o lampião de novo." quando começa a encher, e um aviso de óleo no fim abaixo de 25%.
- Rodada 4 (notas 7,8 e 8,5; a perspectiva está encerrada e a próxima área é a iluminação):
  - As calçadas das fachadas pousam na mesma linha da rua: `margem_base()` desconta as linhas vazias de baixo de cada peça (a enxaimel ficava ~5 px acima).
  - Névoa da borda do mundo com 180 px e alfa 0,5 (era 100 px e 0,7).
  - Facho 18% mais fraco (energia 1,9 → 1,55), com a borda do cone 25% mais macia (`Luz.cone`).
  - A lanterna de parede da biblioteca (marcador `LanternaBiblioteca`) começa apagada, porque a biblioteca está no escuro. Ela acende junto com a janela só se a Lume gastar a Brasa no fim (`capitulo.gd`, `_acender_janela`). No final "ficar no escuro" continua apagada.

## Tecla de ação e retratos

- Perto de uma moradora ou de um gancho aparece um balão com a tecla e o verbo ("falar", "pendurar", "pegar"), desenhado pelo HUD (`_desenhar_acao`). A tecla mostrada segue o último aparelho usado: E no teclado, A no controle.
- Retratos de diálogo próprios em `assets/pecas/retrato-*.png` (256 px), recortados da folha do Gemini `art/assets/orig/retratos-dialogo-2.webp` (a primeira versão, `retratos-dialogo.webp`, envelhecia a Dona Espiral; a segunda usa os sprites do jogo como referência).

## Idiomas

- Textos em português no código; `scripts/textos_en.gd` tem o par em inglês, com o texto em português como chave. `Opcoes` registra a tradução no TranslationServer, e o jogo usa `tr()` (os Controls do menu traduzem sozinhos). Texto novo sem par aparece em português.
- O idioma segue o sistema na primeira vez e fica salvo em `user://opcoes.cfg` quando o jogador troca no menu. Para fotos: `-- --capitulo --en`.
- Controles de toque em `scripts/toque.gd` (só com tela de toque, ou `-- --toque` para testar).

## Capítulo 2: a botica da Bergamota

- `scripts/capitulo_2.gd` estende o capítulo 1 e troca só o roteiro. `praca.gd` troca o script do nó Capitulo em `_enter_tree` quando `Progresso.capitulo == 2` (autoload `scripts/progresso.gd`, que leva Brasas e escolhas de um capítulo para o outro; fica só na memória).
- O fim do capítulo 1 agora continua para o 2 ("E ou Espaço para continuar"). Para começar direto: `-- --cap2`; para jogar sozinho e tirar fotos: `-- --cap2 --capitulo` (fotos `art/shots/cap2-*.png`).
- Etapas: falar com a Bergamota → acolher as três sombras das ervas (tipo `erva` em `sombra.gd`, cada uma com o ícone do ingrediente e uma lembrança) → ela explica a chama quente → pegar a chama na fonte (balão "pegar a chama", via `acao_extra()` do capítulo) → levar até o fogão → enquanto a água esquenta ela conta o segredo → a escolha (Brasa ou segurar junto). (A primeira versão pedia 4 s parada ao lado dela; no teste ficou parado demais e saiu.)
- Chama quente (`lume.chama`, `lume.calor`): sem facho, óleo gasta o dobro, o calor dura 5,5 s na chuva e volta debaixo dos abrigos: calçada coberta pelos beirais (acima do marcador `Calcada`), em volta da fonte e das duas barracas nas cabeceiras da ponte da direita (`Abrigo0`, `Abrigo1`). Pendurar o lampião apaga a chama. O HUD mostra o medidor "chama quente".
- Marcadores novos em `gera_praca.py`: `Fogao`, `Calcada`, `Abrigo0-1`, `Erva0-2`, e as peças `Barraca0-1`. Arte nova do Gemini: `art/assets/pecas/orig/pecas-capitulo-2.webp` (barraca, fogareiro apagado e aceso, casca de bergamota, hortelã, pote de mel).

## Capítulo 3: a torre da Tique

- `scripts/capitulo_3.gd`, mesmo esquema do capítulo 2: `praca.gd` troca o roteiro quando `Progresso.capitulo == 3`, e o fim do capítulo 2 agora continua para ele. Direto: `-- --cap3`; demonstração com fotos: `-- --cap3 --capitulo` (`art/shots/cap3-*.png`).
- O facho mirado no mostrador (`facho_no_relogio()`: ângulo de até 0,2 rad e até 760 px, porque a torre é alta) faz os ponteiros andarem 9 minutos do relógio por segundo. A cada hora o sino toca e uma sombra tipo `erva` aparece num dos marcadores `Erva0-2`; o relógio só volta a andar depois de acolhê-la.
- Os ponteiros são um Node2D filho da torre, no espaço da textura (centro 483,1433): herdam escala e luz. Uma luz no mostrador e a câmera subindo (`Camera.offset`) acompanham o facho.
- Idioma: `internationalization/locale/fallback="pt"`. Antes, com o jogo em português, o Godot caía na tradução inglesa (o padrão de reserva é `en`) e mostrava em inglês tudo o que já tinha tradução.

## Progresso salvo e escolha de capítulo

- `scripts/progresso.gd` (autoload `Progresso`) salva em `user://progresso.cfg`: o capítulo atual, até onde já foi liberado e, para cada capítulo, as Brasas e escolhas com que ele começa (`inicios`). No fim de um capítulo, `Progresso.concluir(n)` guarda o ponto de partida do próximo; o capítulo 3 guarda `inicios[4]`, como a história terminou.
- A praça chama `Progresso.preparar()` ao carregar: todo capítulo começa do seu ponto de partida, então recomeçar ou jogar de novo não leva junto uma Brasa gasta na tentativa anterior.
- Fechar e abrir o jogo volta ao capítulo em que parou. No menu de pausa, "Capítulo" lista os liberados; escolher um recarrega a praça nele.
- Nos modos de teste (`--demo`, `--capitulo`, `--cap2`, `--cap3` etc.) nada é lido nem salvo, para não mexer no save de quem joga.

## Menu de pausa

- `scripts/menu.gd` desenha o menu à mão (sem botões do Godot), no espírito do Favo Fundo: uma lista só, a linha escolhida com faixa âmbar, valores que se ajustam na própria linha (capítulo, volumes, tela cheia, idioma) e a ajuda no rodapé.
- Teclado e controle: ↑ ↓ (ou direcional) escolhe, ← → ajusta, Enter/E/A confirma, Esc/B/Start volta. Mouse e toque: passar por cima escolhe, clicar confirma, clicar na barra do volume ajusta.
- Painel pintado pelo Gemini (`art/assets/orig/painel-menu.png`); `art/pecas.py` (`painel_menu`) separa a moldura (nine-patch, `painel-menu.png`) da lanterna do topo (`painel-menu-lanterna.png`), que é desenhada por cima sem esticar.
- No navegador não há "Sair do jogo".

## Ponte de reflexo

- `capitulo.gd` → `ponte_acesa()`: a ponte existe inteira enquanto o facho cobre algum ponto dela (amostras no meio e dos lados), e por mais 0,35 s depois que a luz sai (`PONTE_FOLGA`), piscando antes de sumir. A Lume só cai se estiver na água com a ponte apagada.
- Antes só valia o pedaço dentro do cone. O cone sai do lampião, na ponta da vara; mirando para a frente, os pés da Lume ficavam atrás dele e ela caía mesmo vendo a ponte. A demonstração (`-- --capitulo`) agora atravessa nos dois sentidos (`cap-reflexo`, `cap-reflexo-norte`).

## Epílogo

- `scripts/epilogo.gd` (capítulo 4 no `Progresso`; o fim da torre agora continua para ele). Lê as escolhas salvas em `inicios[4]`. Roteiro e tabela dos finais: `art/historia-epilogo.md`.
- A sombra da enchente é o tipo `enchente` em `sombra.gd`: grande, não foge do facho (ele só desfaz o abraço), alcance de 120 px, exige a Lume parada e usa `tempo_proprio` (10 s − 2,5 s por escolha junto).
- `praca.amanhecer(forca, tempo)` clareia o `CanvasModulate` da noite para uma luz rosada de manhã, esmaece as gotas (`modulate:a`, o CPUParticles2D não tem `amount_ratio`) e abaixa o som da chuva.
- Testes: `-- --cap4 --capitulo` (três escolhas juntas), com `--misto` (duas) ou `--brasas` (nenhuma, 2 Brasas). Fotos `art/shots/epi-*.png`.

## Iluminação

- Halo: `Luz.halo(luz, tamanho, forca)` cria um `brilho.gd`, um CanvasLayer (camada 1, `follow_viewport_enabled`) com dois sprites aditivos (miolo e névoa). Fica fora do `CanvasModulate` da noite, por isso sai quente em vez de azulado. Copia da luz a posição, a cor, a força e o tamanho (o halo do lampião acompanha o óleo) e some quando ela apaga ou fica invisível. De dia (manhã do epílogo, `--mapa` de dia) quase some. Usado nos postes e na fonte, no lampião da Lume, no gancho, na lanterna da biblioteca e no fogareiro.
- Água: `scripts/agua.gdshader` no `Chao/Agua`. Duas camadas de normais de ruído (`NoiseTexture2D` sem emenda, montada em `praca._criar_agua()`) correndo em sentidos diferentes, e um `light()` que soma ao difuso um reflexo especular com a câmera ao sul. Toda luz que chega na água acende brilhos; o reflexo cresce com a raiz da energia para o facho não virar placa branca.
- Postes com cor própria (`luzes_fixas.gd`, `COR`), um pouco mais alaranjada que o lampião.
- Rodada 1 de crítica de luz (`art/critica-luz-r1.md`): textura radial com borda longa (1 → 0,9 → 0,62 → 0,25 → 0, 15% além do raio), halos com miolo #FFF0CC e ar #FFBB70, reflexo da água quebrado em pedaços e no tom #FFE2AE, vinheta a 40%.
- Chuva: `scripts/chuva.gdshader` nas gotas. `praca._acender_chuva()` passa, a cada quadro, a posição na tela de cada halo aceso (grupo `brilho`, até 16). Gotas a 70% longe das luzes e a 150% perto, com tom morno. No Godot 4 o `COLOR` do fragment já inclui a textura: não multiplique de novo.
- `praca.amanhecer()` também apaga a vinheta (até 6%) e baixa os postes para 22% da energia.
- Capturas: a variável de ambiente `FOTOS` muda a pasta das fotos das demonstrações (padrão `art/shots`). Exemplo: `FOTOS=E:/mothlight-build/shots`.
