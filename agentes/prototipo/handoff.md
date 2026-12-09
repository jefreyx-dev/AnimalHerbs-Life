# Handoff — protótipo

_Atualizado: 2026-12-09_

## Estado atual

Render simplificado e com FXAA; scripts de gameplay sem os erros conhecidos. Smoke test headless e import do editor limpos em 09/12, depois da integração do personagem novo. Falta só o fluxo interativo com log completo.

## Última sessão (09/12)

- `d0fb413` `perf(render)`: FXAA ligado em `MainWorld._ready` para suavizar o 3D sem MSAA (feedback "um pouco duro").
- `bff1d3d` `fix(player)`: rig do companheiro não duplica mais quando `herbbeasts_changed` dispara duas vezes no mesmo frame.
- `7366ee7` `fix(player)`: ataque não acessa `global_position`/`get_tree()` depois que a cena sai da árvore (segundo erro real do console, `Player.gd:358`).
- Validação: `godot --headless --path . --quit-after 180` → só `MAINWORLD READY`; `--editor --quit` → nenhum erro/aviso de import.

## Sessões anteriores

- `722d6b2`: MSAA off, sombra Soft Very Low, 2 splits, SSAO off, materiais compartilhados.
- `f4c1ee1`: SDFGI e SSIL desligados (teste de look/custo).
- `83a4dc6`: `GiantMob` não chama `move_and_slide()` depois de trocar de cena.
- `7b68422`: timer `<= 0.0`, rank clampado, autoshot em `user://prints`.
- `53c38e9`: instância liberada no prompt + tipagem `PlayerController`.

## Próximo passo

1. Rodar o jogo (F5) e colar o Output completo em `docs/desenvolvimento/pesquisa/2026-12-06-log-console.md` — passos 1, 3 e 6 do plano de console.
2. Dizer se o FXAA melhorou o "duro" ou se borrou. Se ainda estiver duro, o próximo alvo é contraste/luz (tonemap/exposição), não serrilhado.
3. Validar os 60 fps no Ryzen 5 3400G / Vega iGPU; se não der em 1600×900, testar resolução interna menor.

## Bloqueios e dúvidas

- `project.godot` tem uma alteração não commitada de outro agente (remoção de `window/stretch/mode` e `msaa_3d=0`, ambos default) — não commitar por cima sem saber.
- `assets/animals/`, `assets/enemies/`, `assets/items/` etc. estão untracked, vindos da frente de personagem — não são meus.
- `TurnBattle.gd` ainda tem screenshot em caminho absoluto e `get_image()` sem guarda; arquivo não é mais meu, mas fica registrado.

## Onde parei

Commits até `bff1d3d` em `main`. Planos de console e render abertos; ambos dependem de validação visual/interativa do humano.
