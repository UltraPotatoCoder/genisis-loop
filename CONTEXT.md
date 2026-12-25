# Genisis Loop: contexto do projeto

> **Regra:** depois de **qualquer** alteração ao jogo, venha de que conversa vier, atualiza este ficheiro.
> Acrescenta uma entrada ao **Registo de alterações**, com a data, o commit e o que mudou, e corrige as secções acima se deixarem de estar certas.
> Este ficheiro está na raiz da pasta do jogo e do repositório. Para dar contexto a uma conversa nova, partilha-o no início.

## Resumo
- **Jogo:** terror psicológico em primeira pessoa, com estética PS2 (low poly, texturas detalhadas, nevoeiro amarelado, filtro amarelo). Desde `f42a6b2` o nevoeiro está a 10% da densidade original (`environments/vesper_dusk.tres`: fog 0.0022, volumétrico 0.0016). Neste momento tem os três atos: Ato 1 (a avenida de Vesper), Ato 2 (o porto, o hospital e A Fenda) e Ato 3 (a Cidade Exterior, com 7 finais).
- **Motor:** Godot 4.8 (Forward+), GDScript.
- **Repositório:** https://github.com/UltraPotatoCoder/genisis-loop (público, branch `main`).
- **Pasta no PC do Tyrone:** `C:\Users\guica\Desktop\Genisis Loop`. É a raiz do projeto, onde está o `project.godot`.
- **Documentos de história:** em `Planning and Brainstorm/` (Game Pitch, Lore Bible, Story Bible, The Drift, Game Plan e `direcao-de-arte.md`).

## Como trabalhar com o Tyrone
- Responder sempre em **português de Portugal**.
- Fazer **um commit para o GitHub a cada atualização média ou grande**. As mensagens de commit são em português.
- Depois de cada alteração, copiar os ficheiros mudados para a pasta do PC. Não copiar os `.import`, porque o Godot gera-os.
- Mostrar o resultado com renders ou capturas sempre que a mudança for visual.
- As texturas que ele envia vão para `textures/new/`, que está no `.gitignore` e tem `.gdignore`. As versões usadas no jogo ficam em `textures/<nome>/`.
- Usar só fontes locais e livres, nunca descarregadas da web. Para já são Liberation e DejaVu.
- Publicar uma Release no GitHub só com o OK dele.
- As notas do god mode estão em `dev_notes/notes.json`, com capturas em `dev_notes/shots/`, na pasta do PC. Quando ele pedir "analisa as notas", lê esses ficheiros, faz as mudanças e põe `"estado": "resolvida"` em cada nota tratada.

## História e lore (resumo)
- **Eli Marsh**, 34 anos, trabalha no turno da noite como funcionário da **Meridian Records**, uma empresa que arquiva memórias no **Ledger**. Ele é a **iteração 412**.
- **Outras personagens:** a vizinha **Mara Voss**, o **Supervisor Aurel** e o **Dr. Hollis Reed**.
- **Motivos recorrentes:**
  - O despertador das **06:47**.
  - A chuva que se repete a cada **38 segundos**, com o mesmo trovão.
  - O erro de escrita **GENISIS**.
  - **The Drift**.
  - O slogan "Enquanto alguém estiver a ver, está tudo bem."
- **Loop do Ato 1:**
  - O dia dura 600 s reais (10 minutos). A hora do jogo começa às 06:47, avança 12 vezes mais depressa e chega às 08:47.
  - O reset não dá nenhum aviso (decisão do Tyrone): o Ato 1 deve parecer uma cidade normal, com vida do dia a dia.
  - Dormir ou esperar até ao fim do dia reinicia o loop.
  - A Mara lembra-se de mais em cada loop e no 3.º dá uma nota.
  - A partir do 2.º loop aparece um papel colado num candeeiro.
  - O pombo morto ativa a flag `took_pigeon`. Tem de sobreviver a todas as passagens de nível (o `test_act2.gd` confirma).
- **Ato 2** (o dia não recomeça, os relógios engasgam-se):
  1. Com a nota da Mara do 3.º loop (`mara_note`) abre o metro da avenida, que dá ao **porto**.
  2. O telefone público 0647 toca: é uma voz igual à do Eli, uns segundos adiantada (`e0_called`).
  3. No **Hospital Central**, o Dr. Reed chega-se demais (com o pombo, guarda distância). O elevador só abre com o código **0647** (`lift_unlocked`).
  4. Na **morgue** há 411 gavetas com MARSH, ELI. A 412 está aberta e quente. À segunda vez o Eli deita-se: ecrã de carregamento falso e ficha de entrada com o nome de utilizador do PC (só se mostra, não se guarda nem se envia).
  5. Acorda como doente (`act2_awake`): toda a gente tem a cara do Eli menos a Mara, e a rua inteira vira-se ao mesmo tempo. O metro abre para a Linha 3.
  6. **A Fenda**: metro inundado com a gravação do Elias (`elias_voicemail`), corredor que só acaba para quem volta para trás, o quarto do Eli com cada vez mais portas (`extra_door_choice`) e o **E-0** (`met_e0`).
  7. Escolha: sentar-se (`sat_with_e0`, volta ao Ato 1 com mais um loop) ou abrir a porta para a **sala de controlo** (`act2_reveal`), onde os monitores mostram o jogador em direto. Tocar no ecrã acaba o ato (`act2_done`) e abre a Cidade Exterior.
