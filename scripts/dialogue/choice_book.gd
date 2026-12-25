class_name ChoiceBook
## Todas as conversas com escolhas. Para acrescentar uma: procura a pessoa na cena e escreve aqui
##   "<who>/<nome do nó>": [fala, [[resposta, réplica], [resposta, réplica, {efeitos}]], "eco"]
## (sem who, só o nome do nó). Curtas: uma fala, duas ou três respostas, uma réplica.
## "@2" e "@3" no fim da chave valem a partir desse loop. O eco é o que a pessoa diz nos dias seguintes; %s é o que respondeste antes.
##
## Quase nenhuma muda a história. As que contam (o jogo nunca o diz):
##   mara       soma-se em trust_mara: na última rua (L1), se for negativo, a Mara não estende a mão
##   reed_wish  o que se pede ao Dr. Reed: "dormir" atrasa a saída pela praça, "sair" atrasa a cama 412, "lembrar" encurta o olhar para a câmara
##   A resposta ao Aurel, no gabinete, decide se a cadeira dele fica livre (city_story.gd)

const BOOK := {
	"main": {
		"Mara": ["Mara: Bom dia, Eli. Vai chover o dia todo, não vai?", [
			["Vai. Como ontem.", "Mara: Ontem? ...Pois foi. Ontem também.", {"mara": 1}],
			["Não sei. Acabei de acordar.", "Mara: Acabas sempre de acordar."],
			["Agora não posso.", "Mara: Vai, vai. Às 06:47 já cá estás outra vez.", {"mara": -1}]]],
		"Mara@2": ["Mara: Bom dia, Eli. Vai chover o... Espera. Já te disse isto?", [
			["Já. Ontem.", "Mara: Então não sou só eu.", {"mara": 1}],
			["Não. É a primeira vez.", "Mara: Ou mentes ou esqueceste-te. Não sei qual é pior.", {"mara": -1}]]],
		"Mara@3": ["Mara: Eli. Já tivemos esta conversa. Ontem. E anteontem.", [
			["Eu sei. Também me lembro.", "Mara: Então guarda isto. Não é a tua letra. É a minha.", {"mara": 1}],
			["Estás cansada, Mara.", "Mara: Estou. Há quatrocentos dias. Toma.", {"mara": -1}]]],
		# --- café
		"Empregada/Barista": ["Empregada: O costume?", [
			["Sim, o costume.", "Empregada: Já está a sair. Já estava a sair."],
			["Hoje quero um chá.", "Empregada: Um café, então."],
			["O que é que eu costumo pedir?", "Empregada: Isso. Pergunta sempre isso."]], "Empregada: Ontem foi «%s». Hoje é o mesmo?"],
		"Cliente/Friend1": ["Cliente: Ela sonhou com uma rua como esta. Mas do lado errado.", [["Errado como?", "Cliente: Com a sua porta à direita."], ["Foi só um sonho.", "Cliente: Foi o que ela disse. No sonho."]]],
		"Reformado/Reader": ["Reformado: Tempestade solar. Outra vez.", [["Posso ver a data?", "Reformado: É de hoje. Não me peça para a ver outra vez."], ["Leia outra página.", "Reformado: Não há outra página."]]],
		"Homem com pressa/Regular": ["Homem com pressa: Não posso ficar. Tenho de lá estar às 06:47.", [["Já passa das 06:47.", "Homem com pressa: Então ainda vou a tempo."], ["Fique mais um pouco.", "Homem com pressa: Também me pediu isso ontem. Eu fiquei."]]],
		# --- farmácia
		"Farmacêutico/Pharmacist": ["Farmacêutico: O SOMNOL do costume, senhor Marsh?", [
			["Sim.", "Farmacêutico: Um à noite. Se acordar às 06:47, está a funcionar."],
			["Não. Quero ficar acordado.", "Farmacêutico: É a mesma caixa."],
			["Para que serve?", "Farmacêutico: Para não perguntar."]], "Farmacêutico: Ontem disse-me «%s». Já fez efeito?"],
		"Ajudante/Assistant": ["Ajudante: Falta uma caixa de MEMORIL.", [["Fui eu?", "Ajudante: Se tivesse sido, não se lembrava."], ["Conte outra vez.", "Ajudante: Conto sempre outra vez."]]],
		"Homem à espera/Waiting": ["Homem à espera: Tenho o quarenta e sete. Estão no seis.", [["Está quase.", "Homem à espera: Está sempre quase."], ["Troque comigo.", "Homem à espera: O seu também é o quarenta e sete."]]],
		# --- bar
		"Barman/Barman": ["Barman: Turno da noite, não é? O que vai ser?", [
			["Uma cerveja.", "Barman: Já a bebeu. Está aí o copo."],
			["Água.", "Barman: Da torneira ou da rua?"],
			["Nada. Só vim ver.", "Barman: Então está no sítio certo. Aqui toda a gente vê."]], "Barman: Ontem foi «%s». Quer pagar essa primeiro?"],
		"Estivador/Drinker1": ["Estivador: Aquele barco não descarrega há semanas.", [["O que é que lá vem?", "Estivador: Ninguém pergunta. Agora já perguntou o senhor."], ["Não é comigo.", "Estivador: Foi o que eu disse. Depois li o nome na caixa."]]],
		"Marinheiro/PoolPlayer": ["Marinheiro: Diga-me um buraco. Eu meto lá a preta.", [["O do canto.", "Marinheiro: Era esse que eu ia falhar."], ["O do meio.", "Marinheiro: Era esse que eu ia falhar."]]],
		"Cliente/TableDrinker": ["Cliente: Sente-se. Essa cadeira é sua.", [["Está à minha espera?", "Cliente: De um amigo. Trabalha à noite. Tem o seu casaco."], ["Fico de pé.", "Cliente: Também ele ficava."]]],
		# --- lavandaria
		"Dona da lavandaria/Laundress": ["Dona da lavandaria: Marsh, não é? Tenho aqui quarenta camisas suas.", [["Só tenho três.", "Dona da lavandaria: Hoje. Só tem três hoje."], ["Obrigado. Levo amanhã.", "Dona da lavandaria: É o que está escrito em todas."]]],
		"Homem no banco/Watcher": ["Homem no banco: Gosto de ver rodar. Para que lado acha que vai?", [["Para a direita.", "Homem no banco: Agora sim. Porque disse."], ["Para a esquerda.", "Homem no banco: Agora sim. Porque disse."]]],
		"Empregado/Cleaner": ["Empregado: Cuidado, está molhado.", [["De onde vem a água?", "Empregado: De baixo. Mas cá em baixo não há nada."], ["Eu tenho cuidado.", "Empregado: Da última vez também tinha."]]],
		# --- tabacaria e relojoaria
		"Dono da tabacaria/Tobacconist": ["Dono da tabacaria: Lotaria? Escolha um número.", [["O 7.", "Dono da tabacaria: Saiu o 412."], ["O 412.", "Dono da tabacaria: Saiu o 412. Não vale, já sabia."], ["Não jogo.", "Dono da tabacaria: Fez bem. Saiu o 412."]], "Dono da tabacaria: «%s», ontem. Quer mudar de número?"],
		"Estivador/Smoker": ["Estivador: É o último maço. Prometo.", [["Acredito.", "Estivador: Não devia. Já lhe prometi isto."], ["Disse isso ontem.", "Estivador: Ontem também era verdade."]]],
		"Relojoeiro/Watchmaker": ["Relojoeiro: Todos certos ao segundo. Quer que lhe atrase o seu?", [["Atrase.", "Relojoeiro: Feito. Agora são os outros que estão errados."], ["Deixe-o estar.", "Relojoeiro: Foi o que o relógio também pediu."]]],
		"Vendedora/Seller": ["Vendedora: Temos horas para todos os gostos. Procura alguma?", [["As 06:48.", "Vendedora: Essa está esgotada."], ["Só estou a ver.", "Vendedora: Também elas."]]],
		# --- Meridian
		"Rececionista/Receptionist": ["Rececionista: Marsh, está atrasado.", [["Quanto?", "Rececionista: Trinta e oito segundos. Como sempre."], ["Desculpe.", "Rececionista: Já o desculpei ontem. Ainda dura."], ["Cheguei a horas.", "Rececionista: Vou escrever isso. Não fica escrito, mas escrevo."]]],
		"Visitante/Visitor": ["Visitante: Venho levantar uma memória. Só não sei qual.", [["Uma boa?", "Visitante: Se fosse boa, não a tinha deixado cá."], ["Eu ajudo-o a procurar.", "Visitante: Obrigado. Era sobre alguém que me ajudava."]]],
		"Colega/Typist0": ["Colega: Apareceu outro GENISIS mal escrito. Corrijo?", [["Corrige.", "Colega: Já está. ...Voltou."], ["Deixa ficar.", "Colega: Foi o que disseste no anterior."]]],
		"Colega/Typist1": ["Colega: Dormiste mal, Eli?", [["Dormi bem.", "Colega: Tens cara de quem dormiu trezentas vezes."], ["Não me lembro.", "Colega: Então dormiste bem."]], "Colega: «%s». Disseste-me o mesmo com a mesma cara."],
		"Colega/CoolerA": ["Colega: Ouviste o trovão? Parece sempre o mesmo.", [["É sempre o mesmo.", "Colega: Fala baixo. Foi por dizer isso que mudaram o outro de piso."], ["Não ouvi nada.", "Colega: Espera trinta e oito segundos."]]],
		"Arquivista/Archivist": ["Arquivista: M de Marsh. Temos muitos. Qual é o senhor?", [["O primeiro.", "Arquivista: Esse já saiu."], ["O último.", "Arquivista: Dizem todos isso."]]],
		"Supervisor Aurel/Supervisor": ["Supervisor Aurel: Senhor Marsh. A sua produtividade está dentro do esperado. Alguma questão?", [["Nenhuma.", "Supervisor Aurel: Era o esperado."], ["Quem é que está a ver?", "Supervisor Aurel: Alguém. Por isso é que está tudo bem."], ["Quero demitir-me.", "Supervisor Aurel: Com certeza. Deixe a carta junto das outras."]]],
		"Colega/CoffeeMachine": ["Colega: A máquina deixa-te escolher. Carrega num.", [["Chá.", "Colega: Saiu café."], ["Chocolate.", "Colega: Saiu café."], ["Café.", "Colega: Saiu chá. Nunca tinha feito isso."]]],
		"Colega/Kitchen0": ["Colega: Alguém levou o meu almoço. Tinha nome.", [["Que nome?", "Colega: O teu, agora que penso nisso."], ["Não fui eu.", "Colega: Ainda não te acusei. Vou acusar às oito."]]],
		"Colega/LoungeSofaB": ["Colega: O jornal diz que amanhã chove.", [["E depois de amanhã?", "Colega: O jornal não tem essa página."], ["Já dizia ontem.", "Colega: Com as mesmas palavras. Que alívio."]]],
		"Cliente/Friend2": ["Cliente: Olhe que a chuva parou.", [["Parou?", "Cliente: Não, afinal não."], ["Não parou nada.", "Cliente: Estragou-me a surpresa."]]],
		"Senhora/Patient": ["Senhora: É para o meu marido. Não dorme. O que é que o senhor toma?", [["SOMNOL.", "Senhora: Também ele. Ficam os dois acordados."], ["Nada.", "Senhora: Vê-se."]]],
		"Cliente/Shopper": ["Cliente: Só vim buscar pensos. Não me lembro onde me cortei.", [["Na mão.", "Cliente: Olhe, pois foi. Agora mesmo."], ["Não vejo corte nenhum.", "Cliente: Então vim cedo demais."]]],
		"Estudante/Drinker2": ["Estudante: Escolhe a próxima música. Tenho moedas.", [["Uma valsa.", "Estudante: Só há esta. É uma valsa."], ["Silêncio.", "Estudante: Essa custa mais."]]],
		"Homem a dormir/Sleeper": ["Homem a dormir: Mmh... mais cinco minutos.", [["Acorde.", "Homem a dormir: ...isso é o que diz o despertador..."], ["(Deixá-lo dormir)", "Homem a dormir: ...obrigado, mãe..."]]],
		"Pescador/PoolRival": ["Pescador: Ele demora. Quer ficar com a minha vez?", [["Quero.", "Pescador: Então ponha-se na fila. Atrás de mim."], ["Não sei jogar.", "Pescador: Ele também não. Por isso é que demora."]]],
		"Estudante/Reader": ["Estudante: Faltam 38 segundos. Esperas comigo?", [["Espero.", "Estudante: Faltam 38 segundos."], ["Não tenho tempo.", "Estudante: Tens. Está ali escrito."]]],
		"Cliente/Loader": ["Cliente: Perdi uma meia e encontrei três. Alguma é sua?", [["A azul.", "Cliente: Não há nenhuma azul. Mas leve."], ["Nenhuma.", "Cliente: Todos dizem isso. E andam descalços."]]],
		"Cliente/Browser": ["Cliente: Esta revista tem uma fotografia da minha rua. Com uma porta a mais.", [["É a rua errada.", "Cliente: É o meu carro que está à porta."], ["Bata a essa porta.", "Cliente: Já bati. Abri eu."]]],
		"Cliente/Customer": ["Cliente: Procuro um relógio que não faça barulho à noite.", [["Leve um parado.", "Cliente: Já tenho dois. São os que fazem mais barulho."], ["Durma sem relógio.", "Cliente: E depois quem é que me acorda? O senhor?"]]],
		# --- Meridian: os outros
		"Colega/Typist2": ["Colega: Shh. Estou a transcrever um aniversário. Queres ouvir?", [["Quero.", "Colega: Apagam as velas. Depois ninguém bate palmas."], ["É privado.", "Colega: Era. Pagaram para deixar de ser deles."]]],
		"Colega/Typist4": ["Colega: O terminal diz que são 06:47. Reinicio?", [["Reinicia.", "Colega: Diz que são 06:47."], ["Não mexas.", "Colega: Boa ideia. Da outra vez reiniciou-me a mim."]]],
		"Colega/Typist5": ["Colega: Faltam-me três pastas do Bloco 14. Pergunto por elas?", [["Pergunta.", "Colega: Perguntas tu? Eu tenho filhos."], ["Não perguntes.", "Colega: Que pastas?"]]],
		"Colega/CoolerB": ["Colega: O do turno da noite nunca foi para casa, sabias?", [["Quem?", "Colega: Não digo. Tem o teu casaco."], ["Eu fui para casa.", "Colega: Foi o que ele disse."]]],
		"Colega/RunnerGround": ["Colega: Isto tem de estar no segundo piso às oito. Levas tu?", [["Levo.", "Colega: Deixa. Não confio em quem diz logo que sim."], ["Não.", "Colega: Também eu disse que não."]]],
		"Chefe de equipa/SpeakerGround": ["Chefe de equipa: Marsh. Estamos no diapositivo doze. Alguma ideia?", [["Passar ao treze.", "Chefe de equipa: Ideia registada. Voltemos ao doze."], ["Nenhuma.", "Chefe de equipa: Ótimo. Era a resposta do diapositivo."]]],
		"Colega/MeetingGround0": ["Colega: Estamos em reunião. Ficas?", [["Fico.", "Colega: Então não respires tão alto."], ["Já vou.", "Colega: Sortudo."]]],
		"Colega/MeetingGround1": ["Colega: Percebeste alguma coisa disto?", [["Tudo.", "Colega: Então explica-me depois. Ontem não explicaste."], ["Nada.", "Colega: Boa. Pensei que era só eu."]]],
		"Colega/MeetingGround2": ["Colega: Estou a apontar tudo. Como se escreve o teu nome?", [["M-A-R-S-H.", "Colega: Já cá estava. Quarenta vezes."], ["Não escrevas o meu nome.", "Colega: «Não... escrevas... o meu... nome.» Já está."]]],
		"Colega/MeetingGround3": ["Colega: Isto podia ter sido um memorando.", [["Podia.", "Colega: O memorando foi sobre esta reunião."], ["Eu gosto de reuniões.", "Colega: Vou fingir que não ouvi."]]],
		"Colega/MeetingGround4": ["Colega: Ainda falta muito?", [["Está a acabar.", "Colega: Disseste isso no princípio."], ["Acabou de começar.", "Colega: Outra vez?"]]],
		"Colega/LoungeSofaA": ["Colega: Pausa de dez minutos. Já vai em quarenta. Sentas-te?", [["Só um minuto.", "Colega: Foi assim que eu comecei."], ["Tenho trabalho.", "Colega: Tens a certeza? Qual?"]]],
		"Colega/LoungeArmchair": ["Colega: Dizem que há câmaras aqui. Incomoda-te?", [["Incomoda.", "Colega: A mim incomodava era se não houvesse."], ["Não.", "Colega: Olha, piscou."]]],
		"Colega a dormir/LoungeAsleep": ["Colega a dormir: Zzz... só mais cinco minutos...", [["Acorda.", "Colega a dormir: ...já acordei... foi ontem..."], ["(Deixar dormir)", "Colega a dormir: ...ainda são 06:47..."]]],
		"Colega/Kitchen2": ["Colega: Sonhei que trabalhava aqui. Depois acordei e vim trabalhar. E tu?", [["Sonhei com chuva.", "Colega: Isso não é sonhar. É ter janela."], ["Não sonho.", "Colega: Sonhas. Eu é que arquivei."]]],
		"Colega/CafeWriter": ["Colega: Escrevo à minha mulher e não me lembro da morada. Ajudas-me?", [["Tenta «Vesper».", "Colega: Já tentei. Vem devolvida."], ["Telefona-lhe.", "Colega: Atendo sempre eu."]]],
		"Colega/RunnerLounge": ["Colega: Vou só esticar as pernas. Vens?", [["Vou.", "Colega: Então vai à frente. Eu já te apanho."], ["Fico.", "Colega: Fazes bem. Isto não leva a lado nenhum."]]],
		"Arquivista-chefe/Speaker2A": ["Arquivista-chefe: O esquecimento é linear. Perguntas?", [["Linear até onde?", "Arquivista-chefe: ...De que é que estávamos a falar?"], ["Nenhuma.", "Arquivista-chefe: Então volto ao início."]]],
		"Colega/Meeting2A0": ["Colega: Podes fechar a porta?", [["Fecho.", "Colega: Obrigado. Agora só falta fechá-la outra vez."], ["Não há porta.", "Colega: Por isso é que está frio."]]],
		"Colega/Meeting2A1": ["Colega: Aponta: esquecimento linear.", [["Já apontei.", "Colega: Onde? A folha está em branco."], ["Não tenho caneta.", "Colega: Está atrás da tua orelha. Está sempre."]]],
		"Colega/Meeting2A2": ["Colega: Eu faço as atas. Digo que vieste?", [["Diz.", "Colega: Já tinha dito. Escrevi-as ontem."], ["Não digas.", "Colega: Escrevi que pediste isso."]]],
		"Colega/Meeting2A3": ["Colega: Eu concordo com o que ele vai dizer. E tu?", [["Concordo.", "Colega: Vês? Poupámos meia hora."], ["Ainda não o ouvi.", "Colega: Também não. É mais seguro assim."]]],
		"Colega/Watcher0": ["Colega: Estamos a ver.", [["A ver o quê?", "Colega: Agora? Tu."], ["Posso ver também?", "Colega: Não há mais cadeiras deste lado."]]],
		"Colega/Watcher1": ["Colega: Alguém tem de estar a ver.", [["Porquê?", "Colega: Fecha os olhos e diz-me o que fica."], ["Eu fico a ver por ti.", "Colega: ...Não. Não digas isso outra vez."]]],
		"Colega/Watcher2": ["Colega: Shh.", [["O que foi?", "Colega: Shh."], ["(Ficar calado)", "Colega: Obrigado. Era a tua parte."]]],
		"Colega/Watcher3": ["Colega: Ele ainda não olhou para cima.", [["Quem?", "Colega: Não olhes para cima."], ["E se olhar?", "Colega: Então temos de olhar para outro lado."]]],
		"Colega/CorridorPhone": ["Colega: Sim. Sim. Não. ...É para ti.", [["Quem é?", "Colega: Desligou quando perguntaste."], ["Diz que não estou.", "Colega: Ele sabe que estás. Está a ouvir-te."]]],
		"Colega/PosterReader": ["Colega: Falta uma letra neste cartaz. Vês qual?", [["O E.", "Colega: Não digas isso em voz alta aqui."], ["Está tudo bem.", "Colega: É isso que lá diz. Mas falta uma letra."]]],
		"Colega/RunnerTop": ["Colega: A sala 2B está ocupada. Procuras alguém?", [["Quem lá está?", "Colega: Nunca vi. Mas está sempre ocupada."], ["Ninguém.", "Colega: Então é mesmo na 2B."]]],
		"Oradora/Lecturer": ["Oradora: A memória é um recurso. O senhor aí. Lembra-se do primeiro diapositivo?", [["Lembro.", "Oradora: Curioso. Não houve."], ["Não.", "Oradora: Perfeito. É esse o objetivo."]]],
		"Colega/Audience0": ["Colega: Shh. Vais sentar-te?", [["Vou.", "Colega: Esse lugar está ocupado. Por ti, ontem."], ["Fico de pé.", "Colega: Assim ele vê-te."]]],
		"Colega/Audience1": ["Colega: Já começou.", [["Há quanto tempo?", "Colega: Quando entraste."], ["Então vou-me embora.", "Colega: Isso também faz parte."]]],
		"Colega/Audience2": ["Colega: Este é o meu diapositivo preferido. E o teu?", [["O seguinte.", "Colega: É igual a este."], ["Este também.", "Colega: Vês? Afinal temos coisas em comum."]]],
		"Colega/Audience3": ["Colega: Zzz...", [["Psst.", "Colega: Zzz... próximo diapositivo... zzz..."], ["(Deixar dormir)", "Colega: Zzz."]]],
		"Colega/Audience4": ["Colega: Isto é obrigatório?", [["É.", "Colega: Ainda bem. Já estava a gostar."], ["Não.", "Colega: Então porque é que as portas abrem para dentro?"]]],
		"Colega/Audience5": ["Colega: Baixa-te, não vejo.", [["Desculpa.", "Colega: Agora vejo. Preferia não ver."], ["Não há nada para ver.", "Colega: Ainda bem que alguém o diz."]]],
		"Colega/Audience6": ["Colega: Já vi esta apresentação. Conto-te o fim?", [["Conta.", "Colega: Acendem as luzes e estamos todos cá."], ["Não contes.", "Colega: Não ias acreditar."]]],
	},
	"porto": {
		"Capataz/Foreman": ["Capataz: Faltava uma caixa. A 412. É consigo?", [["Não é minha.", "Capataz: Tem o seu tamanho."], ["O que é que tem dentro?", "Capataz: Hoje, nada. Assine à saída."]]],
		"Estivador/Docker1": ["Estivador: O navio continua cheio. Quer ajudar?", [["Quero.", "Estivador: Já ajudou. Veja as suas mãos."], ["Não posso.", "Estivador: Ninguém pode. Mas cá estamos."]]],
		"Pescador/Fisherman1": ["Pescador: Ontem pesquei um relógio. Quer saber que horas eram?", [["06:47.", "Pescador: Então foi o senhor que o perdeu."], ["Não quero saber.", "Pescador: Fez bem. Deitei-o fora. Voltou."]]],
		"Velho/Fisherman2": ["Velho: Do outro lado há outra cidade. Quer acenar?", [["(Acenar)", "Velho: Pronto. Agora já sabem."], ["Não.", "Velho: Alguém acenou por si."]]],
		"Homem/Smoker": ["Homem: Desculpe. Pensei que era outra pessoa.", [["Quem?", "Homem: O que passou aqui há bocado. De costas."], ["Sou outra pessoa.", "Homem: Foi o que ele disse."]]],
		"Mulher/Woman": ["Mulher: Hoje não há metro. Como é que veio?", [["De metro.", "Mulher: Então foi ontem."], ["A pé.", "Mulher: Não há rua até aqui."]]],
		"Fiel de armazém/Clerk": ["Fiel de armazém: A guia está aí. Falta a sua assinatura.", [["Já lá está.", "Fiel de armazém: Está. Era para ver se dizia."], ["Não vou assinar.", "Fiel de armazém: Não é preciso. Está assinada."]]],
		"Rececionista/Receptionist": ["Rececionista: Nome?", [["Marsh. Eli Marsh.", "Rececionista: O senhor já deu entrada. Ainda agora."], ["Prefiro não dizer.", "Rececionista: Marsh, então. O senhor já deu entrada."]]],
		"Senhora/Waiting1": ["Senhora: Tenho a 412. Vão na 411 desde que cheguei.", [["Fique com a minha vez.", "Senhora: É essa que eu tenho."], ["Há de chegar.", "Senhora: É isso que me assusta."]]],
		"Enfermeira/Nurse": ["Enfermeira: Cama 2? Fizemo-la de lavado para si.", [["Não estou doente.", "Enfermeira: Ainda não. Mas já está feita."], ["Obrigado.", "Enfermeira: Da outra vez gritou. Assim é melhor."]]],
		"Cama 1/Patient19": ["Cama 1: Ouvi-te chegar ontem. Trazias essa cara.", [["Ontem não vim.", "Cama 1: Então quem é que chorou?"], ["Que cara?", "Cama 1: A que toda a gente há de ter."]]],
		"Dr. Reed/Reed": ["Dr. Reed: Eli. Ainda bem. Desta vez veio pelo seu pé. De que é que precisa?", [
			["De dormir.", "Dr. Reed: Isso arranja-se. Vou pôr na ficha.", {"reed_wish": "dormir"}],
			["De sair daqui.", "Dr. Reed: Daqui de onde, Eli? ...Vou pôr na ficha.", {"reed_wish": "sair"}],
			["De me lembrar.", "Dr. Reed: Isso é a febre a subir. Vou pôr na ficha.", {"reed_wish": "lembrar"}]]],
		"Técnica/Tech": ["Técnica: As duas radiografias são suas. Qual quer levar?", [["A primeira.", "Técnica: Essa é de amanhã."], ["A segunda.", "Técnica: Essa ainda não a tirámos."]]],
		"Mara/Mara": ["Mara: Eli. Olha para mim. Eles têm todos a tua cara. Eu tenho a minha?", [
			["Tens. És a única.", "Mara: Então não tires os olhos de mim. Nem quando eu não estiver.", {"mara": 1}],
			["Como é que sei que és tu?", "Mara: Não sabes. Eu também não sei se és tu. Vim à mesma."],
			["Deixa-me passar.", "Mara: Passa. Eu espero. É o que eu faço.", {"mara": -1}]]],
		"Estivador/Docker2": ["Estivador: O guindaste desce e nunca pousa. Conta comigo?", [["Um, dois...", "Estivador: ...trinta e oito. Vê?"], ["Tenho mais que fazer.", "Estivador: Eu também tinha."]]],
		"Estivador/Docker3": ["Estivador: Estou na pausa. Tem lume?", [["Tenho.", "Estivador: Guarde. Não tenho cigarros."], ["Não.", "Estivador: Ainda bem. Aqui tudo arde devagar."]]],
		"Marinheiro/Sailor1": ["Marinheiro: Ainda não saímos do porto. Quer vir connosco?", [["Para onde?", "Marinheiro: Até ali. O mar acaba ali."], ["Enjoo.", "Marinheiro: Impossível. O barco nunca se mexeu."]]],
		"Estivador/Stocker": ["Estivador: Arrumo as caixas e de manhã estão no cais. O que é que faria?", [["Deixava-as no cais.", "Estivador: Tentei. De manhã estavam arrumadas."], ["Fechava a porta.", "Estivador: Fechei. Fiquei eu do lado de fora."]]],
		"Arquivista/Reader": ["Arquivista: Este processo ainda não aconteceu. Quer lê-lo?", [["Quero.", "Arquivista: Começa assim: «Quis lê-lo.»"], ["Não.", "Arquivista: É o que diz a última linha."]]],
		"Rapariga/Waiting2": ["Rapariga: O meu irmão está aí dentro. Os dois.", [["Qual é o verdadeiro?", "Rapariga: Não me peça isso. A minha mãe pediu."], ["Vai correr bem.", "Rapariga: A qual deles?"]]],
		"Homem/Waiting3": ["(O homem dorme. Os olhos mexem-se ao mesmo tempo que os teus.)", [["(Fechar os olhos)", "(Quando os abres, os dele estão a fechar-se.)"], ["(Não olhar)", "(Ele também vira a cara.)"]]],
		"Mulher/Waiting4": ["Mulher: Foi uma tempestade solar. Viu-a?", [["Vi.", "Mulher: Ninguém viu. Só veio no jornal."], ["Estava a dormir.", "Mulher: Estávamos todos."]]],
		"Empregada de limpeza/Cleaner": ["Empregada de limpeza: Está a pisar o que acabei de limpar.", [["Desculpe.", "Empregada de limpeza: Deixe. Quando acabar, ainda não comecei."], ["Está seco.", "Empregada de limpeza: Então ainda não limpei."]]],
		"Cama 3/Patient20": ["Cama 3: Tenho duas mães. Uma deixou de vir. Viste-a?", [["Vi.", "Cama 3: Então é a outra que não existe."], ["Não.", "Cama 3: Ela disse que ias dizer isso."]]],
		"Cama 4/Patient21": ["(Mexe os lábios. Está a dizer o boletim do tempo.)", [["E amanhã?", "Cama 4: ...chuva."], ["(Ouvir)", "(Acaba. Recomeça. É a tua voz.)"]]],
		"Cama 5/Patient22": ["Cama 5: Contas as gavetas por mim? Parei na oitenta e sete.", [["Conto.", "Cama 5: Não pares na tua."], ["Não.", "Cama 5: Também eu disse que não."]]],
		"Cama 7/Patient23": ["Cama 7: Trinta e oito. Trinta e oito. Quanto falta?", [["Trinta e oito.", "Cama 7: Tu percebes."], ["Nada. Acabou.", "Cama 7: ...Trinta e oito."]]],
		"Cama 8/Patient24": ["Cama 8: O doutor cheira a nada. Já reparaste?", [["Já.", "Cama 8: Tu também. Desculpa."], ["É do desinfetante.", "Cama 8: Esse cheira a limão."]]],
		"Homem/Calm1": ["Homem: Feche os olhos. Está a ver a sua casa?", [["Estou.", "Homem: A porta está do lado certo. Aproveite."], ["Não vejo nada.", "Homem: Então já lá está."]]],
		"Mulher/Calm2": ["Mulher: Entrei por dez minutos. Que ano é?", [["O mesmo.", "Mulher: Que alívio. O mesmo de quando?"], ["Não sei.", "Mulher: Vê? Sente-se. É tão mais leve."]]],
	},
	"cidade": {
		"Operador/Operator0": ["Operador: O 331 está a lavar os dentes. Mando-o parar?", [["Manda.", "Operador: Já tinha parado. Só faltava alguém dizer."], ["Deixa-o.", "Operador: Parou à mesma."]]],
		"Operador/Operator4": ["Operador: Um colega contou-me que o 412 uma vez escolheu.", [["Escolheu o quê?", "Operador: Não sei. Cortaram essa parte."], ["Isso não acontece.", "Operador: Foi o que o colega escreveu a seguir."]]],
		"Inspetora/Reader": ["Inspetora: Na torre em frente há alguém como eu. Aceno?", [["Acene.", "Inspetora: Ela acenou primeiro."], ["Não acene.", "Inspetora: Ela ficou à espera. Agora está a olhar para si."]]],
		"Contínua/Trolley": ["Contínua: Boa noite, operador. Cuidado com o degrau.", [["Que degrau?", "Contínua: O que o senhor vai ver a partir de agora."], ["Boa noite.", "Contínua: Boa noite, operador. Cuidado com o degrau."]]],
		"Supervisor de piso/Pacer": ["Supervisor de piso: O senhor deu duzentos e onze passos. Falta um.", [["Dou-o agora.", "Supervisor de piso: Agora são duzentos e treze."], ["Não estava a contar.", "Supervisor de piso: Nós estávamos."]]],
		"Arquivista/Keeper1": ["Arquivista: Está aqui tudo o que vai fazer. Quer ler?", [["Quero.", "Arquivista: Diz aqui que não leu."], ["Não.", "Arquivista: Diz aqui que perguntou outra vez."]]],
		"Operadora/Sitter": ["Operadora: O senhor também sonha com chuva?", [["Todas as noites.", "Operadora: Então era o senhor. Eu via-o de cima."], ["Não sonho.", "Operadora: Ainda bem. Ocupa menos espaço."]]],
		"Receção/Reception": ["Receção: Bem-vindo à Cidade Exterior. Primeira visita?", [["Sim.", "Receção: Assine aqui, por baixo das suas outras assinaturas."], ["Não.", "Receção: Dizem todos que não, da primeira vez."]]],
		"Mulher à espera/Waiting2": ["Mulher à espera: Venho entregar uma reclamação. Assina comigo?", [["Assino.", "Mulher à espera: Obrigada. É contra si."], ["De que se queixa?", "Mulher à espera: De me terem ouvido."]]],
		"Cozinheira/Cook1": ["Cozinheira: Sopa ou sopa?", [["Sopa.", "Cozinheira: Boa escolha."], ["Sopa.", "Cozinheira: Boa escolha."], ["Não tenho fome.", "Cozinheira: Então sopa."]]],
		"Operadora/Eater2": ["Operadora: Sentei-me ao seu lado ontem. Sabe o que me disse?", [["Não.", "Operadora: Exatamente. Disse «Não»."], ["Que não me lembrava.", "Operadora: Quase. Estava mais triste."]]],
		"Mulher à janela/Watcher": ["Mulher à janela: A torre está mais perto. Diga que não está.", [["Não está.", "Mulher à janela: Obrigada. Diga outra vez amanhã."], ["Está.", "Mulher à janela: Eu sei. Só queria que alguém mentisse."]]],
		"Mara/Mara": ["Mara: Não me perguntes como. Fui comprar pão e a rua tinha crescido.", [
			["Vem comigo.", "Mara: Para onde? Aqui tudo dá a volta. Mas obrigada.", {"mara": 1}],
			["Volta para casa, Mara.", "Mara: A minha casa veio atrás de mim. Está ali."],
			["Tu não és real.", "Mara: Pois não. E mesmo assim estás a falar baixo.", {"mara": -1}]]],
		"Operador/Operator1": ["Operador: A minha dobra sempre a mesma camisa. Acha que ela sabe?", [["Sabe.", "Operador: Então dobra para mim."], ["Não sabe.", "Operador: É pena. Está a acenar."]]],
		"Operador/Operator2": ["Operador: Se ele olhar para a câmara, eu desvio os olhos. E o senhor?", [["Também.", "Operador: É mais educado."], ["Olho de volta.", "Operador: Não diga isso perto do microfone."]]],
		"Operador/Operator3": ["Operador: Tenho o turno todo. E o senhor?", [["Acabei o meu.", "Operador: Isso existe?"], ["Também.", "Operador: Vê-se que sim."]]],
		"Operador/Operator5": ["Operador: Escreva tudo. O que é que eles estão a fazer agora?", [["A dormir.", "Operador: Pronto. Adormeceram."], ["Não sei.", "Operador: Coitados. Ficaram parados."]]],
		"Operador/Operator6": ["Operador: Já viu alguém entrar de turno?", [["Eu entrei.", "Operador: Não. O senhor já cá estava."], ["Nunca.", "Operador: Pois é. Só saímos."]]],
		"Operador/Operator7": ["Operador: Trinta e oito segundos, trinta e oito minutos. Trinta e oito quê, de si?", [["Anos.", "Operador: Ainda não. Mas está perto."], ["Nada.", "Operador: Vou pôr «por preencher»."]]],
		"Estafeta/Runner": ["Estafeta: Pastas do dia. Quer a de hoje ou a de ontem?", [["A de hoje.", "Estafeta: É a de ontem com a data riscada."], ["A de ontem.", "Estafeta: Essa já é a de hoje."]]],
		"Limpeza/Mopper": ["Limpeza: Limpo as pegadas de quem ainda não passou. Vai por ali?", [["Vou.", "Limpeza: Eu sei. Já limpei."], ["Vou por outro lado.", "Limpeza: Também já limpei esse."]]],
		"Arquivista/Keeper2": ["Arquivista: Originais: zero. Quer conferir?", [["Confira outra vez.", "Arquivista: Zero."], ["Acredito em si.", "Arquivista: Não devia. Eu também não conto."]]],
		"Técnico/Keeper3": ["Técnico: Esta luz está vermelha. Troco?", [["Troque.", "Técnico: Pronto. Voltou a dormir."], ["Deixe estar.", "Técnico: Então alguém vai acordar cansado."]]],
		"Operador a dormir/Sleep1": ["(Diz, a dormir: «...e para amanhã...»)", [["Chuva.", "(Sorri, sem acordar.)"], ["(Não dizer nada)", "(Diz ele: «...chuva.»)"]]],
		"Operador a dormir/Sleep2": ["(Respira ao mesmo tempo que os outros.)", [["(Suster a respiração)", "(Param todos. Esperam por ti.)"], ["(Afastar-te)", "(Alguém respira por ti.)"]]],
		"Operador a dormir/Sleep3": ["(Tem os olhos abertos. Está a dormir.)", [["(Passar a mão à frente)", "(Os olhos seguem-na. O sono não.)"], ["(Fechar-lhe os olhos)", "(Abrem-se quando te viras.)"]]],
		"Operador a dormir/Sleep4": ["(Mexe a mão como quem carrega num botão.)", [["(Segurar-lhe a mão)", "(É a tua que se mexe.)"], ["(Contar as vezes)", "(Trinta e oito. Pára. Recomeça.)"]]],
		"Operador a dormir/Sleep5": ["(Sussurra o teu nome. O outro.)", [["Que nome?", "(Ri-se baixinho, a dormir.)"], ["Sou o Eli.", "(Abana a cabeça, a dormir.)"]]],
		"Operador/Dresser": ["Operador: Visto-me, trabalho, dispo-me. Falta-me alguma coisa?", [["Comer.", "Operador: Isso é às seis e trinta. Alguém o faz por mim."], ["Viver.", "Operador: Não vem na lista."]]],
		"Operadora/Folder": ["Operadora: O canto do lençol dobra-se assim. Vê?", [["Vejo.", "Operadora: Então a próxima é a sua."], ["Está torto.", "Operadora: Não diga isso. Tenho de começar a noite outra vez."]]],
		"Operador/Trio0": ["Operador: Somos três. Conte-nos.", [["Três.", "Operador: Conte-se a si também."], ["Quatro.", "Operador: Obrigado. Já desconfiávamos."]]],
		"Operador/Trio1": ["Operador: Não pare entre nós. Fica-se com a voz de outro.", [["Não tenho medo.", "Operador: Foi a minha voz que disse isso."], ["(Afastar-te)", "Operador: Melhor. Essa ainda é sua."]]],
		"Operador/Trio2": ["Operador: Hoje éramos para ser quatro. Vem?", [["Vou.", "Operador: Então falta um."], ["Não.", "Operador: Também disse que não quando éramos dois."]]],
		"Guarda/Guard": ["Guarda: Pode sair, se quiser. Quer?", [["Quero.", "Guarda: A praça é grande e acaba. Boa sorte."], ["Para onde?", "Guarda: Lá para fora. Que é cá dentro, visto dali."]]],
		"Mulher à espera/Waiting1": ["Mulher à espera: Tenho a senha 413. Já chamaram?", [["Ainda não.", "Mulher à espera: Então ainda está a tempo."], ["Já passou.", "Mulher à espera: Não me assuste. O senhor ainda aqui está."]]],
		"Mulher/PlaqueReader": ["Mulher: Está mal escrito. GENISIS. Digo a alguém?", [["Diga.", "Mulher: Disse-lhe a si. Já está."], ["Deixe ficar.", "Mulher: É o que toda a gente responde."]]],
		"Cozinheiro/Cook2": ["Cozinheiro: Nunca se partiu uma tigela. Quer experimentar?", [["(Deixar cair uma)", "Cozinheiro: Vê? Nem caiu."], ["Não, obrigado.", "Cozinheiro: Noventa e quatro. Continuam noventa e quatro."]]],
		"Operador/Eater0": ["Operador: Trinta e oito colheres e toca. Vou em que número?", [["Vinte.", "Operador: Obrigado. Então ainda tenho fome."], ["Trinta e sete.", "Operador: Já? Hoje passou depressa."]]],
		"Operadora/Eater1": ["Operadora: Não olhe para a janela.", [["Porquê?", "Operadora: Porque depois começa a contar."], ["(Olhar)", "Operadora: Um. Dois. Três. Pronto, agora somos dois."]]],
		"Operador/Eater3": ["Operador: Passas-me o pão?", [["(Passar o pão)", "Operador: Obrigado. Estendi a mão antes, reparaste?"], ["Não.", "Operador: Eu já o tenho. Era só para falar."]]],
		"Operadora/Eater4": ["Operadora: Lá em baixo o café é melhor. Já provou?", [["Já.", "Operadora: Que sorte. Eu só o vi num ecrã."], ["Não me lembro.", "Operadora: O senhor pede sempre o mesmo."]]],
		"Operadora/Eater5": ["Operadora: Estou à espera que alguém entorne. Entorna o senhor?", [["(Entornar)", "Operadora: Caiu tudo dentro do copo. Que pena."], ["Não.", "Operadora: Ninguém entorna."]]],
		"Operador/Eater6": ["Operador: Levamos todos o copo à boca ao mesmo tempo. Tente não o fazer.", [["(Tentar)", "Operador: Tentou ao mesmo tempo que nós."], ["Não tenho copo.", "Operador: Olhe para a sua mão."]]],
		"Operadora/Eater7": ["Operadora: Diz-se que há um homem que olhou para a câmara.", [["E depois?", "Operadora: Depois diz-se baixo."], ["Que câmara?", "Operadora: Essa. Não aponte."]]],
		"Operador/Eater8": ["Operador: Se eu parar de comer, eles param?", [["Experimente.", "Operador: Parei. Pararam. Agora quem é que recomeça?"], ["Não pare.", "Operador: Tem razão. Alguém pode estar com fome."]]],
		"Operador/Eater9": ["Operador: Não tenho fome. Tenho horário. E o senhor?", [["Tenho fome.", "Operador: A esta hora? Não está previsto."], ["Nem isso.", "Operador: Então sente-se. Ajuda a passar."]]],
		"Operadora/Eater10": ["Operadora: Este lugar é o seu. Quer que me levante?", [["Quero.", "Operadora: Está quente. Vai estranhar."], ["Fique.", "Operadora: Obrigada. Diz sempre isso."]]],
		"Operador/Queue0": ["Operador: A fila anda. Eu é que não. Passa à frente?", [["Passo.", "Operador: Continua atrás de mim. É estranho, não é?"], ["Eu espero.", "Operador: Então somos uma fila."]]],
		"Operador/Queue1": ["Operador: O que é a sopa hoje?", [["É sopa.", "Operador: Outra vez a minha preferida."], ["Não sei.", "Operador: Também é boa, essa."]]],
		"Operador/Queue2": ["Operador: Está na fila ou só parado?", [["Na fila.", "Operador: Então ande quando eu andar."], ["Só parado.", "Operador: É a mesma coisa. Mas sem sopa."]]],
	},
	"raiz": {
		# só depois da gaveta 413, se ela não te estendeu a mão (raiz_story.gd)
		"Mara/pede": ["Mara: Já decidiste, não já?", [
			["Desculpa, Mara. Fica.", "Mara: Demoraste. (Estende a mão.)", {"mara": 3}],
			["É melhor assim.", "Mara: Então não olhes para mim quando o fizeres."]]],
	},
}

