# Handoff — inimigos

_Atualizado: 2026-12-09_

## Estado atual

Referências do board analisadas; 4 modelos em produção por subagentes. Nada integrado ao Godot ainda.

## Última sessão

- Li contexto, decisões D011/D012 e o estado dos mobs primitivos.
- Extraí os 10 pins do board "animais zombie" em reloads (6 por carga anônima).
- Criei o plano e disparei 2 subagentes: canídeos (cão + lobo de musgo) e pequenos (coelho + aranha).

## Próximo passo

Revisar os GLBs/previews em `assets/enemies/zombie/`. Aprovar silhueta e paleta; depois integrar `ZombieVisual.gd` no `SmallMob`, mantendo o rig primitivo como fallback.

## Bloqueios e dúvidas

Nenhum. A divergência D011 não bloqueia porque esta leva usa cor chapada/faceta, sem textura pintada.

## Onde parei

`docs/planos/em-execucao/2026-12-09-inimigos-zumbi.md`
