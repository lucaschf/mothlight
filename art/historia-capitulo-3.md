# Capítulo 3: a torre da Tique

> Implementado em `godot/scripts/capitulo_3.gd`.

## A ideia em uma frase
O relógio da torre parou às nove e sete, na noite da enchente. Foi a Tique que parou: se o ponteiro andar, aquela noite vira ontem.

## O segredo (fecha o que os capítulos 1 e 2 abriram)
A companheira da Dona Espiral tinha deixado o relógio de bolso na bancada da Tique para consertar, prometido para terça. Não ficou pronto. Sem relógio, ela não viu a hora passar esperando o chá na beira do canal. A Bergamota acha que a culpa foi do chá; a Tique acha que foi do relógio. A Lume diz o que nenhuma das duas consegue: foi a água.

## Mecânica nova: o facho faz o tempo andar
- O facho, que no capítulo 2 ficou de lado, volta como protagonista: mirado no mostrador (lá no alto da torre), destrava o mecanismo e os ponteiros andam. O facho gasta óleo, então às vezes é preciso voltar à fonte.
- Com o facho no relógio, o mostrador acende e a câmera sobe para mostrar os ponteiros.
- A cada hora (dez, onze, meia-noite) o sino toca e espanta uma sombra com uma lembrança para um canto da praça. Ela só se acolhe do jeito gentil: parada, sem facho. A luz que faz o tempo andar não serve para lembrar.

## Passo a passo
1. Falar com a Tique, na porta da torre.
2. Três vezes: facho no mostrador até a próxima hora → sino → acolher a sombra no lugar que o aviso diz.
3. À meia-noite, falar com a Tique: o segredo, a fala da Lume e a escolha.
4. A escolha:
   - **Gastar uma Brasa:** o relógio de bolso volta a andar; a Tique o guarda e não conta nada. A Lume esquece a música que cantava para dormir.
   - **Levar o relógio parado:** a Tique leva o relógio, do jeito que ficou, até a Dona Espiral, e o sino toca meia-noite para a cidade inteira.

## Arte
- Mostrador da torre sem os ponteiros pintados: o Gemini redesenhou o mesmo relógio (`art/assets/orig/relogio-sem-ponteiros.png`) e `art/pecas.py` cola só o disco na peça. Os ponteiros são desenhados pelo jogo.
- Sino: `godot/assets/sons/sino.wav`, sintetizado (parciais de sino com decaimento longo).
