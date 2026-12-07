# Fontes da UI

Duas fontes pixel da coleção Google Fonts, ambas sob SIL Open Font License 1.1.
As licenças completas estão nesta pasta.

| Arquivo | Uso | Fonte |
|---|---|---|
| `Silkscreen-Regular.ttf` | títulos, status e rótulos de seção (caixa alta) | https://fonts.google.com/specimen/Silkscreen |
| `PixelifySans.ttf` | corpo, botões, inventário, números e prompt | https://fonts.google.com/specimen/Pixelify+Sans |

## Por que duas

- **Silkscreen** dá o tom técnico/angular e já é caixa alta, ideal para títulos curtos.
- **Pixelify Sans** tem minúsculas e largura proporcional, necessária para nomes longos
  de item, skills e textos de botão sem estourar o painel de 312 px.

## Import no Godot

- Tamanhos de uso: **20 px** (títulos/prompt), **15 px** (corpo, botões, seções,
  status) e **10 px** (números de slot/auxiliares).
- Antialiasing, hinting e subpixel positioning desligados; mipmaps desligados;
  fallback de sistema desligado.
- A UI renderiza na resolução nativa da janela (`stretch/mode="disabled"`, D008),
  então o texto não sofre downscale fracionário em 1280×720.
- O tema `assets/ui/ui_theme.tres` é quem aponta cada variação para a fonte certa.

## Regenerar/atualizar

Baixe novamente das URLs acima, mantenha o nome dos arquivos e rode o import do
Godot. Não edite os `.ttf`; a licença exige manter o aviso de copyright.
