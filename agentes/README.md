# Agentes

Uma pasta por **agente de longo prazo**. Subagent efêmero (tarefa pontual) **não** ganha pasta.

## Quando criar

Crie pasta só quando as três coisas forem verdade:

1. A função atravessa sessões (não é uma tarefa, é um papel).
2. Tem escopo claro do que faz e do que não faz.
3. Produz handoff com frequência.

Exemplos que justificam pasta: gameplay, combate/balance, arte e visual, lore e conteúdo, QA/performance, orquestração.
Não justificam: "ajustar a barra de stamina", "consertar este bug".

## Como criar

1. Copie `_template/` para `agentes/<slug>/` (slug em minúsculas, sem espaço: `gameplay`, `combate`).
2. Preencha `AGENTE.md`.
3. Adicione a linha na tabela abaixo.
4. Commit: `docs(agentes): cria agente de <função>`.

## Os quatro arquivos

| Arquivo | O que é | Como escrever |
|---|---|---|
| `AGENTE.md` | identidade: papel, escopo, limites | muda pouco; edite quando o papel muda |
| `handoff.md` | **estado atual**: onde parei, próximo passo | **sobrescreva** toda sessão; ≤ 15 linhas |
| `historico.md` | o que foi feito, por sessão | **append** no fim, entrada datada |
| `memoria.md` | o que vale para sempre (padrões, armadilhas, caminhos) | curto; se crescer, vira `memoria/<tema>.md` |

Diferença que importa: `handoff` é fotografia (reescreve), `historico` é diário (acrescenta), `memoria` é aprendizado (destila).

## Agentes ativos

| Agente | Função | Status |
|---|---|---|
| `orquestrador` | coordena prioridade, planos e delegação | ativo |
| `prototipo` | console limpo, render leve e evolução do protótipo Godot | ativo |
| `personagem` | import e rigging do humano do forge2D | ativo |
| `herbbeasts` | evolução, fusão, árvore de skills e vivarium das criaturas | ativo |
| `inimigos` | roster visual de inimigos, do Blender ao encontro | ativo |
| `ui` | fecha a UI no forge2D e porta para o Godot | ativo |

## Status

`ativo` · `pausado` (volta depois) · `arquivado` (não usa mais; pasta fica no repo como histórico).
