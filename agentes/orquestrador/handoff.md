# Handoff — orquestrador

_Atualizado: 2026-12-09_

## Estado atual

Fase 1 em andamento. Uma frente concluída e três planos ativos:

| Frente | Agente | Estado |
|---|---|---|
| UI | `ui` | **concluída** → `planos/concluidos/2026-12-06-ui-forge2d.md` (tema em `assets/ui/ui_theme.tres`, resolução nativa) |
| Personagem | `personagem` | humano Quaternius integrado, UAL tocando, **textura provisória** de naufrágio; espera `human_apose` e paleta final |
| Protótipo | `prototipo` | console limpo (log parcial capturado) + render (knobs aplicados, **sem baseline**) |
| HerbBeasts | `herbbeasts` | design v0 pronto (evolução, fusão, árvore de skills), **aguardando validação** antes de codar |

## Última sessão

09/12: confirmou a máquina de referência (PC do dev) e o orçamento de 16,6 ms/frame; consolidou o plano de render sem perder o progresso registrado pelos agentes.

## Próximo passo

1. Fechar o plano de console com o log completo do fluxo (explorar → inventário → batalha).
2. Fechar o plano de render com baseline medido e comparação D3D12 × Vulkan.
3. Revisar o look "duro" sem MSAA: testar FXAA antes de reverter qualidade.
4. Trocar a textura provisória do player quando a paleta final existir.

## Bloqueios e dúvidas

- `human_apose` do forge2D ainda vazio: a malha final do personagem depende disso.
- Paleta final da direção de arte não definida; a textura do player é provisória.
- Falta o log **completo** do console (há apenas captura parcial com o erro do `GiantMob`, já corrigido).
- **D011 aberta:** a Bíblia de Arte (low-poly facetado, sombra colorida) conflita com D006 (pixel art) e com o kit de UI já entregue. Nenhum asset novo de personagem/UI antes de o humano decidir.

## Onde parei

Planos ativos: console, render, personagem e HerbBeasts em `docs/planos/em-execucao/`. UI concluída em `docs/planos/concluidos/`.
