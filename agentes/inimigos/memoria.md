# Memória durável — inimigos

## Padrões do projeto que uso

- Frente do modelo = +Z; origem no chão, centro entre os pés.
- Low-poly facetado, flat shading, sem textura pintada; cor por material/faceta.
- `player_toon.gdshader` é o shader base; contorno inverted hull.
- Partes separadas (pernas, orelhas, cauda) para animação procedural, sem UAL.

## Armadilhas

- O board do Pinterest limita a 6 pins por carga anônima; coletar em reloads.
- Não usar as imagens do board como asset: são referência de linguagem.
- Não commitar `.godot/` nem arquivos não relacionados de outros agentes.

## Caminhos e comandos úteis

- Blender 5.3: `C:\Program Files\Blender Foundation\Blender 5.3\blender.exe`
- `assets/enemies/zombie/` — GLBs e previews
- `tools/blender/enemies/` — geradores
- `scripts/SmallMob.gd` — mob pequeno atual
- `scripts/GiantMob.gd` — mob gigante atual

## Decisões que me afetam

- D011 — bíblia de arte é a referência master.
- D012 — novos mobs devem reutilizar o cel shading do player.
