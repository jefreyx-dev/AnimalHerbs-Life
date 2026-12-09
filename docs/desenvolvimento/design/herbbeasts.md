# HerbBeasts — sistema de criaturas

- **Status:** proposta v0 (design, não implementado)
- **Criado:** 2026-12-09
- **Dono do design:** humano · **Dono da implementação:** `agentes/herbbeasts`
- **Base de código:** `scripts/GameState.gd` (criação, fusão, rank-up), `scripts/CreatureMeshBuilder.gd` (genes → malha), `scripts/TurnBattle.gd` (2 ativas em combate)

## Identidade

**HerbBeast** = criatura nascida do cruzamento entre uma **planta** e um **DNA animal**. Não é um bicho selvagem capturado: é **cultivado**. O jogador planta, colhe uma criatura e depois a molda por fusão.

Isso diferencia o jogo de um "pet de captura" comum: o vínculo vem do tempo de cultivo e das escolhas de DNA.

## Pilares

1. **Cultivar é criar.** A planta define linhagem; o DNA define mutação.
2. **Fusão é a progressão real.** Nível sobe, mas o salto vem de combinar DNA e bestas.
3. **Genes visíveis.** Toda fusão muda a criatura no 3D (`genes`), não só os números.
4. **Rank não é nível.** Rank E→S é qualidade genética; nível é experiência.

## Ciclo de vida

```
semente + DNA (opcional)
        ↓  canteiro (cultivo)
   colheita → HerbBeast (Lv 1)
        ↓  batalhas (XP)
   evolução por estágio
        ↓  DNA / outra besta / cristal
   fusão → nova criatura, teto maior
```

## Modelo de dados (o que já existe)

| Campo | Papel |
|---|---|
| `uid` | identidade única |
| `plant_id` | linhagem vegetal (`jaca_pau`, `morango`) |
| `animal_dna` | DNA animal dominante (vazio = puro) |
| `level` | experiência (hoje fixo em 3; proposta: 1–30) |
| `rank` | E,D,C,B,A,S — qualidade genética |
| `fusion_count` | quantas fusões a linhagem acumulou |
| `hp` / `max_hp` | vida |
| `skills[]` | `{name, rank, power, mutant_bonus, locked}` |
| `genes{}` | `body_shape`, `head_shape`, `limb_style`, cores, `scale_mod` |

## Evolução

Quatro estágios, definidos por **nível + rank**. A evolução muda silhueta, escala e o teto de skills — nunca é só um multiplicador.

| Estágio | Nível | Rank mínimo | O que muda |
|---|---|---|---|
| **Broto** | 1–4 | E | silhueta pequena, 1 skill ativa |
| **Jovem** | 5–11 | D | cresce, ganha 1 slot de passiva |
| **Adulto** | 12–19 | B | 2 skills ativas (limite de combate), genes completos |
| **Ancião** | 20+ | A | `scale_mod` maior, aura, 2 passivas |

- **Forma Mutante** (camada extra): `rank S` + `fusion_count ≥ 3` → variação visual (cor/espinhos) e +1 passiva. Não é um 5º estágio; é um estado.
- Evolução é **automática** ao atingir nível+rank. Não consome item.
- Fusão **reseta o nível para 1**, mas sobe o teto em +2 (máx. 40) e preserva genes. É o trade-off central: perde-se tempo de nível, ganha-se potencial.

## Progressão

- **XP por batalha**: participou = 100%, reserva (`vivarium`) = 30%.
- **Nível**: +1 a cada `80 + 20×nível` de XP. Cap 30 (40 com fusões).
- **Rank**: sobe por **Potencial Mutante** (ver abaixo), não por XP.
- **Mutação de skill**: a cada vitória, cada skill com `mutant_bonus > 0` rola o bônus e pode subir 1 rank (já existe em `try_trigger_mutant_rank_ups`).

## Fusão

Três modos, do mais simples ao mais arriscado:

| Modo | Custo | Resultado | Risco |
|---|---|---|---|
| **DNA** | 1 item de DNA (+ nível ≥ 3) | adiciona skill e troca genes do animal | skill pode entrar travada |
| **Duas bestas** | 2 bestas ativas | filho com genes sorteados, rank = maior dos pais | perde as duas; skills podem cair de rank |
| **Cristal de Ressonância** | 1 cristal | trava a melhor skill / garante reroll | consome recurso raro |

Regras propostas:
- Filho herda **linhagem da mãe** (`plant_id` de A) e **DNA do pai** (B).
- `rank` do filho = maior rank dos pais; **+1 nível de rank** se ambos forem A ou S.
- Skills: 2 sorteadas do pool; queda de rank vira **Potencial Mutante** (já implementado como `mutant_bonus`).

## Potencial Mutante

Transformar o bônus aleatório atual em **recurso visível**:

- Fusão que derruba rank de skill gera **Pontos de Mutação** (1 por rank perdido).
- Pontos compram: subir 1 rank de skill, desbloquear nó fora da linhagem, ou reroll de gene.
- Exibido na ficha da besta. O jogador entende por que a fusão "valeu a pena" mesmo com perda.

## Combate

- 2 HerbBeasts ativas; a de índice 0 acompanha na exploração.
- Cada uma usa **1 skill por turno**; skills têm rank e poder (já implementado).
- Elemento da planta e do DNA define afinidade (ver código de cor da Bíblia de Arte). Vantagem/desvantagem simples: ×1,5 forte / ×0,75 fraco.
- A besta que participa ganha XP; a reserva ganha 30%.

## Vivarium

- Capacidade inicial **6**, expansível.
- Bestas na reserva não morrem, ganham 30% de XP e podem ser usadas em fusão.
- Ordenação por rank, nível e linhagem. Uma besta não pode ser excluída se for a única da linhagem — evita perder a árvore inteira.

## Aquisição

- **Cultivo**: semente + DNA no canteiro → colheita.
- **Zonas selvagens**: mobs dropam DNA; plantas raras dropam semente. Captura direta fica **fora do escopo v1** (contradiz o pilar "cultivar é criar").
- **Mercado** (futuro): vender/exchange de genes.

## Visual (Bíblia de Arte)

- Low-poly facetado, flat shading, **cor por faceta**.
- `genes` mapeiam direto para peças: corpo, cabeça, membro, escala e as duas cores.
- Cada estágio precisa ser legível **de cima**, na câmera top-down.
- Cores seguem as **trincas** base · sombra · luz, não preenchimento chapado.

## Em aberto (decidir antes de implementar)

1. Nomes definitivos dos estágios (Broto/Jovem/Adulto/Ancião ou outros).
2. Nível 1–30 é a escala certa? O protótipo usa 3 fixo.
3. Captura direta de besta selvagem entra ou não?
4. Elementos nascem da planta, do DNA ou dos dois?
5. Herança: linhagem da mãe + DNA do pai, ou escolha do jogador?