- **Ato 3, a Cidade Exterior** (o dia é um ciclo de 38 minutos, das 06:09 às 06:47; o jogador fica onde está e a cidade recomeça à volta dele, a que se chama **sincronização**):
  1. **O turno:** o Eli é o operador e dá ordens ao sujeito 412 no ecrã, mas os botões nunca fazem o que dizem. No fim, o ecrã mostra-o a ele, de costas (`a3_shift`).
  2. **06:47:** todos os despertadores tocam ao mesmo tempo (`a3_sync`). O Aurel explica-se a ler de uma folha (`a3_told`) e manda-o ao cacifo 87 (`badge_87`). Com o crachá na mão, confessa que já foi um sujeito (`a3_aurel`) e deixa a cadeira livre.
  3. **O Ledger** (abre com o crachá): o terminal, a porta do L1 e o que está escondido no arquivo.
  4. **L1** (`raiz.tscn`): Vesper e a Cidade Exterior na mesma rua, sem chuva. Só se entra com o pombo do Ato 1 (`took_pigeon`).
- **Os 7 finais** (`scripts/act3/ending.gd`):
  - Conformidade: deitar-se na cama 412 (volta ao Ato 1).
  - Fuga: sair pelo portão do fundo da praça.
  - Substituição: sentar-se na cadeira do Aurel.
  - Apagamento: RECUSAR TUDO no terminal. Avisa antes e só apaga `user://arquivo.cfg` (finais e notas).
  - O Observador: olhar muito tempo para a câmara, ou não fazer nada, na sala de observação.
  - Fusão: no L1, puxar a alavanca ou dar a mão à Mara.
  - As Doze Notas: juntar as 12 notas dos três atos no terminal.
- **A ordem cresce de ato para ato** (pedido do Tyrone): o Ato 1 é desarrumado, no Ato 2 as pessoas partilham 4 ritmos e no Ato 3 cada sincronização arruma mais a cidade.
  - 1.ª: toda a gente faz o mesmo gesto ao mesmo tempo. 2.ª: as cabeças seguem o jogador. 3.ª: a praça forma duas alas de gente igual, com a cara do Eli.
  - Ao mesmo tempo, Vesper entra na cidade: a porta do Bloco 14, um candeeiro, um bloco de tijolo, o quarto do Eli no átrio. As torres aproximam-se.
  - A **Mara** nunca entra na ordem. É a única coisa estável.
- **Regras da história:** o jogo nunca confirma nenhuma versão dos factos, e nada visível no jogo deve dar pistas sobre o final verdadeiro.

## Controlos
- **WASD** anda · **Shift** corre · **rato** olha · **E** interage · **F11** alterna entre janela e ecrã inteiro.
- **Esc** (ou **Start** no comando) abre o menu de definições em qualquer lado. No jogo também pausa e mostra Menu inicial e Sair do jogo.
- **Manter a roda do rato carregada:** zoom x2.
- **Nas conversas com escolhas:** teclas 1, 2 e 3, ou rodar a roda do rato (cruzeta no comando) e E para confirmar.
- **Comando** (Xbox ou 8BitDo em modo X-input): stick esquerdo anda · stick direito olha · A interage · B fecha · L3 ou LB corre · LT faz zoom.
- **God mode** (só em builds de debug, ou seja, ao correr a partir do editor):
  - F1 abre o painel com Tempo, Teleporte, Notas, Mundo e Ajuda.
  - F2 voar · F3 parar o tempo · F4 info no ecrã · F5 nota com marcador e captura
  - F6 teleportar para onde olhas · F7 voltar ao sítio anterior · F8 marcadores
  - Com o painel aberto, um clique direito no mundo teleporta para esse ponto.
  - F9 abre o **seletor de texturas** para a superfície para onde estás a olhar (ver "Texturas: seletor e regras").

## Estrutura técnica
- **Cena inicial:** `scenes/menu/main_menu.tscn` (Começar / Ato 2 / Ato 3 / Definições / Sair). O Ato 1 é `scenes/main.tscn` (nó raiz "Vesper") e o Ato 2 está em `scenes/act2/porto.tscn` e `scenes/act2/fenda.tscn`. O Ato 3 está em `scenes/act3/cidade.tscn` e `scenes/act3/raiz.tscn`. "Começar", "Ato 2" e "Ato 3" limpam sempre a partida anterior (`GameState.reset()`), mas não o arquivo de finais e notas.
- **Autoloads:**
  - `GameState` (`scripts/game_state.gd`): flags, consciência e `loop_count`.
  - `GodMode` (`scripts/dev/god_mode.gd`).
  - `Settings` (`scripts/settings/settings_menu.gd`): o menu de pausa e definições.
    - Guarda tudo em `user://settings.cfg`.
    - Cria os buses de áudio "Ambiente" (chuva e vento, e o bus "Rain" envia para ele) e "Efeitos" (o resto). Atribui o bus a cada som automaticamente.
    - Aplica ao jogador o FOV e as sensibilidades.
  - `TextureOverrides` (`scripts/texture_overrides.gd`): aplica as regras e as escolhas de texturas sempre que o nível abre.
