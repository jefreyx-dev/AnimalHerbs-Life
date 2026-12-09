# Console limpo: zerar erros e avisos do Godot

- **Status:** em execucao
- **Dono:** `agentes/prototipo`
- **Criado:** 2026-12-06
- **Atualizado:** 2026-12-06
- **Área:** world | player | hud | battle | docs

## Objetivo

O projeto abre, roda e joga (explorar → interagir → batalha → voltar) sem nenhum `ERROR` ou `WARNING` no console. Base limpa antes de mexer em render e de importar os assets finais.

## Estado conhecido em 06/12/2026

- Godot 4.7.2 em `C:\Program Files\Godot\Godot_v4.7.2-stable_win64.exe`.
- `godot --headless --path . --quit-after 240` roda **limpo**: só imprime `MAINWORLD READY`.
- `godot --headless --path . --editor --quit` também não acusou erro de import.
- Conclusão provisória: o que suja o console deve estar em **render janela/D3D12**, em **fluxo interativo** (HUD, inventário, batalha) ou em aviso que só aparece no editor. Não trabalhar de memória — capturar o log real.

## Passos

- [ ] 1. Capturar o console real: abrir no editor, F5, jogar até entrar e sair de uma batalha, copiar o Output inteiro para `docs/desenvolvimento/pesquisa/2026-12-06-log-console.md`. _(captura parcial em 06/12; falta o Output completo)_
- [x] 2. Classificar linha por linha: fatal / erro de script / erro de recurso / warning de import / spam de print. Ordenar por frequência. _(feito por leitura estática, sem log; ver notas)_
- [ ] 3. Rodar cada cena isolada para separar problema de cena de problema de fluxo: `Main.tscn`, `HUD.tscn`, `TurnBattle.tscn`. _(adiado junto com o passo 1)_
- [x] 4. Corrigir um grupo por commit, do erro que aparece sempre para o que aparece em caso raro. Anotar aqui o que era e o que virou. _(53c38e9, 7b68422, 83a4dc6, bff1d3d)__
- [x] 5. Limpar prints de debug (`MainWorld.gd`, `HUD.gd`, `TurnBattle.gd`) ou concentrar atrás de uma flag única de debug. _(nenhum print de debug nos scripts de gameplay; restam só os de diagnóstico em `MainWorld.gd` e `TurnBattle.gd`, ambos atrás de `autoshot.flag`)_
- [ ] 6. Revalidar o fluxo completo e anexar o log limpo. _(09/12: headless e import do editor limpos; falta o fluxo interativo)_

## Critério de aceite

- [ ] Abrir o projeto no editor sem `ERROR` nem `WARNING` no console.
- [ ] Explorar, abrir inventário, interagir e vencer uma batalha sem erro.
- [ ] Log final limpo salvo em `docs/desenvolvimento/pesquisa/`.
- [ ] Um commit por correção, no formato `fix(escopo): ...`.

## Notas durante a execução

- 06/12: execução sem log real, por leitura estática (pedido do humano). Nenhum `print()` de debug nos 10 scripts de gameplay.
- 06/12: corrigido em `53c38e9` — `_nearby_interactables` podia guardar instância já liberada; casts de `Node3D` → `PlayerController` em `SmallMob`, `GiantMob` e `EncounterZone`.
- 06/12: corrigido em `7b68422` — timer de cultivo com `<= 0.0`; rank da fusão clampado (find inválido não cai mais em "S"); autoshot do `MainWorld.gd` grava em `user://prints` e ignora imagem nula.
- 06/12: erro real capturado — `GiantMob.gd:115` chamava `move_and_slide()` depois de trocar de cena. Corrigido em `83a4dc6` (return após iniciar batalha + guarda `is_inside_tree()`).
- 09/12: `godot --headless --path . --quit-after 180` e `--editor --quit` limpos depois da integração do personagem novo. `bff1d3d` corrigiu o rig duplicado do companheiro.
- 09/12: segundo erro real capturado — `Player.gd:358` acessava `global_position`/`get_tree()` depois de o ataque abrir batalha. Corrigido em `7366ee7` (posição/tree capturadas antes + guards `is_inside_tree()`).
- 09/12: para o humano — falta só rodar o fluxo interativo e colar o Output completo.
- Pendências fora do escopo desta passada:
  - `TurnBattle.gd:37`: mesmo padrão de screenshot em caminho absoluto e `get_image()` possivelmente nulo — arquivo está com outro agente, não tocar.
  - `SmallMob.mob_name` e `TurnBattle.beast_rigs` são campos mortos; `battle_context["active"]` é escrito e nunca lido/resetado.
  - `assets/ui/ui_theme.tres` já foi commitado pela frente de UI; conferir se não voltou a ficar untracked.

## Resultado (ao concluir)

_(preencher ao mover para `concluidos/`)_
