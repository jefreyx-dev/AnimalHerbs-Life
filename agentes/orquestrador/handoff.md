# Handoff — orquestrador

_Atualizado: 2026-12-06_

## Estado atual

Fase 1 organizada: 4 planos abertos e 3 agentes de frente criados para as sessões paralelas.

| Frente | Agente | Plano |
|---|---|---|
| Protótipo Godot | `prototipo` | console limpo + render |
| Personagem | `personagem` | import/rig do humano |
| UI | `ui` | UI final no forge2D |

## Última sessão

Mapeou o protótipo (HUD/Cena de batalha construídos em código, config de render, headless limpo), registrou o pipeline do forge2D e a direção de arte, criou planos e agentes.

## Próximo passo

Aguardar os handoffs das três frentes. Revisar cada entrega contra o `AGENTS.md` e mover o plano para `concluidos/` quando o critério de aceite fechar.

## Bloqueios e dúvidas

- Pastas do forge2D (`game_icons`, `human_apose`) estão vazias — as frentes de personagem e UI dependem do humano gerar os pacotes.
- Falta o log real do console do Godot para o plano de console.
- Máquina de referência para a meta de 60 fps ainda não definida.

## Onde parei

Planos em `docs/planos/em-execucao/`; agentes em `agentes/prototipo`, `agentes/personagem`, `agentes/ui`.
