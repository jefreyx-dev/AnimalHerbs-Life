# zombie_spider — aranha zumbi de carapaça pálida

Modelo low-poly facetado para o Godot, gerado de forma reproduzível por
`tools/blender/enemies/gerar_inimigos_zumbi.py`. Sem textura pintada, sem smooth shading.

## Dimensões (1 unidade = 1 m)

- Largura (X): 1,25 m
- Comprimento (Y no Blender / frente +Z no GLB): 1,09 m
- Altura (Z): 0,54 m
- Origem no chão, centro entre os pés. Frente = +Z no GLB (+Y up); no Blender a frente fica em -Y.

## Triângulos

**972 triângulos** somando as partes, flat shading. Faixa alvo: 350–900.

| Parte | Triângulos |
|---|---|
| `abdomen` | 120 |
| `cephalothorax` | 200 |
| `egg_sac` | 20 |
| `fang_l` | 12 |
| `fang_r` | 12 |
| `leg_1` | 76 |
| `leg_2` | 76 |
| `leg_3` | 76 |
| `leg_4` | 76 |
| `leg_5` | 76 |
| `leg_6` | 76 |
| `leg_7` | 76 |
| `leg_8` | 76 |

## Materiais

| Nome | Hex | Uso |
|---|---|---|
| `ZS_Carapace` | `#B8A88A` | carapaça pálida: cefalotórax, abdômen e pernas |
| `ZS_Rot` | `#4A3A55` | podridão: placas, nódulos, articulações e garras |
| `ZS_Sac` | `#6A7A3A` | saco de ovos |
| `ZS_Eye` | `#D94A2A` | olhos emissivos |

Principled BSDF, roughness 1.0, metallic 0. Olhos usam emission.

## Partes e pivôs

| Objeto | Pivô | Triângulos |
|---|---|---|
| `cephalothorax` | centro do cefalotórax | 200 |
| `abdomen` | cintura, à frente do abdômen | 120 |
| `egg_sac` | encaixe sob o abdômen | 20 |
| `fang_l` | base da presa esquerda | 12 |
| `fang_r` | base da presa direita | 12 |
| `leg_1` | quadril dianteiro esquerdo | 76 |
| `leg_2` | quadril dianteiro direito | 76 |
| `leg_3` | quadril esquerdo 2 | 76 |
| `leg_4` | quadril direito 2 | 76 |
| `leg_5` | quadril esquerdo 3 | 76 |
| `leg_6` | quadril direito 3 | 76 |
| `leg_7` | quadril traseiro esquerdo | 76 |
| `leg_8` | quadril traseiro direito | 76 |

Todas as partes são objetos separados parented ao Empty raiz `ZombieSpider`.
Transforms de rotação/escala já estão aplicados; a translação guarda o pivô.

## Reprodução

Da raiz do repo:

```powershell
& "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" --background --factory-startup --python "tools/blender/enemies/gerar_inimigos_zumbi.py"
```

O script reconstrói o `.blend`, exporta o `.glb` com `use_selection=True`,
`export_apply=True`, `export_format='GLB'` e +Y up, renderiza `preview.png`
(768×768, 3/4) e `preview_top.png` (topo) e valida o GLB reimportando-o.

## Verificação

- Reimportado no Blender: 972 triângulos, partes e materiais conferem.
- Câmeras no GLB: 0; luzes no GLB: 0.
- Bounding box reimportada: min [-0.6268, -0.5104, 0.0238] / max [0.6268, 0.58, 0.56].

As oito pernas pivotam no quadril. leg_1/3/5/7 são esquerdas e leg_2/4/6/8 direitas, da frente para trás.
