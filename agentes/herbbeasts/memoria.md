# Memória durável — HerbBeasts

## Taxonomia v1 (nome é contrato)

- **Verdalis** = planta carnívora: broto → muda → adulta.
- **Putris** = animal zumbi; dropa partes do próprio corpo e da cadeia alimentar.
- **HerbBeast** = Verdalis adulto evoluído com partes de Putris; evo 1, 2 e 3.
- **Murcho** = pet montável, espécie já evoluída; selvagem, capturável, 6 no início.

## O que já existe no código

- `GameState.create_herbbeast(plant_id, rank, level, animal_dna)` — modelo antigo, trata tudo como "herbbeast".
- `fuse_herbbeast_with_dna` / `fuse_two_herbbeasts` — fusão da v0, **substituída** pela evolução v1.
- `try_trigger_mutant_rank_ups()` — mutação aleatória; a v1 troca por herança.
- `CreatureMeshBuilder.build_herbbeast_rig(hb)` — genes → malha.
- `TurnBattle` usa `skills[0]`/`skills[1]` e corta a lista em 2.

## Armadilhas

- `level = 3` está hardcoded na colheita e na fusão; exigência de fusão é `level >= 3`.
- Fusão antiga **remove as duas bestas** e insere o filho no índice 0.
- Só existem `jaca_pau` e `morango` no `create_herbbeast` (`if is_jaca else`); não há tabela de espécies.
- Não há montaria, áudio rítmico nem save em disco.

## Caminhos úteis

- Design: `docs/desenvolvimento/design/herbbeasts.md`, `arvore-de-skills.md`
- Plano: `docs/planos/em-execucao/2026-12-09-herbbeasts-evolucao-skills.md`
- Putris (roster visual): `assets/enemies/zombie/`, plano `2026-12-09-inimigos-zumbi.md`
- Elementos/cores: `docs/desenvolvimento/arte/biblia-de-arte-resumo.md`

## Decisões que me afetam

- D005 — UI vem de assets, sem `StyleBoxFlat`
- D011 — Bíblia de Arte é a referência visual master
