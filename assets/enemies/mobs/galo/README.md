# galo — Galo Zumbi

- **Arquivo de jogo:** `models/galo.glb` (5,47 MB)
- **Fonte Blender:** `models/galo.blend`
- **Dimensões no jogo:** 1,05 m de altura
- **Malha:** 38.720 vértices / 50.000 triângulos (Meshy estática)
- **Rig:** armadura bípede customizada com 26 ossos, derivada dos nomes de
  ossos e das ações do Fox; as asas usam a cadeia frontal e as pernas a
  cadeia traseira
- **Texturas:** `textures/galo_basecolor.png`, `_normal.png`, `_orm.png` —
  1024×1024
- **Clipes:** `Idle`, `Walk`, `Run` (Gallop), `Attack`, `Damage` (HitReact1),
  `Death`
- **Previews:** `images/galo_preview_3q.png`, `_top.png` e
  `images/previews/` (idle, walk, run, attack, damage, death)

Gerado por `tools/blender/enemies/rig_aves_verme.py`.

```powershell
& "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" --background --factory-startup --python "tools\blender\enemies\rig_aves_verme.py"
```

O script monta uma armadura bípede no lugar da malha estática, aplica as ações
do Fox por nome de osso, cria os pesos, reduz as texturas para 1024, exporta o
GLB com os seis clipes e renderiza os previews.
