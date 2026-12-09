# Histórico — orquestrador

## 2026-12-06

- Fez: criou o sistema de memória do repositório (`AGENTS.md`, `docs/`, `agentes/`), decidiu a hierarquia de agentes e inicializou o git local.
- Resultado: qualquer harness novo consegue retomar o projeto lendo arquivos, sem depender de conversa.
- Commit(s): `bb7c6ed`, `c72e452`.
- Aprendizado: manter `handoff.md` curto; detalhe vai para `historico.md`.

## 2026-12-09 — Bíblia de Arte

- Fez: adicionou a Bíblia de Arte ao repo (29 MB, imagens embutidas, hash SHA256 verificado), destilou o resumo operacional e registrou D011 como referência visual master.
- Resultado: referência versionada e navegável sem abrir o HTML; divergência com D006/D009 exposta em vez de silenciada.
- Commit(s): `art(referencias): adiciona biblia de arte multi-escala`, `docs(arte): resume a biblia e registra divergencia com a direcao atual`.
- Aprendizado: referência nova que conflita com decisão antiga pede decisão marcada como "em revisão", não reescrita silenciosa.

## 2026-12-09

- Fez: confirmou a máquina de referência como o PC do dev (Ryzen 5 3400G / Vega 11 / ~6 GB / 59 Hz) e fixou o orçamento de 16,6 ms por frame; consolidou o plano de render preservando o progresso dos agentes (`722d6b2`, `f4c1ee1`) e sincronizou o handoff com o estado real (UI concluída, personagem integrado, console/render pendentes de medição).
- Resultado: plano de render sem perda de histórico, com tabela de hardware e passo explícito de D3D12 × Vulkan.
- Commit(s): `docs(render): consolida maquina de referencia e orcamento de frame`, `docs(agentes): sincroniza orquestrador com o estado de 09/12`.
- Aprendizado: com sessões paralelas, **ler `git status`, `git diff` e o arquivo em `HEAD` antes de reescrever** qualquer doc compartilhado — plano é memória viva e pode ter sido atualizado por outro agente.

## 2026-12-06

- Fez: organizou a fase 1 do protótipo. Mapeou o código (HUD e TurnBattle construídos em código, config Forward+/D3D12/MSAA 4×/sombras no máximo), registrou os pacotes do forge2D e a direção de arte (pixel art densa, sem dithering, UI minimalista, personagem de naufrágio), e abriu 4 planos: console limpo, render, personagem e UI.
- Resultado: três frentes paralelas com agente, plano e handoff próprios; orquestrador só revisa e mantém a memória coerente.
- Commit(s): `docs(contexto): registra pipeline do forge2D...`, `docs(planos): abre os quatro planos da fase 1`, `docs(agentes): cria agentes de personagem, ui e prototipo`.
- Aprendizado: pasta de agente é o que permite abrir um chat novo sem reexplicar o projeto; o plano carrega o "o quê", o handoff carrega o "onde parei".

## 2026-12-06

- Fez: adicionou `origin` (`jefreyx-dev/AnimalHerbs-Life`) e publicou `main`; trocou a D003 pela D004 e ajustou o `AGENTS.md` com regras de push.
- Resultado: sessão passa a terminar sincronizada; proibido `--force` e reescrita de commit publicado.
- Commit(s): `docs(git): publica no GitHub e atualiza decisão de remote`.
- Aprendizado: decisão de infraestrutura muda rápido — registrar a substituição em vez de apagar evita confusão de quem ler depois.
