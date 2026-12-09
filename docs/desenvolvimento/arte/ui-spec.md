# Spec visual da UI — fase 1 (forge2D)

- **Status:** fechada para a fase 1 em 2026-12-06
- **Dono:** `agentes/ui`
- **Fonte dos assets:** `C:\Users\User\Desktop\Projeto Game AI\AnimalsHerblife\game_icons\ui`
- **Resultado no repo:** `assets/ui/` + `assets/ui/atlas/` + `assets/ui/fonts/`
- **Plano:** `docs/planos/concluidos/2026-12-06-ui-forge2d.md`; criação de personagem em `docs/planos/concluidos/2026-12-09-criacao-personagem.md`

## Princípios

- Pixel art de alta densidade, **1:1** no desenho.
- Sem dithering: cor chapada, transições em bandas, alpha limpo.
- UI minimalista: hierarquia por espaço e tipografia; moldura fina, sem ornamento.
- Paleta terrosa e dessaturada, com verde-mar (natureza), ferrugem (fusão) e vermelho (HP).
- Nada de `StyleBoxFlat`, `ColorRect` decorativo ou `Polygon2D` no HUD.

## Grade e escala

- Grade base: **4 px**.
- Assets nativos em **1×**. Exibir em 1:1 ou em múltiplos inteiros.
- Exceção planejada: ícone de inventário 64×64 exibido em **32×32** (2:1 exato).
- Não usar escala fracionária; se precisar de outro tamanho, gerar um novo asset.
- A UI renderiza na resolução nativa da janela (`display/window/stretch/mode="disabled"`,
  D008). 1600×900 é a referência; 1280×720 é o mínimo validado. Assim o texto e os
  ícones ficam 1:1 nas duas resoluções, sem downscale fracionário.

## Paleta

| Token | Hex | Uso |
|---|---|---|
| `void` | `#080B0C` | fundo do slot / vazio |
| `ink` | `#0B0F11` | texto sobre barras claras |
| `panel` | `#101618` | fundo do painel (alpha 236) |
| `panel_deep` | `#0B1012` | painel recessado |
| `panel_inner` | `#06090A` | trilho / poço |
| `edge` | `#2C3A3E` | borda padrão |
| `edge_soft` | `#1F292C` | borda secundária |
| `edge_dark` | `#141B1D` | sombra de borda |
| `bevel` | `#212E32` | brilho superior |
| `bevel_hi` | `#3D5054` | brilho forte |
| `text` | `#E6E9E6` | texto principal |
| `text_dim` | `#8A9694` | texto secundário |
| `text_faint` | `#5B6866` | texto desabilitado |
| `teal` | `#5FA88C` | seleção / natureza |
| `teal_hi` | `#8CD6B7` | destaque verde-mar |
| `teal_dark` | `#2C5447` | sombra verde-mar |
| `green` | `#5FA86B` | stamina |
| `green_hi` | `#92CE91` | brilho stamina |
| `green_dark` | `#2E5637` | sombra stamina |
| `rust` | `#C98B4B` | fusão / ação primária |
| `rust_hi` | `#E8B370` | brilho ferrugem |
| `rust_dark` | `#6E4822` | sombra ferrugem |
| `red` | `#B5484A` | HP |
| `red_hi` | `#D46A6A` | brilho HP |
| `red_dark` | `#5E2226` | sombra HP |
| `amber` | `#E0A85A` | olhos / detalhe quente |
| `steel` | `#B9C2C6` | lâmina |
| `bone` | `#E2D8BE` | presas / osso |

## Medidas e 9-slice

| Peça | Nativo | Margens 9-slice | Uso |
|---|---|---|---|
| `panel_bg.png` | 448×448 | 24 px | painéis e batalha |
| `panel_inner.png` | 192×192 | 12 px | poço / tooltip |
| `slot_*.png` | 80×80 | 14 px | hotbar |
| `prompt_bg.png` | 384×48 | 16 px | prompt de interação |
| `button_*.png` | 160×56 | 16 px | botões (conteúdo 14×7) |
| `hud_bar_bg.png` | 384×32 | — | fundo de barra |
| `hud_bar_hp_fill.png` | 384×32 | — | preenchimento HP |
| `hud_bar_stamina_fill.png` | 384×32 | — | preenchimento stamina |
| `divider_wide.png` | 312×8 | — | status / painel |
| `divider_short.png` | 96×8 | — | laterais da hotbar |
| `checkbox_*.png` | 24×24 | — | checkbox |
| `scroll_track.png` | 12×64 | — | trilho |
| `scroll_grabber.png` | 12×40 | — | grabber |

### Layout de referência (1600×900)

- Barras em `(26, 22)`, 384×32, separação 8.
- Hotbar centrada embaixo, 4 slots de 80×80, separação 12; divisores de 96×8.
- Prompt centrado, 384×48, acima da hotbar.
- Painel lateral à direita: 360 px de largura, margem 18 px, topo/base 22 px.
- Conteúdo do painel: 312 px (24 px de margem 9-slice em cada lado).
- Batalha: painel superior 620×120 em `(28, 24)`; painel inferior 960×126 centrado embaixo.

