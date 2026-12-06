# Contexto do projeto

> Memória estável. Se algo aqui deixar de ser verdade, corrija na hora — é pior ter contexto errado do que contexto nenhum.

## Em uma frase

**AnimalHerbs Life** é um jogo de **sobrevivência** 3D top-down em Godot, onde o jogador explora, cultiva ervas, coleta recursos e enfrenta criaturas, capturando e fundindo "HerbBeasts".

## Stack

- **Engine:** Godot 4.7.2 (Forward+, D3D12 no Windows)
- **Linguagem:** GDScript tipado
- **Viewport:** 1600×900, stretch `canvas_items`
- **Cena principal:** `res://scenes/Main.tscn`
- **Autoload:** `GameState` (`scripts/GameState.gd`)

## Sistemas que já existem

| Sistema | Onde | Observação |
|---|---|---|
| Estado global, inventário, cultivo, HerbBeasts, contexto de batalha | `scripts/GameState.gd` | autoload; emite sinais (`inventory_changed`, etc.) |
| Mundo, zonas, iluminação, spawn | `scripts/MainWorld.gd` | constrói o blockout em runtime |
| Player (movimento, sprint, stealth, ataque, interação) | `scripts/Player.gd` | |
| HUD, hotbar, inventário | `scripts/HUD.gd`, `scenes/HUD.tscn` | |
| Combate por turnos | `scripts/TurnBattle.gd`, `scenes/TurnBattle.tscn` | ranks E→S |
| Mobs pequenos / grandes | `scripts/SmallMob.gd`, `scripts/GiantMob.gd` | |
| Zonas de encontro | `scripts/EncounterZone.gd` | |
| Coleta / interação / árvores | `scripts/InteractableItem.gd`, `scripts/ShakeTree.gd` | |
| Geração procedural de malhas de criatura | `scripts/CreatureMeshBuilder.gd` | |

## Pilares (a confirmar)

1. Sobrevivência com pressão de recursos (comida, água?, abrigo?)
2. Cultivo de ervas como economia central
3. HerbBeasts: captura, criação e fusão de DNA
4. Exploração de um mundo com ruínas e ecossistemas corrompidos

## Em aberto

Coisas que **não** estão definidas e não devem ser inventadas por um agente sem o humano confirmar:

- Loop principal de sobrevivência (fome, sede, temperatura, noite?)
- Progressão do jogador e das HerbBeasts
- Lore, nomes de regiões, facções
- Condição de vitória/derrota ou meta de longo prazo
- Escopo de plataforma e arte final

Enquanto estiver em aberto, decisões vão para `desenvolvimento/` e só viram regra quando o humano confirmar em `decisoes.md`.
