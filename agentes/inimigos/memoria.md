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
- `scripts/SmallMob.gd` — mob pequeno; usa `enemy_id`, stats e DNA por criatura, e cai no rig de caixas se o GLB falhar
- `scripts/GiantMob.gd` — mob gigante; `RIGGED_VISUALS` mapeia `mob_id` para o visual rigado e cai no colosso de caixas se não houver GLB
- `scripts/RiggedAnimalVisual.gd` — base para GLB rigado: escala por altura, toon/contorno, Idle/Walk/Run por velocidade, Attack/Damage/Death one-shot
- `scripts/JavaliVisual.gd` — GLB do javali com clipes Idle/Walk/Run/Attack/Damage/Death
- `assets/enemies/boss/javali/` — GLB rigado, `.blend`, texturas 1024, previews e README
- `tools/blender/enemies/rig_javali.py` — riga o javali com a armadura do Bull
- `tools/blender/enemies/rig_quadrupedes.py` — riga cão/rato/cervo/iena/elefante com Wolf/Fox/Deer/Bull
- `tools/blender/enemies/rig_aves_verme.py` — armaduras bípedes de galo/avestruz e cadeia do minhocoçu

Comando de geração do javali:

```powershell
& "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" --background --factory-startup --python "tools\blender\enemies\rig_javali.py"
```

Comando de geração:

```powershell
& "C:\Program Files\Blender Foundation\Blender 5.3\blender.exe" --background --factory-startup --python "tools\blender\enemies\gerar_inimigos_zumbi.py"
```

- Workbench headless funciona; previews 768x768 com exposição 0.5.
- Partes animáveis: `body`, `head`, `jaw`, `tail`, `leg_fl/fr/bl/br`; coelho `ear_l/r`; aranha `cephalothorax`, `abdomen`, `leg_1..8`, `fang_l/r`, `egg_sac`.
- Frente = +Z; origem no chão; transforms de rotação/escala aplicados, translação guarda o pivô.

## Chefe javali (2026-12-14)

- Rig de quadrúpede: reutilizar `animais/glTF/Bull.gltf` (42 ossos, 30 deformáveis). Não usar `ARMATURE_AUTO` em malha Meshy: falha com peso zero.
- Pesos: 3 ossos mais próximos por distância ao segmento, peso 1/d³, normalizado; filtra ossos `IK`, `PoleTarget` e `FF`.
- Export glTF: imagens packed mantêm os bytes originais; para reduzir textura, salvar 1024 e **recarregar do disco** (`bpy.data.images.load`) antes de exportar.
- Escala do rig: 0.16 no Blender casa o Bull (≈4,5 m) no javali (≈0,82 m); no Godot o modelo recebe 2.57× para 2,1 m.
- Velocidades naturais medidas no Godot: Walk ≈0,76 m/s, Run ≈1,87 m/s; playback do `JavaliVisual` acelera até 2,2×.
- `mob_id = "javali_anciao"`: 420 HP, 26 ATK, drop `dna_javali`, cabeçada de 0,85 s antes de `TurnBattle`.

## Lote completo de mobs e chefes (2026-12-14)

- Os FBX antigos de galo/rato/avestruz/cervo/elefante/iena eram de outras espécies (Imp/Fox/Alpaca/Donkey/Cow/Wolf); os GLBs Meshy novos batem com as referências e são a fonte usada.
- Todos os GLBs Meshy são estáticos (1 malha, ~50k triângulos, 3 texturas 4096). O pipeline importa o rig doador, apaga a malha do doador, encaixa a armadura pela altura, cria pesos por distância e reduz texturas para 1024.
- Aves: armadura bípede de 26 ossos com nomes do Fox/Deer; ações aplicadas por nome. Asas na cadeia frontal, pernas na cadeia traseira.
- Minhocoçu: cadeia de 11 ossos (Base, Body, Back, Torso, Torso2, Torso3, Neck1-3, Head, Jaw) animada pelas ações do Wolf; base mascarada no osso `Base`.
- `GameState.DNA_FUSION_SPECS` centraliza nome, skill, poder, cores e genes de cada DNA. `TurnBattle` deriva `animal_id` de `dna_drop`.
- HUD gera um botão de fusão por DNA presente no inventário; `HFlowContainer` evita overflow.
- Velocidades naturais (walk/run) medidas pelo pé traseiro: cão 0,80/1,81; rato 0,46/1,05; galo 0,25/0,94; avestruz 0,53/3,27; cervo 1,12/3,66; elefante 1,49/3,92; iena 1,68/3,79; minhocoçu usa 0,8/1,8 por não ter pé.
- Diagnósticos: `tests/_diag_all_animals.tscn`, `tests/_diag_fusion.tscn`, `tests/_showcase_animals.tscn`.


## Decisões que me afetam

- D011 — bíblia de arte é a referência master.
- D012 — novos mobs devem reutilizar o cel shading do player.
