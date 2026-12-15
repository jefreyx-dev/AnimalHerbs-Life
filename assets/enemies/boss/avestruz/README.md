# avestruz — Avestruz Herbívoro

- **Arquivo de jogo:** `models/avestruz.glb` (6,55 MB)
- **Fonte Blender:** `models/avestruz.blend`
- **Dimensões no jogo:** 2,40 m de altura
- **Malha:** 49.201 vértices / 50.000 triângulos (Meshy estática)
- **Rig:** armadura bípede customizada com 26 ossos, derivada dos nomes de
  ossos e das ações do Deer; pescoço longo, asas na cadeia frontal e pernas
  na cadeia traseira
- **Texturas:** `textures/avestruz_basecolor.png`, `_normal.png`, `_orm.png`
  — 1024×1024
- **Clipes:** `Idle`, `Walk`, `Run` (Gallop), `Attack` (Kick),
  `Damage` (HitReact1), `Death`
- **Previews:** `images/avestruz_preview_3q.png`, `_top.png` e
  `images/previews/` (idle, walk, run, attack, damage, death)

Gerado por `tools/blender/enemies/rig_aves_verme.py`.

```powershell
& "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" --background --factory-startup --python "tools\blender\enemies\rig_aves_verme.py"
```

O script monta uma armadura bípede no lugar da malha estática, aplica as ações
do Deer por nome de osso, cria os pesos, reduz as texturas para 1024, exporta o
GLB com os seis clipes e renderiza os previews.
