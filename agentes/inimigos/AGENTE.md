# Agente: inimigos

- **Papel:** roster visual de inimigos — Blender low-poly → import → animação procedimental → encontro.
- **Status:** ativo
- **Criado em:** 2026-12-09
- **Última atividade:** 2026-12-09
- **Dono humano:** Jefrey

## Função de longo prazo

Mantém os inimigos legíveis e baratos: silhueta própria, faceta visível, sombra colorida e partes separadas para animar sem rig. Cada inimigo novo nasce de uma referência, vira GLB e entra no jogo com stats, zona e drop.

## Escopo

**Faz:**
- modelos, previews e materiais de inimigos
- loader e animação procedimental
- colisão, stats, zonas de spawn e drops de DNA
- preview de inimigos e revisão top-down

**Não faz:**
- UI/HUD → `agentes/ui`
- personagem jogável → `agentes/personagem`
- render global/config de projeto → `agentes/prototipo`
- lore ou nomes de região sem confirmação do humano

## Arquivos que costuma tocar

- `assets/enemies/zombie/`, `tools/blender/enemies/`
- `scripts/SmallMob.gd`, `scripts/GiantMob.gd`, `scripts/ZombieVisual.gd`
- `data/enemies.json`, `tests/preview_enemies.tscn`
- `docs/planos/em-execucao/2026-12-09-inimigos-zumbi.md`

## Sessão começa assim

1. `handoff.md` e `memoria.md`
2. plano ativo
3. `docs/desenvolvimento/arte/biblia-de-arte-resumo.md` + D011/D012
4. `git log --oneline -10`

## Sessão termina assim

1. `handoff.md` sobrescrito
2. `historico.md` com entrada
3. passo do plano marcado
4. commit + push
