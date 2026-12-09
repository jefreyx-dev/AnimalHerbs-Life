# HerbBeasts: evolução, fusão e árvore de skills

- **Status:** em execucao
- **Dono:** `agentes/herbbeasts`
- **Criado:** 2026-12-09
- **Atualizado:** 2026-12-09
- **Área:** herbbeasts | battle | cultivation | ui

## Objetivo

Transformar o HerbBeast de "boneco com 2 skills fixas" em criatura com progressão própria: estágios de evolução, XP, fusão que compensa, potencial mutante gastável e árvore de skills por linhagem.

Design de referência: `docs/desenvolvimento/design/herbbeasts.md` e `design/arvore-de-skills.md`.

## Passo 0 — validar o design

- [ ] Fechar as 5 decisões em aberto de `herbbeasts.md` (nomes dos estágios, escala 1–30, captura, elemento, herança).
- [ ] Fechar as 4 decisões de `arvore-de-skills.md` (árvore por besta ou linhagem, respec, passivos no combate, árvore do jogador fora de escopo).

Sem isso, não implementar.

## Fase 1 — modelo de dados

- [ ] Adicionar campos com default retrocompatível em `create_herbbeast`: `xp`, `stage`, `element`, `mutation_points`, `tree` (nós desbloqueados).
- [ ] Migrar bestas já salvas/em memória sem quebrar `GameState`.
- [ ] Documentar o schema no design doc (não duplicar em código e doc).

## Fase 2 — XP, nível e evolução

- [ ] XP ao vencer batalha: 100% para ativas, 30% para `vivarium`.
- [ ] Curva `80 + 20×nível`, cap 30 (40 com fusões).
- [ ] Estágios: Broto 1–4, Jovem 5–11, Adulto 12–19, Ancião 20+; gate de rank (D/B/A).
- [ ] Evolução automática ao atingir nível+rank: recalcular stats e avisar na UI.
- [ ] `CreatureMeshBuilder` recebe estágio e muda escala/silhueta (low-poly facetado, Bíblia de Arte).

## Fase 3 — fusão e potencial mutante

- [ ] Queda de rank na fusão gera Pontos de Mutação (1 por rank).
- [ ] Filho herda linhagem da mãe + DNA do pai; rank = maior dos pais (+1 se ambos A/S).
- [ ] Fusão reseta nível para 1 e sobe o teto em +2.
- [ ] Cristal: trava skill do topo ou reroll de gene (custo 1).
- [ ] Tela de fusão mostra o que será herdado **antes** de confirmar.

## Fase 4 — árvore de skills

- [ ] Layout por linhagem em dados (9 nós + ultimate), gerado a partir de `plant_id`/`animal_dna`.
- [ ] Regras de desbloqueio: nível 5/12/20, rank C/B/S, pré-requisito do ramo.
- [ ] Ramo DNA bloqueado sem `animal_dna`.
- [ ] `locked` do cristal acende só na Forma Mutante.
- [ ] Respec por cristal devolve pontos do ramo.

## Fase 5 — combate e UI

- [ ] `TurnBattle`: 2 skills ativas por besta, passivos aplicados no cálculo, vantagem elemental ×1,5/×0,75.
- [ ] Ultimate com recarga de 1 turno.
- [ ] Ficha da besta: estágio, XP, rank, elemento, pontos de mutação.
- [ ] Painel da árvore com requisito visível em nó bloqueado, usando o tema existente (sem `StyleBoxFlat`).
- [ ] Vivarium: capacidade 6, ordenação, proteção contra excluir a última da linhagem.

## Fase 6 — validação

- [ ] Teste: criar → evoluir para Jovem → fundir → ganhar pontos → desbloquear nó.
- [ ] Teste: vitória dá XP às ativas e 30% à reserva.
- [ ] Teste: fusão de duas A/S gera rank acima.
- [ ] Console limpo (sem erro novo).
- [ ] Prints antes/depois na câmera top-down.

## Critério de aceite

- [ ] Uma besta sai de Broto e chega a Adulto só jogando.
- [ ] Fusão muda visual e gera Potencial Mutante gastável.
- [ ] Árvore desbloqueia skill nova e ela aparece no combate.
- [ ] Nenhuma besta existente quebra ao carregar o jogo.

## Riscos

- O protótipo fixa `level = 3` na colheita; mudar a escala afeta fusão (exige nível ≥ 3) e saves em memória.
- Passivos não existem no combate atual, que só tem 2 botões de skill — pode exigir refatorar a fila de turnos.
- UI da árvore é grande; validar em 1280×720 (mínimo do projeto).

## Notas durante a execução

_(preencher)_

## Resultado (ao concluir)

_(preencher ao mover para `concluidos/`)_
