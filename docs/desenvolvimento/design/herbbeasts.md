# HerbBeasts — sistema de criaturas (v1)

- **Status:** canon em consolidação (design, não implementado)
- **Criado:** 2026-12-09 · **Revisado:** 2026-12-11
- **Dono do design:** humano · **Dono da implementação:** `agentes/herbbeasts`
- **Base de código:** `scripts/GameState.gd`, `scripts/CreatureMeshBuilder.gd`, `scripts/TurnBattle.gd`

## Taxonomia (nome é lei no código)

| Termo | O que é | Origem |
|---|---|---|
| **Verdalis** | planta carnívora. Broto → muda → adulta. | semente de um Verdalis adulto |
| **Putris** | animal zumbi. Dropa partes do próprio corpo e de presas da cadeia alimentar. | mundo |
| **HerbBeast** | criatura evoluída: Verdalis adulto + partes de Putris. Tem 3 níveis de evolução. | canteiro de cultivo |
| **Murcho** | pet montável, espécie já evoluída (Verdalis + Putris). Selvagem e capturável. | mundo |

> O código atual usa `herbbeast` para tudo. Na v1, **Verdalis** é a planta e **HerbBeast** é o resultado da evolução — o modelo de dados precisa separar `kind`.

## Pilares

1. **Cultivar é criar.** O Verdalis nasce de semente, não de captura. Captura é atalho, não o caminho principal.
2. **Comer é evoluir.** Partes de Putris são o combustível da evolução e deixam marca visual.
3. **Skill não acompanha rank.** Rank baixo com skill alta existe — e custa **menos skills**.
4. **Toda evolução é uma perda.** Evoluir pode descartar a melhor skill. A escolha do que alimentar importa.

## Ciclo de vida

```
Verdalis adulto (selvagem)
   └─ dropa semente da mesma espécie
        └─ canteiro: planta → germina → broto → muda → adulta
             ├─ upa de nível comendo SEMENTES da mesma espécie
             └─ adulta come PARTES DE PUTRIS → evolução
                  └─ HerbBeast evo 1 → evo 2 → evo 3 (ultimate)
```

**Captura** (flauta): Verdalis adulto selvagem e Murcho — ver seção própria.
**Murchos** não são cultivados: existem prontos no mundo (6 no início).

## Verdalis

- **Semente:** dropa de Verdalis adulto **da mesma espécie**. Sem adulto selvagem, a espécie se perde.
- **Canteiro:** semente → germinação → **broto** → **muda** → **adulta**. Tempo por estágio no canteiro.
- **Nível:** sobe comendo **sementes da mesma espécie** (não de outra planta).
- **Dieta:** só a **adulta** come partes de Putris. Broto e muda recusam.
- **Skills:** 2 na fase adulta (ex.: rank C + rank D).
- **Rank:** E→S. Rank baixo pode ter skill alta, mas com **menos skills**.

## Putris

- Animal zumbi. Ao morrer, dropa **partes** do próprio corpo e de animais da sua **cadeia alimentar**.
- Exemplo: `cobra` → dropa partes de cobra, roedor, rã.
- Cada parte carrega **DNA da espécie** e **rank**. A parte é o item de evolução.
- **Roster v1** (já modelado pelo agente `inimigos`): cão zumbi, lobo de musgo, coelho zumbi, aranha zumbi.
- **Cadeia v1 proposta:** lobo → cão/coelho · aranha → coelho · cão → coelho.

## Captura — flauta

Vale para **Verdalis adulto** e **Murcho**.

1. Alvo abaixo de **30% de vida**.
2. Tocar a flauta → overlay de **9 notas** subindo na tela.
3. O jogador acerta a tecla no momento da nota. **6 acertos em 9** capturam.
4. Quanto menor a vida (29% → 1%), **mais lenta a nota** e mais suave a música — a janela de acerto cresce.
5. Falhar não mata o alvo; ele reage e a captura falha.

Capturar um **Verdalis adulto** é permanente: ele passa a ser seu.

**Murchos:** limite de **6 no início** do jogo (roster a escolher). Montaria liberada ao capturar.

## Evolução (só no canteiro)

Pré-requisito: **Verdalis adulta em repouso** + partes de Putris. Rank maior exige mais comida.

### Tabela de evolução 1 (proposta a balancear)