## Quem passa na rua não tem conversas: diz uma coisa qualquer, que não tem a ver com nada.
const STREET := [
	"Esqueci-me do pão.", "Hoje o meu cão não quis sair de casa.", "Estes sapatos apertam-me.", "Tenho de ligar à minha irmã.",
	"Deixei o arroz ao lume.", "Já não fazem laranjas como dantes.", "O meu vizinho anda a aprender trompete.", "Perdi outra vez as chaves.",
	"Acho que vou cortar o cabelo.", "O elevador lá do prédio está avariado.", "Comprei tinta para a sala. É verde.", "Dói-me um dente.",
	"O autocarro vinha cheio.", "A minha sobrinha faz anos no sábado.", "Nunca gostei de sopa de nabos.", "Deviam arranjar este passeio.",
	"O gato partiu-me uma jarra.", "Ando a ler um livro muito aborrecido.", "Amanhã começo a dieta.", "Fiquei sem pilhas no rádio.",
]

static func key_of(who: Node) -> String:
	if who.has_meta("talk_key"):
		return who.get_meta("talk_key")
	var title := str(who.get("who")) if "who" in who else ""
	return "%s/%s" % [title, who.name] if title != "" else str(who.name)

## A conversa desta pessoa neste dia: {key, say, options, repeat}. Vazio se não tiver nenhuma.
static func find(who: Node, gs: Node) -> Dictionary:
	var scene := who.owner.scene_file_path if who.owner else ""
	if scene == "" and who.is_inside_tree() and who.get_tree().current_scene:
		scene = who.get_tree().current_scene.scene_file_path
	var people: Dictionary = BOOK.get(scene.get_file().get_basename(), {})
	var base := key_of(who)
	for day in range(mini(gs.loop_count, 3), 0, -1):
		var key := base if day == 1 else "%s@%d" % [base, day]
		if not people.has(key):
			continue
		var e: Array = people[key]
		var say: String = e[0]
		var before = gs.flags.get("said_" + key)
		if e.size() > 2 and before != null:
			say = e[2] % String(before).trim_suffix(".")
		return {"key": key, "say": say, "options": e[1], "repeat": who.has_meta("talk_key")}
	return {}
