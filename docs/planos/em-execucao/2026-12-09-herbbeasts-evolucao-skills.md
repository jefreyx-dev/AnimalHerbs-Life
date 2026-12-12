# HerbBeasts v1: Verdalis, Putris, captura e evolução

- **Status:** em execucao
- **Dono:** `agentes/herbbeasts`
- **Criado:** 2026-12-09 · **Revisado:** 2026-12-11
- **Área:** herbbeasts | cultivation | battle | mobs | ui

## Objetivo

Implementar o ciclo completo da v1: semente → Verdalis (broto/muda/adulta) → alimentação com partes de Putris → HerbBeast (evo 1/2/3), com captura por flauta e Murchos montáveis.

Design canônico: `docs/desenvolvimento/design/herbbeasts.md` e `arvore-de-skills.md`.

## Passo 0 — validar o design

- [ ] Fechar as pendências de `herbbeasts.md`: confirmar "os 5 ranks" (E–A), o pós-evolução (upa ou não), a lista dos 6 Murchos e se capturar Verdalis adulta é permanente.

Sem isso, não implementar.

## Fase 1 — taxonomia e dados

- [ ] Separar `kind` no modelo: `verdalis`, `putris_part`, `herbbeast`, `murcho`.
- [ ] Tabela de espécies de Verdalis (id, rank base, 2 skills, estágios, tempo de cultivo).
- [ ] Tabela de espécies de Putris (id, rank base, 2 skills, partes dropadas, cadeia alimentar).
- [ ] Itens: semente de Verdalis, parte de Putris (com DNA da espécie e rank).
- [ ] Migrar os dicionários atuais sem quebrar `GameState` nem o save em memória.

## Fase 2 — Verdalis no canteiro

- [ ] Plantar semente → germinação → broto → muda → adulta, com tempo por estágio.
- [ ] Subir de nível comendo **sementes da mesma espécie**.
- [ ] Bloquear partes de Putris para broto/muda; só adulta aceita.
- [ ] Recusar semente de outra espécie (mensagem clara).
- [ ] Ficha do Verdalis: estágio, nível, rank, skills, dieta.

## Fase 3 — Putris e drops

- [ ] Integrar o roster do agente `inimigos` (cão, lobo de musgo, coelho, aranha) como Putris.
- [ ] Drop por espécie **e** por cadeia alimentar (ex.: cobra → roedor/rã).
- [ ] Partes entram no inventário com DNA + rank.
- [ ] Bestiário mostra origem e cadeia.

## Fase 4 — Evolução 1 (canteiro)

- [ ] Verdalis adulta em repouso + N partes (tabela por rank) → evolução.
- [ ] Rank resultante: menor rank + 1 até o maior rank (confirmar fórmula).
- [ ] Mutação visual na skin com a parte comida (via `CreatureMeshBuilder`).
- [ ] Skills: herança, upgrade de skill igual, possível perda da mais forte.
- [ ] Tela de evolução mostra ganhos e perdas **antes** de confirmar.

## Fase 5 — Evolução 2

- [ ] 10 partes de Putris rank B+.
- [ ] Segunda parte visual.
- [ ] 30% de chance de reset de skills (2 skills B+); sem reset, ranks sobem.

## Fase 6 — Captura por flauta

- [ ] Gatilho: alvo < 30% de vida (Verdalis adulto e Murcho).
- [ ] Overlay de 9 notas; acerto de tecla; **6/9** captura.
- [ ] Velocidade das notas e suavidade da música proporcionais à vida (29% → 1%).
- [ ] Falha não mata o alvo.
- [ ] Teste de input sem áudio (fallback visual).

## Fase 7 — Murchos

- [ ] Roster inicial de 6 Murchos (a definir com o humano).
- [ ] Captura igual à flauta.
- [ ] Montaria: ativar/desativar, velocidade, visual.
- [ ] Limite de 6 no começo; UI de coleção.

## Fase 8 — Evolução 3 (ultimate)

- [ ] Mesclar dois HerbBeasts de evo 2.
- [ ] Mini-jogo de música com os dois dançando e se aproximando (dificuldade média).
- [ ] Resultado com 3 skills (C/B/A/S) e herança visual acumulada.
- [ ] Falha: um dos dois morre e desaparece.
- [ ] Confirmação explícita antes de iniciar (é destrutivo).

## Fase 9 — UI e validação

- [ ] Ficha do HerbBeast (evo 1–3), bestiário e overlay da flauta usando o tema existente (sem `StyleBoxFlat`).
- [ ] Teste: semente → adulta → comer sementes → evoluir → capturar um Murcho.
- [ ] Teste: evo 3 com falha remove uma criatura.
- [ ] Console limpo e prints top-down.

## Critério de aceite

- [ ] Um Verdalis selvagem dropa semente e a espécie é reproduzível no canteiro.
- [ ] Evolução 1 e 2 mudam visual e skills conforme a tabela.
- [ ] Captura 6/9 funciona e fica mais fácil com o alvo quase morto.
- [ ] Um Murcho capturado pode ser montado.
- [ ] Nenhuma criatura existente quebra ao carregar.

## Riscos

- `level = 3` fixo e fusão exigindo nível ≥ 3: a v1 substitui a fusão antiga, não convive com ela.
- `TurnBattle` corta skills em 2; evo 3 tem 3.
- Não existe sistema de montaria, áudio rítmico nem save em disco.
- O roster de Putris depende da arte low-poly do agente `inimigos` (4 de ~N espécies).
- D011 aberta (Bíblia × pixel art): a mutação de skin precisa de linguagem visual fechada.

## Notas durante a execução

_(preencher)_

## Resultado (ao concluir)

_(preencher ao mover para `concluidos/`)_
