# Memória durável — inimigos

## Padrões do projeto que uso

- Frente do modelo = +Z; origem no chão, centro entre os pés.
- Low-poly facetado, flat shading, sem textura pintada; cor por material/faceta.
- `player_toon.gdshader` é o shader base; contorno inverted hull.
- Partes separadas (pernas, orelhas, cauda) para animação procedural, sem UAL.
- `ZombieVisual` compartilha materiais por `enemy_id/material`, mantém olhos emissivos
  e usa `next_pass` de contorno; o fill do toon é maior que o do player para ler na sombra.

## Armadilhas

- O board do Pinterest limita a 6 pins por carga anônima; coletar em reloads.
- Não usar as imagens do board como asset: são referência de linguagem.
- Não commitar `.godot/` nem arquivos não relacionados de outros agentes.

## Caminhos e comandos úteis

- Blender 5.3: `C:\Program Files\Blender Foundation\Blender 5.3\blender.exe`
- Gerador único: `tools/blender/enemies/gerar_inimigos_zumbi.py`
- `assets/enemies/zombie/` — GLBs, `.blend`, previews e READMEs
- `scripts/ZombieVisual.gd` — carrega GLB, aplica `player_toon` e anima as partes
- `scripts/SmallMob.gd` — mob pequeno; usa `enemy_id` e cai no rig de caixas se o GLB falhar
- `scripts/GiantMob.gd` — mob gigante atual

Comando de geração:

```powershell
& "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" --background --factory-startup --python "tools\blender\enemies\gerar_inimigos_zumbi.py"
```

- Workbench headless funciona; previews 768x768 com exposição 0.5.
- Partes animáveis: `body`, `head`, `jaw`, `tail`, `leg_fl/fr/bl/br`; coelho `ear_l/r`; aranha `cephalothorax`, `abdomen`, `leg_1..8`, `fang_l/r`, `egg_sac`.
- Frente = +Z; origem no chão; transforms de rotação/escala aplicados, translação guarda o pivô.


## Decisões que me afetam

- D011 — bíblia de arte é a referência master.
- D012 — novos mobs devem reutilizar o cel shading do player.
