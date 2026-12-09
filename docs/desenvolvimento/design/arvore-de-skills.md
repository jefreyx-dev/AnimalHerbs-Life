# Árvore de skills — HerbBeasts

- **Status:** proposta v0 (design, não implementado)
- **Criado:** 2026-12-09
- **Depende de:** `herbbeasts.md`

## Modelo

Cada HerbBeast tem uma árvore própria, gerada pela **linhagem** (planta) + **DNA** (animal) + **mutações** acumuladas. Não é uma árvore única global.

```
                  [ULTIMATE]  (rank S)
                       |
        [Ramo Planta]  [Ramo DNA]  [Ramo Mutação]
             |             |            |
          nó 1-3        nó 1-3      nó 1-3
```

- **9 nós** por besta (3 ramos × 3 nós) + 1 ultimate.
- Nós são **ativos** (skill de combate) ou **passivos** (stat/efeito).
- Em batalha só cabem **2 ativos**; o resto é escolha de build.

## Ramos

| Ramo | Fonte | Tema | Exemplos |
|---|---|---|---|
| **Planta** | `plant_id` | resistência, cura, área, veneno | Casca Protetora, Pólen Curativo |
| **DNA** | `animal_dna` | dano direto, mobilidade, instinto | Garra da Selva, Presa Venenosa |
| **Mutação** | fusões | regras quebradas, híbridos | Espinho Duplo, Seiva Instável |

Sem DNA, o ramo DNA fica **bloqueado** (cinza na UI) até a primeira fusão animal.

## Desbloqueio

| Requisito | Regra |
|---|---|
| Nível | nó 1 em Lv 5, nó 2 em Lv 12, nó 3 em Lv 20 |
| Rank | nó 2 exige rank C; nó 3 exige rank B; ultimate exige S |
| Potencial Mutante | nó do ramo Mutação custa 2 pontos; ultimate custa 5 |
| Pré-requisito | nó N exige o nó N-1 do mesmo ramo |

- Skills herdadas de fusão entram **já desbloqueadas**, mesmo fora da curva de nível.
- `locked: true` (cristal) significa que a skill existe mas só acende na Forma Mutante.
- **Respec**: custa 1 cristal de ressonância, devolve os pontos do ramo, não o nível.

## Elementos

O elemento vem da planta e do DNA, e usa o **código de cor da Bíblia de Arte** (lei do jogo):

| Elemento | Cor | Linhagem de exemplo |
|---|---|---|
| Natureza | verde | Jaca-Pau |
| Veneno | verde/roxo | Morango-Espinho |
| Fogo | vermelho/laranja | pimenta (futuro) |
| Gelo/água | ciano | algas (futuro) |
| Raio | amarelo | fungo elétrico (futuro) |
| Trevas | roxo | cogumelo noturno (futuro) |

Vantagem: ×1,5 contra elemento forte; ×0,75 contra fraco. Sem tabela de 7×7 — só um ciclo simples, para o jogador não precisar de consulta.

## Exemplo concreto

**Jaca-Pau** (natureza, tanque)
- Planta 1: Espinho Pesado (ativo, dano)
- Planta 2: Casca Protetora (passivo, +DEF)
- Planta 3: Raiz Profunda (ativo, cura + agarra)
- DNA 1: Garra da Selva (ativo, sangramento)
- Mutação 1: Espinho Duplo (passivo, 25% de repetir ataque)
- Ultimate: Selva Ancestral (área + buff de defesa)

**Morango-Espinho** (veneno, vidro)
- Planta 1: Chicote Ácido (ativo)
- Planta 2: Néctar Tóxico (passivo, aplicar veneno ao ser atacado)
- DNA 1: Presa Venenosa (ativo, veneno forte)
- Mutação 1: Seiva Instável (explode ao morrer)
- Ultimate: Colheita Amarga (dano em área + veneno em todos)

## Regras de balance

- Skill de rank S não pode ter custo zero: toda ultimate consome 1 turno de recarga.
- Nenhum nó pode dar mais de **+25%** em um único stat.
- Passivo defensivo e passivo ofensivo no mesmo ramo: o jogador escolhe um lado.
- Mutação nunca é estritamente melhor: ganha efeito, perde estabilidade (ex.: +dano, −precisão).

## UI

- Árvore em painel próprio, aberta pela ficha da besta.
- Nós bloqueados mostram **o requisito**, não só um cadeado.
- Cores dos nós = elemento (código da Bíblia de Arte).
- Mesmo tema/kit da UI; nada de `StyleBoxFlat` (D005).
- Prévia da skill ao passar o mouse: nome, rank, poder, custo.

## Em aberto

1. Árvore por **linhagem** (compartilhada entre bestas da mesma planta) ou **por besta** (individual)? Proposta: por besta, com layout por linhagem.
2. Respec com cristal é caro demais para o início?
3. Passivos entram no combate por turnos atual, que só tem 2 botões de skill?
4. A árvore do **jogador** (GDD tem 5 estágios de classe) é outro sistema — fica fora deste documento.
