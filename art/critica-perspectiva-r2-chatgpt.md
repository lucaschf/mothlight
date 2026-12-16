# Crítica de perspectiva, rodada 2: ChatGPT (2026-12-15, ~4 min de raciocínio)

Imagens: art/shots/critica-perspectiva-r2-1.jpg e r2-2.jpg. **Nota: 7 / 10.** H = altura da personagem; os exemplos usam H = 100 px.

O ponto principal agora é a integração entre as peças: alguns objetos ainda parecem vistos de alturas diferentes, a ponte ainda sugere escada e a torre se apoia pouco no chão.

## Mudanças da rodada 1
| Mudança | Veredito |
|---|---|
| Calçamento | A escala resolveu; não diminuir mais. Ainda há relevo demais nas áreas iluminadas. |
| Portas | Melhorou, mas falta padronizar: a porta da torre continua pequena e a da loja verde parece de outra escala. |
| Parallax e névoa | A névoa melhorou; o movimento não dá para ver nas capturas. O fundo ainda tem limites duros no panorama. |
| Becos | Parcial; piorou de dia. Alguns vãos viraram retângulos pretos. Falta mostrar o chão entrando antes de sumir. |
| Meio-fio | Resolveu boa parte. Falta contato localizado sob vasos, caixas e bases. |
| Fachadas à noite | Melhorou, mas ainda não basta: a loja e a torre perdem a separação de planos fora do facho. |
| Fonte | Desenho muito melhor. A ordenação ainda não foi demonstrada por trás nem nas diagonais. |
| Ponte | O afunilamento resolveu, mas a ponte ainda lê como escada encostada no muro. |
| Linha d'água | Resolveu o contato. Pode variar um pouco e ganhar reflexos pequenos. |

## O que ainda falta
1. **Alta. Tampos dos barris discordam da fonte:** elipse de 0,30–0,40 contra 0,55. Redesenhar tampo e borda com 0,50–0,55; um tampo de 50 px de largura mostra 25–28 px de profundidade. Não esticar o sprite.
2. **Alta. A ponte ainda parece escada:**
   - o tabuleiro deve entrar 10–15 px sobre cada cabeceira;
   - face frontal de 6–8 px na ponta de baixo;
   - montantes de 25–35 px a cada 55–70 px;
   - contato de 3–5 px entre madeira e pedra (#101821, 35–45%);
   - sombra sob o vão, só na água, com borda de 8–12 px.

   Largura útil de 1,2–1,4 H.
3. **Alta. Sombras de contato fracas:**
   - personagem: 28 × 10 px, #080E19, 30–40%, suavização de 3 px;
   - barris e caixas: contato de 2–4 px, mais forte logo sob a base;
   - fonte: faixa de 4–7 px que se esvai em mais 8–12 px;
   - torre: 5–8 px, acompanhando os degraus.

   Fachadas com um preenchimento amplo #8EA9C5, de 10–15% fora dos fachos.
4. **Média. Portas desiguais:**
   - portas comuns: 1,4–1,6 H de altura e 0,55–0,70 H de largura;
   - torre: vão 20–25% maior, sem mudar a escala da torre;
   - loja: folha 10–15% menor, usando o resto como bandeira.
5. **Média. A torre parece um painel sobre a praça:**
   - embasamento que avança 8–12 px por lado, com topo visível de 18–24 px;
   - degraus coerentes;
   - piso da varanda com 12–18 px;
   - topo (#4A5963) e face (#303D49) separados por 15–20% de luminosidade.
6. **Média. Becos:** mostrar 50–80 px de chão recuando, paredes laterais de 10–18 px e escurecimento ao longo de 40–60 px (#26313B → #111923), sem ponto de fuga.
7. **Média. O fundo ainda é uma faixa:**
   - bordas com transparência por 40–80 px;
   - névoa #293B50 a 12–20%;
   - prédios distantes com 35–45% menos contraste.

   Se a rua de trás puder ser alcançada, ela precisa andar com o mundo (fator 1,0).
8. **Baixa. Calçamento:** juntas com mais 15–20% menos contraste, sem mudar o tamanho. Pelo menos 4 variações de ladrilho, trocando ~25% das ocorrências.

**Ordenação da fonte:** o ponto deve ser o centro da implantação no chão, que fica abaixo do centro visual da água. Testar por trás, pela frente e nas duas diagonais.

## Próximas 5
1. Superfícies horizontais iguais (tampos dos barris na proporção da fonte).
2. Encontros da ponte: desembarques, face frontal, montantes e sombra sob o vão.
3. Apoios: sombras de contato e luz separada entre chão e fachadas.
4. Acesso e base da torre; depois harmonizar a porta da loja.
5. Recuo dos becos e bordas do fundo, conferindo o parallax caminhando.
