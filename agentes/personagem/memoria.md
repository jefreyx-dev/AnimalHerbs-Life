# Memória durável — personagem

## Padrões do projeto que uso

- `Player.gd` monta o visual em código; a lógica de movimento/combate fica no
  `CharacterBody3D` e o visual só é trocado pelo `PlayerVisual`.
- O projeto usa **+Z como frente** (hitbox de ataque em z = +1.15).
- Câmera em terceira pessoa (FOV ~55, olhando de cima/atrás); o personagem
  precisa ler bem em 1280×720, não só em close.
- Personagem **único**, sem raças e sem gênero: altura, porte e cor de cabelo.

## Armadilhas

- O rig Mixamo importa em **centímetros** (Armature com escala ~0,0075) e girado
  90° em X. O eixo "para frente" dos ossos é **+Y local**.
- `BoneAttachment3D` herda a escala do esqueleto: a arma precisa de compensação
  (`1/escala`) no pivot.
- O billboard nativo do `Sprite3D` não funciona com `material_override`; girar
  o sprite no eixo Y em código.
- O material do glTF vem com uma superfície só; o toon shader usa o albedo e
  ignora normal/roughness.
- `class_name PlayerVisual` não é confiável em headless com cache velho; usar
  `preload` no `Player.gd`.
- Blender 5.3: `action.fcurves` não existe mais; assar com `keyframe_insert` e
  exportar com `export_animation_mode='ACTIONS'`.

## Caminhos e comandos úteis

- Pacote do corpo/cabeça: `Projeto Game AI\AnimalsHerblife\personagens\1`
  (`modelos/`, `imagens/`, `animacoes/`); build em `personagens\1\build`.
- Corpo no jogo: `assets/characters/archer/archer.glb` (corpo + 48 clipes).
- Cabeça: `assets/characters/archer/head/head_atlas.png` + `head_hair_mask.png`.
- UAL para retarget: `assets/animations/UAL1_Standard.glb`.
- Build do rig: `blender --background --python tools/blender/build_archer.py --
  --src ... --out ...`.
- Bake: `blender --background --python tools/blender/bake_animations.py --
  --src ... --blend ... --out ... [--clips Idle,Walk]`.
- Atlas: `python tools/build_head_atlas.py <pasta>`.
- Teste: `godot --headless --path . --script res://tests/test_player_visual.gd`.
- Previews: `preview_player_visual.gd`, `preview_hand.gd`,
  `preview_archer_anim.gd`, `preview_hair_colors.gd`, `preview_game.gd`.

## Decisões que me afetam

- D007 — substituída: base Quaternius/UAL saiu de cena.
- D011 — Bíblia de Arte é a referência visual master (cel shading/flat).
- D012 — Cel shading no personagem (flat + contorno).
- D013 — corpo do arqueiro (Mixamo) + cabeça 2D em billboard.

## Pipeline do personagem (2026-12-14)

- Corpo: `archer.glb` (42.937 verts, 1,135 m, PBR 1024²). A malha não tem
  cabeça de propósito; o pescoço é coberto pela camada 2D.
- Animações: retarget da UAL + 3 `.glb` espanhóis + 2 FBX Mixamo, assadas no
  rig Mixamo e exportadas dentro do GLB (48 clipes, **só rotação**).
  `PlayerVisual` remove trilhas de posição/escala em runtime para não ter root
  motion.
- Retarget: o tronco usa delta de mundo (preserva yaw/roll do quadril); os
  membros usam swing (direção do osso), porque as rest poses T/A têm offsets.
- Ossos no Godot: `mixamorig_Head`, `mixamorig_RightHand`,
  `mixamorig_LeftFoot`... (o `:` do glTF vira `_`).
- Cabeça: atlas de 4 vistas (frente/3-4/perfil/costas), `Sprite3D` com
  `hframes=4`, posicionado no osso Head mas sem herdar a rotação/escala dele.
  A vista sai do ângulo câmera↔personagem; o perfil/3-4 espelham no lado oposto.
