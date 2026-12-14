# javali_anciao — Javali Cogumelo Ancião

- **Arquivo de jogo:** `models/javali.glb` (6,3 MB)
- **Fonte Blender:** `models/javali.blend`
- **Dimensões no jogo:** 2,10 m de altura; ~2,75 m de comprimento
- **Malha:** 42.740 vértices / 50.000 triângulos
- **Rig:** armadura do Bull com 42 ossos (30 deformáveis), pesos por distância
- **Texturas:** `textures/javali_basecolor.png`, `javali_normal.png`,
  `javali_orm.png` — 1024×1024
- **Clipes:** `Idle`, `Walk`, `Run` (Gallop), `Attack` (Headbutt),
  `Damage` (HitReact1), `Death`
- **Previews:** `images/javali_preview_3q.png`, `javali_preview_top.png` e
  `images/previews/` (idle, walk, run, attack, damage, death)

Gerado por `tools/blender/enemies/rig_javali.py`.

Comando:

```powershell
& "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" --background --factory-startup --python "tools\blender\enemies\rig_javali.py"
```

O script importa o Bull como fonte de rig, remove a malha do touro, encaixa a
armadura no javali, cria os pesos, reduz as texturas para 1024, exporta o GLB
com os seis clipes e renderiza os previews. O `.glb` em `animations/` contém
apenas a armadura com os clipes, para reuso futuro.