- **Nós principais em `main.tscn`:**
  - `Level/Apartment`, `Level/NPCs` (Mara e Citizens), `Level/Street` (Roads, Buildings, StreetLamps, MeridianOffice, StreetLife, Ads e Traffic)
  - `Player`, `Rain`, `RainSound`, `WindSound`, `LoopManager`, `PS2Filter`, `Cinematics`, `WorldEnvironment` (`environments/vesper_dusk.tres`)
- **Ato 2:**
  - Os níveis são construídos por `tools/act2_harbour.gd` e `tools/act2_seam.gd` (base comum em `tools/act2_lib.gd`). O jogador, a chuva, o filtro e o ambiente são copiados de `main.tscn`: se mudarem lá, corre outra vez os dois construtores. **Cuidado:** apagam o que tiver sido mexido à mão em `porto.tscn` e `fenda.tscn`.
  - `tools/act2_gate.gd` põe a entrada do metro na avenida (`Level/Street/Metro`, em (6.35, 0.15, 34)) e corre no fim do `pipeline.sh`.
  - Os 38 objetos estão em `scenes/props/act2/` (feitos por `tools/act2_props.gd`), as texturas em `textures/act2/` (`tools/act2_tex.py`; `signs_atlas.png` tem os 32 letreiros) e os sons em `audio/act2/` (`tools/act2_audio.py`).
  - Scripts em `scripts/act2/`: `act2_level.gd` faz de `LoopManager` (hora, ecrã preto, falas, viagens), `harbour_story.gd` e `seam_story.gd` conduzem a história, e há um por mecânica (`payphone`, `keypad`, `lift`, `drawer_wall`, `drawer_412`, `intake`, `reed`, `corridor`, `extra_doors`, `seam_door`, `live_wall`, `travel_door`).
  - O nome dos sítios e os teleportes do god mode de cada nível vêm dos metadados `places` e `spots` da cena. O god mode tem botões para saltar entre níveis.
  - `player.locked` prende o jogador (teclado do elevador, ficha, fim do ato); ao contrário de uma nota, o E não o solta.
- **Ato 3:**
  - Os níveis são construídos por `tools/act3_city.gd` e `tools/act3_root.gd` (também sobre `tools/act2_lib.gd`). **Cuidado:** apagam o que tiver sido mexido à mão em `cidade.tscn` e `raiz.tscn`.
  - Os 36 objetos estão em `scenes/props/act3/` (feitos por `tools/act3_props.gd`, que também cria os aspetos `outer_*.tres`), as texturas em `textures/act3/` (`tools/act3_tex.py`) e os sons em `audio/act3/` (`tools/act3_audio.py`).
  - Scripts em `scripts/act3/`: `act3_level.gd` (o ciclo 06:09-06:47, estende `act2_level.gd`), `city_story.gd` e `raiz_story.gd` (a história), `watcher.gd` (altifalantes que comentam o que o jogador faz, déjà-vu e imagem a falhar), `orders.gd` (as ordens que lhe mexem o corpo), `console.gd`, `terminal.gd`, `feed.gd` (o homem no ecrã), `aurel.gd`, `ending.gd`, `slab_door.gd` e `glide.gd`.
  - O que muda no mapa tem os metadados `from` e `until` (número de sincronizações) e está no grupo `a3_change`. Os cartazes estão em `a3_poster`, quem ganha a cara do Eli em `a3_eli` e as torres em `a3_closer`.
  - A ordem das pessoas está em `worker.gd`: `keep_order(1 a 3)` e `fall_in(posição, ângulo, palavra)`. Quem está no grupo `anchor` não obedece.
  - **Ordens ao corpo** (`orders.gd`, classe `BodyOrders`): 14, com os textos em `TEXTS` e uma função `_do_<nome>` por ordem: virar, parar, recuar, não parar, correr, olhar para trás, olhar para cima, fechar os olhos, levantar a mão, olhar para a câmara, reparar em quem está ao lado, repetir uma frase, ir mais devagar e trocar a frente com as costas.
    - A primeira é sempre virar; as outras saem baralhadas, sem repetir até passarem todas as que cabem no sítio. O ritmo está no `watcher.gd` (1 em cada 3 acontecimentos, de 30 a 44 s entre cada um).
    - A partir da 3.ª sincronização quem as dá é a voz do Eli, com as palavras da consola. Nenhuma o empurra para o portão da praça (é um final), nem começa a meio de uma conversa (`_speech_on`).
    - Usam `puppet` e `legs` do `player.gd` e `raise_hand()` do `player_body.gd`. No god mode, separador Tempo, há um botão para dar já uma.
  - `scripts/archive.gd` (classe `Archive`) guarda em `user://arquivo.cfg` os finais vistos e as 12 notas. O menu mostra a contagem. O nome de utilizador do PC só aparece no ecrã, não se guarda.
  - O filtro frio é `materials/ps2_filter_cold.tres`. O parâmetro `unease` do `ps2_post.gdshader` faz a imagem ondular e rasgar (0 nos Atos 1 e 2).
