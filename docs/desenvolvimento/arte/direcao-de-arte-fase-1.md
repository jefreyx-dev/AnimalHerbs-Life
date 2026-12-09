# Direção de arte — Fase 1

> **Referência master:** `referencias/biblia-de-arte-mmorpg-multi-escala.html` — resumo em `biblia-de-arte-resumo.md`. Define **low-poly facetado, flat shading e cel-shading com sombra colorida**.
>
> **Divergência em aberto:** os princípios de pixel art abaixo são anteriores à bíblia e ainda não foram reconciliados (D011). Não produzir textura/malha nova antes de resolver.

- **Status:** em revisão
- **Fonte:** alinhado com o humano em 2026-12-06; bíblia adicionada em 2026-12-09
- **Usado por:** `agentes/personagem`, `agentes/ui`, `agentes/prototipo`

## Princípios de pixel art (em revisão — ver D011)

- **Pixel art de alta densidade** — muitos pixels por elemento, silhueta legível. Nada de sprite 16×16 esticado.
- **Pouco ruído** — áreas chapadas, transições limpas, sem textura granulada aleatória.
- **Sem dithering** — proibido xadrez de transição. Alpha limpo ou gradiente em bandas definidas.
- **UI minimalista** — hierarquia por espaço e tipografia, não por ornamento. Pouca moldura, pouca cor.

## Consequências técnicas no Godot

- Filtro **nearest** em toda textura de UI e de personagem.
- Escala inteira (1×, 2×, 4×) para não borrar pixel.
- **MSAA não serve para pixel art** — é o primeiro candidato a sair no plano de render.
- Se a textura for pixel art em modelo 3D: sem mipmap agressivo e cuidado com anisotropia.

## Personagem

- Humano sobrevivente de **naufrágio**: tecido rasgado e molhado, corda, algas, botas gastas, pele marcada. Sem armadura limpa.
- Base em **A-pose** (`human_apose` no forge2D), pensada para um único personagem
  com características físicas customizáveis.
- **Placeholder atual:** corpo Superhero do Universal Base Characters (Quaternius),
  65 ossos e UAL. A textura realista é provisória; quando o `human_apose` chegar,
  troca-se a malha/textura mantendo o esqueleto.
- **Cel shading no player (2026-12-09):** `assets/shaders/player_toon.gdshader`
  aplica flat shading, bandas duras, sombra colorida, rim e contorno no corpo,
  cabelo e espada. A malha continua a do Quaternius; a textura pintada e o
  cabelo procedural são provisórios (a bíblia pede blocos de cor e malha facetada).
- Paleta sugerida (a confirmar): terra, ferrugem, verde-mar, baixa saturação.

## UI

- Painéis **9-slice**, slots quadrados, barras finas, ícones de **64×64** (32 px no inventário).
- Nada de `StyleBoxFlat` ou cor hardcoded no Godot (D005).
- Estados obrigatórios por elemento: normal, hover, selecionado, desabilitado.
- Spec fechada, paleta, margens e medidas: `docs/desenvolvimento/arte/ui-spec.md`.

## Referências

- **Bíblia de Arte (master):** `docs/desenvolvimento/arte/referencias/biblia-de-arte-mmorpg-multi-escala.html`
- Ícones/UI: `C:\Users\User\Desktop\Projeto Game AI\AnimalsHerblife\game_icons\ui` (kit entregue em 2026-12-06)
- Personagem: `C:\Users\User\Desktop\Projeto Game AI\AnimalsHerblife\human_apose` (em criação)
- GDD: `C:\Users\User\Desktop\Projeto Game AI\GDD - Fase 1 As 9 Raças (v4).docx`
- Kits já na máquina: Universal Animation Library, Universal Base Characters, Kenney Skyboxes.
