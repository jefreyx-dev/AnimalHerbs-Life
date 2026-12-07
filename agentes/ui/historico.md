# Histórico — UI

## 2026-12-06

- Fez: inventariou a UI, fechou a spec visual, gerou o kit pixel art no forge2D e reescreveu HUD/batalha para consumir assets.
- Resultado: 24 peças de UI + 8 ícones 64×64, tema `ui_theme.tres`, atlas/JSON, HUD sem `StyleBoxFlat`/`ColorRect`/`Polygon2D`; validado em 1600×900 e 1280×720.
- Commit(s): `a806c1f`.
- Aprendizado: 9-slice + `StyleBoxTexture` no tema resolve o visual; `TextureRect` dentro de `HBoxContainer` precisa de `size_flags_vertical = SHRINK_CENTER` para não esticar o divisor.

## 2026-12-06 — tipografia e escala nativa

- Fez: integrou Silkscreen + Pixelify Sans (OFL) ao tema, normalizou tamanhos em 20/15/10, desligou antialiasing/hinting/subpixel e mudou o projeto para renderizar a UI na resolução nativa (`stretch=disabled`).
- Resultado: plano `2026-12-06-ui-forge2d.md` concluído e movido para `concluidos/`; UI 1:1 e legível em 1600×900 e 1280×720.
- Commit(s): `0a08a7b`.
- Aprendizado: fonte outline pixel em escala fracionária (0,8×) quebra traços finos; renderizar na resolução nativa resolve. Títulos longos em 20 px não cabem nos 360 px do painel — usar 15 px nas seções.