- **Objetos modulares:** cada prop é uma cena em `scenes/props/<categoria>/`. Os scripts `@tool` constroem a geometria em código, por exemplo:
  - `block.gd`, `fire_escape.gd`, `scripts/street/*` (billboard, mupi, bus_stop, street_tree, car, cat e birds)
  - `scripts/clocks/*` (relógio analógico e relógio digital, que mostram a hora do jogo via `GameClock`)
- **Personagens:** dois corpos low-poly gerados por `scripts/humanoid.gd`. O aspeto vem de um look em `characters/looks/*.tres`, que inclui `face_texture` para pôr uma foto real e `outfit` (casual, cartão ao pescoço, gravata ou fato).
  - Articulações: `HeadPivot`, `LegL/R` + `Knee`, `ArmL/R` + `Elbow` (+ `Hand`). Poses com `pose_leg()`, `reach()` (leva a mão a um ponto), `swing_arm()` e `walk_pose()`.
- **Funcionários do escritório:** 47, em `Level/Street/MeridianOffice/People` (cena `scenes/characters/office_worker.tscn`, script `scripts/office/worker.gd`).
  - Atividades: TYPE, MEETING, PRESENT, LOUNGE, COFFEE, CHAT, PHONE, READ, AUDIENCE, FILE, WALK. Quem tem o mesmo `talk_group` fala à vez.
  - As falas mudam no 2.º e no 3.º loop (`lines`, `lines_loop_2`, `lines_loop_3`). No 1.º loop dão uma olhadela ao jogador; a partir do 3.º não tiram os olhos dele.
  - Dentro do edifício só existe o piso do jogador; da rua só quem está perto dos vidros. Não fazem sombra (as luzes do escritório também não).
  - São colocados por `tools/office_people.gd` (lugares, looks e falas estão todos aí). A secretária `Workstation3` está vazia de propósito: é a do Eli.
- **Lojas da avenida (6):** café, farmácia, bar, lavandaria, tabacaria e relojoaria. Estão em `Level/Street/Buildings/<prédio>/Decor/Shop/Interior` (móveis, luzes, sons e `People`).
  - `tools/shops.gd` coloca tudo (móveis, pessoas e falas). Os móveis são cenas em `scenes/props/shops/`, feitas por `tools/shop_props.gd` (que usa `tools/prop_lib.gd`) com as texturas de `tools/shop_tex.py`. Os sons vêm de `tools/shop_audio.py` e os aspetos `town_*.tres` de `tools/town_looks.gd`.
  - São 28 pessoas, com o mesmo script dos funcionários (`worker.gd`, com `view_distance` > 0). Atividades novas: WIPE, SERVE, BROWSE (dá a volta: entra, mexe, paga, sai), CUE, SLEEP, LIE, MOP, FISH, REPAIR, FOLD e STAND.
  - `scripts/shops/interior.gd` esconde o interior e pára as pessoas quando o jogador está a mais de 30 m.
  - Na tabacaria há dois recortes da história: tempestade solar (`clipping_solar`) e primeiro caso no Bloco 14 (`clipping_first_case`).
- **Cinema (nó `Cinematics`, `scripts/fx/cinematics.gd`):** barras pretas ao acordar e nas conversas, plano mais fechado em quem fala, desfoque ao longe, levantar da cama e nome do sítio com a hora. Desliga-se em Definições > Gráficos > Modo cinematográfico.
  - A cor está em `shaders/ps2_post.gdshader`: sombras frias e luzes âmbar, halo nas luzes, dithering de 16 bits e aberração nos cantos.
  - Os candeeiros da rua têm um feixe de luz falso (`scripts/street/light_cone.gd`).
  - O plano fechado das conversas acaba logo que o jogador desvia o olhar mais de 35° ou se afasta mais de 3 m (`Conversation.engaged`).
