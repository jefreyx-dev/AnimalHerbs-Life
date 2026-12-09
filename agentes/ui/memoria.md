# Memória durável — UI

## Padrões do projeto que uso

- `HUD.tscn` tem só um `CanvasLayer`; a UI nasce em `HUD.gd` (`_build_hud`) e agora vive sob um `Control` `UiRoot` com `theme = ui_theme.tres`.
- `TurnBattle.gd` monta a UI em um `Control` raiz com o mesmo tema.
- Resolução de referência 1600×900, stretch `disabled` (D008); a UI renderiza na resolução nativa e precisa caber em 1280×720.
- Kit nativo 1×, grade 4 px, sem dithering. Ícones 64×64; 32×32 no inventário (2:1).
- Tipografia: Silkscreen (títulos/status) + Pixelify Sans (corpo/botões/números), OFL, em `assets/ui/fonts/`; tamanhos 20/15/10 (D009).
- Criação de personagem: `scripts/CharacterCreation.gd` é um `CanvasLayer` overlay montado pelo `MainWorld`; usa o mesmo tema e tem o pawn como prévia ao vivo, com `Camera3D` temporária (D010).
- Painel de conteúdo: `CenterContainer` + `PanelContainer` com `custom_minimum_size.x`; a altura acompanha o conteúdo e o painel fica centrado na vertical.
- Cabelo do placeholder: `PlayerVisual._setup_hair()` prende uma calota `SphereMesh` + volume da nuca ao osso `Head`, tingidos pela cor escolhida.

## Armadilhas

- `HUD._process` faz polling de input e `_refresh_side_panel()` recria nós: cuidado ao mexer para não piorar o frame time.
- Os assets em `assets/ui/` **não são mais provisórios**. A fonte de verdade está em `...\game_icons\ui`; não descartar sem falar com o humano.
- `StyleBoxFlat` e `ColorRect` continuam proibidos no HUD (D005). Cores e estilos agora ficam no tema, não no script.
- `divider_*.png` dentro de `HBoxContainer` estica na vertical se não tiver `size_flags_vertical = SIZE_SHRINK_CENTER`.
- `TextureProgressBar` corta o preenchimento da esquerda para a direita; o preenchimento tem margem transparente de 4 px.
- Import de UI: `compress/mode=0`, `mipmaps/generate=false`, `fix_alpha_border=false`, `detect_3d/compress_to=0`; filtro global nearest.
- Fonte em escala fracionária perde traços finos (Silkscreen sofre em 0,8×). Com `stretch=disabled` não há esse problema; não voltar para `canvas_items` sem revalidar 1280×720.
- O painel lateral tem 360 px; títulos de seção em 20 px estouram. Use 20 px só em títulos curtos (`INVENTÁRIO`, `SEU TURNO`) e 15 px nas seções longas.
- Com `stretch=disabled`, todo layout novo precisa de âncoras e teste em 1280×720; conteúdo alto do painel fica no `ScrollContainer`.
- O Quaternius FullBody é **careca**: o material `MI_Hair_1` só cobre as sobrancelhas. Não procure malha de cabelo no glTF; o cabelo provisório é a calota do `PlayerVisual`.
- Painel com altura fixa sobra vazio em 720p e pode cortar em telas menores; deixe a altura seguir o conteúdo.
- `PlayerVisual.setup()` recarrega o modelo a cada troca de opção; não chame `_apply_live()` na abertura da tela, só nas trocas.

## Caminhos e comandos úteis

- Fonte do kit: `Projeto Game AI\AnimalsHerblife\game_icons\ui` + `tools/generate_ui.py`.
- Tema: `assets/ui/ui_theme.tres`.
- Fontes: `assets/ui/fonts/` (TTF + OFL + README).
- Spec: `docs/desenvolvimento/arte/ui-spec.md`.
- Inventário: `docs/desenvolvimento/arte/ui-inventario.md`.
- Atlas: `assets/ui/atlas/ui_atlas.json` e `icons_atlas.json`.
- Autoshot: criar `autoshot.flag` na raiz e rodar o jogo; capturas vão para `C:\Users\User\Desktop\AnimalHerbs\prints\`.

## Decisões que me afetam

- D005 — UI final vem de assets, não de código.
- D006 — pixel art alta densidade, sem dithering, UI minimalista.
- D008 — UI em resolução nativa, sem stretch fracionário.
- D009 — tipografia pixel via fontes OFL versionadas.
- D010 — criação de personagem com presets e prévia no pawn.
