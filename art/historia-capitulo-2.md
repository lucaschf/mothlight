# Capítulo 2: o fogão da Bergamota

> Implementado em `godot/scripts/capitulo_2.gd` (v0.5.0). Diferenças da proposta: os abrigos são os beirais, a fonte e duas barracas com toldo (não os ganchos, porque pendurar o lampião apaga a chama); o medidor de calor fica embaixo das Brasas.

## A ideia em uma frase
A Bergamota fazia, toda noite, o chá que esquentava a cidade. Desde a enchente as mãos dela tremem e o fogão está frio. Ela acha que foi culpa dela.

## O segredo (liga com o capítulo 1)
Na terça da enchente, a companheira da Dona Espiral saiu pela beira do canal para buscar o chá na botica: é por isso que as pegadas do capítulo 1 iam naquela direção. A Bergamota se atrasou e o chá não ficou pronto. A companheira esperou na chuva, e a água subiu. Desde então as mãos dela tremem, e ela nunca mais acendeu o fogão.

Quem joga só descobre isso no fim, pelas lembranças. A Dona Espiral não sabe.

## Mecânica nova: a chama quente
- Na fonte, a Lume pode pegar uma **chama quente** no lampião (E perto do lampião do topo da fonte). Enquanto leva a chama:
  - o facho fica desligado;
  - o óleo gasta o dobro;
  - **na chuva** um medidor de calor esfria aos poucos.
- Debaixo de **abrigo** o calor volta: o toldo da botica, os beirais das casas e as áreas acesas pelos ganchos.
- O trajeto vira um quebra-cabeça de rota: ir de abrigo em abrigo, ou pendurar o lampião num gancho no caminho para fazer um abrigo novo.
- Se o calor acaba, a chama apaga e a Lume volta à fonte. Não tem punição além disso.

## Passo a passo
1. **Falar com a Bergamota** (já existe). Ela pede desculpas: as mãos tremem, o fogão está frio, e a receita ficou no escuro.
2. **As sombras das ervas.** Três sombrinhas tímidas guardam os ingredientes, cada uma num canto escuro:
   - perto da torre: casca de bergamota;
   - atrás dos caixotes: hortelã;
   - no beco: um pote de mel.

   Acolher cada uma (parada, sem facho, como no capítulo 1) devolve um item e uma lembrança. As lembranças contam o segredo aos poucos.
3. **Levar a chama até o fogão** pela praça na chuva, com a mecânica nova.
4. **O chá.** As mãos da Bergamota tremem demais para servir. A Lume fica ao lado dela com o lampião (um anel que fecha, como o acolher), e o chá fica pronto.
5. **A escolha** (Brasa, como no capítulo 1):
   - **Gastar uma Brasa:** as mãos da Bergamota param de tremer de vez e ela volta a fazer o chá de toda noite. A Lume esquece mais uma coisa dela.
   - **Segurar junto:** as mãos continuam tremendo, mas a Bergamota aceita ajuda. As duas servem o chá juntas, e ela leva uma xícara para a Dona Espiral e conta a verdade.

   No final da Brasa ela não conta nada: as mãos param de tremer, mas o segredo fica guardado.

## Lembranças (fragmentos)
1. "Ela batia na janela da botica toda noite às nove. Duas xícaras, uma de cada lado da mesa."
2. "Naquela terça eu deixei a chaleira no fogo e fui fechar as janelas."
3. "Quando voltei, ela já tinha ido embora pela beira do canal."
4. "A água subiu numa terça. O chá esfriou na mesa."

## O que precisa de arte nova
- Fogão ou fogareiro da botica, aceso e apagado (dá para pôr no toldo da botica, na frente).
- Ícones: casca de bergamota, hortelã, pote de mel (a folha `folhas.png` e o `vasos` podem servir de base).
- Medidor de calor no HUD: uma chaminha ao lado do medidor de óleo.
- Sombras das ervas: variação de cor da sombra miúda, um pouco esverdeada.

## O que muda no código
- `capitulo.gd` vira um capítulo por arquivo: `capitulo_1.gd` (Dona Espiral) e `capitulo_2.gd` (Bergamota), com uma escolha de capítulo no início ou a sequência 1 → 2.
- Na Lume: `chama_quente`, um medidor de calor e a checagem de abrigo, com áreas de abrigo marcadas pelo gerador da cena.
- No `gera_praca.py`: marcadores dos abrigos (toldo, beirais), do fogão e das três sombras das ervas.
