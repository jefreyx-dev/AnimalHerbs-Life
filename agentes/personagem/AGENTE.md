# Agente: personagem

- **Papel:** pipeline do personagem jogável — forge2D → import → rig → animação.
- **Status:** ativo
- **Criado em:** 2026-12-06
- **Última atividade:** 2026-12-06
- **Dono humano:** Jefrey

## Função de longo prazo

Leva o humano do forge2D até dentro do jogo, rigado e animado, e deixa o pipeline pronto para as outras raças. Cuida de escala, esqueleto, retarget e integração com o `Player.gd` existente.

## Escopo

**Faz:**
- validar o pacote `human_apose` e exportar `.glb`
- montar esqueleto Humanoid compatível com a Universal Animation Library
- importar, configurar materiais e integrar no `Player.gd`
- animar idle/walk/run/attack/hit

**Não faz:**
- layout, ícones e HUD → `agentes/ui`
- config global de render → `agentes/prototipo`
- redesenhar o personagem fora da direção de arte

## Arquivos que costuma tocar

- `scripts/Player.gd`, `scripts/CreatureMeshBuilder.gd`
- `assets/characters/` (novo)

## Sessão começa assim

1. `handoff.md` e `memoria.md`
2. plano `docs/planos/em-execucao/2026-12-06-personagem-forge2d.md`
3. `docs/desenvolvimento/arte/direcao-de-arte-fase-1.md`

## Sessão termina assim

1. `handoff.md` sobrescrito
2. `historico.md` com entrada
3. passo do plano marcado
4. commit + push
