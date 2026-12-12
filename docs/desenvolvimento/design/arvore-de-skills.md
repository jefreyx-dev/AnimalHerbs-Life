# Skills — aquisição, herança e evolução

- **Status:** canon em consolidação
- **Criado:** 2026-12-09 · **Revisado:** 2026-12-11
- **Depende de:** `herbbeasts.md`

## Princípio

**Skill não é escada.** Uma criatura de rank E pode carregar uma skill S — o preço é ter **menos skills**. Rank mede o corpo; skill mede o golpe.

| Criatura | Rank | Skills | Leitura |
|---|---|---|---|
| comum | E | E + E/D/C | barata, previsível |
| vidro | E | B / A / S | uma bomba, pouca variedade |
| topo | S | A + A | raro e caro de alimentar |

## Quem tem skill

| Criatura | Skills | Observação |
|---|---|---|
| Verdalis adulta | 2 | skills vêm da espécie da planta |
| Putris | 2 | skills vêm da espécie animal |
| HerbBeast evo 1 | 2 | herda dos dois, pode perder a mais forte |
| HerbBeast evo 2 | 2 (+ reset) | 30% chance de resetar e ganhar 2 skills B+ |
| HerbBeast evo 3 | 3 | C / B / A / S; 3-S raríssimo |

## Herança na evolução 1

Regras, na ordem:

1. Junte as 2 skills do Verdalis + as 2 do Putris.
2. **Skill igual nas duas espécies sobe de rank** (não duplica).
3. **Pode perder a skill mais forte** do conjunto.
4. Resultado: **sempre 2 das 4**. Uma vem do Putris (rank B–S), a outra é sorteada entre E–A.
5. Se nenhuma das duas for B/A/S, continuam sendo 2 — build mais fraca.

Consequência de design: alimentar com Putris que tem a mesma skill do Verdalis é o caminho para **upar** a skill; alimentar com Putris de skill alta e diferente é o caminho para **trocar** a build — com risco de perder a melhor.

### Rank resultante

`sorteio(menor rank + 1 ... maior rank)`, teto em S.

| Pais | Resultado possível |
|---|---|
| E + E | D |
| C + S | B / A / S |
| A + A | S |
| D + C | C / D |

## Evolução 2

- Custo: **10 partes de Putris rank B+**.
- 30% de chance de **resetar** as skills: recebe 2 skills de rank B pra cima.
- Sem reset (70%): mantém a build e os ranks sobem; **pequena chance** de ganhar uma skill nova mais alta, mantendo uma das mais baixas.
- Soma uma segunda parte visual da espécie comida.

## Evolução 3 (ultimate)

- Mescla **dois HerbBeasts de evo 2**, via mini-jogo de música.
- Resultado: **3 skills entre C, B, A e S**.
- Herda as características visuais que o outro HerbBeast acumulou.
- Falha no mini-jogo: um dos dois morre e desaparece.

Distribuição proposta (a balancear):

| Resultado | Chance |
|---|---|
| 3-E | comum |
| 3-C | comum |
| 3-B | incomum |
| 3-A | raro |
| 3-S | raríssimo |

## Árvore (futuro)

A "árvore" visual não substitui a herança: ela organiza o que já foi aprendido.

- Nós = skills da linhagem Verdalis + espécies de Putris absorvidas.
- Ramos por elemento (cores da Bíblia de Arte).
- Nó bloqueado mostra **o que falta comer**, não um cadeado genérico.
- Respec, se existir, custa parte rara — nunca apaga a herança de espécie.

Enquanto a herança não estiver implementada, **não construir UI de árvore**: seria árvore de dados que ainda não existem.

## Integração com o combate

- `TurnBattle` hoje tem 2 botões (`skills[0]`, `skills[1]`) e corta a lista em 2 após fusão.
- Evo 3 exige **3 skills**: ou 3 botões, ou 2 + ultimate com recarga.
- Rank da skill já entra no dano (`RANKS.find(rank) * 6.0`), então a herança não muda a fórmula de combate.
- `mutant_bonus`/`try_trigger_mutant_rank_ups` do protótipo antigo **não é mais o modelo**: a v1 troca mutação aleatória por herança e alimentação. Decidir se o código antigo é removido ou vira "mutação espontânea" de baixa chance.

## Em aberto

1. "Os 5 ranks" da segunda skill da evo 1: leitura adotada é E–A. Confirmar.
2. Skill perdida na evo 1 pode ser recuperada na evo 2/3?
3. Evo 3: as 3 skills vêm de qual pool (pais + acumuladas)?
4. `mutant_bonus` antigo: remover ou manter como mutação rara?
