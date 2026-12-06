# Memória durável — UI

## Padrões do projeto que uso

- `HUD.tscn` tem só um `CanvasLayer`; a UI nasce em `HUD.gd` (`_build_hud`) e agora vive sob um `Control` `UiRoot` com `theme = ui_theme.tres`.
- `TurnBattle.gd` monta a UI em um `Control` raiz com o mesmo tema.
- Resolução base 1600×900, stretch `canvas_items`; validar também em 1280×720.
- Kit nativo 1×, grade 4 px, sem dithering. Ícones 64×64; 32×32 no inventário (2:1).

## Armadilhas

- `HUD._process` faz polling de input e `_refresh_side_panel()` recria nós: cuidado ao mexer para não piorar o frame time.
- Os assets em `assets/ui/` **não são mais provisórios**. A fonte de verdade está em `...\game_icons\ui`; não descartar sem falar com o humano.
- `StyleBoxFlat` e `ColorRect` continuam proibidos no HUD (D005). Cores e estilos agora ficam no tema, não no script.
- `divider_*.png` dentro de `HBoxContainer` estica na vertical se não tiver `size_flags_vertical = SIZE_SHRINK_CENTER`.
- `TextureProgressBar` corta o preenchimento da esquerda para a direita; o preenchimento tem margem transparente de 4 px.
- Import de UI: `compress/mode=0`, `mipmaps/generate=false`, `fix_alpha_border=false`, `detect_3d/compress_to=0`; filtro global nearest.

## Caminhos e comandos úteis

- Fonte do kit: `Projeto Game AI\AnimalsHerblife\game_icons\ui` + `tools/generate_ui.py`.
- Tema: `assets/ui/ui_theme.tres`.
- Spec: `docs/desenvolvimento/arte/ui-spec.md`.
- Inventário: `docs/desenvolvimento/arte/ui-inventario.md`.
- Atlas: `assets/ui/atlas/ui_atlas.json` e `icons_atlas.json`.
- Autoshot: criar `autoshot.flag` na raiz e rodar o jogo; capturas vão para `C:\Users\User\Desktop\AnimalHerbs\prints\`.

## Decisões que me afetam

- D005 — UI final vem de assets, não de código.
- D006 — pixel art alta densidade, sem dithering, UI minimalista.
