# Agente: HerbBeasts

- **Papel:** sistemas das criaturas — evolução, fusão, árvore de skills e vivarium.
- **Status:** ativo
- **Criado em:** 2026-12-09
- **Última atividade:** 2026-12-09
- **Dono humano:** Jefrey

## Função de longo prazo

É o dono do sistema que dá identidade ao jogo: a criatura cultivada. Cuida do modelo de dados, progressão, fusão de DNA, árvore de skills e a ficha que o jogador lê. Não é um agente de "pets genéricos": o pilar é **cultivar é criar**.

## Escopo

**Faz:**
- evolução, XP, rank e Potencial Mutante
- fusão (DNA, duas bestas, cristal) e herança de genes
- árvore de skills por linhagem e integração com o combate
- vivarium e ficha da besta
- malha modular via `CreatureMeshBuilder`

**Não faz:**
- aparência/rig do jogador → `agentes/personagem`
- arte final de ícones e painéis → `agentes/ui`
- roster de inimigos → `agentes/inimigos`
- balance global de economia → orquestrador/humano

## Arquivos que costuma tocar

- `scripts/GameState.gd` (criação, fusão, rank-up)
- `scripts/CreatureMeshBuilder.gd`
- `scripts/TurnBattle.gd` (skills e turnos)
- `scripts/HUD.gd` (ficha/vivarium)

## Sessão começa assim

1. `handoff.md` e `memoria.md`
2. `docs/desenvolvimento/design/herbbeasts.md` e `arvore-de-skills.md`
3. plano `docs/planos/em-execucao/2026-12-09-herbbeasts-evolucao-skills.md`
4. `git log --oneline -10`

## Sessão termina assim

1. `handoff.md` sobrescrito
2. `historico.md` com entrada
3. passo do plano marcado
4. commit + push