- **Conversas com escolhas (`scripts/dialogue/`):**
  - `choice_book.gd` tem todas as falas: uma pergunta, duas ou três respostas e uma réplica curta. Para acrescentar ou mudar uma, é só editar aí; o cabeçalho explica o formato. A chave é `<who>/<nome do nó>`, por isso não se devem mudar os nomes das pessoas nas cenas sem mudar também o livro.
  - Têm conversa todas as pessoas das lojas, do escritório, das docas, do hospital e do interior da Cidade Exterior. Quem anda na rua só diz frases soltas ao calhas (`ChoiceBook.STREET`), sem ligação à história.
  - `conversation.gd` mostra as respostas (filho do HUD do jogador). O jogador não fica preso: ir-se embora ou desviar o olhar acaba a conversa e a pergunta volta mais tarde. Cada conversa responde-se uma vez por dia (ou por sincronização, no Ato 3). As cenas da história usam `await player.conversation.ask(alvo, fala, respostas)`.
  - Quase todas são só ilusão de controlo. As que pesam nos finais (o jogo nunca o diz):
    - **Mara** (`trust_mara`, soma-se nos três atos): se for negativo, no L1 ela não estende a mão e é preciso falar-lhe outra vez para poder ficar com ela.
    - **Dr. Reed** (`reed_wish`): quem pede para dormir é mandado para trás uma vez no portão da praça; quem pede para sair encontra uma ficha na cama 412 à primeira tentativa; quem pede para se lembrar chega mais depressa ao final O Observador.
    - **Aurel**: recusar a cadeira (`a3_refused`) mantém-na ocupada até o jogador voltar atrás.
- **Áudio:**
  - Os passos dependem da superfície: `audio/steps/step_<superfície>_<n>.wav`, com as superfícies pavement, road, wood, carpet e metal.
  - A porta range (`audio/door/door_creak.wav`).
  - O vento ambiente fica entre 5% e 30% na rua e calado dentro dos edifícios.
  - A chuva fica abafada dentro de casa.
  - Escritório (`audio/office/`): teclados, vozes indistintas de quem tem a palavra e um telefone que toca sempre às mesmas horas e ninguém atende.
- **Ferramentas de construção (`tools/`):**
  - `pipeline.sh` regenera `main.tscn` a partir de `main_base_city.tscn.txt` e corre `city.gd`, `office.gd`, `world_extra.gd`, `office_people.gd`, `shops.gd` e `act2_gate.gd`. **Cuidado:** apaga o que tiver sido mexido à mão em `main.tscn` e não esteja nesses scripts.
  - `office_props*.gd` geram os props, modelos e materiais do escritório.
  - `office_looks.gd` cria os looks `office_*.tres` e `office_audio.py` os sons de `audio/office/`.
  - `*.py` geram texturas: posters, anúncios, slides, mostradores de relógio e o fundo do menu.
  - `tools/tests/` tem testes headless (`godot --headless --path . --script tools/tests/test_x.gd`).
  - `tools/` e `Planning and Brainstorm/` têm `.gdignore`: o editor não os importa e não entram na exportação (os testes continuam a correr com `--script`).
  - `test_act2.gd` joga o Ato 2 a andar e a carregar em E: `-- gate`, `porto`, `hospital`, `fenda` ou `cadeira`, com `--fixed-fps 60`.
  - `test_act3.gd` faz o mesmo no Ato 3: `-- turno`, `caminho`, `ordem`, `corpo`, `raiz`, `ficar`, `fins1`, `fins2` ou `segredo`.

### Texturas: seletor e regras
- **Seletor (god mode, F9):** `scripts/dev/texture_picker.gd`. Aponta para qualquer malha (não precisa de colisão) e abre um painel com 4 separadores:
  - **Texturas:** miniaturas quadradas de `textures/biblioteca/` (a pasta onde o Tyrone põe imagens à mão; aceita subpastas e ficheiros ainda não importados), de todas as texturas do jogo, de cada pasta e dos materiais `.tres`. Passar o rato pré-visualiza, clicar escolhe. "Recarregar" volta a ler a pasta. Os mapas `_normal`, `_roughness` e `_ao` ao lado de uma textura são usados sozinhos.
  - **Ajustes:** cor, brilho, rugosidade, metálico, especular, relevo, escala e deslocamento UV, triplanar, emissão, opacidade, ignorar luzes, sombra, dois lados e pixelizado.
  - **Luz:** muda as luzes a menos de 12 m (e o sol): cor, energia, alcance, sombras, ligada. "Acrescentar luz aqui" cria uma luz nova.
  - **Regras:** liga e desliga as regras (só na sessão), recarrega os ficheiros e transforma a escolha atual numa regra.
  - "Aplicar a": só esta superfície, o objeto inteiro, tudo com o mesmo material ou tudo com a mesma textura. Há também copiar/colar aspeto e repor original. Clique esquerdo no mundo escolhe outro objeto.
- **Ficheiros (texto, em `data/`):**
  - `data/texturas_escolhidas.txt`: o que se escolhe com o F9 (o jogo reescreve-o).
  - `data/regras_texturas.txt`: regras à mão para o mapa inteiro, com filtros `material:`, `textura:`, `nome:`, `no:`, `zona:`, `altura:`, `grupo:`, `tudo` e `!`. O cabeçalho explica o formato; os exemplos estão desligados.
  - Não mexem em `main.tscn`, por isso sobrevivem ao `pipeline.sh`. As escolhas ganham às regras. O preset de exportação inclui `data/*.txt`.
