# Personagem: arqueiro 3D + cabeça 2D em camadas

- **Status:** concluído
- **Dono:** `agentes/personagem`
- **Criado:** 2026-12-14
- **Concluído:** 2026-12-14
- **Área:** player

## Objetivo

Substituir o corpo Quaternius pelo **arqueiro do pacote `personagens/1`** e montar
a cabeça em **camadas 2D**. O corpo é 3D, rigado no Mixamo (65 ossos); a cabeça
vem das folhas de rostos/penteados e é presa ao osso `Head` como billboard.
Continua sendo **um único herói**, com altura, porte e cabelo escolhíveis (sem
raças e sem gênero). Colisão, câmera, ataque e game feel existentes não mudam.

## Decisões

1. **Corpo:** arqueiro sem cabeça (42.937 verts, 1,135 m, PBR 4096²), rig
   **Mixamo** de 65 ossos (`mixamorig:*`). Substitui o Quaternius. Ver D013.
2. **Cabeça:** camadas 2D (escolha do humano). Atlas com 4 vistas desenhadas na
   folha: frente, 3/4, perfil e costas. O cabelo é tingido por máscara no shader.
3. **Animações:** retarget da UAL + 3 clipes espanhóis + 2 FBX Mixamo, assadas
   **dentro de `archer.glb`** (48 clipes, só rotação, sem root motion).
4. **Arma:** arco recurvo **procedural** (limbos, punho, corda e pontas
   douradas) preso ao osso da mão direita; aljava com flechas nas costas.
5. **Expressões:** atlas de 5 linhas (neutra, ataque, corrida, dano, morte)
   escolhidas pelo estado do Player; o penteado é preservado por composição.
6. **Braços:** o retarget por direção perdia o roll do braço; todos os clipes
   recebem +24°/-24° em torno do eixo do braço (D015). Sem isso as ombreiras
   caíam para dentro do peito e o personagem parecia sem peitoral. O ângulo
   começou em 42° e caiu para 24°: 42° levantava a aba da ombreira e abria uma
   fresta na frente do ombro.
7. **Mira e flechas:** mirar é segurar o botão direito; a pose de puxar a corda
   é procedural (`AimPoseModifier`), o arco passa a ser orientado em mundo e a
   flecha sai do punho. O alvo trava no inimigo do `locked_target` ou no mais
   próximo do centro da mira. Ver D015.
8. **Aljava:** menor e no meio das costas, penas escuras. Antes as penas claras
   subiam atrás da cabeça e pareciam uma mão levantada.

## O que existe hoje

- `assets/characters/archer/archer.glb`: corpo + 48 clipes + textura 1024².
- `assets/characters/archer/head/head_atlas.png`: 4 vistas × 5 expressões.
- `assets/characters/archer/head/head_hair_mask.png`: máscara do cabelo.
- `assets/shaders/head_billboard.gdshader`: sprite + tintura por luminância.
- `scripts/WeaponBuilder.gd`: arco, aljava e flecha procedurais (malha por sweep).
- `scripts/PlayerVisual.gd`: carrega o GLB, remove trilhas de posição/escala,
  aplica o roll dos braços, mede o passo, prende arco/aljava, posiciona a
  cabeça 2D no osso `mixamorig_Head`, troca vista/expressão e mistura a pose de
  mira.
- `scripts/AimPoseModifier.gd`: `SkeletonModifier3D` com a pose de puxar a corda.
- `scripts/ArcheryController.gd`: mira, trava de alvo, disparo e retículo.
- `scripts/Arrow.gd`: flecha com raycast e `take_hit` no alvo.
- `scripts/AimReticle.gd`: cruz/anel desenhados em código.
- `tools/blender/build_archer.py`: importa corpo + FBX Mixamo, zera a pose,
  aplica A-pose, faz bind por proxy de voxel e corrige pesos de tecido.
- `tools/blender/bake_animations.py`: retarget e bake dos clipes no rig Mixamo.
- `tools/build_head_atlas.py`: recorta as 4 vistas, bleeda a cor sob o alfa,
  monta o atlas e a máscara de cabelo.
