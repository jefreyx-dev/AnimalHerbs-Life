# Memória durável — UI

## Padrões do projeto que uso

- `HUD.tscn` tem só um `CanvasLayer`; a UI nasce em `HUD.gd` (`_build_hud`): barras, hotbar, prompt, painel lateral com inventário/canteiros/fusão.
- `TurnBattle.gd` também monta a própria UI em código.
- Resolução base 1600×900, stretch `canvas_items`.

## Armadilhas

- `HUD._process` faz polling de input e `_refresh_side_panel()` recria nós: cuidado ao reescrever para não piorar o frame time.
- Assets atuais em `assets/ui/` são provisórios; conferir com o humano antes de descartar.
- `StyleBoxFlat` e `ColorRect` são o que precisa sair — não só trocar cor.

## Caminhos e comandos úteis

- Ícones/UI no forge2D: `Projeto Game AI\AnimalsHerblife\game_icons`
- Spec de arte: `docs/desenvolvimento/arte/direcao-de-arte-fase-1.md`

## Decisões que me afetam

- D005 — UI final vem de assets, não de código
- D006 — pixel art alta densidade, sem dithering, UI minimalista
