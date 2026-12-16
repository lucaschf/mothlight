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
}
