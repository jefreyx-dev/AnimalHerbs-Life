# cao_raivoso — Cão Raivoso

- **Arquivo de jogo:** `models/cao_raivoso.glb` (5,96 MB)
- **Fonte Blender:** `models/cao_raivoso.blend`
- **Dimensões no jogo:** 1,05 m de altura
- **Malha:** 39.684 vértices / 50.000 triângulos (Meshy estática)
- **Rig:** armadura do Wolf com 51 ossos, pesos por distância
- **Texturas:** `textures/cao_raivoso_basecolor.png`, `_normal.png`,
  `_orm.png` — 1024×1024
- **Clipes:** `Idle`, `Walk`, `Run` (Gallop), `Attack`, `Damage` (HitReact1),
  `Death`
- **Previews:** `images/cao_raivoso_preview_3q.png`, `_top.png` e
  `images/previews/` (idle, walk, run, attack, damage, death)

Gerado por `tools/blender/enemies/rig_quadrupedes.py`; a versão isolada do
mesmo pipeline fica em `tools/blender/enemies/rig_cao_raivoso.py`.

```powershell
& "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" --background --factory-startup --python "tools\blender\enemies\rig_quadrupedes.py"
```

O script importa o Wolf como fonte de rig, remove a malha do lobo, encaixa a
armadura no cão, cria os pesos, reduz as texturas para 1024, exporta o GLB com
os seis clipes e renderiza os previews. O `.glb` em `animations/` contém apenas
a armadura com os clipes, para reuso futuro.
