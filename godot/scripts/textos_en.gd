extends RefCounted
## Tradução para o inglês. A chave é o texto em português, do jeito que está no código;
## `Opcoes` registra isto no TranslationServer e o jogo usa tr() (os Controls traduzem sozinhos).
## Texto novo em português sem par aqui aparece em português mesmo com o jogo em inglês.

const EN := {
	# modo plataforma
	"Jogo": "Game",
	"Praça, de cima": "Square, top-down",
	"Plataforma, de lado": "Platformer, side view",
	"Vá até a biblioteca, à direita, do outro lado do canal.": "Go to the library, to the right, across the canal.",
	"A água brilha aqui. Mire o facho na água à frente: enquanto a luz estiver nela, a ponte de reflexo segura você.":
		"The water shines here. Aim the beam at the water ahead: while the light is on it, the reflection bridge holds you.",
	"Espaço: pular.  Shift ou pular no ar: asas.  Segure para planar.  Mouse ou Q: facho.  E: interagir.":
		"Space: jump.  Shift or jump in the air: wings.  Hold to glide.  Mouse or Q: beam.  E: interact.",
	"O capítulo da botica, de lado, ainda está sendo construído.": "The apothecary chapter, side view, is still being built.",
	"embaixo da torre": "under the tower",
	"na praça da fonte": "in the fountain square",
	"no cais da biblioteca, do outro lado do canal": "on the library quay, across the canal",
	"Daqui o facho não chega. Suba pela barraca e pelo beiral até a varanda da torre.":
		"The beam can't reach from here. Climb the stall and the ledge to the tower balcony.",
	"Mire o facho no mostrador, logo acima.": "Aim the beam at the clock face, just above.",
	# capítulo da Dona Espiral: falas
	"Não adianta bater, querida. Sem a voz dela, os livros não falam.":
		"No use knocking, dear. Without her voice, the books won't speak.",
	"Ela saía toda noite pela beira do canal. As pegadas dela ainda devem estar lá, mas eu não enxergo nada no escuro.":
		"She went out every night along the canal. Her footprints must still be there, but I can't see a thing in the dark.",
	"— Capítulo três. Você lê o dragão, eu leio a princesa.":
		"— Chapter three. You read the dragon, I'll read the princess.",
	"— Amanhã a gente termina. Não leia o final sem mim.":
		"— We'll finish tomorrow. Don't read the ending without me.",
	"Você viu ela, não viu? Eu senti daqui.":
		"You saw her, didn't you? I could feel it from here.",
	"Eu nunca li o final. Achei que, se não lesse, ela ainda ia voltar pra terminar.":
		"I never read the ending. I thought that if I didn't, she would still come back to finish it.",
	"A janela... está quente de novo.": "The window... it's warm again.",
	"Vou ler o final em voz alta. Pra ela, e pra quem quiser ouvir.":
		"I'll read the ending out loud. For her, and for anyone who wants to listen.",
	"Fica um pouco, então. A gente lê no escuro mesmo, baixinho.":
		"Stay a while, then. We'll read in the dark, quietly.",
	"Vou pendurar uma luzinha na janela. Só pra mesa, só pra mim.":
		"I'll hang a little light in the window. Just for the table, just for me.",
	"...e ela marcava a página com uma fita vermelha.": "...and she marked the page with a red ribbon.",
	"Duas vozes lendo a mesma história, uma de cada lado da mesa.":
		"Two voices reading the same story, one on each side of the table.",
	"\"Não leia o final sem mim\", ela dizia.": "\"Don't read the ending without me,\" she used to say.",
	"A água subiu numa terça. Ninguém leu nada naquela noite.":
		"The water rose on a Tuesday. Nobody read anything that night.",
	"Os livros ficaram esperando a outra voz.": "The books kept waiting for the other voice.",
	"Obrigada por ficar. Vou ler mais um pouco.": "Thank you for staying. I'll read a little longer.",
	"Você gastaria uma Brasa para reacender a janela da biblioteca?":
		"Would you spend an Ember to relight the library window?",
	"Acender (Lume esquece algo)": "Light it (Lume forgets something)",
	"Ficar com ela no escuro": "Stay with her in the dark",
	"Hoje não, querida. Minhas mãos ainda tremem.": "Not today, dear. My hands are still shaking.",
	"Volte outra noite. Quem sabe eu tenha coragem de acender o fogão.":
		"Come back another night. Maybe I'll be brave enough to light the stove.",
	"Tic... e nada de tac.": "Tick... and no tock.",
	"O ponteiro está parado de propósito. Volte quando a água baixar.":
		"The hand stopped on purpose. Come back when the water goes down.",
	# nomes
	"Dona Espiral (atrás da porta)": "Dona Espiral (behind the door)",
	"Lembrança": "Memory",
	"A biblioteca": "The library",
	# objetivos
	"Vá até a biblioteca, do outro lado do canal, a noroeste.":
		"Go to the library, across the canal, to the northwest.",
	"Pendure o lampião num gancho e siga as pegadas no escuro.":
		"Hang the lantern on a hook and follow the footprints in the dark.",
	"Volte com o lampião e acolha a sombra da leitora.": "Come back with the lantern and welcome the reader's shadow.",
	"Volte à porta da biblioteca.": "Go back to the library door.",
	# avisos e dicas
	"A água brilha aqui. Mire o facho na água: enquanto a luz estiver nela, a ponte de reflexo aparece.":
		"The water shines here. Aim the beam at the water: while the light is on it, the reflection bridge appears.",
	"Splash! A ponte de reflexo some quando a luz sai de cima.":
		"Splash! The reflection bridge vanishes when the light moves off it.",
	"Lume esqueceu o cheiro da primeira chama que viu. Restam %d Brasas.":
		"Lume forgot the smell of the first flame she ever saw. %d Embers left.",
	"A janela voltou a brilhar. Lume esqueceu uma lembrança.":
		"The window is glowing again. Lume forgot a memory.",
	"A janela ficou escura, com uma luzinha só para a mesa.":
		"The window stayed dark, with a little light just for the table.",
	"Mariposas acolhidas: %d   ·   Brasas: %d de 5": "Moths welcomed: %d   ·   Embers: %d of 5",
	"Fim do capítulo de teste.": "End of the test chapter.",
	"Pendure o lampião num gancho e ande no escuro para ver as pegadas.":
		"Hang the lantern on a hook and walk in the dark to see the footprints.",
	"A porta da biblioteca rangeu.": "The library door creaked.",
	"As pegadas terminam numa sombra sentada, com um livro no colo.":
		"The footprints end at a seated shadow with a book in its lap.",
	"Sem o lampião, o escuro mostra o que a luz esconde.": "Without the lantern, the dark shows what the light hides.",
	"Uma sombra bebeu um pouco do óleo. Que frio.": "A shadow drank some of the oil. So cold.",
	"A fonte enche o lampião de novo.": "The fountain fills the lantern again.",
	"O lampião do cais enche o seu de novo.": "The quay lamp fills yours again.",
	"O óleo está no fim. A fonte da praça e o lampião do cais enchem o seu.": "The oil is running out. The square's fountain and the quay lamp fill yours.",
	"O óleo está no fim. Volte à fonte da praça para encher o lampião.":
		"The oil is almost gone. Go back to the fountain in the square to fill the lantern.",
	"Fique parada perto dela, sem o facho, para acolher.": "Stand still near it, without the beam, to welcome it.",
	"Segure o botão do mouse (ou Q) para mirar o facho.  Shift: asas.  E: interagir.  Esc: menu.":
		"Hold the mouse button (or Q) to aim the beam.  Shift: wings.  E: interact.  Esc: menu.",
	"Esquerda: andar.  Segure à direita para mirar o facho.  E: interagir.":
		"Left: walk.  Hold on the right to aim the beam.  E: interact.",
	# HUD
	"brasas": "embers",
	"mariposas: %d": "moths: %d",
	"falar": "talk",
	"pendurar": "hang",
	"pegar": "take",
	"asas": "wings",
	"E ou Espaço para jogar de novo": "E or Space to play again",
	# menu
	"Pausa": "Paused",
	"Volume geral": "Master volume",
	"Chuva e ambiente": "Rain and ambience",
	"Passos e efeitos": "Steps and effects",
	"Tela cheia (F11)": "Fullscreen (F11)",
	"Idioma": "Language",
	"Continuar": "Continue",
	"Recomeçar o capítulo": "Restart the chapter",
	"Sair do jogo": "Quit the game",
	# capítulo 2: a botica da Bergamota
	"Na botica, alguém deixou o fogão esfriar.": "At the apothecary, someone let the stove go cold.",
	"E ou Espaço para continuar": "E or Space to continue",
	"Fale com a Bergamota, na botica.": "Talk to Bergamota at the apothecary.",
	"Encontre as sombras que guardam as ervas do chá (%d de 3).": "Find the shadows guarding the tea herbs (%d of 3).",
	"Leve as ervas para a Bergamota.": "Bring the herbs to Bergamota.",
	"Leve a chama quente da fonte até o fogão da botica.": "Carry the warm flame from the fountain to the apothecary stove.",
	"Fique com a Bergamota enquanto o chá fica pronto.": "Stay with Bergamota while the tea gets ready.",
	"Fale com a Bergamota.": "Talk to Bergamota.",
	"Ah, é você. Desculpa a bagunça. Faz tempo que eu não abro a botica.":
		"Oh, it's you. Sorry about the mess. I haven't opened the shop in a long time.",
	"Minhas mãos não param de tremer desde a enchente. O fogão esfriou, e a receita do chá ficou no escuro.":
		"My hands haven't stopped shaking since the flood. The stove went cold, and the tea recipe got lost in the dark.",
	"As sombras levaram as ervas: a casca de bergamota, a hortelã e o mel. Elas têm medo de luz forte.":
		"The shadows took the herbs: the bergamot peel, the mint and the honey. They're scared of strong light.",
	"Você trouxe tudo... Agora falta o fogo.": "You brought everything... Now we just need fire.",
	"Fogo de fósforo não serve. Esse fogão só acende com a chama quente do lampião da fonte.":
		"A match won't do. This stove only lights with the warm flame from the fountain lantern.",
	"Mas a chuva apaga a chama no caminho. Ande de abrigo em abrigo: debaixo dos toldos e beirais ela se recupera.":
		"But the rain puts it out on the way. Go from shelter to shelter: under awnings and eaves it recovers.",
	"Está estalando... Faz tanto tempo.": "It's crackling... It's been so long.",
	"Fica aqui comigo um pouquinho? Sozinha eu derrubo a chaleira.": "Will you stay with me a little? On my own I'll knock the kettle over.",
	"Ela batia na minha janela toda noite às nove. Duas xícaras, uma de cada lado da mesa.":
		"She knocked on my window every night at nine. Two cups, one on each side of the table.",
	"Naquela terça eu me atrasei. Ela foi esperar o chá na beira do canal... e a água subiu.":
		"That Tuesday I was late. She went to wait for the tea by the canal... and the water rose.",
	"Ninguém sabe. Nem a Dona Espiral. Eu nunca mais acendi o fogão.":
		"Nobody knows. Not even Dona Espiral. I never lit the stove again.",
	"As minhas mãos... pararam. Obrigada, querida.": "My hands... they stopped. Thank you, dear.",
	"Vou fazer o chá de toda noite de novo. Mas isso que eu te contei fica entre nós, tá?":
		"I'll make the nightly tea again. But what I told you stays between us, okay?",
	"Ainda tremem. Mas segurando junto não derrama, né?": "They still shake. But if we hold it together, it won't spill, right?",
	"Vou levar uma xícara pra Dona Espiral. E vou contar tudo pra ela. Já está na hora.":
		"I'll take a cup to Dona Espiral. And I'll tell her everything. It's time.",
	"Duas xícaras na janela, às nove. Uma de cada lado da mesa.": "Two cups at the window, at nine. One on each side of the table.",
	"A chaleira apitou, e ninguém veio buscar.": "The kettle whistled, and nobody came for it.",
	"O chá esfriou na mesa, esperando a outra mão.": "The tea went cold on the table, waiting for the other hand.",
	"casca de bergamota": "bergamot peel",
	"hortelã": "mint",
	"pote de mel": "honey jar",
	"Lume pegou: %s.": "Lume took: %s.",
	"Todas as ervas. Volte à Bergamota.": "All the herbs. Go back to Bergamota.",
	"A chama quente ficou no gancho e se apagou. Volte à fonte.": "The warm flame stayed on the hook and went out. Go back to the fountain.",
	"Debaixo do abrigo a chama se recupera.": "Under the shelter the flame recovers.",
	"A chuva apagou a chama quente. Pegue outra na fonte.": "The rain put out the warm flame. Get another at the fountain.",
	"A chama está fraca! Corra para um abrigo.": "The flame is weak! Run to a shelter.",
	"pegar a chama": "take the flame",
	"chama quente": "warm flame",
	"A chama quente pulou para o lampião. Sem facho até o fogão!": "The warm flame jumped into the lantern. No beam until the stove!",
	"O chá está pronto.": "The tea is ready.",
	"Fique parada ao lado dela, com o lampião aceso.": "Stand still beside her, with the lantern lit.",
	"Ela sempre trazia chá da botica, sabia? Duas xícaras, toda noite.": "She always brought tea from the apothecary, you know? Two cups, every night.",
	"A Bergamota veio aqui. A gente chorou um pouco, e depois leu.": "Bergamota came by. We cried a little, and then we read.",
	"Ainda faltam ervas. Procure nos cantos escuros da praça.": "Some herbs are still missing. Look in the dark corners of the square.",
	"A chama quente está no lampião da fonte. Cuidado com a chuva.": "The warm flame is in the fountain lantern. Mind the rain.",
	"Fica pertinho de mim só mais um pouco.": "Stay close to me just a little longer.",
	"Volte amanhã. Vai ter chá.": "Come back tomorrow. There will be tea.",
	"Minhas mãos não param. Você gastaria uma Brasa por elas?": "My hands won't stop. Would you spend an Ember on them?",
	"Gastar uma Brasa (Lume esquece algo)": "Spend an Ember (Lume forgets something)",
	"Segurar a xícara junto com ela": "Hold the cup together with her",
	"Lume esqueceu a cor do céu antes da chuva. Restam %d Brasas.": "Lume forgot the color of the sky before the rain. %d Embers left.",
	"A botica": "The apothecary",
	"As mãos da Bergamota pararam de tremer, e o segredo ficou guardado.": "Bergamota's hands stopped shaking, and the secret stayed hidden.",
	"As mãos ainda tremem, mas agora ela não serve o chá sozinha.": "Her hands still shake, but now she doesn't pour the tea alone.",
	"Fim do capítulo 2.": "End of chapter 2.",
	# capítulo 3: a torre da Tique
	"Na torre, o relógio parou às nove e sete.": "In the tower, the clock stopped at seven past nine.",
	"Fale com a Tique, na torre do relógio.": "Talk to Tique at the clock tower.",
	"Ilumine o relógio da torre com o facho para o tempo andar (%d de 3).": "Light the tower clock with the beam to make time move (%d of 3).",
	"Fale com a Tique.": "Talk to Tique.",
	"O sino espantou uma sombra %s. Acolha-a.": "The bell scared a shadow %s. Welcome it.",
	"Dong! O sino espantou uma sombra %s.": "Dong! The bell scared a shadow %s.",
	"perto da torre": "near the tower",
	"do outro lado da praça, a oeste": "across the square, to the west",
	"no canto de baixo, perto do poste apagado": "in the bottom corner, by the dark lamppost",
	"Mire o facho no mostrador, lá no alto da torre.": "Aim the beam at the clock face, high up on the tower.",
	"Tic... e nada de tac. Fui eu que parei o relógio, sabia? Às nove e sete.":
		"Tick... and no tock. I'm the one who stopped the clock, you know? At seven past nine.",
	"Se o ponteiro andar, a noite da enchente acaba. E aí ela vira ontem.":
		"If the hands move, the night of the flood ends. And then it becomes yesterday.",
	"Mas a cidade inteira ficou presa nessa hora. Você acende o mostrador pra mim? Com luz forte o mecanismo destrava.":
		"But the whole town got stuck at that hour. Will you light the clock face for me? Strong light unlocks the mechanism.",
	"Mire o facho no mostrador, lá em cima. Cada hora que passa, o sino espanta uma lembrança.":
		"Aim the beam at the clock face, up there. Every hour that passes, the bell scares out a memory.",
	"Meia-noite. Fazia tanto tempo que eu não ouvia esse sino.": "Midnight. It's been so long since I heard that bell.",
	"Ela me deixou o relógio de bolso pra consertar. Eu prometi pra terça. Não ficou pronto.":
		"She left me her pocket watch to fix. I promised it for Tuesday. It wasn't ready.",
	"Sem relógio ela não viu a hora passar, lá na beira do canal. Eu parei a torre pra ela não ter se atrasado.":
		"Without a watch she didn't see the time go by, out by the canal. I stopped the tower so she wouldn't have been late.",
	"A Bergamota acha que foi o chá. Você acha que foi o relógio.": "Bergamota thinks it was the tea. You think it was the watch.",
	"Não foi o chá, nem o relógio. Foi a água.": "It wasn't the tea, or the watch. It was the water.",
	"...Foi a água.": "...It was the water.",
	"O relógio dela ainda está parado. Gastaria uma Brasa por ele?": "Her watch is still stopped. Would you spend an Ember on it?",
	"Levar o relógio parado até a Dona Espiral": "Take the stopped watch to Dona Espiral",
	"Tic... tac. Ele anda. Vou guardar com cuidado, do lado do meu.": "Tick... tock. It runs. I'll keep it carefully, next to mine.",
	"Um dia eu conto pra Dona Espiral. Hoje não.": "Someday I'll tell Dona Espiral. Not today.",
	"Parado mesmo, ele é dela. A Dona Espiral tem que receber do jeito que ficou.":
		"Stopped or not, it's hers. Dona Espiral should get it just as it was left.",
	"Vem comigo até a biblioteca? Eu não sei bater naquela porta sozinha.": "Will you come with me to the library? I don't know how to knock on that door alone.",
	"Às nove ela passou aqui embaixo olhando o pulso vazio, e perguntou as horas para a torre.":
		"At nine she walked by down here looking at her empty wrist, and asked the tower for the time.",
	"O relógio de bolso dela ficou na minha bancada, aberto, esperando uma peça.": "Her pocket watch stayed on my workbench, open, waiting for a part.",
	"Ela disse que ia buscar o chá e voltava para pegar o relógio.": "She said she'd fetch the tea and come back for the watch.",
	"Lume esqueceu a música que cantava para dormir. Restam %d Brasas.": "Lume forgot the song she used to sing herself to sleep. %d Embers left.",
	"A torre": "The tower",
	"O relógio de bolso voltou a andar, e a Tique o guardou em silêncio.": "The pocket watch runs again, and Tique kept it in silence.",
	"A Tique levou o relógio parado até a biblioteca, e o sino tocou meia-noite para a cidade inteira.":
		"Tique took the stopped watch to the library, and the bell rang midnight for the whole town.",
	"Fim do capítulo 3.": "End of chapter 3.",
	"Capítulo": "Chapter",
	"ligada": "on",
	"desligada": "off",
	"Tela cheia": "Fullscreen",
	"Enter para ir": "Enter to go",
	"↑ ↓ escolhe  ·  ← → ajusta  ·  Enter confirma  ·  Esc volta": "↑ ↓ choose  ·  ← → adjust  ·  Enter confirm  ·  Esc back",
	"Meia-noite. Volte à Tique.": "Midnight. Go back to Tique.",
	"Ilumine o relógio de novo para a próxima hora.": "Light the clock again for the next hour.",
	"A Tique trouxe o relógio dela. Parado nas nove e sete. Do jeitinho que ela deixou.":
		"Tique brought me her watch. Stopped at seven past nine. Just the way she left it.",
	"A Bergamota me contou tudo. Agora eu sei por que ela foi pela beira do canal.": "Bergamota told me everything. Now I know why she went along the canal.",
	"Escutou? O relógio da torre está parado desde aquela noite.": "Did you hear? The tower clock has been stopped since that night.",
	"Passa na botica depois. Tem chá.": "Stop by the apothecary later. There's tea.",
	"Tic... tac.": "Tick... tock.",
	# epílogo: a manhã
	"Epílogo": "Epilogue",
	"Falta pouco para amanhecer. A Dona Espiral chamou todo mundo.": "Dawn is close. Dona Espiral called everyone.",
	"Volte à biblioteca: a Dona Espiral chamou todo mundo.": "Go back to the library: Dona Espiral called everyone.",
	"Acolha a sombra da enchente, na beira do canal.": "Welcome the shadow of the flood, by the canal.",
	"Volte à Dona Espiral.": "Go back to Dona Espiral.",
	"Você esqueceu o cheiro da primeira chama que viu? Era cera derretida e chuva. Você me contou na primeira noite, sentada no degrau.":
		"You forgot the smell of the first flame you ever saw? It was melted wax and rain. You told me on the first night, sitting on the step.",
	"O céu antes da chuva era cor de chá com leite. Daqui a pouco você vê de novo, e aí não precisa mais lembrar.":
		"The sky before the rain was the color of milky tea. Soon you'll see it again, and then you won't need to remember.",
	"A música que você cantava pra dormir? Eu ouvia da torre. Tic, tac, tic... era assim, devagarinho.":
		"The song you used to sing yourself to sleep? I could hear it from the tower. Tick, tock, tick... like that, slowly.",
	"A botica continua fechada. O segredo da Bergamota ficou lá dentro, com ela.": "The apothecary is still closed. Bergamota's secret stayed inside, with her.",
	"A torre anda, mas a Tique não desceu. O relógio de bolso continua no bolso dela.": "The tower runs, but Tique didn't come down. The pocket watch is still in her pocket.",
	"Elas vieram junto. Ninguém precisa chegar perto sozinha.": "They came along. Nobody has to go near it alone.",
	"Só a Dona Espiral veio. Vai demorar.": "Only Dona Espiral came. It will take a while.",
	"A luz forte só assusta. Chegue perto sem o facho, e fique.": "Strong light only scares it. Come close without the beam, and stay.",
	"Estamos aqui. Pode ir.": "We're here. You can go.",
	"Olha o céu.": "Look at the sky.",
	"Você veio. A noite está acabando, mas a água ainda não deixou o canal.": "You came. The night is ending, but the water still hasn't left the canal.",
	"A Bergamota trouxe chá. Quatro xícaras hoje.": "Bergamota brought tea. Four cups today.",
	"E a Tique trouxe as horas. Já passa da meia-noite, finalmente.": "And Tique brought the time. It's past midnight, at last.",
	"Chamei as outras, mas ninguém respondeu. Acho que cada uma ficou com o que guardava.": "I called the others, but nobody answered. I think each one stayed with what she was keeping.",
	"Tem uma sombra grande na beira do canal, bem onde ela esperou. Ninguém tem coragem de chegar perto.": "There's a big shadow by the canal, right where she waited. Nobody dares to go near it.",
	"Ela está ali, no caminho das pegadas. Vá sem pressa.": "It's there, on the path of the footprints. Take your time.",
	"Obrigada por ficar.": "Thank you for staying.",
	"Ela esperou o chá olhando para a torre parada, e sorriu. Disse que voltava.": "She waited for the tea looking at the stopped tower, and smiled. She said she'd be back.",
	"A água subiu mais rápido que qualquer relógio. Não foi o chá, nem o relógio, nem a janela.": "The water rose faster than any clock. It wasn't the tea, or the watch, or the window.",
	"Está clareando. Volte à Dona Espiral.": "It's getting light. Go back to Dona Espiral.",
	"A noite acabou, mas ainda chove. Volte à Dona Espiral.": "The night is over, but it's still raining. Go back to Dona Espiral.",
	"Obrigada, querida. Eu não ia conseguir chegar perto sozinha.": "Thank you, dear. I couldn't have gone near it alone.",
	"Ninguém teve culpa. A gente só precisava dizer isso em voz alta, juntas.": "It was nobody's fault. We just needed to say it out loud, together.",
	"Obrigada, querida. Cada uma ficou com o seu pedaço da noite.": "Thank you, dear. Each of us kept her own piece of the night.",
	"Talvez um dia a gente junte tudo.": "Maybe someday we'll put it all together.",
	"Eu não lembro mais. Mas agora eu sei.": "I don't remember anymore. But now I know.",
	"Eu lembro de tudo. Até da chuva.": "I remember everything. Even the rain.",
	"Ainda chove": "Still raining",
	"Quase manhã": "Almost morning",
	"A manhã": "The morning",
	"A noite acabou, mas a chuva continua. Cada uma guardou o seu segredo.": "The night is over, but the rain goes on. Each of them kept her secret.",
	"A chuva afinou. Nem todo mundo veio, mas a porta da biblioteca ficou aberta.": "The rain thinned. Not everyone came, but the library door stayed open.",
	"A chuva afinou. Quase todo mundo veio, e a porta da biblioteca ficou aberta.": "The rain thinned. Almost everyone came, and the library door stayed open.",
	"A chuva parou. As quatro tomaram chá na biblioteca, com o relógio parado em cima da mesa.": "The rain stopped. The four of them had tea in the library, with the stopped watch on the table.",
	"Lembranças que a Lume perdeu: %d   ·   Brasas: %d de 5": "Memories Lume lost: %d   ·   Embers: %d of 5",
	"Fim.": "The end.",
}