- **Teste:** `tools/tests/test_texture_picker.gd`.

### Coordenadas úteis (mundo)
- **Porto (`porto.tscn`):** a Rua do Cais vai de z = -65 a 65 em x ∈ [-7, 7], as docas ficam em x > 8, o Armazém 14 em x ∈ [9, 23] e z ∈ [38, 60], o hospital em x ∈ [-31.2, -7.2] e z ∈ [-6, 22] e a morgue por baixo, em y = -30.
- **A Fenda (`fenda.tscn`):** estação em z = 100, corredor em z = -100, quarto nas coordenadas do Ato 1, sala do E-0 em x = 200 e sala de controlo em x = 300.
- **Cidade Exterior (`cidade.tscn`):** a estação fica em x ∈ [-22, 22] e z ∈ [-32, 0] (sala de observação, gabinete do Aurel e Ledger a norte do corredor de z = -17 a -14; dormitório, átrio e refeitório a sul). A praça vai de z = 0 a 70, com a parte de baixo em y = -1.2 e o portão em z = 68.
- **L1 (`raiz.tscn`):** a rua vai de z = 8 a -64.
- **Avenida principal:**
  - A estrada fica em x ∈ [-4, 4] e z ∈ [-84, 84], com a superfície em y = 0.
  - Os passeios ficam em |x| de 4 a 7, com y = 0.15. As fachadas estão em |x| = 7.
- **Ruas transversais:**
  - Ficam centradas em z = ±42 (de 38 a 46) e vão de x = -64 a 64.
  - Os carros circulam pela direita: as faixas da avenida estão em x = ±2 e as das transversais em z = ±40 e ±44. São 5 carros (definidos em `tools/world_extra.gd`), cada um com um som de motor em loop (`audio/car/car_engine_loop.wav`, `engine_db` -7 dB, ouve-se até 50 m).
- **Escritório da Meridian (`MeridianOffice`):**
  - Está em (7, 0.15, 11.5), com rotação y = -90°. O mundo corresponde a (7 - z_local, 0.15 + y_local, 11.5 + x_local).
  - Tem 3 pisos de 3.4 m.
  - **R/C:** receção, open space, gabinete do supervisor e reuniões.
  - **1.º andar:** lounge, copa ("COPA") e WCs.
  - **2.º andar:** salas 2A e 2B e o auditório.
  - A escada fica em x local ∈ [-8.5, -5.2] e z local ∈ [-11.4, -16].
- **Prédio do Eli:** a porta da rua está em (-7.1, 0.15, 7.98) (`Level/Apartment/Structure/Door`) e a janela do quarto em z = 4.2. O `world_extra.gd` reserva as duas para nenhum mupi, árvore ou paragem ficar à frente.
- **Cadeiras:** quem se senta olha para -Z local e o encosto fica em +Z. Com yaw θ, a cadeira fica virada para (-sin θ, -cos θ).

## Registo de alterações
Formato: `data · commit · o que mudou`. A entrada mais recente fica no fim.

### 2026-12-20
- `8b8ccf3`: commit inicial com os documentos de planeamento e as referências visuais.
- `b5a6a47` … `cab42c0`: base Godot 4.8 com o apartamento e a rua de Vesper, o loop das 06:47, objetos modulares e o preset de exportação para Windows.
- `7e52d92`: o jogador sobe degraus baixos, como os passeios.
- `8b22efa`, `cadbba0`: fachada Facade022B e calçada PavingStones119, fachada sem brilho branco e texturas a 1024 px.
- `848042d`: mapa maior, textura de estrada (Road009C) e transeuntes.
- `3b05b27`: quarto do Eli com parquet (WoodFloor070) e paredes de madeira descascada.
- `da4bece`: personagens PS2 (homem e mulher) com caras trocáveis, render a 1080p e tecla F11.
- `c247857`: quarto redecorado com o pack de props retro e a cama nova.
- `84b7b7b`, `90e1a5b`: a porta do quarto abre com E e tem textura nas duas faces; a chuva fica abafada dentro de casa.
- `32d5468`, `6f2dd8a`: candeeiro de teto, teto com PaintedPlaster010 e estática do rádio mais baixa.
- `141ddef`, `1de2b6a`: ecrã inteiro no arranque, janelas e portas nos prédios, os NPCs olham para o jogador e a chuva fica mais baixa.
- `3286e44`, `2622483`: tijolo mixed e stacked aleatório e candeeiros de rua arqueados.
- `48fecde` … `601f9f1`:
  - Prédios variados, garagens, becos com escadas de incêndio e contentores verdes.
  - Lojas com néon e logótipo próprio, incluindo a cruz da farmácia.
  - Câmaras de vigilância que seguem o Eli.
- `7a0aeb2`: escadas de incêndio refeitas.
- `0d850de`: a nota na secretária passa a ser um caderno de espiral escrito à mão.
- `4734097`: menos chuva e cruz da farmácia presa à parede.
- `b48eca3`:
  - Corpo do Eli e passos que dependem da superfície.
  - A câmara abana ao andar.
  - Estrada mais molhada, portas de madeira em tons alternados e limites nas escadas de incêndio.