- `scripts/CharacterCreation.gd`: altura, porte e cabelo (sem gênero).
- `tests/test_player_visual.gd`: contrato headless do visual (inclui mira).
- `tests/test_player_states.gd`: interação, dano, morte e renascimento.
- `tests/test_archery.gd`: pose de mira, flecha voando e `take_hit`.
- `tests/preview_player_visual.gd`, `preview_hand.gd`, `preview_archer_anim.gd`,
  `preview_hair_colors.gd`, `preview_expressions.gd`, `preview_aim.gd`,
  `preview_archery_game.gd`: PNGs de revisão.

## Passos

- [x] 1. Organizar o pacote em `modelos/`, `imagens/` e `animacoes/`.
- [x] 2. Importar o corpo e o FBX Mixamo; zerar a pose, aplicar A-pose e escalar
      pelo pescoço.
- [x] 3. Bind por proxy de voxel (remesh 0,02 + decimate 0,35 + data transfer),
      fundir dedos na mão e corrigir pesos de pernas/tecido.
- [x] 4. Corrigir o retarget: delta de mundo no tronco e swing nos membros.
- [x] 5. Assar 48 clipes e exportar `archer.glb`.
- [x] 6. Extrair o atlas de 4 vistas + máscara de cabelo com color bleed.
- [x] 7. Trocar o `PlayerVisual` para o GLB novo, cabeça 2D e ossos Mixamo.
- [x] 8. Atualizar testes headless, calibração de passo e previews.
- [x] 9. Remover o seletor de gênero da criação (um herói só).
- [x] 10. Revisar pesos de tecido em poses extremas (giro e duas mãos ainda
      abrem a capa em alguns quadros).
- [x] 11. Modelar o arco recurvo + aljava (procedurais, `WeaponBuilder.gd`) e
      tirar a espada provisória.
- [x] 12. Usar expressões faciais por evento (ataque, corrida, dano, morte) no
      atlas de 5 linhas.
- [x] 13. Ligar `Interact` e `Death01` ao gameplay (interação com timer e
      morte/renascimento).
- [x] 14. Normalizar a altura do herói para 1,78 m e conferir no jogo real.
- [x] 15. Corrigir o roll dos braços em todos os clipes (ombreiras dentro do
      peito) e reduzir/baixar a aljava.
- [x] 16. Pose de mira procedural, retículo e trava no inimigo.
- [x] 17. Disparar flechas com dano, stamina e cooldown; mirar bloqueia o golpe
      corpo a corpo.

## Critério de aceite

- [x] Cabeça 2D acompanha o osso Head em Idle, Walk e Sword_Attack.
- [x] A vista da cabeça troca com o ângulo da câmera (frente/3-4/perfil/costas).
- [x] Cabelo escolhido tinge o sprite sem perder o sombreado pintado.
- [x] Altura e porte escalam o personagem e a cabeça juntos.
- [x] Colisão, câmera e ataque continuam iguais.
- [x] Nenhum erro de script/shader nos testes headless.
- [x] Tecido sem esticões em qualquer clipe da biblioteca.
- [ ] Pés 100% sem deslize (depende de rever a velocidade do jogo).
- [x] Arco e aljava aparecem no jogo, presos à mão e às costas.
- [x] Expressão muda em ataque, corrida, dano e morte.
- [x] Interact e Death01 tocam no gameplay; morte renasce com HP cheio.
- [x] Ombros abrem na pose parada; o peito não parece oco.
- [x] Segurar o botão direito puxa a corda, mostra a mira e trava no inimigo.
- [x] O clique esquerdo mirando dispara uma flecha que causa dano.
- [x] A aljava não aparece mais como uma mão atrás da cabeça.

## Em aberto

- Não existe clipe de arco na biblioteca: a puxada é procedural e some quando
  houver um clipe próprio.
- O respawn é fixo em (0, 0.5, 4); não há ponto de renascimento por zona.
- O lock-on manual e a câmera de terceira pessoa vivem em trabalho concorrente
  (Q/mouse do meio + `MainWorld.gd`); a mira automática do arqueiro funciona
  sem eles.
- Clipes de duas mãos/giro (`Idle_2hand`, `Charged_Spinning_Attack`) não estão
  ligados ao gameplay.
- A flecha é reta e infinita (sem gravidade nem munição); a aljava é visual.

## Notas durante a execução

