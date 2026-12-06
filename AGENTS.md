# AGENTS.md — AnimalHerbs Life

Ponto de entrada para **qualquer** agente, em **qualquer** harness (opencode, Claude Code, Codex, Cursor, Copilot, Gemini...).
Leia este arquivo inteiro antes de agir. Ele é curto de propósito.

## Projeto

Jogo de **sobrevivência** em Godot 4.7.2 (GDScript, 3D top-down).
Repositório local: `C:\Users\User\Desktop\AnimalHerbs Life`
Remote: `origin` → https://github.com/jefreyx-dev/AnimalHerbs-Life.git (branch `main`)

Estado atual: protótipo jogável. Já existem exploração, HUD, inventário/hotbar, cultivo, HerbBeasts (fusão de DNA estilo Jade Cocoon), combate por turnos, mobs e coleta.
O resto do escopo (lore, loop de sobrevivência, progressão) ainda está em aberto — ver `docs/contexto.md` → "Em aberto".

## Regra de ouro

> **A conversa é descartável. O repositório é a memória.**

Se uma informação importante não está escrita em um arquivo do repo, ela não existe para o próximo agente.
Por isso toda sessão termina com **handoff atualizado** e **commit feito**.

## Leitura obrigatória ao iniciar

1. Este `AGENTS.md`
2. `docs/contexto.md` — memória estável do projeto
3. `docs/planos/em-execucao/` — o plano ativo (se houver)
4. Sua pasta de agente em `agentes/<sua-funcao>/` → `handoff.md` e `memoria.md` (se existir)
5. `git log --oneline -15` — o que mudou recentemente

Não comece a codar antes disso. É barato e evita retrabalho.

## Hierarquia

```
Humano (dono do projeto)
└── Orquestrador            agentes/orquestrador/     decide prioridade, quebra em planos, delega
    ├── Agentes de longo prazo (pastas próprias)       ex.: gameplay, arte, balance, lore, QA
    │   └── Subagents efêmeros (sem pasta)             tarefa pontual, devolvem resultado
    └── Subagents efêmeros (sem pasta)
```

| Nível | Quem é | Decide | Onde vive |
|---|---|---|---|
| 1 | Humano | rumo do jogo, aprova o que é grande | fora do repo |
| 2 | Orquestrador | o que fazer agora, divisão de trabalho, plano ativo | `agentes/orquestrador/` |
| 3 | Agente de longo prazo | como fazer dentro do seu escopo | `agentes/<nome>/` |
| 4 | Subagent / sessão avulsa | executa a tarefa recebida e devolve o resultado | em lugar nenhum |

Regras da hierarquia:

- **Só o nível 3+ ganha pasta própria**, e só se a função atravessa sessões. Tarefa pontual não vira agente.
- Subagent não cria pasta, não escreve plano novo e não muda decisão estrutural. Ele devolve o resultado para quem o chamou; esse alguém registra.
- Conflito de escopo: quem está no nível mais alto decide. Dúvida real → pergunte ao humano.
- Todo agente de nível 3 obedece a este `AGENTS.md`. Seu `AGENTE.md` só restringe, nunca relaxa regras daqui.

## Mapa de memória

| Caminho | Guarda | Quando atualizar |
|---|---|---|
| `docs/contexto.md` | o que o jogo é, sistemas, stack, combinados estáveis | quando algo estrutural muda |
| `docs/decisoes.md` | decisões duráveis com motivo (ADR leve) | ao decidir algo que afeta sessões futuras |
| `docs/planos/em-execucao/` | planos aprovados e em andamento | ao começar/avançar um plano |
| `docs/planos/concluidos/` | planos já executados (histórico de trabalho) | ao concluir um plano |
| `docs/desenvolvimento/` | rascunhos, specs em aberto, protótipos, números de balance | enquanto a ideia ainda não fechou |
| `agentes/<nome>/` | identidade, handoff, histórico e memória de um agente | toda sessão desse agente |
| `git log` | o que mudou no código, e por quê | todo commit |

**Três camadas, do mais estável ao mais volátil:** `docs/contexto.md` + `decisoes.md` (projeto) → `planos/` (trabalho) → `agentes/*/handoff.md` (sessão).

## Ciclo de trabalho

