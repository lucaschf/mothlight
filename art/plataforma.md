# Modo plataforma: a história de lado

A mesma história da praça (os três capítulos e o epílogo, com as mesmas falas e escolhas), jogada de lado. Fica no mesmo jogo: no menu de pausa, a linha **Jogo** troca entre "Praça, de cima" e "Plataforma, de lado". Cada modo tem o próprio progresso salvo.

## Controles de lado
- Andar: A/D ou setas (alavanca esquerda).
- Pular: Espaço (A no controle). Soltar cedo dá um pulo mais baixo. O pulo ainda vale um instante depois de sair da beirada, e se for apertado um pouco antes de pousar, sai quando os pés tocam o chão.
- Asas: Shift (B), ou pular de novo no ar. É um impulso por salto. Segurar o pulo ou as asas caindo faz a Lume planar, se estiver com o lampião.
- Facho: mouse ou Q. Sem mouse, aponta para a frente; cima e baixo inclinam.
- Interagir: E, Enter (X no controle).

## O que muda de cada mecânica
| Praça | Plataforma |
|---|---|
| Ponte de reflexo, um atalho no canal | A ponte de reflexo é o único jeito de atravessar o canal. Enquanto o facho bate na água, ela segura a Lume. |
| Pegadas no chão, vistas de cima | Pegadas deitadas no alto do paredão, só no escuro e perto da Lume. |
| Asas: um impulso para qualquer lado | Asas: um segundo pulo, e planar. |
| Splash: volta para onde estava | Cair no canal: volta ao último chão firme e perde 10 de óleo. |

## Capítulo 1 (pronto): a biblioteca
Uma rua só, da esquerda para a direita: beco escuro (a leitora), praça da fonte (gancho, Bergamota), rua (barril e caixotes, que pedem as asas; toldo da barraca; Tique), canal, cais da biblioteca (gancho, porta). As pegadas saem da porta, atravessam o canal e terminam no beco.

## Capítulo 2 (pronto): a botica
A mesma rua; a botica fica perto do canal, longe da fonte. As sombras das ervas estão no beco escuro, em cima do toldo da barraca e em cima dos caixotes do cais (pedem pulo e asas). A chama quente aguenta 3,2 s na chuva e se recupera debaixo dos abrigos: a fonte, o beiral da casa azul, o beiral da torre e a barraca. Enquanto a Lume leva a chama, o chão seco debaixo de cada abrigo brilha. O trecho mais difícil é subir o barril e os caixotes na chuva.

## Capítulo 3 (pronto): a torre
Lá de baixo o facho não alcança o mostrador: a Lume sobe pelo toldo da barraca, por um beiral na torre e chega à varanda. De lá o facho faz o tempo andar. A cada hora o sino espanta uma sombra para um canto da rua: embaixo da torre, a praça da fonte e o cais da biblioteca (do outro lado do canal, pela ponte de reflexo). Os ponteiros como plataformas que giram ficaram para depois.

## Epílogo (pronto)
A Lume começa na rua, atravessa o canal pela ponte de reflexo e encontra na porta da biblioteca a Dona Espiral e quem ela acompanhou (quem recebeu a Brasa ficou em casa). A sombra da enchente aparece na beira do canal, do lado da biblioteca, com 230 px de altura. Quando a Lume chega perto, as que vieram ficam em volta, viradas para ela, e cada escolha "junto" tira 2,5 s do abraço (10 s sozinha). Depois a noite clareia: o céu atrás das casas é um painel no mundo, então clareia junto com a rua, e a chuva afina ou para conforme as escolhas. As falas e os quatro finais são os da praça.

## Arte
As fachadas e os objetos da praça já são vistos de frente e foram reaproveitados. O que precisou de desenho novo saiu do Gemini, com as casas, a fonte e o paredão como referência (`art/assets/pecas/orig/pecas-lado.webp` e `pecas-lume-pulo.webp`, recortados por `art/pecas.py`):
- `fonte-lado`: a fonte da praça vista de lado (a original é vista de cima);
- `beiral`: os abrigos da botica e o degrau da torre;
- `quina-canal`: a coluna de pedras onde o chão acaba, dos dois lados do canal;
- `muro-canal-arco`: o paredão do outro lado do canal, com a boca do túnel;
- `muro-baixo`: o muro atrás das casas do fundo;
- `lume-pulo`: a Lume agachada (ao pousar), subindo, no alto e caindo.

A folha também trouxe uma ponte de pedra, que ficou de fora: no jogo, o canal só se atravessa pela ponte de reflexo.
