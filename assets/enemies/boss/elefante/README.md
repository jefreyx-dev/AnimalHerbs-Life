# elefante — Elefante do Pântano

- **Arquivo de jogo:** `models/elefante.glb` (4,93 MB)
- **Fonte Blender:** `models/elefante.blend`
- **Dimensões no jogo:** 2,90 m de altura
- **Malha:** 33.438 vértices / 50.000 triângulos (Meshy estática)
- **Rig:** armadura do Bull com 42 ossos, pesos por distância
- **Texturas:** `textures/elefante_basecolor.png`, `_normal.png`, `_orm.png`
  — 1024×1024
- **Clipes:** `Idle`, `Walk`, `Run` (Gallop), `Attack` (Headbutt),
  `Damage` (HitReact1), `Death`
- **Previews:** `images/elefante_preview_3q.png`, `_top.png` e
  `images/previews/` (idle, walk, run, attack, damage, death)

Gerado por `tools/blender/enemies/rig_quadrupedes.py`.

```powershell
& "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" --background --factory-startup --python "tools\blender\enemies\rig_quadrupedes.py"
```

O script importa o Bull como fonte de rig, remove a malha do touro, encaixa a
armadura no elefante, cria os pesos, reduz as texturas para 1024, exporta o GLB
com os seis clipes e renderiza os previews.