- O GLB do arqueiro referencia texturas externas extraídas pelo importador
  (`archer_texture_pbr_*.png`). Apagar esses PNGs quebra o corpo em runtime;
  se sumirem, apagar o `.import` do GLB e reimportar recria os arquivos.
- O rig Mixamo importa em centímetros (Armature com escala ~0,0075). A arma é
  compensada em `WeaponPivot`; a cabeça e a aljava são posicionadas em
  coordenadas de mundo.
- Os ossos chegam ao Godot com underscore: `mixamorig_Head`, `mixamorig_RightHand`.
- O esqueleto fica girado 90° em X dentro da Armature; o eixo "para frente" dos
  ossos é **+Y local**, não Z. A medição de passo usa esse eixo e converte cm→m.
- O billboard nativo do `Sprite3D` não vale com `material_override`; o sprite é
  girado no eixo Y em `_process`.
- O retarget preserva o alvo com erro ~0°, mas ombros/quadril têm offsets de
  rest diferentes: por isso o tronco usa delta de mundo e os membros usam swing.
- 312 vértices ficaram sem peso no bind e travavam no repouso (esticões); o
  `ensure_weighted` os prende ao osso mais próximo.
- A capa tinha 1.705 vértices ligados a antebraço/mão nas costas; o
  `fix_back_cloth` move esse tecido para quadril/lombar.
- O `class_name PlayerVisual` não é confiável em headless com cache velho; o
  `Player.gd` usa `preload`.
- Expressões: a prancha de rostos é careca; o atlas compõe o rosto da expressão
  sobre a base com cabelo e recoleta a camada de cabelo por cima. O casamento é
  feito por registro de máscara de pele do queixo para baixo (IoU ~0,7).
- O arco é modelado no plano XY (limbos em Y), girado 90° em Z para ficar
  vertical na mão; o punho fica em `BOW_POSITION.y`.
- Roll dos braços: multiplicar o key de rotação por `Quaternion(UP, ângulo)` à
  direita preserva a direção do osso e gira só a malha em torno dele. O
  antebraço recebe o giro inverso para a mão não ser puxada para dentro.
- **Setup repetido acumulava o twist:** o `PackedScene` do GLB é cacheado e o
  `AnimationPlayer` compartilha a biblioteca de animações. A prévia da criação e
  o `apply_appearance` chamam `setup` duas vezes; sem duplicar a biblioteca, o
  twist ia a 84° em jogo (as prévias, com um setup só, pareciam certas). Agora
  cada setup duplica a biblioteca pristina (`_anim_source_cache`) antes de
  editar.
- A capa cobre o braço direito no Idle (o braço fica atrás do tecido). O
  `ArmPoseModifier` inclina os braços ~3° para frente e 4° para fora; na mira
  ele zera o peso para o `AimPoseModifier` posar os braços por inteiro. A
  inclinação era 9°, mas ela descolava a aba da ombreira e abria a frente do
  ombro; a abdução é que tira o braço de trás da capa.
- O arco na mira era posicionado com a mão do Idle: `_update_bow_aim` roda no
  `_process`, antes de o `SkeletonModifier3D` posar o esqueleto. O modificador
  agora guarda `aim_hand_world` e o `PlayerVisual` prende o arco nessa mão.
- `SkeletonModifier3D` roda depois do `AnimationPlayer`; no headless o callback
  não é chamado, então os testes chamam `_process_modification()` na mão.
- A flecha usa `intersect_ray` por quadro (não atravessa alvo rápido) e sobe a
  árvore de pais até achar `take_hit`.

## Resultado (ao concluir)

Concluído: corpo do arqueiro com rig Mixamo e 48 clipes, cabeça 2D de 4 vistas
com 5 expressões, arco recurvo e aljava procedurais, escala de 1,78 m, cabelo
tingível, Interact e Death01 ligados, morte com renascimento, roll dos braços
corrigido (peito/ombreiras) sem acumular entre setups, braços à frente da capa,
mira com puxada procedural, trava de alvo e flechas com dano. Testes headless
verdes (`test_player_visual`, `test_character_creation`, `test_player_states`,
`test_archery`, `calibrate_locomotion`); previews em `docs/personagens/`.
Pendências: clipe de arco próprio, deslize de pés em velocidade máxima, respawn
fixo e munição.
