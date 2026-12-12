# Histórico — HerbBeasts

## 2026-12-11

- Fez: reescreveu o design para a v1 com a taxonomia do humano — Verdalis, Putris, HerbBeast e Murcho; cultivo por sementes, dieta por partes de Putris, captura por flauta e evolução em 3 níveis. Fechou a regra de rank (E+E→D, teto S) e a herança de 2 skills na evo 1.
- Resultado: design canônico alinhado ao jogo; plano reescrito em 9 fases.
- Commit(s): `docs(design): consolida HerbBeasts v1...`, `docs(design): fecha regras de rank e skills da evolucao 1`.
- Aprendizado: nome é contrato de código — `herbbeast` no código antigo agora significa só a forma evoluída.

## 2026-12-09

- Fez: escreveu o design v0 do sistema de HerbBeasts (identidade, ciclo, evolução, fusão, Potencial Mutante, vivarium) e da árvore de skills; abriu o plano de implementação em 6 fases.
- Resultado: sistema projetado sobre o código existente, sem reescrever o protótipo.
- Commit(s): `docs(design): propoe HerbBeasts, evolucao e arvore de skills`, `docs(planos): abre plano de HerbBeasts`.
- Aprendizado: o `mutant_bonus` que já existia virou o recurso "Potencial Mutante" — transformar mecânica implícita em recurso visível dá profundidade sem código novo. _(superado pela v1: mutação aleatória sai de cena)_
