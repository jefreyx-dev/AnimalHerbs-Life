# Handoff — inimigos

_Atualizado: 2026-12-14_

## Estado atual

Os quatro animais zumbis originais continuam em `SmallMob`/`ZombieVisual`.
Agora o mundo também tem:

- **Mobs pequenos:** `cao_raivoso`, `galo` e `rato`, com GLB rigado e seis
  clipes cada.
- **Chefes:** `javali_anciao` (já existente), `avestruz`, `cervo`, `elefante`,
  `iena` e `minhocucu`, todos em `GiantMob` com GLB rigado, batalha por turnos
  e drop de DNA próprio.

O javali não foi refeito. A batalha por turnos continua sem modelo 3D.

## Última sessão

- Novos GLBs Meshy confirmados contra as referências: cão, galo, rato,
  avestruz, cervo, elefante, iena e minhocoçu.
- `tools/blender/enemies/rig_quadrupedes.py` riga os quadrúpedes com Wolf
  (cão/iena), Fox (rato), Deer (cervo) e Bull (elefante).
- `tools/blender/enemies/rig_aves_verme.py` monta armaduras bípedes para galo
  e avestruz e uma cadeia em S para o minhocoçu; a base do verme fica rígida.
- Pastas organizadas em `assets/enemies/{mobs,boss}/<id>/{models,textures,
  images,animations}` com README por criatura.
- `RiggedAnimalVisual.gd` concentra escala, toon/contorno, loop e transições;
  cada criatura tem um script curto com `model_path`, altura e velocidades.
- `SmallMob` ganhou `galo`/`rato`, stats por `enemy_id` e `dna_drop`/
  `dna_name` configuráveis. `GiantMob` agora instancia qualquer visual do mapa
  `RIGGED_VISUALS` e usa `rigged_visual` no lugar de `javali_visual`.
- `MainWorld` spawna os três mobs novos e os cinco chefes novos; o javali
  continua em `(-20, 0, 17)`.
- `GameState` ganhou `DNA_FUSION_SPECS` data-driven para todos os animais;
  `TurnBattle` deriva o `animal_id` do `dna_drop`. A HUD lista um botão por
  DNA presente no inventário em `HFlowContainer`.

## Validação

- `godot --headless --import` sem erro.
- `tests/_diag_all_animals.tscn`: todos os 9 visuais instanciam, têm os seis
  clipes e os mobs/chefes montam o visual correto.
- `tests/_diag_fusion.tscn`: as 11 fusões de DNA retornam nome e skill.
- `Main.tscn` headless (`--quit-after 120`) imprime `MAINWORLD READY` sem erro.
- Showcase renderizado em
  `C:\Users\User\AppData\Local\Temp\opencode\showcase_animals.png`.
- Velocidades naturais medidas no Godot e gravadas nos scripts de visual.
- Lote publicado em `main` no commit `3409343`.

## Próximo passo

Revisar em jogo com o humano: escala relativa (principalmente rato/galo),
leitura top-down, agressão dos chefes e se o minhocoçu deslizando com a base
rígida funciona visualmente. Ajustar raios/velocidades/spawns se pedido.

## Bloqueios e dúvidas

- Aprovação visual humana do lote (passo 7 do plano novo).
- O passo 3 do plano de zumbis e o passo 5 do plano do javali continuam
  pendentes de aprovação visual.

## Onde parei

- `docs/planos/em-execucao/2026-12-14-mobs-bosses-herblife.md`
- `docs/planos/em-execucao/2026-12-14-boss-javali.md`
- `docs/planos/em-execucao/2026-12-09-inimigos-zumbi.md`
