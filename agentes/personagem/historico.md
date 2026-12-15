# Histórico — personagem

## 2026-12-06

- Fez: recebeu a pasta de agente e o plano de import/rig.
- Resultado: nada alterado no projeto ainda.
- Commit(s): `docs(agentes): cria agentes de personagem, ui e prototipo`.
- Aprendizado: —

## 2026-12-06 (sessão 2)

- Fez: executou o Plano B aprovado — base Superhero Quaternius (M/F), esqueleto
  de 65 ossos, clipes da UAL sem retarget, `PlayerVisual`, integração no
  `Player.gd`, espada no `hand_r`, filtro nearest, hook de customização,
  testes headless e screenshots de revisão.
- Resultado: personagem visível e animando no jogo; `tests/test_player_visual.gd`
  verde (65 ossos, 9 clipes, altura, walk sem root motion).
- Commit(s): `b07f7ff` (assets) e `276790e` (feat).
- Aprendizado: o projeto usa +Z como frente; não girar o glTF em PI. `class_name`
  global pode falhar em headless com cache velho; usar `preload` no `Player.gd`.

## 2026-12-06 (sessão 3)

- Fez: gerou a textura provisória de naufrágio (`tools/generate_player_texture.py`),
  aplicou em runtime no `PlayerVisual` (só o albedo), refez a espada provisória
  (lâmina, guarda e cabo) e atualizou previews e testes.
- Resultado: personagem com pele curtida e shorts de tecido; teste headless
  verde com as duas texturas (M/F); `Main.tscn` headless sem erros.
- Commit(s): `b111146`.
- Aprendizado: o tecido do Quaternius é cinza neutro (53,53,53), não azulado —
  a máscara precisa ser "escuro + dessaturado", não "azul > vermelho".

## 2026-12-09 (sessão 4)

- Fez: mediu o passo natural dos clipes pelos ossos dos pés e ligou a
  velocidade da animação à velocidade real do Player, com teto por clipe.
  Criou `tests/calibrate_locomotion.gd` e ampliou o teste principal.
- Resultado: Walk 1,02 / Sprint 3,51 / Crouch 0,82 m/s medidos; em jogo o
  Sprint fica praticamente casado (2,73x) e Walk/Crouch em 2x. Teste headless
  verde e `Main.tscn` sem erros.
- Commit(s): `79d2d52`.
- Aprendizado: `AnimationPlayer.seek(t, true)` atualiza a pose na hora, então
  dá para medir o passo sem rodar o jogo em tempo real.

## 2026-12-09 (sessão 5)

- Fez: criou `tests/preview_hand.gd` para closes da mão direita (idle e meio do
  `Sword_Attack`) e corrigiu o encaixe da espada — antes o cabo ficava atrás do
  punho e a lâmina atravessava a mão.
- Resultado: cabo na palma, guarda após os dedos, lâmina além da mão; previews
  `docs/personagens/player_hand_{idle,attack}.png`.
- Commit(s): `a605649`.
- Aprendizado: a origem de `hand_r` é o punho e +Y vai em direção aos dedos;
  por isso o cabo precisa de y positivo.

## 2026-12-09 (sessão 6)

- Fez: corrigiu o ataque, que era encerrado em 0,18 s enquanto o clipe
  `Sword_Attack` tem 1,53 s. Agora toca a 2,2x (~0,70 s), fica ativo até o fim
  e não aceita reentrada; o cooldown acompanha a duração.
- Resultado: golpe completo visível; `attack_duration()` exposto no
  `PlayerVisual` e coberto pelo teste headless. Movimento e hitbox mantidos.
- Commit(s): `a336935`.
- Aprendizado: `attack_cooldown` sozinho não impedia duas corrotinas de ataque
  ao mesmo tempo; o guard `not is_attacking` fecha isso.


## 2026-12-09 — cel shading no player