## Criação de personagem

- Overlay da primeira partida em `scripts/CharacterCreation.gd`, montado pelo
  `MainWorld`; usa o mesmo `ui_theme.tres` e nenhum estilo em código.
- Painel de **448 px** à esquerda (40 px de margem), centrado na vertical e com
  altura do conteúdo (`CenterContainer` + `PanelContainer`), para não sobrar
  vazio em 1600×900 nem cortar em 1280×720.
- Conteúdo: título `HeaderLabel`, subtítulo `MutedLabel` com autowrap, divisor
  `divider_wide`, seções `TealLabel`, opções em `Button` com a escolhida em
  `AccentButton`, confirmar em `AccentButton` e dica `TinyLabel`.
- Opções: gênero masculino/feminino; altura e porte **0.95 / 1.00 / 1.05**;
  cabelo Natural, Preto, Castanho, Ruivo, Loiro e Branco.
- Prévia: o próprio pawn do mundo + `Camera3D` temporária à direita do painel
  (FOV 35, `player + (0, 1.35, 4.2)`, olhando para `player + (-1.2, 0.95, 0)`).
- Durante a criação: player pausado; HUD, companion, anel de som e hitboxes de
  debug ocultos. Tudo é restaurado ao confirmar.

## Estados

- **Slot:** normal, hover, selecionado, desabilitado.
- **Botão:** normal, hover, pressionado, desabilitado; variante `AccentButton` em ferrugem.
- **Checkbox:** marcado/desmarcado (24×24), sem fundo de botão.
- **Barra:** fundo + preenchimento; o preenchimento é cortado da esquerda para a direita.
- **Scrollbar:** trilho + grabber (hover/pressed usam o mesmo grabber por enquanto).

## Tipografia

- **Silkscreen** (`assets/ui/fonts/Silkscreen-Regular.ttf`): títulos, status e
  rótulos de seção em caixa alta.
- **Pixelify Sans** (`assets/ui/fonts/PixelifySans.ttf`): corpo, botões,
  inventário, números e prompt.
- Ambas são pixel fonts **OFL 1.1**, versionadas com as licenças na mesma pasta
  (D009).
- Tamanhos: 20 (títulos/prompt), 15 (corpo, botões, seções, status), 10 (números
  de slot e textos auxiliares).
- Texto sobre barra: `BarLabel` 15 px, branco com contorno escuro de 2 px.
- Import: `antialiasing=0`, `hinting=0`, `subpixel_positioning=0`,
  `generate_mipmaps=false`, `allow_system_fallback=false`.
- Como a UI é renderizada em resolução nativa (D008), o texto não sofre downscale
  fracionário em 1280×720.
- **Ressalva:** as fontes não foram desenhadas no forge2D. Se o projeto exigir
  100% de autoria própria, gerar uma bitmap font no forge2D e trocar apenas as
  referências do tema.

## Tema Godot

- `assets/ui/ui_theme.tres` concentra cores, fontes, estilos 9-slice, botões, checkbox e scrollbar.
- `HUD.gd` e `TurnBattle.gd` só escolhem variações (`HeaderLabel`, `TealLabel`, `AccentButton`, `UiCheckBox`, `BattleButton` etc.).
- Nenhuma cor de fundo/borda em código.

## Importação

- Filtro global: `rendering/textures/canvas_textures/default_texture_filter=0` (nearest).
- Todos os `.import` de UI: `compress/mode=0`, `mipmaps/generate=false`,
  `process/fix_alpha_border=false`, `detect_3d/compress_to=0`.
- `CanvasItem.texture_filter = TEXTURE_FILTER_NEAREST` também é explícito nos nós críticos.

## Atlas

- `assets/ui/atlas/ui_atlas.png` + `ui_atlas.json`.
- `assets/ui/atlas/icons_atlas.png` + `icons_atlas.json`.
- O JSON traz `x`, `y`, `w`, `h` e, quando aplicável, `nine: [esquerda, topo, direita, base]`.
- O código atual usa os PNGs individuais; o atlas fica pronto para batching/otimização futura.

## Critérios de aceite

- [x] Nenhum `StyleBoxFlat`, `ColorRect` decorativo ou `Polygon2D` no HUD.
- [x] Fundos, bordas, barras, slots, botões, checkbox e ícones vêm de texturas.
- [x] Inventário, hotbar, barras e batalha funcionando em 1600×900.
- [x] Legível em 1280×720.
- [x] Spec + atlas versionados.
- [x] Tipografia pixel com acentos pt-BR, sem a fonte padrão do Godot.
- [x] Tela de criação de personagem no tema/kit, com prévia 3D ao vivo.
- [ ] Fonte desenhada no forge2D (opcional; hoje usa OFL, D009).

## Revisão visual

- `game_icons/ui/preview_ui.png` (fora do repo) mostra o kit composto.
- Capturas do jogo em 1600×900 e 1280×720 ficam em
  `C:\Users\User\Desktop\AnimalHerbs\prints\` (fora do repo).