1. **Enquadrar** — ache o plano ativo ou crie um novo em `docs/planos/em-execucao/` copiando `docs/planos/_modelo.md`.
   Ideia ainda crua vai para `docs/desenvolvimento/` primeiro. Não abra plano para coisa de 5 minutos.
2. **Executar em passos pequenos** — um passo coerente = um commit.
3. **Fechar** — preencha "Resultado" e mova o plano para `docs/planos/concluidos/`.
4. **Registrar** — decisão estrutural? `docs/decisoes.md`. Projeto mudou de forma? `docs/contexto.md`.
5. **Handoff** — atualize `handoff.md` (sobrescreva), `historico.md` (append) e `memoria.md` (só o que é durável).
6. **Commit** — ver abaixo. Nunca encerre com trabalho não commitado e não explicado.

## Git

Um único histórico em `main`, sincronizado com `origin`. Commit é a memória do *código*; o handoff é a memória do *raciocínio*.

**Formato**

```
tipo(escopo): resumo no imperativo, até ~72 caracteres

Por que essa mudança foi feita e o que foi validado.
Se algo ficou pendente ou quebrado, diga aqui.
```

Tipos: `feat`, `fix`, `refactor`, `docs`, `art`, `balance`, `test`, `chore`.
Escopos comuns: `world`, `player`, `hud`, `inventory`, `battle`, `herbbeasts`, `cultivation`, `mobs`, `ui`, `docs`, `repo`.

**Regras**

- Um commit = uma mudança com sentido próprio. Não misture refactor com feature com docs.
- `git status` e `git diff` antes de `git add`. Nunca `git add -A` sem olhar. Nunca commitar `.godot/`.
- Commits em português, imperativo (`adiciona`, `corrige`, `move`), não `adicionei`/`added`.
- O corpo explica o **porquê**, não repete o diff. Referencie o plano quando existir (`Plano: docs/planos/...`).
- Não reescreva histórico (`amend`/`rebase`/`reset --hard`) sem autorização explícita do humano.
- Commits vão direto para `main`; sem branches de longa duração por enquanto (D004).
- `git push` ao final de cada sessão de trabalho, depois do handoff. Sessão só termina sincronizada.
- **Nunca** `push --force`. Se o push for rejeitado por divergência, pare, leia o que existe em `origin` e resolva com `pull --rebase` — sem sobrescrever trabalho remoto.
- Antes de encerrar a sessão: `git status` limpo, ou o motivo documentado no handoff.
- Se mexeu em cena principal ou autoload, valide abrindo o projeto no Godot antes de commitar.

**Exemplos bons**

```
feat(battle): adiciona fila de turnos com velocidade

Turnos agora seguem o atributo de velocidade em vez da ordem de spawn.
Validado abrindo TurnBattle.tscn e vencendo um SmallMob.
```

```
fix(hud): corrige barra de stamina estourando em 100%

Clamp aplicado no update do HUD, não só no GameState.
```

```
docs(agentes): registra handoff do agente de gameplay

Plano: docs/planos/concluidos/2026-12-06-...
```

## Estilo de código

- Seguir o padrão dos scripts existentes: GDScript tipado, `snake_case` para variáveis/funções, `PascalCase` para nós/classes.
- Código e nomes de arquivos em **inglês**; documentação, planos e commits em **pt-BR**.
- Nada de addon, plugin ou dependência nova sem registrar a decisão em `docs/decisoes.md`.
- Não conserte o mundo de passagem. Achou problema fora do escopo? Anote no plano ou em `docs/desenvolvimento/`.

## Não faça

- Colocar token, senha ou caminho pessoal sensível no repo.
- Apagar plano concluído ou pasta de agente — arquive/marque como `arquivado`.
- Sobrescrever arquivo com mudanças não commitadas de outra pessoa sem entender o que havia ali.
- `--force` em qualquer coisa, ou reescrever commits já enviados ao `origin`.

## Estrutura

```
AGENTS.md                  ← você está aqui
docs/
  README.md                mapa da memória
  contexto.md              o projeto em 1 página
  decisoes.md              decisões duráveis
  planos/
    em-execucao/           planos ativos
    concluidos/            planos já executados
    _modelo.md             template
  desenvolvimento/         rascunhos, specs e artefatos em construção
agentes/
  README.md                como criar um agente
  _template/               esqueleto de pasta de agente
  orquestrador/            agente que coordena o projeto
scenes/  scripts/  assets/ código Godot
```
