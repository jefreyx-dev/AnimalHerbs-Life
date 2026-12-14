# Handoff — personagem

_Atualizado: 2026-12-14 (sessão 2)_

## Estado atual

O herói é o **arqueiro Mixamo** (65 ossos) com **cabeça 2D em 4 vistas e 5
expressões** (neutra, ataque, corrida, dano, morte), **arco recurvo e aljava
procedurais** e altura normalizada em **1,78 m**. A espada provisória saiu. O
`Player.gd` toca `Interact` (0,6 s) ao interagir e `Death01` + renascimento
quando o HP zera. Hitboxes de depuração agora começam desligados (F3 liga).
Testes verdes: `test_player_visual`, `test_character_creation`,
`test_player_states`, `calibrate_locomotion`. Previews em `docs/personagens/`.

## Última sessão

- **Bug do teste do humano:** os PNGs `archer_texture_pbr_*.png` extraídos pelo
  importador do GLB foram apagados por engano na sessão 1; o corpo carregava
  sem textura. Restaurados reimportando o GLB (apagar `archer.glb.import` e
  rodar `--import` recria os três PNGs). Eles precisam ficar versionados.
- **Escala:** `TARGET_HEIGHT = 1.78` no `PlayerVisual.setup`; cabeça, arco,
  aljava e velocidade natural dos clipes (Walk 0,99 / Sprint 3,44 / Crouch
  0,80 m/s) escalam junto.
- **Arco:** `scripts/WeaponBuilder.gd` (limbos por sweep de Catmull-Rom, punho,
  corda, pontas douradas) preso ao `mixamorig_RightHand`; aljava com 3 flechas
  atrás do Spine2. `BOW_ROTATION = (0,0,90)`, `BOW_POSITION.y = 0.075`.
- **Expressões:** `tools/build_head_atlas.py` reescrito; atlas 1520×1800
  (4 vistas × 5 linhas) composto por registro de máscara de pele do queixo.
- **Interact/Death:** edições pequenas em `Player.gd` (`death_timer`,
  `interact_timer`, `_die`, `_respawn`).
- Commit: `2a5a8e2` (sessão 1) e o commit desta sessão: _(preencher)_.

## Próximo passo

1. Combate a distância de verdade: flecha, mira e recarga; hoje o ataque é uma
   bordoada com o arco usando o hitbox corpo a corpo do `Sword_Attack`.
2. Ligar `Idle_2hand` / `Charged_Spinning_Attack` quando o combate pedir.
3. Reavaliar o respawn fixo em (0, 0.5, 4) — criar ponto por zona.
4. Câmera/HUD: o herói fica no centro inferior, com as pernas atrás da hotbar
   em 1280×720; quem mexe na câmera (MainWorld, trabalho concorrente) pode
   subir o alvo do olhar.
5. Tecido em giro/duas mãos: melhorou com `fix_back_cloth`, mas conferir de
   novo se aqueles clipes entrarem no gameplay.

## Bloqueios e dúvidas

- `scripts/Player.gd`, `MainWorld.gd`, `project.godot`, `HUD.gd`, mobs e
  `Dungeon*` têm trabalho concorrente não commitado. Nesta sessão o
  `Player.gd` foi commitado **só com os hunks do personagem** (via
  `git update-index`); os hunks de lock-on/câmera continuam no working tree
  como modificação local.

## Onde parei

Plano ativo: `docs/planos/em-execucao/2026-12-14-personagem-arqueiro-cabeca-2d.md`
(passos 1–14 concluídos; só o deslize de pés segue aberto). Decisões: D013
(arqueiro + cabeça 2D) e D014 (arco, expressões, escala, morte/interação).

## Pendências de repositório

- Não commitar os arquivos do trabalho concorrente listados acima.
- `tools/blender/__pycache__` e `autoshot.flag` não versionar.