- Fez: implementou `player_toon.gdshader` (flat shading por derivadas, bandas duras, sombra colorida, rim/fill e contorno por `next_pass`), aplicou no corpo/cabelo/espada, deu forma de anime ao cabelo placeholder e adicionou luz de prévia na criação.
- Resultado: player alinhado à Bíblia de Arte (D011/D012), validado em 1600×900 e 1280×720; `test_player_visual` e `test_character_creation` com 0 falhas.
- Commit(s): `76c537f`.
- Aprendizado: rim/fill somados em branco lavam o cabelo ruivo; multiplicar pelo `ALBEDO` preserva a cor. Sombra projetada do cabelo marcava o rosto — desligar `cast_shadow` do cabelo resolveu. Textura pintada e cabelo procedural ainda não seguem a bíblia.

## 2026-12-14 — arqueiro + cabeça 2D

- Fez: substituiu o Quaternius pelo corpo do arqueiro (`personagens/1`), rig
  Mixamo de 65 ossos. Ajustou A-pose em coordenadas de mundo, bind por proxy de
  voxel, correção de pesos (dedos, pernas, tecido das costas). Retarget por
  delta (mundo no tronco, swing nos membros) e bake de 48 clipes dentro de
  `archer.glb`. Montou atlas 2D de 4 vistas + máscara de cabelo e integrou no
  `PlayerVisual`; removeu o gênero da criação; atualizou testes e previews.
- Resultado: cabeça acompanha o osso Head em Idle/Walk/Sword_Attack; vistas
  trocam com a câmera; cabelo tinge por máscara; `test_player_visual` e
  `test_character_creation` com 0 falhas. Previews em `docs/personagens/`.
- Commit(s): `2a5a8e2`.
- Aprendizado: rig Mixamo fica em cm e +Y local é a frente; `BoneAttachment3D`
  herda a escala; billboard nativo não vale com `material_override`; a capa
  tinha 1.705 vértices no antebraço/mão.

## 2026-12-14 (sessao 2) — arco, expressoes, escala e morte/interacao

- Fez: restaurou as texturas externas do GLB (apagadas por engano; o corpo
  ficava sem textura no jogo). Normalizou o heroi para 1,78 m. Modelou arco
  recurvo e aljava procedurais (`WeaponBuilder.gd`), tirou a espada. Ref
  `build_head_atlas.py` para 4 vistas x 5 expressoes (neutra, ataque, corrida,
  dano, morte) compostas sobre o penteado. Ligou Interact e Death01 no
  `Player.gd` (timer de interacao, morte e renascimento). Hitboxes de debug
  passam a iniciar desligados.
- Resultado: `test_player_visual`, `test_character_creation`,
  `test_player_states` e `calibrate_locomotion` com 0 falhas; previews
  atualizados (`player_in_game.png`, `player_expressions.png`, `player_hand_*`).
- Commit(s): `717c119`.
- Aprendizado: o GLB depende dos PNGs `archer_texture_pbr_*.png` extraidos no
  import; apagar o `.import` do GLB e reimportar recria. O arco precisa girar
  90 graus em Z no punho (osso +Y = dedos).

## 2026-12-14 (sessao 3) — bracos, mira, trava de alvo e flecha

- Fez: corrigiu o roll dos bracos (as ombreiras caíam para dentro do peito)
  pos-multiplicando as keys por `Quaternion(UP, ±42°)`. Reduziu/baixou a aljava
  e escureceu as penas. Criou a mira procedural (`AimPoseModifier`), o arco
  orientado em mundo, a trava automatica/manual de alvo, o reticulo desenhado em
  codigo e a flecha com raycast e dano (`Arrow.gd`). `Player.gd` ganhou
  `aiming`/`archery`, bloqueio do golpe corpo a corpo e velocidade reduzida.
- Resultado: `test_player_visual`, `test_character_creation`,
  `test_player_states`, `test_archery` e `calibrate_locomotion` com 0 falhas;
  mirar/disparar validado em jogo e em previews (`player_aim.png`,
  `player_aim_in_game.png`, `player_arrow_in_game.png`).
- Commit(s): `5be0428`.
- Aprendizado: `SkeletonModifier3D` roda depois do `AnimationPlayer` (bom para
  poses procedurais), mas o callback nao roda em headless; `set_bone_global_pose`
  do pai exige `force_update_bone_child_transform` para o filho ler a pose nova.
  O retarget por swing descartava o roll — ombros precisam do twist local.

