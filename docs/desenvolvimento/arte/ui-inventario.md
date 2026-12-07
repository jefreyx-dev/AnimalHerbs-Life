# Inventário da UI — estado antes do kit forge2D

- **Status:** levantamento fechado em 2026-12-06
- **Dono:** `agentes/ui`
- **Plano:** `docs/planos/concluidos/2026-12-06-ui-forge2d.md` (passo 1)
- **Fonte do código:** `scripts/HUD.gd`, `scripts/TurnBattle.gd`, `scenes/HUD.tscn`

## Resolução e estrutura

- Base 1600×900; a UI precisa continuar legível a 1280×720. (Hoje o projeto usa `stretch=disabled`, D008.)
- `HUD.tscn` tem só um `CanvasLayer`. O HUD é montado em `HUD.gd`.
- `TurnBattle.gd` monta a própria UI em um `CanvasLayer` separado.

## Elementos e estados

| Elemento | Onde nasce | Tamanho de desenho | Estados / observação |
|---|---|---|---|
| Barra de HP | `HUD._create_sloped_bar` | 384×32 | fundo + preenchimento; valor 0–100 |
| Barra de stamina | idem | 384×32 | fundo + preenchimento; valor 0–100 |
| Texto de status | `HUD.stealth_label` | linha livre | modo (EXPLORANDO/CORRENDO/STEALTH), som, atalhos |
| Divisor superior | `HUD._make_angular_divider` | 312×8 | linha angular, sem ornamento |
| Prompt de interação | `HUD.prompt_label` | 384×48 | placa + texto centralizado; some quando vazio |
| Slot da hotbar | `HUD._create_hotbar_slot` | 80×80 | normal, hover, selecionado, desabilitado; ícone 64×64; número e contagem |
| Divisores da hotbar | `_make_angular_divider` | 96×8 | um de cada lado dos 4 slots |
| Painel lateral | `HUD.side_panel` | 360×~856 | 9-slice; conteúdo 312 px; rolável |
| Linha de inventário | `_refresh_side_panel` | altura 32 | ícone 32×32 + nome + quantidade |
| Botão de canteiro | `_mini_btn` | largura variável × 38 | normal, hover, pressionado, desabilitado |
| Checkbox de cristal | `use_crystal_check` | 24×24 | marcado / desmarcado |
| Linha de HerbBeast | `_refresh_side_panel` | linha livre | nome, nível, skills; texto verde |
| Botões de fusão | `_mini_btn` | largura variável × 38 | variante de destaque (rust) |
| Painel superior de batalha | `TurnBattle._build_battle_ui` | 620×120 | 9-slice; título + status inimigo/aliado |
| Painel inferior de batalha | idem | 864×~126 | 9-slice; log + 6 ações |
| Botões de batalha | `TurnBattle._make_btn` | 90–170×44 | normal, hover, pressionado, desabilitado; “Atacar” e “Extrair DNA” em destaque |
| Scrollbar do painel | `ScrollContainer` | 10 px | trilho + grabber |

## Ícones (8)

| Chave | Uso | Tamanho nativo |
|---|---|---|
| `icon_seed` | sementes (jaca, morango) | 64×64 |
| `icon_sap` | seiva sagrada | 64×64 |
| `icon_fertilizer` | adubo | 64×64 |
| `icon_dna` | DNA animal | 64×64 |
| `icon_crystal` | cristal de ressonância | 64×64 |
| `icon_sword` | arma / ataque | 64×64 |
| `icon_herbbeast` | HerbBeast genérico | 64×64 |
| `icon_stealth` | furtividade | 64×64 |

## Problemas do estado anterior

- `StyleBoxFlat` e cores literais em `HUD.gd` e `TurnBattle.gd`.
- Divisores desenhados com `Polygon2D`.
- Ícones provisórios em 128×128, sem grade/paleta comum.
- Painel lateral e botões sem estados visuais.

## O que o kit precisa entregar

- Painel 9-slice (24 px), painel interno (12 px), slot 9-slice (14 px), prompt (16 px), botões (16 px).
- Barras de 384×32 com preenchimento chapado em bandas.
- Divisores de 312×8 e 96×8.
- 8 ícones 64×64 com a mesma paleta e leitura em fundo escuro.
- Atlas + JSON com coordenadas e margens; versão individual para o código atual.
