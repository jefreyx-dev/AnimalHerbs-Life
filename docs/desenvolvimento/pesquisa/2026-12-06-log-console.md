# Log do console — 2026-12-06

Arquivo de destino do passo 1 do plano `docs/planos/em-execucao/2026-12-06-console-limpo.md`.

> **Status:** captura parcial. O humano colou dois erros; o restante do Output ainda não foi anexado.

## Saída

```
1. E 0:02:21:682   GiantMob.gd:115 @ _physics_process(): Condition "!is_inside_tree()" is true. Returning: Transform3D()
  <Fonte em C++>scene/3d/node_3d.cpp:649 @ get_global_transform()
  <Rastreamento de Pilha>GiantMob.gd:115 @ _physics_process()

2. E 0:03:04:933   Player.gd:358 @ _perform_attack(): Condition "!is_inside_tree()" is true. Returning: Transform3D()
  <Fonte em C++>scene/3d/node_3d.cpp:649 @ get_global_transform()
  <Rastreamento de Pilha>Player.gd:358 @ _perform_attack()
                Player.gd:290 @ _physics_process()
```

## Classificação

| Linha | Tipo | Causa | Correção |
|---|---|---|---|
| `GiantMob.gd:115` | erro de fluxo | O mob entra em batalha dentro do próprio `_physics_process`; `change_scene_to_file` tira a cena da árvore e o `move_and_slide()` logo depois falha com `!is_inside_tree()`. | `return` após `_start_turn_battle` + guarda `not is_inside_tree()` no topo do processo. |
| `Player.gd:358` | erro de fluxo | O ataque acerta um mob que abre batalha; o fluxo continua e acessa `global_position` / cria timer com a cena saindo da árvore. | Posição e `SceneTree` capturadas antes dos hits; guards de `is_inside_tree()` após cada hit, após o await e no topo do `_physics_process`. |

## Próximo

- Recolher o Output completo (explorar → inventário → interação → batalha → voltar) para confirmar que não sobrou outro erro.
