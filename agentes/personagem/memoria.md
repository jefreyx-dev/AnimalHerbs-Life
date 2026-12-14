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
- Espada provisória: `BoneAttachment3D` no `mixamorig_RightHand`; o pivot
  compensa a escala do esqueleto. Lâmina de 0,60 m (a anterior, 0,78, tocava o
  chão no personagem menor).
- Ataque: `Sword_Attack` 1,53 s a 2,2x (~0,70 s); `attack_duration()` mantém o
  ataque ativo até o fim.
- Passo natural medido (pés): Walk 0,77 m/s, Sprint 2,65 m/s, Crouch_Fwd
  0,62 m/s. Os tetos `MAX_SPEED_SCALE` (2,0/2,8/2,0) limitam o blur.
- `Interact` e `Death01` têm clipe, mas ainda não estão ligados ao gameplay.
- O clipe `A_TPose` é removido da biblioteca em runtime.
