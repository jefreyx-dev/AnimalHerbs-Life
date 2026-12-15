# Mobs e chefes HerbLife — lote completo

- **Status:** em execução
- **Dono:** agente `inimigos`
- **Criado:** 2026-12-14
- **Atualizado:** 2026-12-14
- **Área:** mobs / arte / integração

## Objetivo

Trazer para o jogo todos os mobs e chefes das pastas
`Projeto Game AI/AnimalsHerblife/mobs` e `.../boss`, com modelo, texturas,
imagens e animações organizados por criatura, rig/animação feitos no Blender
headless e integração de stats, spawns e drops.

O javali já tinha sido integrado antes e não foi refeito.

## Decisões

- **Fontes:** os GLBs Meshy novos de `cao raivoso`, `galo`, `rato`,
  `avestruz`, `cervo`, `elefante`, `iena` e `minhocoçu` batem com as
  referências. Os FBX antigos (Imp/Fox/Alpaca/Donkey/Cow/Wolf) ficaram fora
  do jogo por não corresponderem às espécies.
- **Quadrúpedes:** `cao_raivoso` e `iena` usam o rig do Wolf; `rato` usa o
  Fox; `cervo` usa o Deer; `elefante` usa o Bull. Pesos manuais por distância
  aos ossos deformáveis, como no javali (`ARMATURE_AUTO` falha em malha Meshy).
- **Aves:** `galo` e `avestruz` usam uma armadura bípede customizada (26 ossos)
  com os nomes de ossos do Fox/Deer. As ações do pack são aplicadas por nome;
  as asas usam a cadeia frontal e as pernas a cadeia traseira.
- **Minhocoçu:** cadeia customizada de 11 ossos em S (Base, Body, Back, Torso,
  Torso2, Torso3, Neck1, Neck2, Neck3, Head, Jaw) animada pelas ações do Wolf.
  A base de terra é mascarada para o osso estático `Base`.
- **Texturas:** todas as 4096 são reduzidas para 1024 e recarregadas do disco
  antes do export, como no javali.
- **Clipes:** `Idle`, `Walk`, `Run`, `Attack`, `Damage`, `Death` em todos os
  GLBs de jogo; `animations/<id>_animations.glb` guarda só a armadura.
- **Gameplay:** mobs pequenos em `SmallMob` (`cao_raivoso`, `galo`, `rato`) e
  chefes em `GiantMob` (`javali_anciao`, `avestruz`, `cervo`, `elefante`,
  `iena`, `minhocucu`). Drops de DNA por criatura e fusão data-driven em
  `GameState`; a HUD lista um botão por DNA disponível no inventário.

## Passos

- [x] 1. Inventariar os GLBs novos e confirmar visual contra as referências.
- [x] 2. Rigar `cao_raivoso`, `rato`, `cervo`, `iena` e `elefante` com
  `tools/blender/enemies/rig_quadrupedes.py`.
- [x] 3. Rigar `galo`, `avestruz` e `minhocucu` com
  `tools/blender/enemies/rig_aves_verme.py`.
- [x] 4. Organizar `models/`, `textures/`, `images/previews/` e
  `animations/` em cada pasta, com README por criatura.
- [x] 5. Integrar visuais, specs de colisão/velocidade, spawns no
  `MainWorld`, drops de DNA e fusões.
- [x] 6. Validar import headless, instanciar todos os visuais/mobs/chefes,
  medir velocidades naturais e renderizar showcase no Godot.
- [ ] 7. Revisar escala/leitura top-down em jogo com o humano e ajustar.

## Critério de aceite

- [x] Os 8 novos GLBs têm skin, seis clipes e texturas 1024.
- [x] Todos os mobs/chefes instanciam no Godot sem erro de parse/runtime.
- [x] Spawns, stats, DNA e fusões ligados no mundo.
- [x] `Main.tscn` abre no Godot headless sem erro.
- [ ] Aprovação visual do humano em jogo.

## Notas durante a execução

- O GLB do cão é estático (39.684 vértices / 50.000 triângulos); o rig do Wolf
  foi encaixado por altura. O mesmo vale para os demais Meshy.
- O `galo` tem asas com garras na malha; a cadeia frontal do Fox dá um
  movimento de asa/braço aceitável para um mutante zumbi.
- O `minhocoçu` tem boca aberta e base de terra; a base fica rígida e o corpo
  balança, ataca e tomba nos clipes.
- Velocidades naturais medidas no Godot pelo pé traseiro:
  cão 0,80/1,81 m/s, rato 0,46/1,05, galo 0,25/0,94, avestruz 0,53/3,27,
  cervo 1,12/3,66, elefante 1,49/3,92, iena 1,68/3,79 (walk/run).
- O showcase de validação foi gerado em
  `C:\Users\User\AppData\Local\Temp\opencode\showcase_animals.png`.
- Commit `3409343` publicado em `main`; falta só a aprovação visual do humano
  para fechar o passo 7.
- Scripts: `rig_quadrupedes.py`, `rig_aves_verme.py` e `rig_cao_raivoso.py`.
