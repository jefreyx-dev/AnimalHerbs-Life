# rato — Rato Zumbi

- **Arquivo de jogo:** `models/rato.glb` (5,67 MB)
- **Fonte Blender:** `models/rato.blend`
- **Dimensões no jogo:** 0,58 m de altura
- **Malha:** 38.592 vértices / 50.000 triângulos (Meshy estática)
- **Rig:** armadura do Fox com 51 ossos, pesos por distância
- **Texturas:** `textures/rato_basecolor.png`, `_normal.png`, `_orm.png` —
  1024×1024
- **Clipes:** `Idle`, `Walk`, `Run` (Gallop), `Attack`, `Damage` (HitReact1),
  `Death`
- **Previews:** `images/rato_preview_3q.png`, `_top.png` e
  `images/previews/` (idle, walk, run, attack, damage, death)

Gerado por `tools/blender/enemies/rig_quadrupedes.py`.

```powershell
& "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" --background --factory-startup --python "tools\blender\enemies\rig_quadrupedes.py"
```

O script importa o Fox como fonte de rig, remove a malha da raposa, encaixa a
armadura no rato, cria os pesos, reduz as texturas para 1024, exporta o GLB com
os seis clipes e renderiza os previews.
