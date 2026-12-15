# iena — Hiena Florida

- **Arquivo de jogo:** `models/iena.glb` (6,56 MB)
- **Fonte Blender:** `models/iena.blend`
- **Dimensões no jogo:** 2,10 m de altura
- **Malha:** 45.790 vértices / 50.000 triângulos (Meshy estática)
- **Rig:** armadura do Wolf com 51 ossos, pesos por distância
- **Texturas:** `textures/iena_basecolor.png`, `_normal.png`, `_orm.png` —
  1024×1024
- **Clipes:** `Idle`, `Walk`, `Run` (Gallop), `Attack`, `Damage` (HitReact1),
  `Death`
- **Previews:** `images/iena_preview_3q.png`, `_top.png` e
  `images/previews/` (idle, walk, run, attack, damage, death)

Gerado por `tools/blender/enemies/rig_quadrupedes.py`.

```powershell
& "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" --background --factory-startup --python "tools\blender\enemies\rig_quadrupedes.py"
```

O script importa o Wolf como fonte de rig, remove a malha do lobo, encaixa a
armadura na hiena, cria os pesos, reduz as texturas para 1024, exporta o GLB com
os seis clipes e renderiza os previews.
