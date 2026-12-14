# Boss — Javali Cogumelo Ancião

Plano para adicionar o javali cogumelo (Meshy, malha estática) como chefe de
mundo aberto, com rig e animações de quadrúpede feitos no Blender headless.

- **Status:** em execucao
- **Dono:** agente `inimigos`
- **Criado:** 2026-12-14
- **Atualizado:** 2026-12-14
- **Área:** mobs / arte

## Objetivo

Trazer o javali de `Projeto Game AI/AnimalsHerblife/boss/javali` para o jogo:
organizar modelo, imagens e animações em pastas separadas, rigar a malha
estática e aplicar clipes de idle, walk, run, ataque, dano e morte, e integrar
como `GiantMob` com batalha por turnos.

## Decisões

- **Rig:** a armadura do Bull (`animais/glTF/Bull.gltf`, 42 ossos) é a fonte
  mais próxima de um javali. O Bull fornece `Attack_Headbutt`, `Gallop`,
  `Walk`, `Idle`, `Death` e `Idle_HitReact`. `inimigos pequenos` só tem
  `.blend`/`.obj` e o Bestiary só tem Imp/Puglin, sem clipes melhores.
- **Pesos:** `ARMATURE_AUTO` falhou silenciosamente (peso total 0); os pesos
  são calculados por distância aos 30 ossos deformáveis (3 vizinhos, queda
  cúbica), o que segura a malha de 50 mil triângulos.
- **Encaixe:** armadura do Bull escalada em 0.16 e centralizada no javali;
  clipes com trilhas de location escaladas junto. No jogo o modelo recebe
  escala 2.1 / 0.817 ≈ 2.57, ficando com 2,1 m de altura.
- **Pastas:** `assets/enemies/boss/javali/{models,textures,images,animations}`.
- **Texturas:** as três PNGs 4096 são reduzidas para 1024 e recarregadas do
  disco antes do export (senão o exportador usa os bytes packed originais).
- **Clipes no GLB:** `Idle`, `Walk`, `Run` (Gallop), `Attack` (Headbutt),
  `Damage` (HitReact1), `Death`.
- **Gameplay:** `GiantMob` com `mob_id = "javali_anciao"` usa
  `JavaliVisual.gd`; os demais ids mantêm o colosso de caixas. O chefe
  aparece no mundo em `(-20, 0, 17)`, tem 420 HP, 26 ATK e dropa
  `dna_javali`.

## Passos

- [x] 1. Inventariar a pasta fonte e confirmar que o GLB é estático (0 skins,
  0 animações, 3 texturas 4096).
- [x] 2. Medir o Bull, casar altura/origem e testar pesos manuais com renders
  das seis poses.
- [x] 3. Criar `tools/blender/enemies/rig_javali.py`, separar pastas e exportar
  `javali.glb` (6.3 MB) + `javali_animations.glb` + previews.
- [x] 4. Integrar `JavaliVisual.gd` no `GiantMob`, spawnar no `MainWorld` e
  ligar o drop `dna_javali` (GameState + HUD).
- [ ] 5. Revisar o chefe em jogo com o humano (escala, contraste e agressão)
  e ajustar o que for pedido.

## Critério de aceite

- [x] O javali aparece no mundo com idle/walk/run animados e vira para o
  jogador.
- [x] A cabeçada toca antes da troca para a batalha por turnos.
- [x] `javali.glb` tem skin, seis clipes e texturas 1024.
- [ ] Leitura top-down aprovada pelo humano.
- [x] Sem erro de import/parse no Godot headless.

## Notas durante a execução

- O GLB original tem 41,6 MB, 42.740 vértices e 50.000 triângulos; depois do
  rig e texturas 1024 o GLB de jogo ficou em 6,3 MB.
- `image.scale()` + `image.save()` não bastam: o exportador glTF reaproveita
  o buffer packed. A solução foi recarregar as PNGs 1024 do disco e trocar as
  imagens antes do export.
- Velocidade natural dos clipes no javali (medida em Godot pelo pé da frente):
  Walk ≈ 0,76 m/s e Run ≈ 1,87 m/s. O playback acelera até 2,2× para
  acompanhar a perseguição de 4,2 m/s.
- O script é `tools/blender/enemies/rig_javali.py`; os previews ficam em
  `assets/enemies/boss/javali/images/`.
