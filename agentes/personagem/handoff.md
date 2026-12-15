# Handoff — personagem

_Atualizado: 2026-12-14 (sessão 4, elenco de três heróis)_

## Estado atual

O jogo tem **três heróis selecionáveis** na criação de personagem, todos com o
rig Mixamo de 65 ossos:

| id | herói | arma | combo | altura | cabeça |
|---|---|---|---|---|---|
| `archer` | Arqueira da Floresta | arco + flecha | 1 golpe | 1,78 m | 2D (4×5) |
| `axe` | Guerreira do Machado | machado dourado duplo | 3 golpes | 1,78 m | 2D (4×5) |
| `tekko` | Esquilo Tekko | manopla de 3 garras | 3 golpes | 1,55 m | 3D do modelo |

- `scripts/CharacterCatalog.gd` é a fonte única (retrato, modelo, atlas, arma,
  clipes, dano/stamina/velocidade/alcance, altura-alvo, trança/rabo).
- `GameState.appearance_character` guarda a escolha; a criação ganhou a linha
  **PERSONAGEM** com retratos e descrição.
- Combo: janela de 0,55 s, fila de input (apertar no meio do golpe emenda),
  dano/stamina por passo do catálogo. Machado: `Stepping_Diagonal_Chop` →
  `Low_Lunging_Strike` → `Charged_Spinning_Attack`. Esquilo: `Punch_Jab` →
  `Punch_Cross` → `Charged_Spinning_Attack`.
- Trança da guerreira: 12 gomos 3D presos ao osso `Head`, vento + inércia.
- Rabo do esquilo: `WindSwayModifier` gira `Tail`/`Tail2` depois do
  `AnimationPlayer`.
- Mira só com arco (`Player.aiming` exige `player_visual.has_bow()`).

Testes verdes: `test_character_roster` (novo), `test_player_visual`,
`test_character_creation`, `test_player_states`, `test_archery`,
`calibrate_locomotion`. Preview: `docs/personagens/roster.png`
(`tests/preview_characters.gd`).

## Última sessão

- **Rig dos corpos estáticos:** `tools/blender/build_character.py` generaliza o
  pipeline do arqueiro (`--model --name --arm-angle --tail --fbx`). Machado com
  `--arm-angle 12`; esquilo com `--arm-angle 34 --tail` (cria
  `mixamorig:Tail`/`Tail2`, 9.305 verts). `bake_animations.py` ganhou
  `--out-name/--anim-dir/--fbx-dir`. Saída: `axe.glb` 9,85 MB e `tekko.glb`
  9,2 MB, 48 clipes cada, textura 1024.
- **Atlas da guerreira:** `tools/build_head_atlas_heroine.py` monta 4 vistas ×
  5 expressões só com as artes dela (frente/costas do corpo inteiro + prancha de
  expressões). O rosto é registrado pela silhueta de pele e o cabelo é
  repintado por cima; a máscara de cabelo vem do alfa da camada de cabelo.
- **Armas:** `WeaponBuilder.build_axe()` (lâminas em leque, couro, espigão,
  penas) e `build_tekko()` (manopla afunilada, correias, 3 garras em prisma
  plano). `_flat_prism` agora triangula polígono com
  `Geometry2D.triangulate_polygon` — a fatição antiga deixava a lâmina preta por
  winding invertido e com metade das faces.
- **Encaixe:** o `+Y` do osso da mão do Mixamo aponta para os dedos. Tekko 0° e
  machado 0° (cabeça apoiada no chão, cabo subindo pela mão). Tekko em 180°
  subia as garras pelo peito — não repetir.
- **Trança:** 8 gomos paravam na cintura; 12 gomos (~0,70 m) chegam ao quadril.
- **Combo no Player:** `_combo_step`, `_combo_window`, `_queued_attack`,
  `_attack_damage`, `_attack_range`; `_refresh_attack_profile()` escala a caixa
  de ataque pelo alcance do herói; `apply_appearance(..., character)`.
- **Retratos:** `assets/characters/{archer,axe,tekko}/portrait.png`.

## Próximo passo

1. Clipe dedicado de tekko (os atuais são socos UAL) e de machado a duas mãos
   (hoje a mão esquerda acompanha o clipe mas não segura o cabo).
2. Trança e rabo não colidem com o corpo/saia; o rabo do esquilo balança até no
   dano/morte (o modificador roda sempre).
3. Revisar a câmera/lock-on quando o trabalho concorrente for commitado: o
   combo e a mira foram validados sem ele.
4. Altura-alvo do esquilo (1,55 m) veio do corpo curto + rabo; revisar com o
   humano em jogo.

## Bloqueios e dívidas

- `project.godot`, `HUD.gd`, `MainWorld.gd` (câmera/lock-on/masmorra), mobs,
  `InteractableItem.gd` e `Dungeon*` têm trabalho concorrente não commitado.
  `Player.gd`/`MainWorld.gd` foram commitados **só com os hunks do personagem**.
- **`SmallMob.gd` não compila no working tree** (trabalho concorrente): a linha
  nova `var chase_speed := float(spec.get("speed", 4.4))` usa `spec` fora de
  escopo em `_physics_process`. Não é desta sessão; avisar o dono do trabalho.
- `tools/blender/__pycache__` e `autoshot.flag` não versionar.

## Onde parei

Plano concluído: `docs/planos/concluidos/2026-12-14-personagens-machado-tekko.md`.
Decisões: D016 (elenco e combo) e D017 (rig Blender + rabo/trança procedurais).
Commit `1218a47` (feat(player): adiciona guerreira do machado e esquilo tekko),
pushado em `main`. Os hunks do personagem em `Player.gd`/`MainWorld.gd` entraram
nesse commit; lock-on, câmera e masmorra continuam no working tree de outra
sessão.
