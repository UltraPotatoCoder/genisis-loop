# Genisis Loop: direção de arte (MVP Ato 1)

Estilo escolhido: nevoeiro amarelado clássico, com o aspeto da PS2 (era 2001-2006).
Referências: `References/` (quarto vitoriano, mãos com comando, personagens, cidade ao entardecer).

## Geometria
- Low poly com silhuetas legíveis: 300-1500 triângulos por prop, 3000-6000 por personagem.
- Arestas facetadas visíveis em objetos redondos (candeeiros, garrafas, mãos).
- Sem vertex wobble nem pixelização tipo PS1.

## Texturas
- Fotográficas e "pintadas", com muito detalhe impresso na textura (padrões de tapete, papel de parede, xadrez das roupas, sujidade).
- 256-512 px por objeto, filtragem bilinear (não nearest).
- Iluminação parcialmente "pintada" nas texturas; sem normal maps no MVP.

## Luz e cor
- Luz quente e pontual (candeeiros, postes) contra sombras frias.
- Cores saturadas mas sujas; filtro amarelo/sépia por cima de tudo em Vesper.
- Céu de fim de tarde/noite com névoa rosada-amarela na distância.

## Pós-processamento (Godot 4)
- Resolução interna ~640x480, ampliada para o ecrã.
- Nevoeiro volumétrico denso (distância visível 30-60 m nas ruas).
- Color grading amarelado, leve bloom nas luzes, grão de filme subtil, sem scanlines.
