# Handoff — protótipo

_Atualizado: 2026-12-06_

## Estado atual

Render simplificado e scripts de gameplay com uma passada de higiene estática. Nada foi executado no Godot nesta sessão (pedido do humano: ler código e simplificar, sem medir/testar).

## Última sessão

- `perf(render)` `722d6b2`: MSAA off, sombra Soft Very Low, 2 splits, SSAO off, materiais do blockout compartilhados por albedo/roughness.
- `fix(scripts)` `53c38e9`: descarta interagíveis liberados no prompt; tipa player como `PlayerController` em mobs/zonas.
- `fix(scripts)` `7b68422`: timer de cultivo com `<= 0.0`, rank da fusão clampado, autoshot em `user://prints` com guarda para imagem nula.
- `fix(mobs)` `83a4dc6`: mob que abre batalha não chama mais `move_and_slide()` com a cena fora da árvore (erro real capturado no console).
- `perf(render)` `f4c1ee1`: SDFGI e SSIL desligados para o humano comparar look e custo.
- Planos de console e render atualizados; máquina de referência registrada no `docs/contexto.md`.

## Próximo passo

1. Rodar o jogo (F5) e capturar o Output completo em `docs/desenvolvimento/pesquisa/2026-12-06-log-console.md` — passos 1, 3 e 6 do plano de console. Já há uma captura parcial com o erro do `GiantMob`.
2. O humano está comparando o look sem SDFGI/SSIL; aguardar feedback ("um pouco duro" após MSAA off — se for serrilhado, testar FXAA).
3. Máquina de referência definida (Ryzen 5 3400G / Vega iGPU / 8 GB); validar se 60 fps em 1600×900 é viável ou se precisa baixar a resolução interna.

## Bloqueios e dúvidas

- `assets/ui/ui_theme.tres` está untracked e é carregado por `HUD.gd`/`TurnBattle.gd`; a frente de UI precisa commitá-lo junto, senão vira erro de recurso.
- `HUD.gd` e `TurnBattle.gd` têm mudanças não commitadas de outro agente — não tocar/commitar por cima.

## Onde parei

Commits `722d6b2`, `53c38e9`, `f8bbef1`, `e31d8a4` e `7b68422` em `main`. Planos de console e render ainda abertos (faltam execução real e medição). `Player.gd`, `project.godot`, `HUD.gd` e `TurnBattle.gd` estão com outros agentes — não editar por cima.
