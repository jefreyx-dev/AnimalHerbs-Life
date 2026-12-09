# Inimigos — animais zumbis (primeira leva)

- **Status:** em execucao
- **Dono:** agente `inimigos`
- **Criado:** 2026-12-09
- **Atualizado:** 2026-12-09
- **Área:** mobs

## Objetivo

Trocar os mobs primitivos por uma primeira leva de animais zumbis low-poly facetados, com leitura top-down e animação procedimental, sem depender de rig/UAL. O jogador deve reconhecer cão, lobo de musgo, coelho e aranha antes de ler o nome.

## Passos

- [x] 1. Analisar o board "animais zombie" e separar referência de ambientação/anatomia.
- [ ] 2. Gerar 4 GLBs no Blender 5.3: `zombie_hound`, `moss_wolf`, `zombie_rabbit`, `zombie_spider`.
- [ ] 3. Revisar previews/turntables e aprovar a silhueta de cada um.
- [ ] 4. Integrar no Godot com `player_toon`, partes separadas e animação procedimental; manter o rig primitivo como fallback.
- [ ] 5. Levar stats/zona/drop para dados e montar preview top-down.

## Critério de aceite

- [ ] Os 4 inimigos aparecem no mundo e na batalha com silhueta distinta.
- [ ] Flat shading, facetas visíveis e sombra colorida; sem textura pintada.
- [ ] Nenhum erro novo no console do Godot.
- [ ] Handoff do agente atualizado e commit feito.

## Notas durante a execução

- O board tem 10 pins; para visitante aparecem 6 por carga, então a coleta foi feita em reloads.
- Pins 6–9 são ambientação/anatomia (caverna, portão, urso, "Momo"), não entram no roster.
- Referências úteis: cão descarnado (pin 0), coelho roxo (1), lobo coberto de musgo (2), lobo zumbi (3), folha de coelho (4), aranha low-poly (5).
- Sem rig/UAL nesta leva: pernas, orelhas, cauda e mandíbula saem como nós separados para animação procedural no Godot.
- Sem testes nesta rodada (pedido do humano); validação é visual + abrir o projeto.
