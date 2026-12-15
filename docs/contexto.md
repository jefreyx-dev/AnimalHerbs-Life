# Contexto do projeto

> Memória estável. Se algo aqui deixar de ser verdade, corrija na hora — é pior ter contexto errado do que contexto nenhum.

## Em uma frase

**AnimalHerbs Life** é um jogo de **sobrevivência** 3D top-down em Godot, onde o jogador explora, cultiva ervas, coleta recursos e enfrenta criaturas, capturando e fundindo "HerbBeasts".

## Stack

- **Engine:** Godot 4.7.2 (Forward+, D3D12 no Windows)
- **Linguagem:** GDScript tipado
- **Viewport:** 1600×900 de referência, stretch `disabled` (UI em resolução nativa; 1280×720 validado)
- **Máquina de referência:** AMD Ryzen 5 3400G (Radeon RX Vega 11, iGPU), ~6 GB de RAM utilizável, tela 1920×1080 @ 59 Hz — piso de hardware do projeto; orçamento de **16,6 ms/frame**
- **Cena principal:** `res://scenes/Main.tscn`
- **Autoload:** `GameState` (`scripts/GameState.gd`)

## Fase atual

**Fase 1 — protótipo.** Três frentes em paralelo. O projeto tem **três heróis jogáveis** (sem raças), escolhidos na criação junto com as características físicas: a arqueira da floresta (arco, mira e flecha), a guerreira do machado (combo de três golpes) e o esquilo tekko (garra de antebraço).

1. **Godot** — console limpo, render mais leve, protótipo jogável (`agentes/prototipo`)
2. **Personagem** — humano do forge2D importado, rigado e animado (`agentes/personagem`)
3. **UI** — kit minimalista do forge2D + tipografia pixel portados para o HUD, a batalha e a criação de personagem (`agentes/ui`)

Os assets do kit são gerados **fora do repo**, no asset forge2D, e chegam aqui como arquivo pronto. O repo guarda o resultado, não o gerador. Exceção: as fontes pixel são OFL, ficam versionadas em `assets/ui/fonts/` com as licenças (D009).

| Pacote | Caminho externo | Estado em 06/12/2026 |
|---|---|---|
| Ícones e UI | `C:\Users\User\Desktop\Projeto Game AI\AnimalsHerblife\game_icons\ui` | kit entregue; atlas + JSON prontos |
| Base do personagem | `C:\Users\User\Desktop\Projeto Game AI\AnimalsHerblife\personagens\1` | corpo do arqueiro sem cabeça (rig Mixamo) integrado; cabeça 2D em camadas (D013). As pastas `personagens/2` (machado) e `personagens/3` (esquilo tekko) alimentam os outros dois heróis (D016/D017) |

## Direção de arte (fase 1)

**Referência master:** Bíblia de Arte — `docs/desenvolvimento/arte/referencias/biblia-de-arte-mmorpg-multi-escala.html` (resumo operacional em `biblia-de-arte-resumo.md`). Define low-poly facetado, flat shading, cel-shading com sombra colorida, mundo de ruína retomado pela natureza e UI pintada/diegética.

- **Divergência aberta (D011):** a diretriz anterior de pixel art de alta densidade/sem dithering (D006) está em revisão.
- Humano com **roupa de naufrágio** (tecido rasgado, corda, algas, botas gastas).
- **Personagem 3D:** cel shading com flat shading, contorno e sombra colorida (D011/D012). Por enquanto só o player; mundo e mobs seguem os materiais atuais.
- Checklist de aprovação e trincas de cor: `docs/desenvolvimento/arte/biblia-de-arte-resumo.md`.

Detalhe em `docs/desenvolvimento/arte/direcao-de-arte-fase-1.md`.



| Sistema | Onde | Observação |
|---|---|---|
| Estado global, inventário, cultivo, HerbBeasts, contexto de batalha | `scripts/GameState.gd` | autoload; emite sinais (`inventory_changed`, etc.) |
| Mundo, zonas, iluminação, spawn | `scripts/MainWorld.gd` | constrói o blockout em runtime |
| Player (movimento, sprint, stealth, ataque, interação) | `scripts/Player.gd` | lógica no `CharacterBody3D`; visual em `scripts/PlayerVisual.gd` (rig Mixamo 65 ossos + cabeça 2D com 5 expressões), com cel shading flat e contorno. Catálogo dos heróis em `scripts/CharacterCatalog.gd` (D016) |
| HUD, hotbar, inventário | `scripts/HUD.gd`, `assets/ui/ui_theme.tres` | 100% assets do forge2D + fontes pixel OFL; sem `StyleBoxFlat`; UI em resolução nativa |
| Criação de personagem | `scripts/CharacterCreation.gd` | overlay da primeira partida; prévia no pawn; personagem, altura, porte e cabelo |
| Combate por turnos | `scripts/TurnBattle.gd`, `scenes/TurnBattle.tscn` | cena 3D construída em código; ranks E→S |
| Mobs pequenos / grandes | `scripts/SmallMob.gd`, `scripts/GiantMob.gd` | |
| Zonas de encontro | `scripts/EncounterZone.gd` | |
| Coleta / interação / árvores | `scripts/InteractableItem.gd`, `scripts/ShakeTree.gd` | |
| Geração procedural de malhas de criatura | `scripts/CreatureMeshBuilder.gd` | |

## Criaturas (design v1, não implementado)

Taxonomia definida em D012: **Verdalis** (planta carnívora), **Putris** (animal zumbi), **HerbBeast** (Verdalis + Putris evoluído, 3 níveis) e **Murcho** (pet montável).

- Cultivo por semente; nível por sementes da mesma espécie; partes de Putris só na fase adulta.
- Captura por flauta (6 acertos em 9 notas) para Verdalis adulto e Murcho.
- Evolução só no canteiro; a ultimate mescla dois HerbBeasts de evo 2.
- Design: `docs/desenvolvimento/design/herbbeasts.md` e `arvore-de-skills.md`.
- O código atual de `GameState.gd` ainda é o modelo v0 (trata tudo como "herbbeast", fusão e mutação aleatória).

## Pilares (a confirmar)

1. Sobrevivência com pressão de recursos (comida, água?, abrigo?)
2. Cultivo de ervas como economia central
3. HerbBeasts: cultivadas a partir de sementes de **Verdalis**, evoluídas com partes de **Putris**; **Murchos** são pets montáveis capturáveis (D012).
4. Exploração de um mundo com ruínas e ecossistemas corrompidos

O GDD de referência fica fora do repo: `C:\Users\User\Desktop\Projeto Game AI\GDD - Fase 1 As 9 Raças (v4).docx`.

## Em aberto

Coisas que **não** estão definidas e não devem ser inventadas por um agente sem o humano confirmar:

- Loop principal de sobrevivência (fome, sede, temperatura, noite?)
- Progressão do jogador (a progressão das criaturas está definida em design v1)
- Lore, nomes de regiões, facções
- Condição de vitória/derrota ou meta de longo prazo
- Escopo de plataforma e arte final

Enquanto estiver em aberto, decisões vão para `desenvolvimento/` e só viram regra quando o humano confirmar em `decisoes.md`.