- `5ac3a97`: escritório da Meridian Records com receção, open space, gabinete do supervisor e reuniões.
- `a2ce9b8`, `2b9beac`:
  - O escritório passa a ter 3 pisos: lounge, copa, WCs, salas 2A e 2B e um auditório com projetor e slides.
  - Todos os relógios mostram a hora real do jogo.
  - Sons novos: passos gravados, porta a ranger e vento ambiente em loop.
  - Árvores, pássaros, gatos, vasos nas escadas de incêndio e publicidade: billboards com luzes, mupis, paragens de autocarro e cartazes nos becos.
- `6b703f8`:
  - Carros low-poly (sedan, hatch e carrinha) em 6 faixas, que param para o jogador e nos cruzamentos.
  - Cadeiras viradas para a mesa e encostos inclinados para trás.
  - Mesas afastadas da porta do WC no 1.º andar.
  - Mupis e paragens fora das portas.
  - Todos os vidros com a textura de gotas de água.
- `c947811`: ferramenta god mode (F1) com tempo, voo, teleporte e notas com marcadores e capturas.
- `b0292da`: menu inicial, zoom x2 com a roda do rato e suporte para comando Xbox e 8BitDo.
- `13a79c2`: menu inicial minimalista no estilo do cartaz "Esqueceu-se de alguém?" (creme, preto e vermelho), com o vento a 5%.
- `d5d7bc2`:
  - Criado este `CONTEXT.md`, com um `CLAUDE.md` que o importa.
  - A cidade base, `city.gd` e os testes passam a estar em `tools/`, e o `pipeline.sh` funciona a partir do repositório.
- `0a85299`:
  - Menu de definições e pausa (Esc ou Start), guardado entre sessões.
  - **Áudio:** volume geral, ambiente e efeitos.
  - **Gráficos:** ecrã inteiro, resolução 3D, VSync, limite de FPS, sombras, anti-aliasing, nevoeiro volumétrico, filtro PS2, brilho e campo de visão.
  - **Controlos:** sensibilidade do rato e do comando e inverter o eixo Y.
  - O menu inicial ganha o botão Definições.
- `f42a6b2`:
  - Os slides claros do auditório ficaram legíveis: o ecrã está abaixo do limiar do bloom, não leva nevoeiro e os slides escuros recebem mais brilho (`scripts/slideshow.gd`).
  - Há menos carros: passam de 12 para 5.
  - Os carros têm um som de motor suave, que sobe de tom com a velocidade e vai para o bus Efeitos.
  - O nevoeiro está a 10%. Agora vêem-se mais longe as pontas das ruas.
- `18e951b`:
  - O som dos motores está mais alto (-7 dB em vez de -16 dB) e ouve-se de mais longe.
  - O mupi que estava à frente da porta do prédio do Eli passou para a esquina, longe da porta e da janela do quarto.

- `6ca999c`:
  - Seletor de texturas no god mode (F9): miniaturas da pasta `textures/biblioteca/` e das texturas do jogo, pré-visualização ao passar o rato, ajustes de cor, brilho, rugosidade, UV, emissão e opacidade, e edição das luzes perto.
  - Ficheiro de regras `data/regras_texturas.txt` aplicado ao mapa inteiro pelo autoload `TextureOverrides`. As escolhas ficam em `data/texturas_escolhidas.txt`.

### 2026-12-21
- `4f3b1f7` (otimização e limpeza):
  - Caderno da secretária simplificado: 294 mil → 37 mil triângulos e 13 MB → 0,7 MB, sem diferença visível.
  - A chuva já não projeta sombras (obrigava as sombras dos candeeiros a redesenhar todos os frames).
  - Candeeiros de rua e luzes do quarto desvanecem ao longe (luz a partir de 40-45 m, sombras a partir de 20-22 m).
  - Resultado nas capturas de teste: menos 57% de triângulos por frame na avenida e menos 80% no quarto.
  - Apagados ficheiros sem uso: 10 materiais antigos, 7 texturas antigas (asphalt, door, sheet, wallpaper, pavement, plaster, window_night), modelos-fonte `bed.glb`, `PS1RoomAssets.glb` e `SM_Trash.fbx`, as malhas `wall_clock.res` e `trash_b.res`, as cenas `wardrobe.tscn` e `neon_sign.tscn`, o teste `test_step_dbg.gd` e duas funções mortas (`_eff` no seletor e `find_node_by_id` nas regras de texturas).
  - A exportação deixa de incluir `tools/`.

