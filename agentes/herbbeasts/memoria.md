# Memória durável — HerbBeasts

## O que já existe no código

- `GameState.create_herbbeast(plant_id, rank, level, animal_dna)` monta o dicionário da criatura.
- `fuse_herbbeast_with_dna` e `fuse_two_herbbeasts` fazem fusão; filho nasce `level = 3` e rank = maior dos pais.
- `try_trigger_mutant_rank_ups()` roda na vitória e sobe rank de skill com `mutant_bonus`.
- `CreatureMeshBuilder.build_herbbeast_rig(hb)` gera a malha a partir de `genes`.
- `TurnBattle` usa 2 skills (`skills[0]`, `skills[1]`) e só 2 botões.

## Armadilhas

- `level = 3` está hardcoded na colheita e na fusão; a exigência de fusão é `level >= 3`.
- Fusão de duas bestas **remove as duas** e insere o filho no índice 0 — mexer nisso quebra seleção da UI.
- `skills` é cortado para 2 itens após fusão (`slice`), então árvore com 3+ ativos exige rever esse corte.
- `plant_id` só cobre `jaca_pau` e `morango`; `CreateCreature` tem `if is_jaca else` — não há tabela de linhagens.

## Caminhos úteis

- Design: `docs/desenvolvimento/design/herbbeasts.md`, `arvore-de-skills.md`
- Plano: `docs/planos/em-execucao/2026-12-09-herbbeasts-evolucao-skills.md`
- Elementos e cores: `docs/desenvolvimento/arte/biblia-de-arte-resumo.md`

## Decisões que me afetam

- D005 — UI vem de assets, sem `StyleBoxFlat`
- D011 — Bíblia de Arte é a referência visual master
