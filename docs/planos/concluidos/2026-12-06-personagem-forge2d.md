# Personagem: finalizar o humano jogável (Plano B Quaternius)

- **Status:** concluído (substituído pelo arqueiro em 2026-12-14, D013)
- **Dono:** `agentes/personagem`
- **Criado:** 2026-12-06
- **Atualizado:** 2026-12-06
- **Área:** player

## Objetivo

Substituir o boneco procedural do `Player.gd` por um humano 3D rigado e animado,
com aparência customizável: gênero, altura, porte e cor de cabelo. Este projeto
tem **um único personagem principal**, não 9 raças.

## Decisões (06/12/2026)

1. **Plano B:** o pacote `human_apose` do forge2D está vazio. A base usada é o
   Superhero do Universal Base Characters (Quaternius), como placeholder e como
   base de rig. Quando o pacote chegar, troca-se a malha mantendo o esqueleto.
2. **3D texturizado**, com filtro nearest. A textura final pixel art de
   naufrágio ainda não existe; a textura realista do Quaternius é provisória.
3. **Esqueleto Quaternius de 65 ossos**, o mesmo da UAL. Sem Humanoid/BoneMap:
   as animações tocam direto, sem retarget.
4. **Personagem único**; a customização física é feita por
   `PlayerVisual.setup(gender, height, build, hair_color)` e
   `Player.apply_appearance(...)`. A tela de criação fica com o agente de UI.

## O que existe hoje

- `scripts/PlayerVisual.gd`: carrega o corpo M/F, monta o `Skeleton3D`, copia os
  clipes da UAL para um `AnimationPlayer`, remove trilhas de posição/escala
  (sem root motion), aplica filtro nearest, troca o albedo pela textura
  provisória de naufrágio e prende a espada no osso `hand_r`.
- `tools/generate_player_texture.py`: gera as texturas provisórias de
  sobrevivente (pele curtida, shorts de tecido, corda e algas) a partir do
  albedo Quaternius, sem dithering.
- `scripts/Player.gd`: mantém colisão, câmera, ataque, hitbox e game feel
  (squash, lunge, hitstop, shake). O visual procedural virou fallback.
- `tests/test_player_visual.gd`: teste headless do contrato (65 ossos, clipes,
  altura, walk sem root motion).
- `tests/preview_player_visual.gd` e `tests/preview_game.gd`: geram PNGs de
  revisão em `docs/personagens/`.

## Passos

- [x] 1. Confirmar o pacote do forge2D: vazio. Plano B aprovado e base
      Quaternius importada em `assets/characters/`.
- [x] 2. Fixar o esqueleto de 65 ossos da UAL e o caminho sem retarget.
- [x] 3. Importar o `.gltf` (malha + armature + texturas) e a UAL em
      `assets/animations/UAL1_Standard.glb`.
- [x] 4. Ajustar import: `Skeleton3D` localizado por nome, filtro nearest em
      runtime, escala 1 unidade = 1 m.
- [x] 5. Trocar o visual do `Player.gd` pelo `PlayerVisual`, mantendo
      `CapsuleShape3D`, câmera 55°/FOV 48 e a `Area3D` de ataque.
- [x] 6. Animar idle, walk, sprint, stealth, ataque e dano com a UAL, blend de
      0,12 s. `Interact` e `Death01` estão carregados, mas ainda não ligados ao
      gameplay (interação é instantânea e a morte reseta na hora).
- [x] 7. Validar altura vs cápsula, alcance do ataque, console e screenshots.
- [x] 8. Casar a velocidade da animação com a do Player: o `PlayerVisual` mede o
      passo de `Walk`/`Sprint`/`Crouch_Fwd` pelos ossos dos pés e acelera o
      clipe conforme a velocidade real. Sprint fica praticamente casado
      (2,73x); Walk/Crouch limitados a 2x para não virar blur.
- [x] 8b. Grip da espada conferido em close no osso `hand_r`
      (`tests/preview_hand.gd`): cabo na palma, guarda após os dedos e lâmina
      além da mão. Previews: `docs/personagens/player_hand_idle.png` e
      `player_hand_attack.png`.
- [x] 8a. Textura provisória de naufrágio no corpo Quaternius
      (`tools/generate_player_texture.py`), aplicada em runtime pelo
      `PlayerVisual`.
