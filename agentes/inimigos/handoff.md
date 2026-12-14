# Handoff — inimigos

_Atualizado: 2026-12-14_

## Estado atual

Os quatro animais zumbis estão integrados ao mundo via `SmallMob` e
`ZombieVisual.gd`. O chefe **Javali Cogumelo Ancião** está integrado como
`GiantMob` com GLB rigado, seis clipes e drop de DNA. A batalha por turnos
continua sem modelo 3D.

## Última sessão

- `tools/blender/enemies/rig_javali.py` riga o javali estático com a armadura
  do Bull, cria pesos por distância, reduz texturas para 1024 e exporta
  `assets/enemies/boss/javali/models/javali.glb` + `animations/javali_animations.glb`.
- `scripts/JavaliVisual.gd` carrega o GLB, aplica `player_toon` com contorno e
  controla Idle/Walk/Run por velocidade, além de Attack/Damage one-shot.
- `GiantMob` ganhou specs por `mob_id`; `javali_anciao` usa o GLB, colisão
  0,85 × 2,1 m, velocidade 4,2 e cabeçada de 0,85 s antes da batalha.
- `MainWorld` spawna o chefe em `(-20, 0, 17)`; drop `dna_javali` ligado em
  `GameState` e no botão de fusão da HUD.
- Validação: import headless sem erro, cena de diagnóstico instanciando o
  `GiantMob` (Run/Damage/Idle) e screenshot no Godot Forward+.

## Próximo passo

Revisar o chefe em jogo com o humano: escala/contraste top-down, raio de
aggro e se a cabeçada antes da batalha funciona bem. Depois seguir os passos
pendentes do plano de zumbis (stats por `enemy_id`, modelos na batalha).

## Bloqueios e dúvidas

O passo 5 do plano do javali é aprovação visual do humano. O passo 3 do plano
de zumbis também continua pendente de aprovação. O `.blend` fonte do javali
(3,4 MB) e os previews estão versionados; o `.blend1` foi descartado.

## Onde parei

- `docs/planos/em-execucao/2026-12-14-boss-javali.md`
- `docs/planos/em-execucao/2026-12-09-inimigos-zumbi.md`