- Cabelo: o shader `head_billboard.gdshader` tinge pela máscara, multiplicando
  a luminância do pixel. `Color.WHITE` = manter a pintura original.
- Cabelo/olhos: a máscara inclui sobrancelhas e íris (a íris escurece junto);
  evita tingir pele e olhos claros.
- **Texturas externas:** o `archer.glb` depende dos PNGs
  `assets/characters/archer/archer_texture_pbr_*.png` extraídos pelo importador.
  Apagar esses arquivos deixa o corpo sem textura em runtime. Se sumirem,
  apagar `archer.glb.import` e rodar `--import` recria os três.
- **Escala:** o corpo cru mede ~1,13 m; `PlayerVisual.setup` normaliza para
  `TARGET_HEIGHT = 1.78` (multiplicado por altura/porte da criação). Cabeça,
  arco, aljava e `natural_speed` escalam junto (o `unit` do esqueleto inclui o
  scale do modelo).
- **Arco e aljava:** `scripts/WeaponBuilder.gd` (procedural). Arco no
  `mixamorig_RightHand` via `WeaponPivot` compensado; `BOW_ROTATION=(0,0,90)`
  deixa os limbos verticais, `BOW_POSITION.y = 0.075` põe o punho na palma.
  Aljava em posição de mundo a partir do `mixamorig_Spine2`, orientada pelo yaw
  do `PlayerVisual`.
- **Ataque:** `Sword_Attack` 1,53 s a 2,2x (~0,70 s); hoje é uma bordoada com
  o arco (não há combate a distância).
- **Expressões:** atlas 4 vistas × 5 linhas (`hframes=4`, `vframes=5`,
  `frame = expressao*4 + vista`). Linhas: 0 neutra, 1 ataque, 2 corrida,
  3 dano, 4 morte. `set_expression(indice, hold)`; dano segura 0,45 s, morte
  segura a duração do clipe + 0,2 s. Fontes: folha de penteados (base com
  cabelo) + prancha de expressões (rosto careca), compostas por registro de
  máscara de pele do queixo para baixo e recolagem do cabelo da base.
- **Estados do Player:** `interact_timer` (0,6 s, toca `Interact` a 2,2x);
  `death_timer` (duração do `Death01` a 1x; bloqueia input e renasce em
  (0, 0.5, 4) com HP/stamina cheios). `play_idle` força expressão neutra.
- Passo natural medido (pés, com a escala nova): Walk 0,99 m/s, Sprint
  3,44 m/s, Crouch_Fwd 0,80 m/s. Tetos `MAX_SPEED_SCALE` (2,0/2,8/2,0).
- Hitboxes de depuração iniciam **desligados** (`GameState.debug_hitboxes_visible
  = false`); F3 alterna.
- O clipe `A_TPose` é removido da biblioteca em runtime.

## Mira, trava e flecha (2026-12-14, sessão 3)

- **Roll dos braços:** `PlayerVisual._apply_arm_twist()` pós-multiplica cada key
  por `Quaternion(Vector3.UP, ±24°)` (`ARM_TWIST_LEFT/RIGHT_DEG`) no braço e
  pré-multiplica o inverso no antebraço. Preserva a direção do osso; sem o
  inverso, a mão era puxada para dentro. Sem o twist, as ombreiras caem para o
  peito. 42° deixava a aba da ombreira alta e abria a frente do ombro (a parte
  anterior do braço parecia faltar); 24° abre sem descolar a aba.
- **Twist não pode acumular:** o `PackedScene` do GLB é cacheado e a biblioteca
  de animações é compartilhada entre instâncias. `setup` duplica a biblioteca
  pristina (`_anim_source_cache`) antes de editar; sem isso, a prévia da criação
  + `apply_appearance` aplicavam 84° em jogo.
