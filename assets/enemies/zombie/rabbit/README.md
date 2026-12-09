# zombie_rabbit — coelho zumbi inchado

Modelo low-poly facetado para o Godot, gerado de forma reproduzível por
`tools/blender/enemies/gerar_inimigos_zumbi.py`. Sem textura pintada, sem smooth shading.

## Dimensões (1 unidade = 1 m)

- Largura (X): 0,47 m
- Comprimento (Y no Blender / frente +Z no GLB): 0,82 m
- Altura (Z): 0,77 m
- Origem no chão, centro entre os pés. Frente = +Z no GLB (+Y up); no Blender a frente fica em -Y.

## Triângulos

**656 triângulos** somando as partes, flat shading. Faixa alvo: 350–900.

| Parte | Triângulos |
|---|---|
| `body` | 176 |
| `ear_l` | 24 |
| `ear_r` | 24 |
| `head` | 156 |
| `leg_bl` | 64 |
| `leg_br` | 64 |
| `leg_fl` | 64 |
| `leg_fr` | 64 |
| `tail` | 20 |

## Materiais

| Nome | Hex | Uso |
|---|---|---|
| `ZR_Skin` | `#5A3A55` | pele inchada: corpo, cabeça, orelhas, pernas e cauda |
| `ZR_Flesh` | `#A05A6A` | carne exposta: pústulas, mandíbula e interior das orelhas |
| `ZR_Bone` | `#E0CBB0` | dentes, garras e costelas à mostra |
| `ZR_Eye` | `#FF3B2F` | olhos emissivos |

Principled BSDF, roughness 1.0, metallic 0. Olhos usam emission.

## Partes e pivôs

| Objeto | Pivô | Triângulos |
|---|---|---|
| `body` | centro do corpo | 176 |
| `head` | base do pescoço | 156 |
| `ear_l` | base da orelha esquerda | 24 |
| `ear_r` | base da orelha direita | 24 |
| `tail` | base da cauda | 20 |
| `leg_fl` | quadril dianteiro esquerdo | 64 |
| `leg_fr` | quadril dianteiro direito | 64 |
| `leg_bl` | quadril traseiro esquerdo | 64 |
| `leg_br` | quadril traseiro direito | 64 |

Todas as partes são objetos separados parented ao Empty raiz `ZombieRabbit`.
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

- Reimportado no Blender: 656 triângulos, partes e materiais conferem.
- Câmeras no GLB: 0; luzes no GLB: 0.
- Bounding box reimportada: min [-0.2337, -0.4653, 0.01] / max [0.2337, 0.3595, 0.7818].

As orelhas pivotam na base e as quatro pernas no quadril, para animação procedural no Godot. O corpo é assimétrico de propósito (barriga e pústulas).