## 2026-12-14 (sessao 3, correcao dos bracos)

- Fez: o humano apontou que os bracos continuavam com falhas. O twist era
  aplicado de novo a cada `setup` porque a biblioteca de animacoes do GLB
  cacheado e compartilhada (previa da criacao + `apply_appearance` davam 84 em
  jogo). Cada setup agora duplica a biblioteca pristina. O twist passou a
  compensar o antebraco (mao nao vem para dentro) e um `ArmPoseModifier` inclina
  os bracos para frente/fora para a capa nao cobri-los. O arco na mira passou a
  usar a mao ja posada pelo `AimPoseModifier` (antes flutuava no quadril).
- Resultado: `test_player_visual`, `test_character_creation`,
  `test_player_states`, `test_archery` e `calibrate_locomotion` com 0 falhas;
  bracos visiveis em Idle/Walk/Sprint/Attack/Aim e arco na mao em jogo.
- Commit(s): `b59b689`.
- Aprendizado: recursos de cena instanciada sao compartilhados; editar clipes em
  runtime exige duplicar a biblioteca. O `_process` roda antes do
  `SkeletonModifier3D`, entao posicao de osso posado precisa ser publicada pelo
  modificador.

## 2026-12-14 (sessao 3, frente do ombro)

- Fez: o humano circulou a parte anterior do ombro (entre a ombreira e o peito)
  dizendo que estava encolhida ou ausente. Em jogo a causa era o excesso de
  correcao: 42 de twist + 9 de inclinacao levantavam a aba da ombreira e abriam a
  frente do ombro. O twist caiu para 24 e a inclinacao do `ArmPose` para 3,
  mantendo a abducao de 4 para tirar o braco de tras da capa. O teste do
  `ArmPose` passou a checar tambem a abducao (a frente nao pode ser trocada por
  uma inclinacao exagerada).
- Resultado: `test_player_visual`, `test_archery`, `test_character_creation` e
  `test_player_states` com 0 falhas; previews e capturas do jogo regenerados.
  Persistiu a dobra funda da malha na pose de bind (sem animacao), que e do asset
  e nao da pose.
- Commit(s): `b1bb9a7`.
- Aprendizado: a correcao do roll e sensivel; passar do ponto abre a frente do
  ombro em vez de so abrir o peito. Pose procedural tambem pode esconder a
  anatomia (inclinar o braco para frente levanta a aba da ombreira).

## 2026-12-14 (sessão 4, guerreira do machado e esquilo tekko)

- Fez: rigou os dois corpos estáticos no Blender com o pipeline do arqueiro
  (`build_character.py --arm-angle 12` no machado e `34 --tail` no esquilo, que
  ganhou `mixamorig:Tail`/`Tail2`), assou 48 clipes em cada GLB com
  `bake_animations.py --out-name/--anim-dir/--fbx-dir`, montou o atlas 2D da
  guerreira a partir das artes dela, criou `CharacterCatalog.gd` +
  `GameState.appearance_character` + linha PERSONAGEM na criação, armas
  procedurais (`build_axe`, `build_tekko`), trança 3D com vento/inércia,
  `WindSwayModifier` para o rabo e o combo de três golpes no Player.
- Resultado: `test_character_roster` novo + `test_player_visual`,
  `test_character_creation`, `test_player_states`, `test_archery` e
  `calibrate_locomotion` com 0 falhas; `docs/personagens/roster.png` mostra os
  três heróis de frente e de costas.
- Commit(s): `1218a47`.
- Aprendizado: o `+Y` do osso da mão do Mixamo aponta para os dedos (tekko e
  machado entram sem rotação; 180° sobe as garras pelo peito). `_flat_prism`
  precisa de `Geometry2D.triangulate_polygon` e winding invertido em relação à
  convenção matemática, senão a lâmina sai preta. A arma herda a escala em
  centímetros do esqueleto e o `WeaponPivot` compensa com `1/escala`.
