# Handoff — inimigos

_Atualizado: 2026-12-09_

## Estado atual

4 GLBs low-poly gerados e previews revisados. Nada integrado ao Godot ainda.

## Última sessão

- Board "animais zombie" analisado; pins de ambientação separados das criaturas.
- 4 modelos gerados no Blender 5.3 com `tools/blender/enemies/gerar_inimigos_zumbi.py`:
  hound (1.192 tri), moss wolf (960), rabbit (656), spider (972).
- Cada pasta em `assets/enemies/zombie/` tem `.glb`, `.blend`, preview 3/4, topo e README.
- Os subagentes caíram por limite de uso; a geração foi feita localmente.

## Próximo passo

Revisar `docs/desenvolvimento/arte/inimigos/contato_primeira_leva.jpg` e aprovar
silhueta/paleta. Depois integrar um `ZombieVisual.gd` no `SmallMob`, aplicando
`player_toon`, mantendo o rig primitivo como fallback.

## Bloqueios e dúvidas

Nenhum bloqueio técnico. O passo 3 do plano aguarda aprovação visual do humano.
A divergência D011 não afeta esta leva: cor chapada/faceta, sem textura pintada.

## Onde parei

`docs/planos/em-execucao/2026-12-09-inimigos-zumbi.md`
