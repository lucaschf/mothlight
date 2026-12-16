extends RefCounted
## Tradução para o inglês. A chave é o texto em português, do jeito que está no código;
## `Opcoes` registra isto no TranslationServer e o jogo usa tr() (os Controls traduzem sozinhos).
## Texto novo em português sem par aqui aparece em português mesmo com o jogo em inglês.

const EN := {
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
	"A água brilha aqui. Ilumine com o facho para ver a ponte de reflexo.":
		"The water shines here. Light it with the beam to see the reflection bridge.",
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
}
