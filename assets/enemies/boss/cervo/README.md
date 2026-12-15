# cervo — Cervo-Ancião

- **Arquivo de jogo:** `models/cervo.glb` (5,62 MB)
- **Fonte Blender:** `models/cervo.blend`
- **Dimensões no jogo:** 2,50 m de altura
- **Malha:** 39.762 vértices / 50.000 triângulos (Meshy estática)
- **Rig:** armadura do Deer com 46 ossos, pesos por distância
- **Texturas:** `textures/cervo_basecolor.png`, `_normal.png`, `_orm.png` —
  1024×1024
- **Clipes:** `Idle`, `Walk`, `Run` (Gallop), `Attack` (Headbutt),
  `Damage` (HitReact1), `Death`
- **Previews:** `images/cervo_preview_3q.png`, `_top.png` e
  `images/previews/` (idle, walk, run, attack, damage, death)

Gerado por `tools/blender/enemies/rig_quadrupedes.py`.

```powershell
& "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" --background --factory-startup --python "tools\blender\enemies\rig_quadrupedes.py"
```

O script importa o Deer como fonte de rig, remove a malha do cervo original,
encaixa a armadura no modelo Meshy, cria os pesos, reduz as texturas para 1024,
exporta o GLB com os seis clipes e renderiza os previews.