| Rank do Verdalis | Partes de Putris | Rank mínimo das partes |
|---|---|---|
| E | 2 | E |
| D | 3 | E |
| C | 5 | D |
| B | 7 | C |
| A | 10 | B |
| S | 15 | A |

O exemplo do humano: Verdalis **C** come **5 partes** (caudas de cobra) → evoluí.

### Resultado da evolução 1

- **Rank:** sorteio entre **menor rank + 1** e o **maior rank**, com teto em S.
  - C + S → **B / A / S**
  - E + E → **D**
  - A + A → **S** (teto)
- **Visual:** mutação na skin com a parte comida (ex.: cauda de cobra), flat shading e trinca de cor.
- **Skills:** sempre **2 das 4** skills dos pais (2 do Verdalis + 2 do Putris).
  - Pode **perder a skill mais forte** do conjunto.
  - Se nenhuma das duas sobreviventes for B/A/S, continuam sendo 2 — a build fica mais fraca.
  - Uma skill vem do Putris com rank **B–S**; a segunda é sorteada entre os **5 ranks** (E–A).
- **Upgrade:** se Verdalis e Putris tiverem a **mesma skill**, ela sobe de rank em vez de duplicar.

### Evolução 2

- Pré-requisito: comer **10 partes de Putris rank B ou acima**.
- Soma a **segunda parte visual** da espécie comida.
- **30% de chance** de resetar as skills, recebendo 2 skills de **B pra cima**.
- Sem reset (70%): mantém a build e os ranks sobem; há **pequena chance** de ganhar uma skill nova de rank mais alto, mantendo uma das skills mais baixas.

### Evolução 3 — ultimate

- **Mescla um HerbBeast de evo 2 com outro HerbBeast** (não é alimentação).
- Herda as características que o outro acumulou nas evoluções.
- Resultado: **3 skills de rank C / B / A / S** — 3-S é raríssimo, 3-E é comum.
- **Sistema de música** igual ao da captura, com os dois HerbBeasts **dançando e se aproximando** até formarem a nova espécie.
- Dificuldade **média**: 6 acertos em 9 notas, mais rápido que captura.
- **Falha:** a evolução não acontece e **um dos dois HerbBeasts morre e desaparece**.

## Skills e rank

- Verdalis e Putris têm **2 skills** cada.
- Skill tem **rank próprio** (E→S), independente do rank da criatura.
- Regra de leitura: **rank baixo, skill alta = menos skills**. Rank E com skill B/A/S é uma criatura "vidro"; rank E com E + E/D/C é comum.
- No HerbBeast evo 3: 3 skills, de 3-E (comum) a 3-S (raro).
- Detalhe em `arvore-de-skills.md`.

## Nível e XP

- **Verdalis:** sobe de nível no canteiro comendo **sementes da mesma espécie**.
- **HerbBeast:** sobe **somente por XP de batalha** — alimentar não dá nível.
- XP: 100% para quem participa da batalha; 30% para quem está na reserva.
- Curva proposta: `80 + 20×nível`, cap 30.
- Evoluir não é atalho de nível: o XP continua vindo de batalha.

## Combate

- HerbBeast usa as skills herdadas; 2 ativas em campo no turno.
- Evo 3 tem 3 skills — o limite de slots precisa ser revisto no `TurnBattle`.
- Elemento vem da espécie de Putris e da linhagem do Verdalis (cores da Bíblia de Arte).

## UI

- **Ficha do Verdalis:** estágio, nível, rank, skills, dieta.
- **Ficha do HerbBeast:** nível de evolução (1–3), partes absorvidas, skills, rank.
- **Overlay da flauta:** 9 notas, indicador de acerto, tempo desacelerando com a vida.
- **Tela de evolução:** mostra o que será perdido e o que pode ser ganho.
- **Bestiário:** Putris com cadeia alimentar e drops; Verdalis por espécie.
- Sem `StyleBoxFlat`, usar o tema existente (D005).

## Em aberto (precisa de decisão)

1. **Lista dos 6 Murchos** e qual montaria cada um libera — fica para depois; não bloqueia a Fase 1.

Resolvido em 11/12: os 5 ranks são **E–A**; a evo 1 sempre fecha com **2 skills**; o HerbBeast sobe de nível **só por XP de batalha**; capturar um Verdalis adulto é **permanente**.
