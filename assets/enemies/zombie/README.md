# Animais zumbis — primeira leva

Modelos low-poly facetados, sem textura pintada, com partes separadas para
animação procedural no Godot. Gerados por
`tools/blender/enemies/gerar_inimigos_zumbi.py`.

| ID | GLB | Triângulos | Dimensões (L x C x A) | Preview |
|---|---|---|---|---|
| `zombie_hound` | `hound/zombie_hound.glb` | 1.192 | 0,74 x 2,15 x 1,11 m | `hound/preview.png` |
| `moss_wolf` | `moss_wolf/moss_wolf.glb` | 960 | 0,79 x 2,41 x 1,43 m | `moss_wolf/preview.png` |
| `zombie_rabbit` | `rabbit/zombie_rabbit.glb` | 656 | 0,47 x 0,82 x 0,77 m | `rabbit/preview.png` |
| `zombie_spider` | `spider/zombie_spider.glb` | 972 | 1,25 x 1,09 x 0,54 m | `spider/preview.png` |

Contato 3/4 + topo:
`../../../docs/desenvolvimento/arte/inimigos/contato_primeira_leva.jpg`.

## Convenções

- Frente = **+Z** no GLB; origem no chão, centro entre os pés; 1 unidade = 1 m.
- Partes separadas: `body`, `head`, `jaw`, `tail`, `leg_fl/fr/bl/br`; o coelho
  tem `ear_l/r`; a aranha tem `cephalothorax`, `abdomen`, `leg_1..8`, `fang_l/r`
  e `egg_sac`.
- Pernas, orelhas, cauda, mandíbula e abdômen têm pivô no encaixe para rotação
  procedural.
- Cada pasta guarda `.glb`, `.blend`, `preview.png`, `preview_top.png` e
  `README.md` com triângulos, materiais e pivôs.
