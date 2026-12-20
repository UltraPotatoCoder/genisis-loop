# Genisis Loop

Terror psicológico em primeira pessoa, feito em Godot 4.8. Este repositório contém o MVP do Ato 1 (Vesper).

## Como abrir
1. Abre o Godot 4.8 e escolhe **Import**.
2. Seleciona o ficheiro `project.godot` nesta pasta.
3. Carrega em **F5** para jogar.

## Controlos
- **WASD**: andar · **Shift**: correr · **Rato**: olhar
- **E**: interagir · **Esc**: soltar o rato (clica para voltar)

## Estrutura
O jogo é modular: cada objeto é uma cena própria que podes abrir, editar e reutilizar. Uma alteração na cena do objeto (por exemplo `street_lamp.tscn`) muda todas as cópias no mapa.

- `scenes/main.tscn`: o nível de Vesper, que junta tudo
- `scenes/player.tscn`: o jogador e o HUD
- `scenes/characters/`: personagens (`mara.tscn`, `citizen.tscn` para os transeuntes)
- `scenes/props/furniture/`: cama, mesa de cabeceira com despertador, secretária, rádio, cadeira, roupeiro, candeeiros, tapete
- `scenes/props/street/`: candeeiro de rua e `block.tscn`, o bloco usado para prédios, estradas e quarteirões
- `scenes/props/interactive/`: nota legível e o pombo
- `scenes/fx/ps2_filter.tscn`: o filtro PS2 amarelado (põe numa cena qualquer para ter o mesmo look)
- `materials/`: materiais partilhados (`.tres`); mudar um material muda todos os objetos que o usam
- `environments/vesper_dusk.tres`: nevoeiro, luz ambiente e bloom de Vesper
- `textures/`, `audio/`: texturas e sons
- `scripts/`: código GDScript (`loop_manager.gd` controla o loop das 06:47, `game_state.gd` guarda as flags)
- `Planning and Brainstorm/`: documentos de história, lore e referências visuais

### Reutilizar objetos
- Prédios, estradas e passeios são instâncias de `block.tscn`: muda `size` e `material` no Inspector e a malha e a colisão atualizam sozinhas.
- Os transeuntes (`citizen.tscn`) andam entre `point_a` e `point_b`; podes mudar cores, velocidade e frases no Inspector. Repetem o mesmo percurso em cada loop.
- Arrasta uma cena de `scenes/props/` para o nível no editor para criar outra cópia.
- A nota (`note.tscn`) tem `text`, `flag` e `prompt` no Inspector: cada cópia pode ter um texto diferente.
- Para um objeto novo interativo, herda de `scripts/interactable.gd` e implementa `interact(player)`.

## O loop do Ato 1
- O dia começa às 06:47: despertador, boletim do rádio e chuva que se repete a cada 38 segundos (com o mesmo trovão).
- Dormir na cama ou esperar 5 minutos reinicia o dia.
- A Mara repete a mesma frase, mas lembra-se de mais a cada loop; no 3.º loop dá-te uma nota.
- A partir do 2.º loop aparece um papel colado num candeeiro da rua.
- O pombo morto pode ser apanhado (fica guardado na flag `took_pigeon`).

## Estilo visual
PS2 do início dos anos 2000: low poly com texturas detalhadas, nevoeiro denso, luz quente de candeeiros e filtro amarelado. O jogo renderiza a 720p e as texturas são de 1024 px.
