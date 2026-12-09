# Memória durável — personagem

## Padrões do projeto que uso

- `Player.gd` monta o visual em código: cápsula (torso), esfera (cabeça), caixa (espada). A lógica de movimento/combate fica no mesmo `CharacterBody3D` — trocar só o visual.
- Câmera top-down em 55°, FOV 48; personagem precisa ler bem de cima.
- Base A-pose em `Projeto Game AI\AnimalsHerblife\human_apose` (forge2D).

## Armadilhas

- Escala em metros: conferir antes de exportar, senão o modelo entra gigante/pequeno.
- Retarget exige esqueleto Humanoid compatível; rig próprio inventado quebra a Universal Animation Library.
- Pixel art: filtro nearest; mipmap pode borrar a textura.

## Caminhos e comandos úteis

- Universal Animation Library: `Projeto Game AI\Universal Animation Library[Standard]`
- Universal Base Characters: `Projeto Game AI\Universal Base Characters[Standard]`
- GDD: `Projeto Game AI\GDD - Fase 1 As 9 Raças (v4).docx`

## Decisões que me afetam

- D005 — UI final vem de assets, não de código
- D006 — pixel art alta densidade, sem dithering
- D007 — personagem único, base Quaternius 65 ossos, Plano B aprovado
- D011 — Bíblia de Arte é a referência visual master (cel shading/flat)
- D012 — Cel shading no personagem (flat + contorno)

## Pipeline do personagem (2026-12-06)

- Corpo: `assets/characters/Superhero_Male_FullBody.gltf` e
  `Superhero_Female_FullBody.gltf` (Quaternius, 65 ossos).
- Animações: `assets/animations/UAL1_Standard.glb`. No Godot os clipes perdem o
  sufixo `_Loop` (`Idle`, `Walk`, `Sprint`, `Sword_Attack`, `Hit_Chest`...).
- UAL toca direto, sem retarget/Humanoid/BoneMap. Remover trilhas de posição e
  escala para não ter root motion.
- O projeto usa **+Z como frente** (hitbox de ataque em z = +1.15); não girar o
  glTF em `PI`.
- `Player.gd` faz `preload("res://scripts/PlayerVisual.gd")`; não confiar no
  `class_name` global em execução headless.
- Customização: `PlayerVisual.setup(gender, height, build, hair_color)` e
  `Player.apply_appearance(...)`.
- Espada: `BoneAttachment3D` no osso `hand_r`; ajuste fino no `WeaponPivot`.
- Textura provisória: `tools/generate_player_texture.py` (Pillow) gera
  `T_Superhero_{Male,Female}_Survivor.png` a partir do albedo Quaternius. O
  `PlayerVisual` troca só o albedo do material cujo caminho contém
  "superhero"; normal/roughness ficam. Tecido é cinza neutro (53,53,53), então
  a máscara é "escuro + dessaturado", não "azul > vermelho".
- Passo natural medido pelos ossos `foot_l`/`foot_r`: Walk 1,02 m/s, Sprint
  3,51 m/s, Crouch_Fwd 0,82 m/s. `PlayerVisual.play_move(..., move_speed)`
  acelera o clipe com teto (`MAX_SPEED_SCALE`) para reduzir deslize sem virar
  blur; o Sprint fica praticamente casado.
- `tests/calibrate_locomotion.gd` refaz a medição; `tests/test_player_visual.gd`
  valida o passo e a aceleração.
- Grip da espada: o osso `hand_r` tem origem no punho e +Y aponta para os dedos.
  Cabo em y=0,06, guarda em y=0,15, lâmina de 0,15 a 0,93. Close em
  `tests/preview_hand.gd` (`player_hand_idle.png` / `player_hand_attack.png`).
- Ataque: `Sword_Attack` tem 1,53 s. Toca a 2,2x (~0,70 s) via
  `ATTACK_ANIM_SPEED`; `PlayerVisual.attack_duration(speed)` devolve a duração
  e o `Player` mantém `is_attacking` até o fim. Não cortar o clipe.
- `Interact` e `Death01` têm clipe, mas ainda não estão ligados ao gameplay.
- Teste: `godot --headless --path . --script res://tests/test_player_visual.gd`.
- Previews: `godot --path . --script res://tests/preview_player_visual.gd` e
  `preview_game.gd` (geram PNGs em `docs/personagens/`).

## Cel shading (2026-12-09)

- Shader: `assets/shaders/player_toon.gdshader` (`PlayerVisual.TOON_SHADER`).
- Flat shading por derivadas no fragment (`cross(dFdx(VERTEX), dFdy(VERTEX))`);
  não precisa reimportar o glTF nem quebrar as normais.
- Contorno: `next_pass` `StandardMaterial3D` unshaded, `cull_front`, `grow`
  0,011 m. Olhos/sobrancelhas ficam sem contorno.
- `light()` usa bandas com piso (`shadow_floor`) + fill colorido; `ATTENUATION`
  zera em sombra projetada, por isso o fill separado.
- Rim e fill frontal são multiplicados pelo `ALBEDO`; somar branco deixa o
  cabelo ruivo rosa.
- Cabelo: calota + volume da nuca + franja/laterais presos ao `Head`; a sombra
  projetada do cabelo fica desligada para não marcar o rosto.
- Criação: `OmniLight3D` de prévia (energia 1,0, alcance 6 m, sem sombra) para o
  spawn na sombra da copa; removida ao confirmar.
- Textura pintada e cabelo placeholder continuam provisórios; a bíblia pede
  blocos de cor e malha facetada.
- Capturas: `Desktop\AnimalHerbs\prints\cel_flat_female.png` (ruivo) e
  `cel_flat_00_character_creation.png`.