- **Braço atrás da capa:** no Idle o braço direito fica atrás do tecido e o arco
  some. `ArmPoseModifier` (nó `ArmPose`) inclina os braços ~3° para frente e 4°
  para fora; com mira, `influence = 1 - aim_weight` cede a vez ao `AimPose`.
  A inclinação era 9° e descolava a aba da ombreira; a abdução resolve a capa.
- **Aljava:** tubo 0,26 m, r≈0,03, penas escuras, ~0,06 m mais baixa. Penas
  claras junto à cabeça pareciam uma mão levantada.
- **Mira:** segurar o **botão direito** (`Input.is_mouse_button_pressed`), sem
  ação no `project.godot`. `Player.aiming` bloqueia o ataque corpo a corpo.
- **Pose de mira:** `AimPoseModifier` (`SkeletonModifier3D`, nó `AimPose` no
  esqueleto) gira os braços por direção com blend via `influence`. Chame
  `sk.force_update_bone_child_transform(index)` após cada `set_bone_global_pose`.
  Em headless o callback não roda: o teste chama `_process_modification()`.
- **Arco na mira:** `_update_bow_aim()` alinha o arco em mundo (Y=up, X=−aim)
  com blend por `_aim_weight`; usa `AimPoseModifier.aim_hand_world` (a mão já
  posada). Ler o osso no `_process` pegava a mão do Idle e o arco flutuava no
  quadril. Fora da mira volta ao encaixe da mão.
- **Trava:** `ArcheryController.locked_target` (se o Player tiver o campo do
  lock-on manual) ou auto-lock no inimigo mais centralizado (12°, 28 m, grupo
  `lockable_enemies`).
- **Flecha:** `Arrow.gd`, 44 m/s, raycast por quadro, dano 26, custo 8 de
  stamina, cooldown 0,6 s, chama `take_hit(damage, from_pos, false)`.
- **Retículo:** `AimReticle.gd` desenhado em código num `CanvasLayer` próprio;
  não depende do `HUD.gd`.
- **Testes/previews:** `tests/test_archery.gd`, `tests/preview_aim.gd`,
  `tests/preview_archery_game.gd`.
- **Elenco:** `scripts/CharacterCatalog.gd` é a fonte única dos heróis (id,
  retrato, modelo, atlas, arma, clipes e números do combo, altura-alvo,
  trança/rabo). `GameState.appearance_character` guarda a escolha e
  `PlayerVisual.setup(..., character)` monta o herói. Herói novo = catálogo +
  GLB assado + retrato.
- **Rig de corpo estático:** `tools/blender/build_character.py` (proxy voxel +
  pesos + Mixamo, `--arm-angle/--tail/--fbx`) e `bake_animations.py`
  (`--out-name/--anim-dir/--fbx-dir`). O rabo do esquilo é
  `mixamorig:Tail`/`Tail2`.
- **Osso da mão:** o `+Y` do `mixamorig:RightHand` aponta para os dedos. Armas
  modeladas com o cabo/garras em `+Y` entram com rotação 0; 180° vira as garras
  para o antebraço.
- **Arma presa na mão:** `BoneAttachment3D` herda a escala do esqueleto (cm);
  `WeaponPivot` compensa com `1/escala` e a arma é desenhada em metros.
- **Combo:** `Player` guarda `_combo_step/_combo_window/_queued_attack`; a
  janela é 0,55 s e a fila emenda o golpe apertado no meio do clipe. Dano,
  stamina, velocidade e alcance vêm do catálogo (`attack_damage/stamina/speed/
  range`).
- **Malhas procedurais côncavas:** `_flat_prism` usa
  `Geometry2D.triangulate_polygon` e a ordem dos triângulos invertida em
  relação à regra da mão direita (é a frente que o Godot desenha); sem isso a
  face sai preta e faltam triângulos.
- **Balanço procedural:** `WindSwayModifier` (rabo) soma giro em espaço de
  mundo depois do `AnimationPlayer` e precisa de
  `force_update_bone_child_transform()`. A trança é 3D (`_build_braid`) presa ao
  osso `Head`, com vento e inércia de velocidade.
