# Decisões

Registro curto de decisões que afetam sessões futuras. Uma entrada por decisão, **mais recente no topo**, e não se apaga: decisão revertida muda o `Status`, não desaparece.

Formato:

```md
## D000 — Título curto
- **Data:** AAAA-MM-DD
- **Status:** proposta | aceita | substituída por D000
- **Contexto:** o problema
- **Decisão:** o que foi escolhido
- **Consequências:** o que isso obriga daqui pra frente
```

---

## D003 — Repositório git local, sem remote

- **Data:** 2026-12-06
- **Status:** aceita
- **Contexto:** múltiplos harnesses trabalham no mesmo projeto e o histórico precisa ser confiável antes de existir remoto.
- **Decisão:** um único repo git na raiz do projeto, local. Nada de `push`, nada de branch de longa duração por enquanto. Trabalho direto em `main`.
- **Consequências:** commits são a única rede de segurança. Commit pequeno e frequente deixa de ser estilo e passa a ser requisito. Quando houver remote (GitHub/backup), esta decisão é revisada.

## D002 — Documentação em pt-BR, código em inglês

- **Data:** 2026-12-06
- **Status:** aceita
- **Contexto:** o dono do projeto fala português; o ecossistema Godot e os identificadores ficam melhores em inglês.
- **Decisão:** `docs/`, `agentes/`, planos e mensagens de commit em português. Nomes de arquivos, variáveis, funções, nós e classes em inglês.
- **Consequências:** não traduza identificadores existentes; não escreva doc em inglês "para padronizar".

## D001 — Memória do projeto em arquivos versionados no repo

- **Data:** 2026-12-06
- **Status:** aceita
- **Contexto:** o projeto vai ser tocado por harnesses diferentes (opencode, Claude Code, Codex, Cursor...), cada um com contexto próprio e descartável. Sem memória compartilhada, o contexto se perde a cada troca.
- **Decisão:** toda memória durável vive em `docs/` e `agentes/`, versionada no git, com `AGENTS.md` na raiz como porta de entrada. Nenhum agente depende de histórico de conversa.
- **Consequências:** encerrar sessão sem handoff e commit é considerado trabalho incompleto. Pastas de agente são criadas só para funções de longo prazo.
