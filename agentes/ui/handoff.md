# Handoff — UI

_Atualizado: 2026-12-06_

## Estado atual

HUD e batalha são **asset-driven**. O kit do forge2D está em `assets/ui/` (24 peças + 8 ícones 64×64), com `ui_theme.tres`, atlas e JSON. Não há `StyleBoxFlat`, `ColorRect` decorativo nem `Polygon2D` no HUD. A fonte ainda é a padrão do Godot.

## Última sessão

- Inventário em `docs/desenvolvimento/arte/ui-inventario.md`.
- Spec visual fechada em `docs/desenvolvimento/arte/ui-spec.md`.
- Kit gerado fora do repo em `Projeto Game AI\AnimalsHerblife\game_icons\ui` (gerador `tools/generate_ui.py`).
- `HUD.gd` reescrito sobre `ui_theme.tres`; slots com hover e clique; barras com texto.
- `TurnBattle.gd` usando o mesmo painel/botões; textos longos de skill cabem.
- Import nearest global + imports de UI sem `fix_alpha_border`.
- Validado com `autoshot` em 1600×900 e 1280×720.
- Commit: `a806c1f art(ui): entrega kit pixel art e HUD baseado em assets`.

## Próximo passo

1. Fonte bitmap própria (com acentos pt-BR) para fechar o critério “visual 100% assets”; depois mover o plano para `concluidos/`.
2. Opcional: carregar do atlas em runtime se o profiling pedir.

## Bloqueios e dúvidas

- Sem bloqueio técnico. A fonte bitmap é o único item aberto do plano.

## Onde parei

Passos 1–7 do plano `2026-12-06-ui-forge2d.md` marcados. Critério de aceite pendente apenas na tipografia.
