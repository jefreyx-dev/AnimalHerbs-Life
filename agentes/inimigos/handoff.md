# Handoff — inimigos

_Atualizado: 2026-12-11_

## Estado atual

Os quatro animais zumbis estão integrados ao mundo via `SmallMob` e
`ZombieVisual.gd`. A batalha por turnos ainda não mostra o modelo 3D.

## Última sessão

- `scripts/ZombieVisual.gd` carrega hound, moss wolf, rabbit e spider, aplica
  `player_toon` com contorno e anima os pivôs (pernas, cauda, mandíbula,
  orelhas, fangas e corpo) sem rig/UAL.
- `SmallMob` ganhou `enemy_id`, colisão por criatura e fallback para o rig
  primitivo de caixas.
- `MainWorld` spawna as quatro silhuetas em zonas diferentes.
- Validação: execução headless limpa e showcase 3D renderizado no Godot.

## Próximo passo

Revisar a leitura top-down no jogo e aprovar silhueta/paleta. Depois:
1. usar os modelos na batalha por turnos;
2. separar stats/zona/drop por `enemy_id`;
3. montar o preview top-down no mundo.

## Bloqueios e dúvidas

O passo 3 do plano ainda aguarda aprovação visual do humano. O código está
funcional, mas a câmera top-down pode pedir ajuste de escala/contraste.

## Onde parei

`docs/planos/em-execucao/2026-12-09-inimigos-zumbi.md`
