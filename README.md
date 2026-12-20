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
- `scenes/`: cenas do jogo (`main.tscn` é a cena inicial, `player.tscn` o jogador)
- `scripts/`: código GDScript
- `shaders/`: o filtro PS2 amarelado (`ps2_post.gdshader`)
- `Planning and Brainstorm/`: documentos de história, lore e referências visuais

## Estilo visual
PS2 do início dos anos 2000: low poly com texturas detalhadas, nevoeiro denso, luz quente de candeeiros e filtro amarelado. O render 3D corre a metade da resolução para dar o aspeto da época.
