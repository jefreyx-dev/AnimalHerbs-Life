# Personagens: guerreira do machado e esquilo tekko

- **Status:** concluído
- **Dono:** `agentes/personagem`
- **Criado:** 2026-12-14
- **Concluído:** 2026-12-14
- **Área:** player

## Objetivo

Somar dois heróis selecionáveis à arqueira: a **guerreira do machado dourado**
(combo de três golpes e trança que balança com o vento) e o **esquilo tekko**
(manopla de garras, golpes rápidos e rabo que balança). A escolha acontece na
criação de personagem e a arqueira continua funcionando como antes.

## Decisões

1. **Fontes:** corpos de `personagens/2` (machado, 40.934 verts, 1,133 m,
   T-pose) e `personagens/3` (esquilo, 41.938 verts, 0,897 m, A-pose com rabo).
   Os dois são estáticos: sem rig, sem clipes e sem cabeça (o 2 não tem cabeça;
   o 3 tem cabeça 3D).
2. **Rig:** `tools/blender/build_character.py` generaliza o pipeline do arqueiro
   (proxy voxel + transferência de pesos + esqueleto Mixamo do
   `2hand Idle.fbx`). O machado entra com `--arm-angle 12`; o esquilo com
   `--arm-angle 34 --tail`, que cria `mixamorig:Tail`/`Tail2` e pinta 9.305
   verts do rabo. Ver D017.
3. **Clipes:** `tools/blender/bake_animations.py` recebeu `--out-name`,
   `--anim-dir` e `--fbx-dir`, então os dois GLBs saem com 48 clipes cada
   (locomoção UAL + clipes espanhóis + Mixamo). Combo do machado:
   `Stepping_Diagonal_Chop` → `Low_Lunging_Strike` → `Charged_Spinning_Attack`.
   Combo do esquilo: `Punch_Jab` → `Punch_Cross` → `Charged_Spinning_Attack`.
4. **Catálogo:** `scripts/CharacterCatalog.gd` descreve id, nome, retrato,
   modelo, atlas de cabeça (quando existe), arma, clipes e números do combo
   (dano, stamina, velocidade, alcance), altura-alvo e acessórios (trança/rabo).
   `GameState.appearance_character` guarda a escolha; a criação ganhou a linha
   **PERSONAGEM** com os retratos.
5. **Cabeça:** a guerreira usa cabeça 2D como a arqueira, gerada só das artes
   dela (`tools/build_head_atlas_heroine.py`): frente e costas do corpo inteiro
   mais a prancha de expressões, com o rosto registrado pela silhueta de pele e
   o cabelo repintado por cima. O esquilo **não** usa cabeça 2D: o modelo já tem
   cabeça 3D.
6. **Armas procedurais:** `WeaponBuilder.build_axe()` (lâminas em leque, cabo com
   couro, espigão e penas) e `build_tekko()` (manopla afunilada, correias e três
   garras em prisma plano). As lâminas usam `_flat_prism`, agora triangulado com
   `Geometry2D.triangulate_polygon` para aceitar polígono côncavo.
7. **Combo:** o Player ganhou janela de encadeamento de 0,55 s, fila de input
   (apertar no meio do golpe emenda o próximo) e dano/stamina por passo vindos
   do catálogo. O último passo fecha o combo; sem janela, volta ao primeiro. A
   arqueira tem um passo só e nunca encadeia.
8. **Acessórios:** a trança é 3D procedural (12 gomos achatados presos ao osso
   `Head`) e balança com vento + inércia; o rabo do esquilo usa
   `scripts/WindSwayModifier.gd` (giro somado em `Tail`/`Tail2` depois do
   `AnimationPlayer`). Ver D017.
9. **Mira:** só a arqueira mira. `Player` só ativa `aiming` quando
   `player_visual.has_bow()`, então machado e tekko batem direto, sem retícula.

## O que existe hoje

- `assets/characters/axe/axe.glb` (48 clipes, textura 1024), `head/head_atlas.png`
  (4 vistas × 5 expressões), `head/head_hair_mask.png` e `portrait.png`.
- `assets/characters/tekko/tekko.glb` (48 clipes, rabo rigado) e `portrait.png`.
- `assets/characters/archer/portrait.png` para a linha de personagens.
- `scripts/CharacterCatalog.gd`, `scripts/WindSwayModifier.gd` e
  `tests/test_character_roster.gd` (catálogo, armas, cabeça, trança, rabo e
  combo).
- `tests/preview_characters.gd` gera `docs/personagens/roster.png` (frente e
  costas dos três).
- `tools/blender/build_character.py`, `tools/blender/inspect_model.py`,
  `tools/blender/test_tail.py` e `tools/build_head_atlas_heroine.py`.

## Critério de aceite

- [x] A criação lista os três heróis com retrato e troca o modelo ao vivo
- [x] Machado e tekko encadeiam três golpes com dano/stamina por passo
- [x] A trança da guerreira e o rabo do esquilo balançam
- [x] A arqueira continua com arco, mira e flecha
- [x] Testes headless verdes e `Main.tscn` abre
- [x] Handoff atualizado e commit feito

## Notas durante a execução

- O `--arm-angle` do esquilo (34°) afasta os braços do tronco porque o corpo é
  curto e o rabo empurra a silhueta para trás; com 12° o braço encostava na
  saia.
- A primeira versão da lâmina do machado saía preta: o `_flat_prism` fatiado em
  leque estava com a ordem dos triângulos invertida para o Godot. A correção
  trocou a fatição por triangulação de polígono.
- A trança curta (8 gomos) parava na cintura; a referência vai até a coxa.
  Ficou com 12 gomos (~0,70 m) e a cor padrão acompanha o cabelo.
- O tekko gira 0°: o +Y do osso da mão do Mixamo aponta para os dedos, então as
  garras caem para baixo e o cano cobre o antebraço. A tentativa com 180° deixava
  as garras subindo pelo peito.
- A arma não pode ser escalada como o corpo: o `BoneAttachment3D` herda a escala
  do esqueleto em centímetros e o `WeaponPivot` compensa com `1/escala`.

## Resultado (ao concluir)

Entregue: catálogo de três heróis, escolha na criação com retratos, modelos
rigados e assados (machado e esquilo), cabeça 2D só para a guerreira, machado e
tekko procedurais, combo de três golpes com janela e fila de input, trança e
rabo procedurais, mira restrita à arqueira e o teste `test_character_roster`.
Testes headless verdes (`test_character_roster`, `test_player_visual`,
`test_character_creation`, `test_player_states`, `test_archery`,
`calibrate_locomotion`); `docs/personagens/roster.png` mostra os três.

Pendências: clipes de combo ainda são os da UAL/espanhóis (sem clipe dedicado de
tekko), a trança não colide com o corpo, e o ataque do machado é de uma mão
enquanto os clipes são de duas (a mão esquerda acompanha o clipe, mas não segura
o cabo).
