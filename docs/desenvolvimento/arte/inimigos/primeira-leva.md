# Inimigos — primeira leva (animais zumbis)

> Referência de linguagem: board Pinterest "animais zombie" (10 pins, 2026-12-09). As imagens são referência, não asset para copiar.

## Regras globais

- Low-poly facetado, flat shading, sem textura pintada; cor por material/faceta.
- Frente do modelo = **+Z**; origem no chão, centro entre os pés; 1 unidade = 1 m.
- Partes separadas e nomeadas para animação procedural: `body`, `head`, `jaw`, `tail`, `leg_fl`, `leg_fr`, `leg_bl`, `leg_br`, `ear_l`, `ear_r`, `leg_1..8`.
- 2–4 materiais por criatura; olhos podem ser emissivos.
- Orçamento: 350–1.200 triângulos por criatura.
- O contorno e o cel shading vêm do `player_toon.gdshader` no Godot; no Blender, só base color/roughness/emissão.

## Roster

| ID | Referência | Papel | Tamanho aprox. | Paleta | Partes |
|---|---|---|---|---|---|
| `zombie_hound` | cão descarnado, costelas à mostra, mandíbula caída | perseguidor rápido, fraco, em matilha | 1,4 m comp. × 0,9 m alt. | pele `#5B4A3F`, carne `#8A4A4A`, osso `#D8C9A8`, olho `#D94A2A` | corpo, cabeça, mandíbula, 4 pernas, cauda, costelas |
| `moss_wolf` | lobo coberto de musgo e samambaias, olhos acesos | elite/emboscada na floresta | 1,7 m comp. × 1,1 m alt. | casca `#3A3328`, musgo `#5D7031`, folha `#A8C686`, olho `#F2C14E` | corpo, cabeça, 4 pernas, cauda, 5–7 tufos de musgo, 3–4 frondes |
| `zombie_rabbit` | coelho roxo inchado, carne exposta, orelhas longas | enxame, rápido, pouco HP | 0,5 m comp. × 0,4 m alt. | pele `#5A3A55`, carne `#A05A6A`, osso `#E0CBB0`, olho `#FF3B2F` | corpo, cabeça, 2 orelhas, 4 pernas, cauda |
| `zombie_spider` | aranha low-poly de carapaça pálida | emboscada/veneno | 0,9 m enverg. × 0,5 m alt. | carapaça `#B8A88A`, podridão `#4A3A55`, saco `#6A7A3A`, olho `#D94A2A` | cefalotórax, abdômen, 8 pernas, 2 presas, saco de ovos |

## Colisão sugerida

| ID | Cápsula/Box |
|---|---|
| `zombie_hound` | capsule r=0.45, h=1.1 |
| `moss_wolf` | capsule r=0.55, h=1.3 |
| `zombie_rabbit` | capsule r=0.30, h=0.5 |
| `zombie_spider` | box 0.9 × 0.5 × 0.9 |

## Saída por criatura

```
assets/enemies/zombie/<id>/
  <id>.glb
  <id>.blend
  preview.png
  README.md
```

## Entregue em 2026-12-09

| ID | Triângulos | Dimensões (L x C x A) | Preview |
|---|---|---|---|
| `zombie_hound` | 1.192 | 0,74 x 2,15 x 1,11 m | `assets/enemies/zombie/hound/preview.png` |
| `moss_wolf` | 960 | 0,79 x 2,41 x 1,43 m | `assets/enemies/zombie/moss_wolf/preview.png` |
| `zombie_rabbit` | 656 | 0,47 x 0,82 x 0,77 m | `assets/enemies/zombie/rabbit/preview.png` |
| `zombie_spider` | 972 | 1,25 x 1,09 x 0,54 m | `assets/enemies/zombie/spider/preview.png` |

Contato 3/4 + topo: `contato_primeira_leva.jpg` nesta pasta.

