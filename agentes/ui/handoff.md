# Handoff — UI

_Atualizado: 2026-12-06_

## Estado atual

HUD e batalha são **asset-driven**. O kit do forge2D está em `assets/ui/` (24 peças + 8 ícones 64×64), com `ui_theme.tres`, atlas e JSON. Não há `StyleBoxFlat`, `ColorRect` decorativo nem `Polygon2D` no HUD. A tipografia agora é pixel (Silkscreen + Pixelify Sans, OFL) e a UI renderiza na resolução nativa da janela.

O plano `2026-12-06-ui-forge2d.md` foi concluído e movido para `docs/planos/concluidos/`.

## Última sessão

- Tipografia: `assets/ui/fonts/` com Silkscreen (títulos/status) e Pixelify Sans (corpo/botões/números), licenças OFL e README.
- Tema `ui_theme.tres`: `default_font` Pixelify; variações de display em Silkscreen; tamanhos 20/15/10.
- Import das fontes sem antialiasing/hinting/subpixel/mipmaps; fallback de sistema desligado.
- `project.godot`: `window/stretch/mode="disabled"` para manter a UI 1:1 em 1600×900 e 1280×720 (D008).
- `HUD.gd`/`TurnBattle.gd`: status com `StatusLabel`, painel de batalha alargado para 960 px e botões de skill com 210 px.
- Validado com `autoshot` em 1600×900 e 1280×720; capturas em `C:\Users\User\Desktop\AnimalHerbs\prints\`.
- Commits: `0a08a7b art(ui): adiciona tipografia pixel e render nativo` e `29de1e5 docs(ui): conclui plano da UI forge2D`.

## Próximo passo

1. Opcional: carregar do atlas em runtime se o profiling pedir.
2. Opcional: bitmap font desenhada no forge2D se o projeto exigir autoria 100% própria (D009).
3. Próxima frente de UI ainda não aberta: tela de criação de personagem / HUD de sobrevivência, quando o orquestrador definir.

## Bloqueios e dúvidas

- Sem bloqueio técnico.
- Dúvida de escopo: a fonte é OFL, não gerada no forge2D. O plano fechou com essa ressalva registrada; confirmar com o humano se "100% forge2D" precisa incluir tipografia autoral.

## Onde parei

Plano concluído, docs atualizados, commits `0a08a7b` e `29de1e5` enviados para `origin/main`. Só restam os assets não rastreados de outras frentes no working tree.
