# minhocucu — Minhocuçu Devorador

- **Arquivo de jogo:** `models/minhocucu.glb` (6,35 MB)
- **Fonte Blender:** `models/minhocucu.blend`
- **Dimensões no jogo:** 2,20 m de altura
- **Malha:** 48.445 vértices / 50.000 triângulos (Meshy estática)
- **Rig:** cadeia customizada com 11 ossos (Base, Body, Back, Torso,
  Torso2, Torso3, Neck1, Neck2, Neck3, Head, Jaw), animada pelas ações do
  Wolf. A base de terra fica presa ao osso estático `Base`
- **Texturas:** `textures/minhocucu_basecolor.png`, `_normal.png`,
  `_orm.png` — 1024×1024
- **Clipes:** `Idle`, `Walk`, `Run`, `Attack`, `Damage`, `Death`
- **Previews:** `images/minhocucu_preview_3q.png`, `_top.png` e
  `images/previews/` (idle, walk, run, attack, damage, death)

Gerado por `tools/blender/enemies/rig_aves_verme.py`.

```powershell
& "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" --background --factory-startup --python "tools\blender\enemies\rig_aves_verme.py"
```

O script monta a cadeia em S sobre o corpo, aplica as ações do Wolf por nome de
osso, cria os pesos (com máscara para a base não deformar), reduz as texturas
para 1024, exporta o GLB com os seis clipes e renderiza os previews.
