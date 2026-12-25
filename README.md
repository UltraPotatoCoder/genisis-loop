# Genisis Loop

Terror psicológico em primeira pessoa, feito em Godot 4.8. Este repositório contém o MVP do Ato 1 (Vesper).

## Como abrir
1. Abre o Godot 4.8 e escolhe **Import**.
2. Seleciona o ficheiro `project.godot` nesta pasta.
3. Carrega em **F5** para jogar.

## Controlos
- **WASD**: andar · **Shift**: correr · **Rato**: olhar
- **E**: interagir · **Esc** / **Start**: menu de definições e pausa · **F11**: alterna entre ecrã inteiro e janela
- **Clique na roda do rato (manter)**: zoom x2
- **Comando** (Xbox, 8BitDo, etc.): stick esquerdo anda · stick direito olha · **A** interage · **B** fecha · **L3/LB** corre · **LT** zoom

O jogo abre no menu inicial (`scenes/menu/main_menu.tscn`): Começar, Definições ou Sair.

### God mode (só ao testar a partir do editor / builds de debug)
- **F1** painel (tempo, teleporte, notas, mundo) · **F2** voar · **F3** parar o tempo · **F4** info no ecrã
- **F5** nota com marcador e captura (fica em `dev_notes/notes.json`) · **F6** teleportar para onde olhas · **F7** voltar · **F8** marcadores
- Com o painel aberto, clique direito no mundo teleporta para esse ponto.

## Estrutura
O contexto completo e o registo de alterações estão em `CONTEXT.md`.

O jogo é modular: cada objeto é uma cena própria que podes abrir, editar e reutilizar. Uma alteração na cena do objeto (por exemplo `street_lamp.tscn`) muda todas as cópias no mapa.

- `scenes/main.tscn`: o nível de Vesper, que junta tudo
- `scenes/player.tscn`: o jogador e o HUD
- `scenes/characters/`: personagens (`eli.tscn`, `mara.tscn`, `citizen.tscn` para os transeuntes)
- `characters/looks/`: o visual de cada personagem (roupa, cabelo, cara), um ficheiro `.tres` por look
- `scenes/props/furniture/`: cama, mesa de cabeceira com despertador, secretária, rádio, cadeira, roupeiro, candeeiros, tapete
- `scenes/props/room/`: props do quarto do Eli (TV CRT, móvel, consola, comandos, guitarra, amplificador, posters, relógio, livros, lata, roupeiro, porta), feitos a partir do pack `models/room_props/`
- `scenes/props/street/`: candeeiro de rua, janelas (normal, alta, larga; escura e acesa), porta, garagem, montra de loja (`shop_front`), letreiros de néon (`neon/`, um por loja), câmara de vigilância (`security_camera`, segue o Eli quando se aproxima), escada de incêndio (`fire_escape`, muda `levels`), contentor, depósito de água e `block.tscn`
- Cada prédio tem um nó `Decor` com as peças da fachada; as lojas têm `Decor/Shop/Interior` vazio para pores o recheio, o bloco usado para prédios, estradas e quarteirões
- `scenes/props/interactive/`: nota legível e o pombo
- `scenes/fx/ps2_filter.tscn`: o filtro PS2 amarelado (põe numa cena qualquer para ter o mesmo look)
- `models/`: modelos importados (`.glb`); `models/room_props/meshes/` tem a malha de cada prop já à escala
- `materials/`: materiais partilhados (`.tres`); mudar um material muda todos os objetos que o usam
- `environments/vesper_dusk.tres`: nevoeiro, luz ambiente e bloom de Vesper
- `textures/`, `audio/`: texturas e sons
- `scripts/`: código GDScript (`loop_manager.gd` controla o loop das 06:47, `game_state.gd` guarda as flags)
- `Planning and Brainstorm/`: documentos de história, lore e referências visuais

### Reutilizar objetos
- Prédios, estradas e passeios são instâncias de `block.tscn`: muda `size` e `material` no Inspector e a malha e a colisão atualizam sozinhas.
- Os transeuntes (`citizen.tscn`) andam entre `point_a` e `point_b`; podes mudar o `look`, a velocidade e as frases no Inspector. Repetem o mesmo percurso em cada loop.
- Arrasta uma cena de `scenes/props/` para o nível no editor para criar outra cópia.
- A nota (`note.tscn`) tem `text`, `flag` e `prompt` no Inspector: cada cópia pode ter um texto diferente.
- Para um objeto novo interativo, herda de `scripts/interactable.gd` e implementa `interact(player)`.

## Personagens
Há dois corpos low-poly (homem e mulher), gerados por `scripts/humanoid.gd`. O que muda entre personagens é só o **look**, um ficheiro em `characters/looks/` com:
- `body_type` (homem/mulher) e `height`
- `face_texture`: a imagem da cara
- `skin_color`, `hair` e `hair_color`
- `top_texture`/`top_color`, `long_sleeves`, `bottom` (calças ou saia), `bottom_texture`/`bottom_color`, `legwear_color` e `shoe_color`

Vários NPCs podem usar o mesmo look: muda o look e mudam todos.

### Pôr uma cara nova
As caras estão em `textures/faces/` (32x32, com poucas cores) e saem de fotografias guardadas em `textures/new/faces/`, que não vão para o repositório.
1. Põe a foto em `textures/new/faces/` (de frente) e acrescenta em `FACES`, no `tools/faces_tex.py`, os pontos dos olhos, da testa e do queixo. Corre `python3 tools/faces_tex.py`.
2. Em `tools/face_book.gd` diz que looks usam essa cara e corre `tools/faces.gd`. A cor da pele do corpo é tirada da própria foto.

A `man_3` é só do Eli e a `girl_2` só da Mara, para se reconhecerem quando a cidade inteira fica com a cara do Eli.

## O loop do Ato 1
- O dia começa às 06:47: despertador, boletim do rádio e chuva que se repete a cada 38 segundos (com o mesmo trovão).
- Dormir na cama ou esperar 5 minutos reinicia o dia.
- A Mara repete a mesma frase, mas lembra-se de mais a cada loop; no 3.º loop dá-te uma nota.
- A partir do 2.º loop aparece um papel colado num candeeiro da rua.
- O pombo morto pode ser apanhado (fica guardado na flag `took_pigeon`).

## Estilo visual
PS2 do início dos anos 2000: low poly com texturas detalhadas, nevoeiro denso, luz quente de candeeiros e filtro amarelado. O jogo abre em ecrã inteiro (F11 muda para janela 1920×1080; o HUD escala com a janela) e as texturas são de 1024 px.