### 2026-12-24
- `3e775ac`:
  - 47 funcionários no escritório da Meridian, nos 3 pisos: ao computador, na receção, em reuniões, no lounge, na copa, no auditório, ao telefone, no arquivo e a andar com pastas. O Supervisor Aurel está no gabinete. Todos falam com E e as falas mudam com os loops.
  - Corpo das personagens com joelhos, cotovelos e cabeça que roda. Corrigidas as faces viradas para dentro nos braços, pernas e cabelo, e a pele que furava o cabelo (vale também para os transeuntes e a Mara).
  - Sons do escritório: teclados, vozes ao longe e telefone.
  - Aspeto mais cinematográfico: nova cor e dithering no filtro PS2, feixes de luz nos candeeiros, SSAO, desfoque ao longe, barras, plano fechado nas conversas, acordar na cama, câmara que respira e títulos dos sítios. Nova opção "Modo cinematográfico" nas definições.
  - `Rain` com `cast_shadow = 0` passou para a cidade base (vinha da pasta do PC).
  - Novo teste `tools/tests/test_workers.gd`.

### 2026-12-24
- PR 2 (otimização e limpeza) atualizado com o `main` (trabalhadores do escritório e aspeto cinematográfico). O `textures/wood_floor.png` volta a ficar no jogo, porque a escolha F9 da mesa de cabeceira do quarto o usa.
- `073634c`:
  - As 6 lojas da avenida têm mobília, luz própria, sons e 28 pessoas: barman e clientes ao balcão, bilhar, farmacêutico a aviar, clientes que entram, compram e saem, roupa a lavar, relojoeiro à bancada. Todos falam com E e as falas mudam no 2.º e no 3.º loop.
  - 49 móveis novos em `scenes/props/shops/`, roupa nova nas personagens (avental, bata, colete refletor e bata de doente) e nomes das lojas nos títulos e no teleporte do god mode.
  - A chuva fica abafada dentro das lojas e as gotas já não furam o teto delas.
  - Novo teste `tools/tests/test_shops.gd`.
- `d9eb194`:
  - **Ato 2 jogável do princípio ao fim:** porto com docas, navio, grua, contentores e armazém, Hospital Central com receção, enfermaria, gabinete, sala de calma e morgue, e A Fenda (metro inundado, corredor, quarto com portas a mais, E-0 e sala de controlo).
  - 38 objetos, 11 texturas, 10 sons e 30 pessoas novas no porto e no hospital.
  - Entrada do metro na avenida do Ato 1 e botão "ATO 2" no menu inicial. "Começar" passa a limpar a partida anterior.
  - Novo teste `tools/tests/test_act2.gd`.

### 2026-12-25
- `0c43b80`:
  - **Ato 3 jogável do princípio ao fim:** a Cidade Exterior (sala de observação, gabinete do Aurel, Ledger, dormitório, átrio, refeitório e praça), o L1 e os 7 finais. Cerca de 80 pessoas ocupadas, 36 objetos, 10 texturas e 12 sons novos.
  - A cidade fica mais arrumada a cada 06:47 e o mapa muda. Há altifalantes que comentam o que o jogador faz, ordens que lhe mexem o corpo, déjà-vus e a imagem a falhar.
  - O Ato 2 acaba agora na Cidade Exterior em vez do menu, e as pessoas do porto partilham 4 ritmos.
  - Menu com o botão ATO 3 e a contagem de finais e notas. O god mode salta para os dois níveis novos.
  - Novo teste `tools/tests/test_act3.gd`.
- `662d3a3`: na 3.ª sincronização, os operadores que andavam entre o átrio e a praça também entram na formatura (36 pessoas iguais, simétrica).
- `49952d7`: mais maneiras de o Eli ser controlado no Ato 3: as ordens ao corpo passam de 1 para 14, com a mesma frequência, e no fim é a voz dele que as dá. Botão no god mode e parte `corpo` no `test_act3.gd`.
- `727372c`: os dias do Ato 1 passam de 5 para 10 minutos reais (`day_length` em `scripts/loop_manager.gd`). Os relógios andam ao mesmo ritmo e o dia acaba às 08:47 em vez das 07:47. O ciclo do Ato 3 não mudou.

- `d8c4305`:
  - A câmara das conversas volta à vista normal assim que se desvia o olhar da pessoa ou se sai de perto.
  - Cerca de 160 conversas curtas com duas ou três respostas à escolha; algumas pessoas lembram-se no dia seguinte do que se respondeu. Quem anda na rua passa a dizer frases soltas ao calhas.
  - As respostas à Mara, ao Dr. Reed e ao Aurel pesam nos finais, sem fechar nenhum.
  - Novo teste `tools/tests/test_choices.gd` (`-- camara`, `livro`, `mara` ou `efeitos`).

## Pendentes e ideias
- O Tyrone vai enviar texturas para as secretárias do escritório.
- Faltam as fotos reais para as caras das personagens.
- Há ~5000 draw calls na avenida (mais de 1000 malhas separadas). Juntar janelas e props repetidos em MultiMesh ou malhas únicas seria a próxima otimização grande.
- Os Atos 2 e 3 foram testados sem placa gráfica: falta ver os FPS e ouvir os volumes no PC do Tyrone.
- Ainda não houve teste com um comando físico. Falta confirmar os botões no PC do Tyrone.
