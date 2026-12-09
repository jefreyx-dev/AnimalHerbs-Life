# Histórico — protótipo

## 2026-12-06

- Fez: recebeu a pasta de agente e os planos de console limpo e otimização de render.
- Resultado: nada alterado no projeto ainda.
- Commit(s): `docs(agentes): cria agentes de personagem, ui e prototipo`.
- Aprendizado: —

- Fez: leitura estática dos scripts e simplificação do render, sem rodar Godot.
- Resultado: MSAA/SSAO off, sombras mais leves, 2 splits, materiais compartilhados; corrigida instância liberada no prompt e tipagem do player em mobs/zonas.
- Commit(s): `722d6b2`, `53c38e9`, `f8bbef1`, `e31d8a4`.
- Aprendizado: `directional_shadow_mode` não é Project Setting no Godot 4 — é propriedade do `DirectionalLight3D`. `ui_theme.tres` untracked quebra `HUD`/`TurnBattle` se não for commitado junto com a UI.

- Fez: segunda passada de correções estáticas (timer, rank, autoshot), sem rodar Godot.
- Resultado: `<= 0.0` no timer, `clampi` no rank da fusão, autoshot em `user://prints` com guarda de imagem nula.
- Commit(s): `7b68422`.
- Aprendizado: agentes paralelos estão mexendo em `Player.gd`/`project.godot`/`HUD.gd`/`TurnBattle.gd`; checar `git status` antes de editar para não sobrescrever.

- Fez: leu o primeiro log real, corrigiu o erro do `GiantMob` e desligou SDFGI/SSIL a pedido do humano.
- Resultado: fim do erro `!is_inside_tree()` no `move_and_slide`; cena sem GI dinâmico para comparar look; máquina de referência registrada.
- Commit(s): `83a4dc6`, `f4c1ee1`.
- Aprendizado: `change_scene_to_file` pode remover a cena antes do fim do `_physics_process`; sempre retornar logo após trocar de cena.

- Fez: smoke test headless/import depois da integração do personagem, FXAA para o "duro" e correção do rig duplicado do companheiro.
- Resultado: `MAINWORLD READY` sem erros; FXAA ligado; companheiro não duplica mais.
- Commit(s): `d0fb413`, `bff1d3d`.
- Aprendizado: `call_deferred` de um método do Player precisa ser chamado no próprio Player, não no `get_parent()`; rodar headless pegou isso na hora.

- Fez: corrigiu o erro `Player.gd:358` do console (ataque durante troca de cena).
- Resultado: posição/tree capturadas antes dos hits e guards de `is_inside_tree()` no ataque e no `_physics_process`.
- Commit(s): `7366ee7`.
- Aprendizado: qualquer fluxo que possa abrir batalha (ataque/interação) precisa parar de mexer no mundo assim que a cena sai da árvore.