- [ ] 9. Substituir a malha/textura pelo pacote do forge2D quando ele chegar,
      mantendo o esqueleto e a UAL.
- [ ] 10. Ligar `apply_appearance` à tela de criação de personagem (agente UI).

## Critério de aceite

- [x] Personagem visível no mundo e no combate.
- [x] Idle, walk, sprint, stealth, ataque e dano tocam.
- [x] Colisão e câmera iguais ou melhores que as do protótipo.
- [x] Nenhum erro de import ou de console nos testes headless.
- [x] Estrutura pronta para trocar a malha sem reescrever o `Player.gd`.
- [x] Animação acelera conforme a velocidade real (passo medido por clipe).
- [x] Empunhadura da espada alinhada à palma (`hand_r`).
- [ ] Pés 100% sem deslize (exige rever a velocidade de caminhada do jogo e/ou
      arte final).

## Em aberto

- Ligar `Interact` e `Death01` quando o gameplay pedir (hoje a interação é
  instantânea e a morte reseta o HP na hora).
- Textura pixel art de naufrágio definitiva (tecido, corda, algas, botas) e
  paleta final — a atual é provisória e gerada por script.
- Quais características físicas entram na criação: altura, porte, cabelo, cor
  de pele? O hook existe, mas a UI e os limites ainda não.
- O pacote `human_apose` do forge2D continua sendo a fonte final da malha.

## Notas durante a execução

- O `Player.gd` usa +Z como frente (a hitbox de ataque fica em z = +1.15), então
  o glTF do Quaternius **não** leva o giro de `PI` que era usado no projeto
  MMORPG. O modelo entra na orientação original.
- O `class_name PlayerVisual` não é confiável em execução headless com cache
  global velho; o `Player.gd` faz `preload` do script para não depender do cache.
- A UAL é copiada com apenas trilhas de rotação. Posição/escala causariam root
  motion e esticariam o personagem.
- Screenshots: `docs/personagens/player_preview.png`,
  `docs/personagens/player_in_game.png` e o comparativo de textura
  `docs/personagens/textura_sobrevivente.png`.
- A textura provisória é gerada por script (Pillow), não pintada à mão: o
  albedo Quaternius é recolorido em bandas chapadas, sem dithering. Ela
  substitui só o albedo; normal e roughness originais continuam valendo.
- A paleta final pixel art de naufrágio (tecido, corda, algas, botas) ainda
  será arte manual; a versão atual serve para o protótipo sair do realista.
- Passo natural medido pelos ossos `foot_l`/`foot_r` (sem root motion):
  Walk 1,02 m/s, Sprint 3,51 m/s, Crouch_Fwd 0,82 m/s. Como o jogo anda a
  6,2 m/s, casar 100% exigiria ~6x no Walk; por isso há teto por clipe
  (`MAX_SPEED_SCALE`). O teste imprime o passo medido para detectar mudança
  silenciosa nos clipes.
- `tests/calibrate_locomotion.gd` refaz a medição bruta (duração, passo L/R e
  velocidade natural) quando os clipes ou a escala mudarem.
- O osso `hand_r` tem origem no punho e +Y aponta para os dedos: o cabo fica em
  y=0,06 (palma), a guarda em y=0,15 e a lâmina de y=0,15 a 0,93. O close sai
  de `tests/preview_hand.gd` (frente-direita e meio do `Sword_Attack`).
- O `Sword_Attack` dura 1,53 s. O `Player` tocava a 1,5x e encerrava o ataque
  em 0,18 s, cortando o golpe no começo. Agora toca a 2,2x (~0,70 s), mantém
  `is_attacking` até o fim do clipe e bloqueia reentrada. O cooldown acompanha
  a duração.

## Resultado (ao concluir)

O corpo Quaternius foi integrado, animado, com textura provisória de
sobrevivente e validado por teste headless; cumpriu o papel de placeholder.
Em 2026-12-14 ele foi substituído pelo corpo do arqueiro (`personagens/1`) com
rig Mixamo e cabeça 2D em camadas — ver D013 e o plano
`docs/planos/em-execucao/2026-12-14-personagem-arqueiro-cabeca-2d.md`.
A UAL não é mais usada em runtime; os clipes são assados dentro do GLB.
