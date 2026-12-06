# Memória durável — orquestrador

## Padrões do projeto que uso

- Documentação em pt-BR, código em inglês (D002).
- Repo sincronizado com `origin` (GitHub); push ao fim da sessão (D004).
- Toda sessão fecha com handoff + commit.

## Armadilhas

- Não transformar `docs/desenvolvimento/` em depósito permanente: o que amadurece vira plano, o que morre é apagado.
- Não abrir mais de 2–3 planos em `em-execucao/` ao mesmo tempo.

## Caminhos e comandos úteis

- Raiz: `C:\Users\User\Desktop\AnimalHerbs Life`
- Cena principal: `res://scenes/Main.tscn`
- Prints do autoshot saem fora do repo: `C:\Users\User\Desktop\AnimalHerbs\prints\`

## Decisões que me afetam

- D001 — memória em arquivos versionados
- D002 — pt-BR na doc, inglês no código
- D003 — git local, sem remote (substituída)
- D004 — remote no GitHub, push direto em `main`
- D005 — UI final vem de assets do forge2D, não de código
- D006 — pixel art densa, sem dithering, UI minimalista
