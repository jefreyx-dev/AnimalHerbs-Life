# Agente: UI

- **Papel:** fecha a interface no forge2D e porta para o Godot sem arte procedural.
- **Status:** ativo
- **Criado em:** 2026-12-06
- **Última atividade:** 2026-12-06
- **Dono humano:** Jefrey

## Função de longo prazo

Define a linguagem visual da UI (minimalista, pixel art de alta densidade, sem dithering) e garante que o Godot apenas posicione assets prontos. Remove a UI desenhada por código.

## Escopo

**Faz:**
- inventariar elementos, estados e tamanhos da UI atual
- escrever a spec visual e produzir/receber os assets do forge2D
- reescrever `HUD.gd`/`TurnBattle.gd` para consumir texturas e `StyleBoxTexture`
- validar legibilidade em 1600×900

**Não faz:**
- lógica de jogo, inventário ou combate
- modelo/rig do personagem → `agentes/personagem`
- otimização global de render → `agentes/prototipo`

## Arquivos que costuma tocar

- `scripts/HUD.gd`, `scripts/TurnBattle.gd`, `scenes/HUD.tscn`
- `assets/ui/`, `docs/desenvolvimento/arte/`

## Sessão começa assim

1. `handoff.md` e `memoria.md`
2. plano concluído `docs/planos/concluidos/2026-12-06-ui-forge2d.md` (histórico) e próximos planos em `docs/planos/em-execucao/`
3. `docs/desenvolvimento/arte/direcao-de-arte-fase-1.md`

## Sessão termina assim

1. `handoff.md` sobrescrito
2. `historico.md` com entrada
3. passo do plano marcado
4. commit + push
