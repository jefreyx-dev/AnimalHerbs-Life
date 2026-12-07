# Handoff — protótipo

_Atualizado: 2026-12-06_

## Estado atual

Render simplificado e scripts de gameplay com uma passada de higiene estática. Nada foi executado no Godot nesta sessão (pedido do humano: ler código e simplificar, sem medir/testar).

## Última sessão

- `perf(render)` `722d6b2`: MSAA off, sombra Soft Very Low, 2 splits, SSAO off, materiais do blockout compartilhados por albedo/roughness.
- `fix(scripts)` `53c38e9`: descarta interagíveis liberados no prompt; tipa player como `PlayerController` em mobs/zonas.
- `fix(scripts)` `7b68422`: timer de cultivo com `<= 0.0`, rank da fusão clampado, autoshot em `user://prints` com guarda para imagem nula.
- Planos de console e render atualizados com o que foi feito e o que ficou adiado.

## Próximo passo

1. Rodar o jogo (F5) e capturar o Output real em `docs/desenvolvimento/pesquisa/2026-12-06-log-console.md` — passos 1, 3 e 6 do plano de console.
2. Decidir com o humano sobre desligar `sdfgi_enabled`/`ssil_enabled` em `MainWorld.gd` (maior custo restante, muda o look da caverna).
3. Definir a máquina de referência dos 60 fps antes de fechar o plano de render.

## Bloqueios e dúvidas

- `assets/ui/ui_theme.tres` está untracked e é carregado por `HUD.gd`/`TurnBattle.gd`; a frente de UI precisa commitá-lo junto, senão vira erro de recurso.
- `HUD.gd` e `TurnBattle.gd` têm mudanças não commitadas de outro agente — não tocar/commitar por cima.

## Onde parei

Commits `722d6b2`, `53c38e9`, `f8bbef1`, `e31d8a4` e `7b68422` em `main`. Planos de console e render ainda abertos (faltam execução real e medição). `Player.gd`, `project.godot`, `HUD.gd` e `TurnBattle.gd` estão com outros agentes — não editar por cima.
