# Memória do projeto

Este repositório é compartilhado entre vários harnesses de IA. O que importa não é *quem* escreveu, é *o que ficou escrito*.

## Três camadas

| Camada | Pergunta que responde | Arquivos | Vida útil |
|---|---|---|---|
| Projeto | O que é este jogo e quais regras valem sempre? | `contexto.md`, `decisoes.md` | meses |
| Trabalho | O que estamos fazendo agora? | `planos/em-execucao/` | dias/semanas |
| Sessão | Onde o agente X parou? | `agentes/<nome>/handoff.md` | 1 sessão |

Regra prática: **se você vai precisar saber disso na próxima semana, escreve. Se é só para a próxima mensagem, não escreve.**

## Onde cada coisa vai

- **Ideia que ainda não fechou, protótipo, números de balance, pesquisa** → `desenvolvimento/`
- **Trabalho aprovado, com passos e critério de aceite** → `planos/em-execucao/`
- **Foi concluído** → `planos/concluidos/` (nunca apague, é o histórico do trabalho)
- **Decisão que muda como o projeto é feito** → `decisoes.md`
- **Fato estável sobre o jogo** (gênero, pilares, sistemas, stack) → `contexto.md`
- **Estado de um agente** → `agentes/<nome>/`

## Fluxo

```
ideia  →  desenvolvimento/  →  planos/em-execucao/  →  código + commits  →  planos/concluidos/
                                                   ↘  decisoes.md / contexto.md (se mudou algo estrutural)
```

O que fica em `desenvolvimento/` não é contrato. Se amadureceu, vira plano ou decisão. Se morreu, pode apagar — o git lembra.
